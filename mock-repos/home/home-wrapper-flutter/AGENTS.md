# AGENTS.md

> Living Document: verify against actual repo state, update when inaccurate.
<!-- Last verified: 2026-11-05 -->

## Overview

Handback Home plugin for Flutter. Exposes one option surface to apps on top of `home-sdk`.
Owned by the Platform Team.

## Quick Verify

| Action | Command | Notes |
|--------|---------|-------|
| **Test** | `python3 -m unittest discover -s tests -t .` | needs core and `home/home-sdk` in the workspace |
| **Lint** | None, rely on CI | |
| **Build** | N/A | pure Python stand-in |
| **Pre-commit hooks** | None | |

## Project Structure

- `src/home_wrapper_flutter/__init__.py`: `PLUGIN_VERSION`, `REQUIRED_SDK_VERSION`, `SUPPORTED_OPTIONS`, `HomeInspector`
- `tests/`: pin test and option surface

## Architecture

App options (camelCase) map to `CompareConfig` fields. Unknown options raise.

## Common Tasks

- **Exposing a new SDK option:** bump `REQUIRED_SDK_VERSION`, add the option to `SUPPORTED_OPTIONS`
  and `_OPTION_TO_FIELD`, add a forwarding test, bump `PLUGIN_VERSION` (minor).

## Git & Release

Conventional commits with the `HOME-` key. Branch `<type>/HOME-<n>-slug` from `main`.

## Gotchas

- `SUPPORTED_OPTIONS` is user-visible API. Adding is "yes if green" once the SDK shipped it;
  changing or removing is "no by default".
