# Mutation Testing — CubeMoveEngine

## 1. Overview

This document describes the mutation testing strategy used
to evaluate the effectiveness of the Cubo Magico Puzzle
Engine test suite.

Mutation testing introduces controlled defects into
production code to verify whether automated tests can
detect incorrect behavior.

## 2. Scope

Target component:

- CubeMoveEngine

Testing techniques:

- Unit testing
- Property-based testing
- Independent reference testing
- Mutation testing

## 3. Baseline

The original test suite contains 415 passing tests.

| Metric | Result |
|---|---:|
| Baseline tests | 415 |
| Mutations executed | 4 |
| Killed | 4 |
| Survived | 0 |
| Inconclusive | 0 |
| Mutation Score | 100% |

## 4. Mutation catalog

| ID | Description | Status |
|---|---|---|
| M01 | Reverse clockwise direction | KILLED |
| M02 | Reverse counterclockwise direction | KILLED |
| M03 | Reverse both rotation directions | KILLED |
| M04 | Replace double turn with quarter turn | KILLED |

## 5. Experimental results

| Mutation | Passed | Failed |
|---|---:|---:|
| M01 | 381 | 34 |
| M02 | 381 | 34 |
| M03 | 395 | 20 |
| M04 | 386 | 29 |

## 6. Classification criteria

### KILLED

A mutation is classified as KILLED when:

- The original baseline passes.
- The mutant produces assertion failures.
- The original source is restored.
- Source integrity is verified using SHA256.
- The restored baseline passes.

### SURVIVED

A mutation is classified as SURVIVED when:

- Both original baselines pass.
- The mutant test suite also passes.

### INCONCLUSIVE

A mutation is classified as INCONCLUSIVE when
execution evidence is incomplete or inconsistent.

Examples:

- Compilation failure without assertion evidence.
- Failed original baseline.
- Missing exit code.
- Unverified source restoration.
- Incomplete execution log.

## 7. Mutation Score

Mutation Score is calculated as:

Killed / (Killed + Survived) * 100

Current experimental score:

4 / (4 + 0) * 100 = 100%

## 8. Execution

Run an individual mutation:

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass `
    -File .\scripts\mutation-test.ps1 `
    -MutationId M01