# AGENTS.md - Handback Car Domain Router (Level 2)

Entry point for agents working on Handback Car: the vehicle condition product. It holds the repo
map, the conventions and the workflows for this domain. It is loaded only when the `car/` folder
exists in the workspace (see `workspace.yml`, `marker_paths`).

> Living document: verify against repository reality, propose updates when you find drift.
> Org-wide rules are in `templates/org-rules.md`, already loaded at Level 0.

## Start Here

1. The task names a ticket (`CAR-142`) or a repo. Find the repo in the map below.
2. Read that repo's `AGENTS.md` before touching it. Its Quick Verify section has the commands.
3. If the change touches more than one repo, read `architecture/dependency-graph.md` and
   `workflows/cross-repo-changes.md` first. Landing order is not optional.
4. Multi-session work has a tracker in `active-work/`. Read the one for the ticket at hand; do not
   read the others.

Need to clone? See `workflows/workspace-setup.md`. `repos.yaml` is the machine-readable version.

## Quick Orientation

**Product**: Handback Car. A rental or fleet app photographs a vehicle at pickup and again at
return. The shared core compares the two captures and reports what changed. The result decides
deposit disputes, so a missed scratch and a phantom scratch are both expensive.

**Architecture**: `handback-core` (comparison engine, unrouted, shared with Home) is pinned by two
native SDKs, which are pinned by two cross-platform wrappers. Three layers, five repos, one change
to the config schema ripples through all of them.

```
handback-core  ->  car-sdk-android, car-sdk-ios  ->  car-wrapper-flutter, car-wrapper-reactnative
```

**Implementation flow for a new option**: core field with a default, SDK adopts the schema and
forwards the value, wrapper exposes the camelCase option. Each layer is released before the next
one pins it.

## Repository Map

| Repository | Path | Purpose | Pins |
|---|---|---|---|
| handback-core | `core/handback-core/` | shared comparison engine and `CompareConfig` (unrouted; see Level 1) | none |
| Car SDK Android | `car/sdks/car-sdk-android/` | capture and session state on Android | core schema |
| Car SDK iOS | `car/sdks/car-sdk-ios/` | capture and session state on iOS | core schema |
| Flutter plugin | `car/wrappers/car-wrapper-flutter/` | one option surface for Flutter apps | both SDKs |
| React Native plugin | `car/wrappers/car-wrapper-reactnative/` | one option surface for React Native apps | both SDKs |

GitLab project paths for the service scripts are in `repos.yaml` under `project`.

> Starter note. In this repo the five repos are Python stand-ins under `mock-repos/`. The pin
> tests are real: change the core schema and every SDK test fails until the SDK adopts it.

## Conventions

| Topic | File |
|---|---|
| Branch names | `conventions/branching.md` |
| Commit format and types | `conventions/commits.md` |
| Multi-session trackers | `conventions/active-work.md` |
| Release notes and release order | `conventions/release-notes.md` |

Quick reference:

```bash
git checkout -b feature/CAR-142-compare-timeout origin/main
git commit -S -m "feat(CAR-142): forward compare_timeout_ms to the session"
```

## Workflows

| When | File |
|---|---|
| Setting up or extending the workspace | `workflows/workspace-setup.md` |
| A change touches two or more repos | `workflows/cross-repo-changes.md` |
| Cutting a release of any layer | `workflows/release-process.md` |
| Opening or reviewing a merge request | `workflows/merge-request-management.md` |

Org-level workflows (inboxes, locating code) are under `workflows/` at the repo root and are
listed in `templates/org-rules.md`.

## Verification

Every repo has the same Quick Verify command, run from the repo root:

```bash
python3 -m unittest discover -s tests -t .
```

SDK and wrapper tests import their dependencies from sibling repos in the workspace, so the core
(and for wrappers, both SDKs) must be cloned. A pin test failing after a dependency moved is the
expected signal, not a flake. See the repo's `AGENTS.md` Gotchas.

## Autonomy in This Domain

The buckets from `templates/patterns/autonomy-boundaries.md`, with Car examples:

- **Yes if green**: a wrapper exposing an option both SDKs have already released, pin already
  bumped. Tests added for existing behavior.
- **Ask first**: an SDK adopting a core schema bump; a bug fix with more than one plausible fix
  (CAR-137 is one).
- **No by default**: any change to `CompareConfig` or `handback-core`; anything that changes a
  default an integrator relies on; release tooling.

A ticket blocked by another ticket is "no by default" until the blocker has landed. For the
CAR-140 epic that means CAR-144 and CAR-145 cannot start before CAR-142 and CAR-143 are merged
and tagged.

## Active Work and Archive

- `active-work/<EPIC>.md` is the tracker for an in-progress epic; `active-work/<EPIC>/` holds its
  supporting documents. Read the tracker for the ticket you work on. Update it at the end of a
  session.
- `archive/` holds finished epics. It is not loaded and not read unless asked. Lasting knowledge
  is moved out of a tracker into `conventions/` or a repo `AGENTS.md` before archiving. The one
  archived epic here, `archive/CAR-98.md`, is where the release-order rule came from.

## Rule

If this file starts explaining how to build or test one repo, that content belongs in the repo's
`AGENTS.md`. If it starts explaining something Home needs too, that content belongs in
`templates/patterns/`.
