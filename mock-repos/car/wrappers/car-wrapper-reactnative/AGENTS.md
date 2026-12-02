# AGENTS.md

> Living Document: verify against actual repo state, update when inaccurate.
<!-- Last verified: 2026-11-05 -->

## Overview

Handback Car plugin for React Native. Bundles both native SDKs and exposes one option surface to apps.
Owned by the Platform Team.

## Quick Verify

| Action | Command | Notes |
|--------|---------|-------|
| **Test** | `python3 -m unittest discover -s tests -t .` | needs core and both Car SDKs in the workspace |
| **Lint** | None, rely on CI | |
| **Build** | N/A | pure Python stand-in |
| **Pre-commit hooks** | None | |

## Project Structure

- `src/car_wrapper_reactnative/__init__.py`: `PLUGIN_VERSION`, `REQUIRED_SDK_VERSION`, `SUPPORTED_OPTIONS`, `CarScanner`
- `tests/test_pins.py`: fails when an SDK moved and this plugin has not adopted it
- `tests/test_options.py`: the option surface, including rejection of unknown options

## Architecture

App options (camelCase) map to `CompareConfig` fields through `_OPTION_TO_FIELD`. Unknown options
raise. This is deliberate: a silently ignored option is a support ticket three weeks later.

## Common Tasks

- **Exposing a new SDK option:** bump `REQUIRED_SDK_VERSION` to the SDK release that has it, add
  the option to `SUPPORTED_OPTIONS` and `_OPTION_TO_FIELD`, add a forwarding test, bump
  `PLUGIN_VERSION` (minor). Both SDKs must have shipped the option first.

## Git & Release

Conventional commits with the `CAR-` key. Branch `<type>/CAR-<n>-slug` from `main`.

## Gotchas

- `SUPPORTED_OPTIONS` is user-visible API. Adding an option that the SDK already released is
  "yes if green"; changing or removing one is "no by default".
