# AGENTS.md

> Living Document: verify against actual repo state, update when inaccurate.
<!-- Last verified: 2026-11-05 -->

## Overview

The shared comparison engine. Consumed by every Car and Home SDK. Owned by the Platform Team.
A change here is a change for every product; see "no by default" in the autonomy pattern.

## Quick Verify

| Action | Command | Notes |
|--------|---------|-------|
| **Test** | `python3 -m unittest discover -s tests -t .` | run from the repo root |
| **Lint** | None, rely on CI | |
| **Build** | N/A | pure Python stand-in |
| **Pre-commit hooks** | None | |

## Project Structure

- `src/handback_core/__init__.py`: `SCHEMA_VERSION`, `CompareConfig`, `compare()`
- `tests/`: unit tests

## Architecture

`compare(before, after, config)` filters each capture's regions by the config, then diffs labels.
Consumers never see regions; they get a `CompareResult`.

## Common Tasks

- **Adding a field to `CompareConfig`:** give it a default so existing consumers keep working, bump
  `SCHEMA_VERSION` (minor), add a test for the default, and open the follow-up tickets for every
  SDK that pins the old version. Landing order: this repo first, then the SDKs, then the wrappers.

## Git & Release

Conventional commits with the ticket key. Released by tag; SDKs bump their pin in their own MR.

## Gotchas

- A `SCHEMA_VERSION` bump breaks every SDK's pin test on purpose. That is the signal to open the
  SDK tickets, not a reason to skip the bump.
