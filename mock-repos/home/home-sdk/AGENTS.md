# AGENTS.md

> Living Document: verify against actual repo state, update when inaccurate.
<!-- Last verified: 2026-11-05 -->

## Overview

Handback Home SDK, one codebase for both platforms. Owns rooms and inspection state; delegates
the comparison to `handback-core`. Consumed by the Flutter wrapper. Owned by the Platform Team.

## Quick Verify

| Action | Command | Notes |
|--------|---------|-------|
| **Test** | `python3 -m unittest discover -s tests -t .` | needs `core/handback-core` in the workspace |
| **Lint** | None, rely on CI | |
| **Build** | N/A | pure Python stand-in |
| **Pre-commit hooks** | None | |

## Project Structure

- `src/home_sdk/__init__.py`: `SDK_VERSION`, `REQUIRED_CORE_SCHEMA`, `RoomInspection`
- `tests/test_pin.py`: fails when the core schema moved and this SDK has not adopted it

## Architecture

`RoomInspection` holds a move-in and a move-out capture per room and calls `core.compare()` per
room on `finish()`.

## Common Tasks

- **Adopting a core schema bump:** set `REQUIRED_CORE_SCHEMA`, adopt the field, bump `SDK_VERSION`
  (minor), run tests. The wrapper pins `SDK_VERSION`; open its ticket after this lands.

## Git & Release

Conventional commits with the `HOME-` key. Branch `<type>/HOME-<n>-slug` from `main`.

## Gotchas

- None known.
