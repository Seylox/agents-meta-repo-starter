# Level 0 Manual Fallback Template

The bootstrap script `agents-meta-repo-starter/scripts/init-workspace.sh` is the recommended way to
generate Level 0. Use this template only when the script cannot run (no `yq`, no Bash).

If you are using the script, ignore this file.

## What Level 0 is

A local-only router for one person's machine. Untracked. Lives at the workspace root next to the
cloned repositories.

Two files at the workspace root:

- `AGENTS.md`: thin `@`-include manifest, auto-loaded by the agent harness
- `workspace.local.yml`: data file listing active domains, the active team, and which unrouted
  repos are cloned

Level 0 records what is **active** on this machine. Per-domain repo inventories live in each
domain's `repos.yaml`, not here. All routing rules, agent behavior and hard-stop logic live in
Level 1 (`agents-meta-repo-starter/AGENTS.md`). Do not duplicate Level 1 content here.

## workspace.local.yml

Paths are workspace-root-relative. The agent session runs with the workspace root as cwd.

```yaml
level_1:
  path: "agents-meta-repo-starter"

active_domains:
  # Only domains that are active on this machine (any of their marker_paths
  # from agents-meta-repo-starter/workspace.yml exists locally).
  car:
    routing_path: "agents-meta-repo-starter/domains/car"

team: none   # one of the keys under teams: in workspace.yml, or "none"

unrouted:
  # Only unrouted repos actually cloned on this machine.
  handback-core:
    path: "core/handback-core"

local_notes: |
  # Free-form notes. Preserved across syncs when using the bootstrap script.
```

## AGENTS.md

```md
# Handback Workspace (Level 0)

Local workspace shape (active domains, team, unrouted repos) is in workspace.local.yml.
Routing rules and org-wide guidance are in Level 1 (agents-meta-repo-starter).

@workspace.local.yml
@agents-meta-repo-starter/AGENTS.md
@agents-meta-repo-starter/templates/org-rules.md
@agents-meta-repo-starter/domains/car/templates/general-section.md
```

Include each domain's `general-section.md` line only if the domain is active in this workspace.
If a team is set, also include `@agents-meta-repo-starter/teams/<team>/templates/general-section.md`.

Also create `CLAUDE.md` next to it containing the single line `@AGENTS.md`.

## Rule

Do not store secrets, tickets or long task notes here. Keep both files in sync with what is
actually cloned. Run the bootstrap script's `verify` mode if you can; otherwise re-check by hand.
