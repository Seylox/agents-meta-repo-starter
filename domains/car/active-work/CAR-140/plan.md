# CAR-140 implementation plan

Written 2026-10-20 from the tickets, before any code. Verify against the repos before acting;
the constants below are what the repos held on that date. See `../CAR-140.md` for state.

## Sanity check (plan-before-acting)

- **State**: the schema lives in `core/handback-core/src/handback_core/__init__.py`
  (`SCHEMA_VERSION`, `CompareConfig`). Each SDK's `REQUIRED_CORE_SCHEMA` and each wrapper's
  `REQUIRED_SDK_VERSION` pin it. Source of truth for versions: the tags, not the constants.
- **Feedback**: pin tests in every repo; a forwarding test per SDK; an option test per wrapper.
  Quick Verify is the same command everywhere.
- **Blast radius**: both Car SDKs, both Car wrappers, and `home-sdk` (pins the same core).
- **Ordering**: core, then SDKs, then wrappers. Tag before pin. See
  `../../workflows/cross-repo-changes.md`.

## Per repo

### 1. handback-core (CAR-141)

- `CompareConfig`: add `compare_timeout_ms: int = 8000` after `ignore_glare`.
- `SCHEMA_VERSION`: `"1.4.0"` to `"1.5.0"`.
- `compare()`: no behavior change in the stand-in; the real engine reads the ceiling here.
- Test: default is 8000; a config built with 15000 keeps it.
- README: mention the field and its default.
- Expected: both Car SDK pin tests and the Home SDK pin test turn red. Leave them red.
- Bucket: **no by default** (core schema). Supervised, user owns.

### 2. car-sdk-android (CAR-142) and car-sdk-ios (CAR-143)

- `REQUIRED_CORE_SCHEMA`: `"1.4.0"` to `"1.5.0"`.
- `WalkaroundSession`: forwards the config unchanged; confirm, do not change.
- Test: a session built with `compare_timeout_ms=15000` carries it into the comparison.
- `SDK_VERSION`: `"3.2.0"` to `"3.3.0"`.
- README: release entry naming schema 1.5.0.
- Expected: both wrapper pin tests turn red.
- Bucket: **ask first** (adopting a schema bump). One worktree each; can run in parallel.

### 3. car-wrapper-flutter (CAR-144) and car-wrapper-reactnative (CAR-145)

- `REQUIRED_SDK_VERSION`: `"3.2.0"` to `"3.3.0"`.
- `SUPPORTED_OPTIONS`: add `compareTimeoutMs` with type `int`; `_OPTION_TO_FIELD`: map it to
  `compare_timeout_ms`.
- Test: `config_from_options({"compareTimeoutMs": 15000}).compare_timeout_ms == 15000`; the
  existing "unknown option is rejected" test keeps its subject or picks another unknown name.
- `PLUGIN_VERSION`: `"2.1.0"` to `"2.2.0"`.
- README: release entry in the app's words, naming SDK 3.3.0.
- Bucket: **yes if green** once both SDK tags exist and the pin is bumped. Candidates for an
  unattended run; CAR-145 mirrors CAR-144.

## Verification per step

```bash
python3 -m unittest discover -s tests -t .      # in the repo just changed
```

plus, after the core step, the same command in both SDKs to confirm the pins went red for the
right reason (`REQUIRED_CORE_SCHEMA` mismatch), and nothing else.

## Risks

- Tag-before-pin. The CAR-98 failure. Mitigation: the MR description names the tag; the
  reviewer checks it; an unattended run stops if it is missing.
- Home left behind on 1.4.0 with a red pin test in mixed workspaces. Mitigation: the open
  question in the tracker; decide before CAR-141 merges.
- Someone "fixes" the red SDK pins from the core MR. Mitigation: the core ticket says not to.

## Not doing

- Any change to how long the comparison actually takes.
- Validation of the value in the core or the SDKs.
- A Home option. Home's wrapper does not expose the field until Home asks for it.
