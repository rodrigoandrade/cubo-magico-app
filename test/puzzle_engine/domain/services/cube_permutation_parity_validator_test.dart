import 'dart:math';

import 'package:flutter_test/flutter_test.dart';

import 'package:cubo_magico/puzzle_engine/application/services/cube_move_engine.dart';
import 'package:cubo_magico/puzzle_engine/domain/entities/cube.dart';
import 'package:cubo_magico/puzzle_engine/domain/geometry/vector3.dart';
import 'package:cubo_magico/puzzle_engine/domain/services/cube_permutation_parity_validator.dart';
import 'package:cubo_magico/puzzle_engine/domain/services/cube_piece.dart';
import 'package:cubo_magico/puzzle_engine/domain/services/cube_piece_extractor.dart';
import 'package:cubo_magico/puzzle_engine/domain/value_objects/cube_color.dart';
import 'package:cubo_magico/puzzle_engine/domain/value_objects/cube_face.dart';
import 'package:cubo_magico/puzzle_engine/domain/value_objects/cube_move.dart';
import 'package:cubo_magico/puzzle_engine/domain/value_objects/cube_validation_error.dart';

void main() {
  const validator = CubePermutationParityValidator();
  const extractor = CubePieceExtractor();
  const engine = CubeMoveEngine();

  int index(CubeFace face, int row, int column) {
    return face.index * 9 + row * 3 + column;
  }

  CubeMove move(CubeFace face, MoveDirection direction) {
    return CubeMove(face: face, direction: direction);
  }

  Cube swapStickers(Cube cube, int firstIndex, int secondIndex) {
    final facelets = cube.facelets.toList();

    final firstColor = facelets[firstIndex];
    final secondColor = facelets[secondIndex];

    facelets[firstIndex] = secondColor;
    facelets[secondIndex] = firstColor;

    return Cube(facelets);
  }

  Cube replaceSticker(
    Cube cube,
    CubeFace face,
    int row,
    int column,
    CubeColor color,
  ) {
    final facelets = cube.facelets.toList();

    facelets[index(face, row, column)] = color;

    return Cube(facelets);
  }

  /// Swaps the identities of the UR and UF edges while
  /// keeping their reference stickers on the up face.
  Cube swapTwoEdges(Cube cube) {
    return swapStickers(
      cube,
      index(CubeFace.right, 0, 1),
      index(CubeFace.front, 0, 1),
    );
  }

  /// Swaps the identities of the URF and UFL corners.
  Cube swapTwoCorners(Cube cube) {
    return swapStickers(
      cube,
      index(CubeFace.right, 0, 0),
      index(CubeFace.left, 0, 2),
    );
  }

  group('CubePermutationParityValidator', () {
    test('should accept a solved cube', () {
      final result = validator.validate(Cube.solved());

      expect(result.isValid, isTrue);
    });

    test('should return even parity for solved corners', () {
      final corners = extractor.extractCorners(Cube.solved());

      final parity = validator.cornerParity(corners);

      expect(parity, 0);
    });

    test('should return even parity for solved edges', () {
      final edges = extractor.extractEdges(Cube.solved());

      final parity = validator.edgeParity(edges);

      expect(parity, 0);
    });

    test('should validate pieces independently of input order', () {
      final pieces = extractor.extractAll(Cube.solved());

      final result = validator.validatePieces(pieces.reversed);

      expect(result.isValid, isTrue);
    });

    test('should accept every basic legal move', () {
      for (final face in CubeFace.values) {
        for (final direction in MoveDirection.values) {
          final cube = engine.applyMove(Cube.solved(), move(face, direction));

          final result = validator.validate(cube);

          expect(
            result.isValid,
            isTrue,
            reason: 'Failed for $face and $direction',
          );
        }
      }
    });

    test('should return odd parity for a quarter turn', () {
      final cube = engine.applyMove(
        Cube.solved(),
        move(CubeFace.right, MoveDirection.clockwise),
      );

      final corners = extractor.extractCorners(cube);
      final edges = extractor.extractEdges(cube);

      expect(validator.cornerParity(corners), 1);

      expect(validator.edgeParity(edges), 1);
    });

    test('should return even parity for a double turn', () {
      final cube = engine.applyMove(
        Cube.solved(),
        move(CubeFace.right, MoveDirection.doubleTurn),
      );

      final corners = extractor.extractCorners(cube);
      final edges = extractor.extractEdges(cube);

      expect(validator.cornerParity(corners), 0);

      expect(validator.edgeParity(edges), 0);
    });

    test('should restore parity after a move and its inverse', () {
      final original = Cube.solved();

      final cubeMove = move(CubeFace.right, MoveDirection.clockwise);

      final moved = engine.applyMove(original, cubeMove);

      final restored = engine.applyMove(moved, cubeMove.inverse);

      final result = validator.validate(restored);

      expect(restored, original);
      expect(result.isValid, isTrue);
    });

    test('should reject a single swap of two edges', () {
      final cube = swapTwoEdges(Cube.solved());

      final result = validator.validate(cube);

      expect(result.isValid, isFalse);
    });

    test('should reject a single swap of two corners', () {
      final cube = swapTwoCorners(Cube.solved());

      final result = validator.validate(cube);

      expect(result.isValid, isFalse);
    });

    test('should accept simultaneous swaps of corners and edges', () {
      var cube = Cube.solved();

      cube = swapTwoEdges(cube);
      cube = swapTwoCorners(cube);

      final corners = extractor.extractCorners(cube);
      final edges = extractor.extractEdges(cube);

      final cornersParity = validator.cornerParity(corners);

      final edgesParity = validator.edgeParity(edges);

      final result = validator.validate(cube);

      expect(cornersParity, 1);
      expect(edgesParity, 1);
      expect(result.isValid, isTrue);
    });

    test('should return the expected permutation parity error', () {
      final cube = swapTwoEdges(Cube.solved());

      final result = validator.validate(cube);

      expect(
        result.hasError(CubeValidationError.invalidPermutationParity),
        isTrue,
      );
    });

    test('should reject an empty piece collection', () {
      final result = validator.validatePieces([]);

      expect(result.isValid, isFalse);
    });

    test('should reject a collection with missing corners', () {
      final corners = extractor.extractCorners(Cube.solved()).take(7);

      final parity = validator.cornerParity(corners);

      expect(parity, isNull);
    });

    test('should reject a collection with missing edges', () {
      final edges = extractor.extractEdges(Cube.solved()).take(11);

      final parity = validator.edgeParity(edges);

      expect(parity, isNull);
    });

    test('should reject duplicated corner identities', () {
      final cube = replaceSticker(
        Cube.solved(),
        CubeFace.left,
        0,
        2,
        CubeColor.red,
      );

      final corners = extractor.extractCorners(cube);

      final parity = validator.cornerParity(corners);

      expect(parity, isNull);
    });

    test('should reject duplicated edge identities', () {
      final cube = replaceSticker(
        Cube.solved(),
        CubeFace.right,
        0,
        1,
        CubeColor.green,
      );

      final edges = extractor.extractEdges(cube);

      final parity = validator.edgeParity(edges);

      expect(parity, isNull);
    });

    test('should reject an unknown corner identity', () {
      final cube = replaceSticker(
        Cube.solved(),
        CubeFace.right,
        0,
        0,
        CubeColor.white,
      );

      final corners = extractor.extractCorners(cube);

      final parity = validator.cornerParity(corners);

      expect(parity, isNull);
    });

    test('should reject an unknown edge identity', () {
      final cube = replaceSticker(
        Cube.solved(),
        CubeFace.right,
        0,
        1,
        CubeColor.white,
      );

      final edges = extractor.extractEdges(cube);

      final parity = validator.edgeParity(edges);

      expect(parity, isNull);
    });

    test('should reject an invalid corner position', () {
      final corners = extractor.extractCorners(Cube.solved()).toList();

      final originalCorner = corners.first;

      corners[0] = CubePiece(
        type: CubePieceType.corner,
        position: const Vector3(0, 0, 0),
        stickers: originalCorner.stickers,
      );

      final parity = validator.cornerParity(corners);

      expect(parity, isNull);
    });

    test('should reject an incorrect piece type', () {
      final edges = extractor.extractEdges(Cube.solved()).take(8);

      final parity = validator.cornerParity(edges);

      expect(parity, isNull);
    });

    test('should accept a legal sequence of moves', () {
      final cube = engine.applyMoves(Cube.solved(), [
        move(CubeFace.right, MoveDirection.clockwise),
        move(CubeFace.up, MoveDirection.clockwise),
        move(CubeFace.front, MoveDirection.counterClockwise),
        move(CubeFace.left, MoveDirection.doubleTurn),
        move(CubeFace.down, MoveDirection.clockwise),
        move(CubeFace.back, MoveDirection.counterClockwise),
      ]);

      final result = validator.validate(cube);

      expect(result.isValid, isTrue);
    });

    test('should preserve parity after random legal sequences', () {
      final random = Random(42);

      for (var sequence = 0; sequence < 100; sequence++) {
        var cube = Cube.solved();

        for (var step = 0; step < 30; step++) {
          final face = CubeFace.values[random.nextInt(CubeFace.values.length)];

          final direction =
              MoveDirection.values[random.nextInt(MoveDirection.values.length)];

          cube = engine.applyMove(cube, move(face, direction));

          final result = validator.validate(cube);

          expect(
            result.isValid,
            isTrue,
            reason: 'Failed at sequence $sequence, step $step',
          );
        }
      }
    });

    test('should restore the cube after four quarter turns', () {
      final original = Cube.solved();

      final cubeMove = move(CubeFace.right, MoveDirection.clockwise);

      final restored = engine.applyMoves(original, [
        cubeMove,
        cubeMove,
        cubeMove,
        cubeMove,
      ]);

      final corners = extractor.extractCorners(restored);

      final edges = extractor.extractEdges(restored);

      final result = validator.validate(restored);

      expect(restored, original);
      expect(validator.cornerParity(corners), 0);
      expect(validator.edgeParity(edges), 0);
      expect(result.isValid, isTrue);
    });
  });
}
