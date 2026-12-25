import 'package:flutter_test/flutter_test.dart';

import 'package:cubo_magico/puzzle_engine/domain/entities/cube.dart';
import 'package:cubo_magico/puzzle_engine/domain/services/cube_piece.dart';
import 'package:cubo_magico/puzzle_engine/domain/services/cube_piece_extractor.dart';
import 'package:cubo_magico/puzzle_engine/domain/value_objects/cube_face.dart';
import 'package:cubo_magico/puzzle_engine/domain/value_objects/cube_color.dart';
import 'package:cubo_magico/puzzle_engine/domain/geometry/vector3.dart';

void main() {
  const extractor = CubePieceExtractor();

  group('CubePiece', () {
    test('should create a corner with three stickers', () {
      final piece = CubePiece(
        type: CubePieceType.corner,
        position: const Vector3(0, 0, 0),
        stickers: {
          CubeFace.up: CubeColor.white,
          CubeFace.front: CubeColor.green,
          CubeFace.right: CubeColor.red,
        },
      );

      expect(piece.stickerCount, 3);
      expect(piece.colors.length, 3);
    });

    test('should create an edge with two stickers', () {
      final piece = CubePiece(
        type: CubePieceType.edge,
        position: const Vector3(0, 0, 0),
        stickers: {
          CubeFace.up: CubeColor.white,
          CubeFace.front: CubeColor.green,
        },
      );

      expect(piece.stickerCount, 2);
    });

    test('should reject a corner with two stickers', () {
      expect(
        () => CubePiece(
          type: CubePieceType.corner,
          position: const Vector3(0, 0, 0),
          stickers: {
            CubeFace.up: CubeColor.white,
            CubeFace.front: CubeColor.green,
          },
        ),
        throwsArgumentError,
      );
    });

    test('should expose an immutable sticker map', () {
      final piece = CubePiece(
        type: CubePieceType.edge,
        position: const Vector3(0, 0, 0),
        stickers: {
          CubeFace.up: CubeColor.white,
          CubeFace.front: CubeColor.green,
        },
      );

      expect(
        () => piece.stickers[CubeFace.up] = CubeColor.red,
        throwsUnsupportedError,
      );
    });
  });

  group('CubePieceExtractor', () {
    test('should extract exactly eight corners from a solved cube', () {
      final pieces = extractor.extractCorners(Cube.solved());

      expect(pieces, hasLength(8));
      expect(
        pieces.every((piece) => piece.type == CubePieceType.corner),
        isTrue,
      );
    });

    test('should extract exactly twelve edges from a solved cube', () {
      final pieces = extractor.extractEdges(Cube.solved());

      expect(pieces, hasLength(12));
      expect(pieces.every((piece) => piece.type == CubePieceType.edge), isTrue);
    });

    test('should extract twenty movable pieces', () {
      final pieces = extractor.extractAll(Cube.solved());

      expect(pieces, hasLength(20));
      expect(pieces.where((p) => p.type == CubePieceType.corner), hasLength(8));
      expect(pieces.where((p) => p.type == CubePieceType.edge), hasLength(12));
    });

    test('should extract three stickers for every corner', () {
      final pieces = extractor.extractCorners(Cube.solved());

      expect(pieces.every((piece) => piece.stickerCount == 3), isTrue);
    });

    test('should extract two stickers for every edge', () {
      final pieces = extractor.extractEdges(Cube.solved());

      expect(pieces.every((piece) => piece.stickerCount == 2), isTrue);
    });

    test('should ignore the six center facelets', () {
      final pieces = extractor.extractAll(Cube.solved());

      expect(pieces, hasLength(20));
      expect(pieces.any((piece) => piece.stickerCount == 1), isFalse);
    });

    test('should preserve the colors of solved cube corners', () {
      final pieces = extractor.extractCorners(Cube.solved());

      for (final piece in pieces) {
        expect(piece.colors.toSet(), hasLength(3));
      }
    });

    test('should preserve the colors of solved cube edges', () {
      final pieces = extractor.extractEdges(Cube.solved());

      for (final piece in pieces) {
        expect(piece.colors.toSet(), hasLength(2));
      }
    });

    test('should return immutable piece collections', () {
      final pieces = extractor.extractAll(Cube.solved());

      expect(() => pieces.add(pieces.first), throwsUnsupportedError);
    });

    test('should return deterministic extraction order', () {
      final cube = Cube.solved();

      final first = extractor.extractAll(cube);
      final second = extractor.extractAll(cube);

      expect(first.length, second.length);

      for (var index = 0; index < first.length; index++) {
        expect(first[index].position, second[index].position);
        expect(first[index].stickers, second[index].stickers);
      }
    });
  });
}
