# Workspace Setup (Car)

How to get the Handback Car repositories into a workspace that already has the meta-repo.

## Prerequisites

The workspace root exists, `agents-meta-repo-starter/` is cloned into it, and
`bash agents-meta-repo-starter/scripts/init-workspace.sh init` has run once (from an agent:
`init --team <key>` after asking the user). See `ONBOARDING.md` at the repo root if not.

## Clone

All Car repos, plus the shared core they pin:

```bash
git clone git@git.handback.example:handback/core/handback-core.git core/handback-core
git clone git@git.handback.example:handback/car/sdks/car-sdk-android.git car/sdks/car-sdk-android
git clone git@git.handback.example:handback/car/sdks/car-sdk-ios.git car/sdks/car-sdk-ios
git clone git@git.handback.example:handback/car/wrappers/car-wrapper-flutter.git car/wrappers/car-wrapper-flutter
git clone git@git.handback.example:handback/car/wrappers/car-wrapper-reactnative.git car/wrappers/car-wrapper-reactnative
```

Then:

```bash
bash agents-meta-repo-starter/scripts/init-workspace.sh sync     # car becomes active, core listed as unrouted
bash agents-meta-repo-starter/scripts/init-workspace.sh verify   # "no drift detected"
```

> Starter note. There is no GitLab behind these URLs. `bash agents-meta-repo-starter/demo/clone.sh car`
> does the equivalent from the mock repos inside this repo and creates local bare remotes, so
> branches, pushes and worktrees work offline.

## Selective cloning

The domain activates when `car/` exists and is non-empty, so one SDK is enough to get the Car
context loaded. But tests cross repo boundaries:

| To work on | Also clone |
|---|---|
| an SDK | `core/handback-core` |
| a wrapper | `core/handback-core` and both SDKs |
| the core | both SDKs and both wrappers, to see what the schema bump breaks |

The test bootstrap in each repo finds its dependencies by walking up to the workspace root and
looking for the sibling paths from `repos.yaml`. A missing dependency fails the import, not the
pin test, and the error names the path it looked for.

## Expected layout

```
<workspace-root>/
  AGENTS.md  CLAUDE.md  workspace.local.yml      generated
  agents-meta-repo-starter/
  core/handback-core/
  car/
    sdks/car-sdk-android/
    sdks/car-sdk-ios/
    wrappers/car-wrapper-flutter/
    wrappers/car-wrapper-reactnative/
  .worktrees/                                    created on demand
```

## Verification

```bash
for r in core/handback-core car/sdks/car-sdk-android car/sdks/car-sdk-ios \
         car/wrappers/car-wrapper-flutter car/wrappers/car-wrapper-reactnative; do
  (cd "$r" && python3 -m unittest discover -s tests -t . 2>&1 | tail -1)
done
```

Five `OK` lines. Anything else: read that repo's `AGENTS.md` Gotchas.

## Keeping it current

```bash
bash agents-meta-repo-starter/scripts/sync-workspace.sh            # fetch and fast-forward all repos
bash agents-meta-repo-starter/scripts/sync-workspace.sh --dry-run  # report only
```
