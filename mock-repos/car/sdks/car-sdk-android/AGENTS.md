# AGENTS.md

> Living Document: verify against actual repo state, update when inaccurate.
<!-- Last verified: 2026-11-05 -->

## Overview

Handback Car SDK for Android. Owns capture and session state; delegates the comparison to
`handback-core`. Consumed by the Flutter and React Native wrappers. Owned by the Platform Team.

## Quick Verify

| Action | Command | Notes |
|--------|---------|-------|
| **Test** | `python3 -m unittest discover -s tests -t .` | needs `core/handback-core` in the workspace |
| **Lint** | None, rely on CI | |
| **Build** | N/A | pure Python stand-in |
| **Pre-commit hooks** | None | |

## Project Structure

- `src/car_sdk_android/__init__.py`: `SDK_VERSION`, `REQUIRED_CORE_SCHEMA`, `WalkaroundSession`
- `tests/test_pin.py`: fails when the core schema moved and this SDK has not adopted it

## Architecture

`WalkaroundSession` takes a `CompareConfig`, collects two captures, calls `core.compare()`.
The SDK adds no fields of its own to the config; it forwards what the app passes.

## Common Tasks

- **Adopting a core schema bump:** set `REQUIRED_CORE_SCHEMA` to the new version, adopt the new
  field where the session builds or forwards the config, bump `SDK_VERSION` (minor), run tests.
  The wrappers pin `SDK_VERSION`; open their tickets after this lands.

## Git & Release

Conventional commits with the `CAR-` key. Branch `<type>/CAR-<n>-slug` from `main`.

## Gotchas

- Adopting the core bump before the core release is tagged leaves customers on a broken pin.
  Core first, then this repo, then the wrappers. See `domains/car/conventions/release-notes.md`.
