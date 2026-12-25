import 'package:flutter_test/flutter_test.dart';

import 'package:cubo_magico/puzzle_engine/application/services/cube_move_engine.dart';
import 'package:cubo_magico/puzzle_engine/application/services/cube_notation_parser.dart';
import 'package:cubo_magico/puzzle_engine/domain/entities/cube.dart';
import 'package:cubo_magico/puzzle_engine/domain/services/cube_piece.dart';
import 'package:cubo_magico/puzzle_engine/domain/services/cube_piece_extractor.dart';
import 'package:cubo_magico/puzzle_engine/domain/services/cube_piece_validator.dart';
import 'package:cubo_magico/puzzle_engine/domain/value_objects/cube_color.dart';
import 'package:cubo_magico/puzzle_engine/domain/value_objects/cube_validation_error.dart';

void main() {
  const extractor = CubePieceExtractor();
  const validator = CubePieceValidator();
  const engine = CubeMoveEngine();
  const parser = CubeNotationParser();

  group('CubePieceValidator', () {
    test('should validate a solved cube', () {
      final result = validator.validate(Cube.solved());

      expect(result.isValid, isTrue);
      expect(result.errors, isEmpty);
    });

    test('should extract exactly eight corners', () {
      final cube = Cube.solved();
      const extractor = CubePieceExtractor();

      final corners = extractor.extractCorners(cube);

      expect(corners, hasLength(8));
      expect(
        corners.every((piece) => piece.type == CubePieceType.corner),
        isTrue,
      );
    });

    test('should extract exactly twelve edges', () {
      final cube = Cube.solved();
      const extractor = CubePieceExtractor();

      final edges = extractor.extractEdges(cube);

      expect(edges, hasLength(12));

      for (final piece in edges) {
        expect(piece.type, CubePieceType.edge);
        expect(piece.stickers.length, 2);
      }
    });

    test('should extract exactly eight corners', () {
      final cube = Cube.solved();
      const extractor = CubePieceExtractor();

      final corners = extractor.extractCorners(cube);

      expect(corners, hasLength(8));
      expect(
        corners.every((piece) => piece.type == CubePieceType.corner),
        isTrue,
      );
    });

    test('should detect a duplicated corner', () {
      final pieces = extractor.extractAll(Cube.solved()).toList();

      final corners = pieces
          .where((piece) => piece.type == CubePieceType.corner)
          .toList();

      final secondCornerIndex = pieces.indexOf(corners[1]);
      pieces[secondCornerIndex] = corners[0];

      final result = validator.validatePieces(pieces);

      expect(result.hasError(CubeValidationError.duplicatedCorner), isTrue);
      expect(result.hasError(CubeValidationError.missingCorner), isTrue);
    });

    test('should detect a missing corner', () {
      final pieces = extractor.extractAll(Cube.solved()).toList();

      pieces.removeWhere((piece) => piece.type == CubePieceType.corner);

      final result = validator.validatePieces(pieces);

      expect(result.hasError(CubeValidationError.missingCorner), isTrue);
      expect(result.hasError(CubeValidationError.invalidCorner), isTrue);
    });

    test('should detect a duplicated edge', () {
      final pieces = extractor.extractAll(Cube.solved()).toList();

      final edges = pieces
          .where((piece) => piece.type == CubePieceType.edge)
          .toList();

      final secondEdgeIndex = pieces.indexOf(edges[1]);
      pieces[secondEdgeIndex] = edges[0];

      final result = validator.validatePieces(pieces);

      expect(result.hasError(CubeValidationError.duplicatedEdge), isTrue);
      expect(result.hasError(CubeValidationError.missingEdge), isTrue);
    });

    test('should detect a missing edge', () {
      final pieces = extractor.extractAll(Cube.solved()).toList();

      pieces.removeWhere((piece) => piece.type == CubePieceType.edge);

      final result = validator.validatePieces(pieces);

      expect(result.hasError(CubeValidationError.missingEdge), isTrue);
      expect(result.hasError(CubeValidationError.invalidEdge), isTrue);
    });

    test('should detect an invalid corner color combination', () {
      final pieces = extractor.extractAll(Cube.solved()).toList();

      final cornerIndex = pieces.indexWhere(
        (piece) => piece.type == CubePieceType.corner,
      );

      final original = pieces[cornerIndex];

      pieces[cornerIndex] = CubePiece(
        type: CubePieceType.corner,
        position: original.position,
        stickers: {
          for (final face in original.stickers.keys) face: CubeColor.white,
        },
      );

      final result = validator.validatePieces(pieces);

      expect(result.hasError(CubeValidationError.invalidCorner), isTrue);
    });

    test('should detect an invalid edge color combination', () {
      final pieces = extractor.extractAll(Cube.solved()).toList();

      final edgeIndex = pieces.indexWhere(
        (piece) => piece.type == CubePieceType.edge,
      );

      final original = pieces[edgeIndex];

      pieces[edgeIndex] = CubePiece(
        type: CubePieceType.edge,
        position: original.position,
        stickers: {
          for (final face in original.stickers.keys) face: CubeColor.white,
        },
      );

      final result = validator.validatePieces(pieces);

      expect(result.hasError(CubeValidationError.invalidEdge), isTrue);
    });

    test('should validate a cube after legal moves', () {
      final moves = parser.parse("R U R' U' F2 L D'");

      final scrambled = engine.applyMoves(Cube.solved(), moves);

      final result = validator.validate(scrambled);

      expect(result.isValid, isTrue);
    });

    test('should validate a cube after a long legal sequence', () {
      final moves = parser.parse("R U R' U' F B L D R2 U2 F2 B2 L2 D2");

      final scrambled = engine.applyMoves(Cube.solved(), moves);

      final result = validator.validate(scrambled);

      expect(result.isValid, isTrue);
    });

    test('should validate an empty sequence', () {
      final scrambled = engine.applyMoves(Cube.solved(), []);

      final result = validator.validate(scrambled);

      expect(result.isValid, isTrue);
    });

    test('should preserve the original piece collection', () {
      final pieces = extractor.extractAll(Cube.solved());
      final originalLength = pieces.length;

      validator.validatePieces(pieces);

      expect(pieces, hasLength(originalLength));
    });
  });
}
