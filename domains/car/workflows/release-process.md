# Release Process

How a release of any Car layer is cut. Releases are "no by default" for agents: the agent
prepares, the user tags and publishes.

## Flow

```
handback-core tag  ->  SDK tags (Android, iOS)  ->  wrapper tags (Flutter, React Native)
```

Each layer is released before the layer above pins it. This is the same rule as in
`conventions/release-notes.md` and `architecture/dependency-graph.md`; it exists because of
`archive/CAR-98.md`.

## Versions

Semantic versioning per repo. Layers do not share version numbers; what links them is the pin:

| Repo | Version constant | Pins |
|---|---|---|
| handback-core | `SCHEMA_VERSION` | |
| car-sdk-* | `SDK_VERSION` | `REQUIRED_CORE_SCHEMA` |
| car-wrapper-* | `PLUGIN_VERSION` | `REQUIRED_SDK_VERSION` |

- A new field with a default: minor bump in every layer that adopts it.
- A changed default or a removed option: major bump in the layer where the change is visible.
- A fix with no API change: patch bump, no pin change above.

Both SDKs are released at the same version. The wrappers pin one `REQUIRED_SDK_VERSION` for both
platforms, so an SDK released on one platform only cannot be pinned.

## Steps per layer

### Core

1. Release MR: version bump, README entry under Releases. Merge.
2. Tag `v<SCHEMA_VERSION>` on the merge commit.
3. Open or unblock the SDK adoption tickets.

### SDK (both, same version)

1. Adoption MR per `workflows/cross-repo-changes.md`, pinned to the tagged core version.
2. Release MR: `SDK_VERSION` bump, README entry. Merge.
3. Tag `v<SDK_VERSION>` in both SDK repos.
4. Open or unblock the wrapper tickets.

### Wrapper (each)

1. Adoption MR, pinned to the tagged SDK version. The MR description names both SDK tags.
2. Release MR: `PLUGIN_VERSION` bump, README entry in the app's words. Merge.
3. Tag `v<PLUGIN_VERSION>`.
4. Tell support which customer request this closes (the SUP ticket on the epic).

## Checklist before any tag

- [ ] Quick Verify green in the repo
- [ ] the pinned dependency's tag exists on `origin`
- [ ] README Releases entry present, names the ticket and the required dependency version
- [ ] no "Unreleased" leftovers
- [ ] the tracker row for this repo says "released", with the tag

## Hotfixes

Branch `hotfix/CAR-<n>-slug` from the release tag, fix, patch bump, release MR to `main`, tag.
If the hotfix is in the core or an SDK, the layers above need no change unless they must pick the
fix up; then they re-pin with a `chore` commit and a patch release.

## What the agent does and does not do

Does: the adoption MR, the release MR, the README entry, the checklist, the tracker update, a
draft of the support reply.

Does not: tag, publish, or move a ticket to Done. Those are the user's, every time.

> Starter note. The mock repos have no registry and `demo/clone.sh` makes no tags. In the demo,
> "tagged" means "merged on `main` of the bare remote", and the user plays the registry.
