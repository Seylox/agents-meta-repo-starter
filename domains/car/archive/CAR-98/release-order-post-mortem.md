# Post-mortem: Flutter plugin 2.1.0 released before iOS SDK 3.2.0 was tagged

Written 2026-09-02. Blameless. Tracker: `../CAR-98.md`.

## What happened

| When (2026) | Event |
|---|---|
| 08-24 15:10 | iOS SDK MR !36 (CAR-101) merged to `main`. Pin test green. Not tagged. |
| 08-25 09:30 | Flutter plugin MR !27 (CAR-102) rebased on `main`, pin bumped to 3.2.0 for both SDKs. Pin test green: both SDK sources in the workspace carried `SDK_VERSION = "3.2.0"`. |
| 08-25 14:00 | !27 approved and merged. Plugin tagged v2.1.0 and published. |
| 08-26 08:15 | First integrator report: plugin 2.1.0 cannot resolve iOS SDK 3.2.0. Second report 09:40. |
| 08-26 11:40 | iOS SDK tagged v3.2.0. Reports stop within the hour. |

Impact: two integrators, about a day, no data loss. One of them was in the middle of a store
submission.

## Why the checks did not catch it

- **The pin test checks source, not releases.** In a workspace with the SDK cloned, the test
  compares two constants in two files. Both said 3.2.0. The test cannot know whether a tag
  exists.
- **CI was green for the same reason.** The wrapper pipeline builds against the SDK's `main`.
- **The review checked the diff, not the registry.** Nothing in the MR said "requires iOS SDK
  tag v3.2.0", so nobody looked for it.
- **Two people, two repos, one assumption.** Roy assumed Sam would tag iOS right after the
  merge; Sam assumed the tag was part of the release MR that came later.

## What we changed

1. **Rule: tag before pin.** A wrapper or SDK MR that bumps a pin is not marked ready until the
   pinned tag exists on `origin`. In `conventions/release-notes.md`.
2. **The MR description names the tag.** Two lines, `Requires:` and `Epic:`. In
   `workflows/merge-request-management.md`. Reviewers check the tag, not just the diff.
3. **Unattended runs stop on a missing tag.** Added to the wrapper repos' `AGENTS.md` Gotchas
   and to the "yes if green" precondition in the autonomy pattern: the option must be *released*
   one layer down, not merged.
4. **Core README documents the landing order** (!39, CAR-98) so the rule is visible from the
   repo everyone starts in.

## What we did not change

- No tooling check yet. A pre-merge job that resolves the pinned tag against the registry would
  close the gap for good. Not done; nobody has picked it up. If you are reading this because it
  happened again, that job is the fix.

## Follow-ups

- [x] Rule and MR lines documented (2026-09-02)
- [x] Core README landing-order note (!39, 2026-10-23)
- [ ] Registry-resolving pin check in wrapper CI (no ticket)
