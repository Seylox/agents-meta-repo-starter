# Release Notes and Release Order

## Release notes

Every SDK and wrapper repo keeps its release notes in `README.md` under a `## Releases` heading,
newest first. One entry per released version:

```markdown
## Releases

### 3.3.0, 2026-11-12
- Added: `compare_timeout_ms` is read from `CompareConfig` and forwarded (CAR-142).
- Requires handback-core schema 1.5.0.

### 3.2.0, 2026-08-25
- Added: `ignore_glare` forwarded to the core (CAR-98).
```

Rules:

- Categories: Added, Changed, Fixed, Removed. Breaking changes get a line starting with
  **Breaking:** and a migration hint.
- Every entry names the ticket. Every SDK entry names the core schema it requires; every wrapper
  entry names the SDK version it requires.
- No "Unreleased" section during development. The entry is written in the MR that bumps the
  version. In the SDK and wrapper repos that is normally the feature MR itself: one ticket, one
  MR, one release (CAR-144 is the shape). Only when several MRs go into one release does the
  entry wait for the release MR.
- The wrapper entry describes the option in the app's words (`compareTimeoutMs`), the SDK entry in
  the config's words (`compare_timeout_ms`).

> Starter note. The mock repos keep the README short and have no Releases section yet; the first
> release in the demo adds one.

## Release order

A layer is released before the layer above pins it. Concretely:

1. Core MR merged, core tagged (`v1.5.0`).
2. SDK MRs bump the core pin to the tagged version, merge, SDK tagged (`v3.3.0`).
3. Wrapper MRs bump the SDK pin to the tagged version, merge, wrapper tagged (`v2.2.0`).

"Tagged" is the gate, not "merged". The pin tests cannot tell the difference: a local workspace
has the dependency's source, so the test is green as soon as the dependency's MR is merged, or
even while it is only on a branch. Integrators do not have the source. They have the tag.

### How we learned this

CAR-98 (glare handling, 2026-08): the Flutter plugin bumped its SDK pin to 3.2.0 and shipped 2.1.0
while the 3.2.0 SDK tag did not exist yet. Every pipeline was green. Two integrators pulled the
plugin, resolved the SDK pin against nothing, and were broken for a day. Post-mortem in
`archive/CAR-98.md`.

The rule since then: before a wrapper MR that bumps a pin is marked ready, the pinned SDK tag
must exist. The MR description names the tag. In an unattended run the agent checks for the tag
and, if it is missing, stops with a question instead of marking the MR ready.

> Starter note. `demo/clone.sh` creates plain histories without tags. `demo/land.sh` tags each
> release it lands (`v1.5.0`, `v3.3.0`, `v2.2.0`) in the primary checkout and the bare origin, so
> `git -C <repo> ls-remote --tags origin` is the check, as in a real workspace.
