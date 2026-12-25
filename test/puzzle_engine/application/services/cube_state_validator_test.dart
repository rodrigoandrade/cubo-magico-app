import 'dart:math';

import 'package:cubo_magico/puzzle_engine/application/services/cube_move_engine.dart';
import 'package:cubo_magico/puzzle_engine/application/services/cube_notation_parser.dart';
import 'package:cubo_magico/puzzle_engine/application/services/cube_scrambler.dart';
import 'package:cubo_magico/puzzle_engine/application/services/cube_state_validator.dart';
import 'package:cubo_magico/puzzle_engine/domain/entities/cube.dart';
import 'package:cubo_magico/puzzle_engine/domain/value_objects/cube_color.dart';
import 'package:cubo_magico/puzzle_engine/domain/value_objects/cube_face.dart';
import 'package:cubo_magico/puzzle_engine/domain/value_objects/cube_validation_error.dart';
import 'package:cubo_magico/puzzle_engine/domain/value_objects/cube_validation_result.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const validator = CubeStateValidator();
  const parser = CubeNotationParser();
  const engine = CubeMoveEngine();

  List<CubeColor> replaceFacelet(
    List<CubeColor> original,
    int index,
    CubeColor color,
  ) {
    final result = List<CubeColor>.of(original);
    result[index] = color;
    return result;
  }

  List<CubeColor> swapFacelets(
    List<CubeColor> original,
    int first,
    int second,
  ) {
    final result = List<CubeColor>.of(original);

    final temporary = result[first];
    result[first] = result[second];
    result[second] = temporary;

    return result;
  }

  group('CubeValidationResult', () {
    test('should create a valid result', () {
      final result = CubeValidationResult.valid();

      expect(result.isValid, isTrue);
      expect(result.isInvalid, isFalse);
      expect(result.errors, isEmpty);
      expect(result.errorCount, 0);
    });

    test('should create an invalid result', () {
      final result = CubeValidationResult.invalid([
        CubeValidationError.invalidColorCount,
      ]);

      expect(result.isValid, isFalse);
      expect(result.isInvalid, isTrue);
      expect(result.errorCount, 1);
    });

    test('should reject an invalid result without errors', () {
      expect(() => CubeValidationResult.invalid([]), throwsArgumentError);
    });

    test('should remove duplicated errors', () {
      final result = CubeValidationResult([
        CubeValidationError.invalidCenter,
        CubeValidationError.invalidCenter,
        CubeValidationError.invalidColorCount,
      ]);

      expect(result.errorCount, 2);
    });

    test('should identify a specific error', () {
      final result = CubeValidationResult([CubeValidationError.invalidCenter]);

      expect(result.hasError(CubeValidationError.invalidCenter), isTrue);

      expect(result.hasError(CubeValidationError.invalidColorCount), isFalse);
    });

    test('should expose an immutable collection of errors', () {
      final result = CubeValidationResult([CubeValidationError.invalidCenter]);

      expect(
        () => result.errors.add(CubeValidationError.invalidColorCount),
        throwsUnsupportedError,
      );
    });

    test('should not be affected by external collection changes', () {
      final errors = <CubeValidationError>{CubeValidationError.invalidCenter};

      final result = CubeValidationResult(errors);

      errors.clear();

      expect(result.errorCount, 1);
      expect(result.hasError(CubeValidationError.invalidCenter), isTrue);
    });

    test('should allow an empty default result', () {
      final result = CubeValidationResult(const []);

      expect(result.isValid, isTrue);
    });

    test('should represent a valid result as text', () {
      final result = CubeValidationResult.valid();

      expect(result.toString(), 'CubeValidationResult.valid');
    });

    test('should represent an invalid result as text', () {
      final result = CubeValidationResult.invalid([
        CubeValidationError.invalidCenter,
      ]);

      expect(result.toString(), contains('invalidCenter'));
    });
  });

  group('Valid cube states', () {
    test('should validate a solved cube', () {
      final result = validator.validate(Cube.solved());

      expect(result.isValid, isTrue);
      expect(result.errors, isEmpty);
    });

    test('should validate the raw facelets of a solved cube', () {
      final result = validator.validateFacelets(Cube.solved().facelets);

      expect(result.isValid, isTrue);
    });

    test('should validate a cube after a single move', () {
      final moves = parser.parse('R');

      final cube = engine.applyMoves(Cube.solved(), moves);

      expect(validator.validate(cube).isValid, isTrue);
    });

    test('should validate a cube after a double move', () {
      final moves = parser.parse('F2');

      final cube = engine.applyMoves(Cube.solved(), moves);

      expect(validator.validate(cube).isValid, isTrue);
    });

    test('should validate a cube after an inverse move', () {
      final moves = parser.parse("U'");

      final cube = engine.applyMoves(Cube.solved(), moves);

      expect(validator.validate(cube).isValid, isTrue);
    });

    test('should validate a cube after a standard algorithm', () {
      final moves = parser.parse("R U R' U'");

      final cube = engine.applyMoves(Cube.solved(), moves);

      expect(validator.validate(cube).isValid, isTrue);
    });

    test('should validate a cube after a longer algorithm', () {
      final moves = parser.parse("R U R' U' F2 D L' B U2 R2 F' D'");

      final cube = engine.applyMoves(Cube.solved(), moves);

      expect(validator.validate(cube).isValid, isTrue);
    });

    test('should validate a scrambled cube', () {
      final scrambler = CubeScrambler(random: Random(42));

      final cube = engine.applyMoves(Cube.solved(), scrambler.generate());

      expect(validator.validate(cube).isValid, isTrue);
    });

    test('should validate multiple deterministic scrambles', () {
      for (var seed = 0; seed < 50; seed++) {
        final scrambler = CubeScrambler(random: Random(seed));

        final cube = engine.applyMoves(
          Cube.solved(),
          scrambler.generate(length: 50),
        );

        final result = validator.validate(cube);

        expect(
          result.isValid,
          isTrue,
          reason: 'Scramble with seed $seed must be valid.',
        );
      }
    });

    test('should validate a cube restored by inverse moves', () {
      final moves = parser.parse("R U F2 L' D B");

      var cube = engine.applyMoves(Cube.solved(), moves);

      cube = engine.applyMoves(
        cube,
        moves.reversed.map((move) => move.inverse).toList(),
      );

      expect(cube.isSolved, isTrue);
      expect(validator.validate(cube).isValid, isTrue);
    });
  });

  group('Facelet count validation', () {
    test('should reject an empty list', () {
      final result = validator.validateFacelets([]);

      expect(result.isInvalid, isTrue);
      expect(result.hasError(CubeValidationError.invalidFaceletCount), isTrue);
    });

    test('should reject a list with one facelet', () {
      final result = validator.validateFacelets([CubeColor.white]);

      expect(result.hasError(CubeValidationError.invalidFaceletCount), isTrue);
    });

    test('should reject a list with 53 facelets', () {
      final facelets = Cube.solved().facelets.take(53).toList();

      final result = validator.validateFacelets(facelets);

      expect(result.hasError(CubeValidationError.invalidFaceletCount), isTrue);
    });

    test('should reject a list with 55 facelets', () {
      final facelets = [...Cube.solved().facelets, CubeColor.white];

      final result = validator.validateFacelets(facelets);

      expect(result.hasError(CubeValidationError.invalidFaceletCount), isTrue);
    });

    test('should reject a list with 100 facelets', () {
      final facelets = List<CubeColor>.filled(100, CubeColor.green);

      final result = validator.validateFacelets(facelets);

      expect(result.hasError(CubeValidationError.invalidFaceletCount), isTrue);
    });

    test('should not perform other checks on an incomplete state', () {
      final result = validator.validateFacelets([]);

      expect(result.errorCount, 1);
      expect(result.hasError(CubeValidationError.invalidColorCount), isFalse);
      expect(result.hasError(CubeValidationError.invalidCenter), isFalse);
    });

    test('should accept exactly 54 facelets', () {
      final result = validator.validateFacelets(Cube.solved().facelets);

      expect(result.hasError(CubeValidationError.invalidFaceletCount), isFalse);
    });

    test('should not throw when validating an incomplete list', () {
      expect(
        () => validator.validateFacelets([CubeColor.red, CubeColor.blue]),
        returnsNormally,
      );
    });
  });

  group('Color count validation', () {
    test('should reject a cube containing only one color', () {
      final facelets = List<CubeColor>.filled(
        Cube.totalFacelets,
        CubeColor.white,
      );

      final result = validator.validateFacelets(facelets);

      expect(result.hasError(CubeValidationError.invalidColorCount), isTrue);
    });

    test('should reject ten white and eight yellow facelets', () {
      final facelets = replaceFacelet(
        Cube.solved().facelets,
        9,
        CubeColor.white,
      );

      final result = validator.validateFacelets(facelets);

      expect(result.hasError(CubeValidationError.invalidColorCount), isTrue);
    });

    test('should reject an incorrect red color count', () {
      final facelets = replaceFacelet(Cube.solved().facelets, 0, CubeColor.red);

      final result = validator.validateFacelets(facelets);

      expect(result.hasError(CubeValidationError.invalidColorCount), isTrue);
    });

    test('should reject an incorrect orange color count', () {
      final facelets = replaceFacelet(
        Cube.solved().facelets,
        0,
        CubeColor.orange,
      );

      final result = validator.validateFacelets(facelets);

      expect(result.hasError(CubeValidationError.invalidColorCount), isTrue);
    });

    test('should reject an incorrect blue color count', () {
      final facelets = replaceFacelet(
        Cube.solved().facelets,
        0,
        CubeColor.blue,
      );

      final result = validator.validateFacelets(facelets);

      expect(result.hasError(CubeValidationError.invalidColorCount), isTrue);
    });

    test('should reject an incorrect green color count', () {
      final facelets = replaceFacelet(
        Cube.solved().facelets,
        0,
        CubeColor.green,
      );

      final result = validator.validateFacelets(facelets);

      expect(result.hasError(CubeValidationError.invalidColorCount), isTrue);
    });

    test('should accept nine occurrences of every color', () {
      final result = validator.validate(Cube.solved());

      expect(result.hasError(CubeValidationError.invalidColorCount), isFalse);
    });

    test('should preserve valid color counts after swapping facelets', () {
      final facelets = swapFacelets(Cube.solved().facelets, 0, 9);

      final result = validator.validateFacelets(facelets);

      expect(result.hasError(CubeValidationError.invalidColorCount), isFalse);
    });

    test('should not modify the original facelet list', () {
      final facelets = List<CubeColor>.of(Cube.solved().facelets);
      final original = List<CubeColor>.of(facelets);

      validator.validateFacelets(facelets);

      expect(facelets, original);
    });

    test('should return a single color count error', () {
      final facelets = replaceFacelet(
        Cube.solved().facelets,
        0,
        CubeColor.yellow,
      );

      final result = validator.validateFacelets(facelets);

      expect(result.errorCount, 1);
      expect(result.hasError(CubeValidationError.invalidColorCount), isTrue);
    });
  });

  group('Center validation', () {
    test('should accept all expected centers', () {
      final result = validator.validate(Cube.solved());

      expect(result.hasError(CubeValidationError.invalidCenter), isFalse);
    });

    test('should reject an incorrect up center', () {
      final facelets = replaceFacelet(Cube.solved().facelets, 4, CubeColor.red);

      final result = validator.validateFacelets(facelets);

      expect(result.hasError(CubeValidationError.invalidCenter), isTrue);
    });

    test('should reject an incorrect down center', () {
      final facelets = replaceFacelet(
        Cube.solved().facelets,
        13,
        CubeColor.white,
      );

      final result = validator.validateFacelets(facelets);

      expect(result.hasError(CubeValidationError.invalidCenter), isTrue);
    });

    test('should reject an incorrect left center', () {
      final facelets = replaceFacelet(
        Cube.solved().facelets,
        22,
        CubeColor.green,
      );

      final result = validator.validateFacelets(facelets);

      expect(result.hasError(CubeValidationError.invalidCenter), isTrue);
    });

    test('should reject an incorrect right center', () {
      final facelets = replaceFacelet(
        Cube.solved().facelets,
        31,
        CubeColor.orange,
      );

      final result = validator.validateFacelets(facelets);

      expect(result.hasError(CubeValidationError.invalidCenter), isTrue);
    });

    test('should reject an incorrect front center', () {
      final facelets = replaceFacelet(
        Cube.solved().facelets,
        40,
        CubeColor.blue,
      );

      final result = validator.validateFacelets(facelets);

      expect(result.hasError(CubeValidationError.invalidCenter), isTrue);
    });

    test('should reject an incorrect back center', () {
      final facelets = replaceFacelet(
        Cube.solved().facelets,
        49,
        CubeColor.green,
      );

      final result = validator.validateFacelets(facelets);

      expect(result.hasError(CubeValidationError.invalidCenter), isTrue);
    });

    test('should reject two swapped centers with valid color counts', () {
      final facelets = swapFacelets(Cube.solved().facelets, 4, 13);

      final result = validator.validateFacelets(facelets);

      expect(result.hasError(CubeValidationError.invalidCenter), isTrue);

      expect(result.hasError(CubeValidationError.invalidColorCount), isFalse);
    });

    test('should report center and color errors together', () {
      final facelets = replaceFacelet(Cube.solved().facelets, 4, CubeColor.red);

      final result = validator.validateFacelets(facelets);

      expect(result.errorCount, 2);

      expect(result.hasError(CubeValidationError.invalidCenter), isTrue);

      expect(result.hasError(CubeValidationError.invalidColorCount), isTrue);
    });

    test('should use the center color defined by CubeFace', () {
      final facelets = List<CubeColor>.of(Cube.solved().facelets);

      for (final face in CubeFace.values) {
        final index = face.index * 9 + 4;

        expect(facelets[index], face.centerColor);
      }

      expect(validator.validateFacelets(facelets).isValid, isTrue);
    });
  });

  group('Validator behavior', () {
    test('should return equivalent results on repeated validation', () {
      final cube = Cube.solved();

      final first = validator.validate(cube);
      final second = validator.validate(cube);

      expect(first.errors, second.errors);
      expect(first.isValid, second.isValid);
    });

    test('should not modify the cube', () {
      final cube = Cube.solved();
      final original = cube.copy();

      validator.validate(cube);

      expect(cube, original);
    });

    test('should not share errors between independent validations', () {
      final invalid = validator.validateFacelets([]);

      final valid = validator.validate(Cube.solved());

      expect(invalid.isInvalid, isTrue);
      expect(valid.isValid, isTrue);
    });

    test('should validate an entity with incorrect color counts', () {
      final facelets = replaceFacelet(
        Cube.solved().facelets,
        0,
        CubeColor.green,
      );

      final cube = Cube(facelets);

      final result = validator.validate(cube);

      expect(result.hasError(CubeValidationError.invalidColorCount), isTrue);
    });

    test('should validate a long sequence of legal moves', () {
      final scrambler = CubeScrambler(random: Random(123));

      final cube = engine.applyMoves(
        Cube.solved(),
        scrambler.generate(length: 500),
      );

      expect(validator.validate(cube).isValid, isTrue);
    });

    test('should expose an immutable validation result', () {
      final result = validator.validateFacelets([]);

      expect(() => result.errors.clear(), throwsUnsupportedError);
    });
  });
}
