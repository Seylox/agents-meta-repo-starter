# AGENTS.md - Handback Home Domain Router (Level 2)

Entry point for agents working on Handback Home: the property condition product. Loaded only when
the `home/` folder exists in the workspace (see `workspace.yml`, `marker_paths`).

> Living document: verify against repository reality, propose updates when you find drift.
> Org-wide rules are in `templates/org-rules.md`, already loaded at Level 0.

## Start Here

1. The task names a ticket (`HOME-31`) or a repo. Find the repo in the map below.
2. Read that repo's `AGENTS.md` before touching it. Quick Verify is near the top.
3. A change that touches the core is cross-domain: Car pins the same core. Stop and say so.

Need to clone? See `workflows/workspace-setup.md`. `repos.yaml` is the machine-readable version.

## Quick Orientation

**Product**: Handback Home. A property manager or landlord app photographs each room at move-in
and again at move-out. The shared core compares the captures room by room and reports what
changed. The result feeds deposit disputes, the same business as Car with walls instead of
bumpers.

**Architecture**: `handback-core` (shared with Car) is pinned by one multiplatform SDK, which is
pinned by one Flutter wrapper. Two layers above the core, two repos.

```
handback-core  ->  home-sdk  ->  home-wrapper-flutter
```

Home is smaller than Car on purpose: one SDK for both platforms, one wrapper. The landing order
is the same idea with fewer rows.

## Repository Map

| Repository | Path | Purpose | Pins |
|---|---|---|---|
| handback-core | `core/handback-core/` | shared comparison engine (unrouted; see Level 1) | none |
| Home SDK | `home/home-sdk/` | rooms, inspection state, per-room comparison | core schema |
| Flutter plugin | `home/home-wrapper-flutter/` | one option surface for Flutter apps | Home SDK |

GitLab project paths for the service scripts are in `repos.yaml` under `project`.

> Starter note. In this repo the repos are Python stand-ins under `mock-repos/`.

## Conventions

| Topic | File |
|---|---|
| Branch names | `conventions/branching.md` |
| Commit format and types | `conventions/commits.md` |

Multi-session trackers, release notes and cross-repo landing follow the same shape as the
patterns this domain opts into (see `templates/general-section.md`). Home has no `active-work/`
folder yet; the first multi-session epic creates it, mirroring the structure described in
`templates/patterns/plan-before-acting.md` (Task Tracking).

## Workflows

| When | File |
|---|---|
| Setting up or extending the workspace | `workflows/workspace-setup.md` |
| Opening a merge request | `templates/patterns/gitlab-mr-workflow.md` with the project paths from `repos.yaml` |

## Verification

```bash
python3 -m unittest discover -s tests -t .
```

The SDK needs `core/handback-core` in the workspace; the wrapper needs the core and the SDK.

## Autonomy in This Domain

- **Yes if green**: the wrapper exposing an option the SDK already released.
- **Ask first**: SDK behavior changes such as HOME-31 (a new inspection state is not an option
  forward; it changes what `finish()` reports).
- **No by default**: anything in `handback-core`; anything that changes what an existing
  integrator's inspection result looks like.

## Rule

If this file starts explaining how to build or test one repo, that belongs in the repo's
`AGENTS.md`. If it starts explaining something Car needs too, that belongs in `templates/patterns/`.
