# Workspace Setup (Home)

How to get the Handback Home repositories into a workspace that already has the meta-repo. For
the first-time setup of the workspace itself, see `ONBOARDING.md` at the repo root.

## Clone

```bash
git clone git@git.handback.example:handback/core/handback-core.git core/handback-core
git clone git@git.handback.example:handback/home/home-sdk.git home/home-sdk
git clone git@git.handback.example:handback/home/home-wrapper-flutter.git home/home-wrapper-flutter

bash agents-meta-repo-starter/scripts/init-workspace.sh sync     # home becomes active
bash agents-meta-repo-starter/scripts/init-workspace.sh verify   # "no drift detected"
```

> Starter note. There is no GitLab behind these URLs. `bash agents-meta-repo-starter/demo/clone.sh home`
> does the equivalent from the mock repos inside this repo. In the demo, Home is the domain that
> is *not* cloned, so the agent hard-stops on HOME-31.

## Selective cloning

| To work on | Also clone |
|---|---|
| the SDK | `core/handback-core` |
| the wrapper | `core/handback-core` and `home/home-sdk` |

## Expected layout

```
<workspace-root>/
  agents-meta-repo-starter/
  core/handback-core/
  home/
    home-sdk/
    home-wrapper-flutter/
```

## Verification

```bash
for r in core/handback-core home/home-sdk home/home-wrapper-flutter; do
  (cd "$r" && python3 -m unittest discover -s tests -t . 2>&1 | tail -1)
done
```

Three `OK` lines.
