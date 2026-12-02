# sync-workspace.sh

Fetch and fast-forward every git repo in the workspace to its default branch, then sync
submodules. Replaces ad-hoc `for d in ...; do git ...; done` loops for the common "update all
repos to latest main" request.

## Usage

```bash
bash agents-meta-repo-starter/scripts/sync-workspace.sh            # sync everything
bash agents-meta-repo-starter/scripts/sync-workspace.sh --dry-run  # fetch + report, no changes
bash agents-meta-repo-starter/scripts/sync-workspace.sh --list     # print inventory, no network
bash agents-meta-repo-starter/scripts/sync-workspace.sh --no-submodules
```

Output is one row per repo: path, current branch, status, HEAD (or `before -> after` when it
moved), and submodule state.

## Safety guarantees

- **Never touches a dirty repo.** Reported as `DIRTY (skipped)` and left alone.
- **Never switches branches.** A repo on a feature branch is fetched and reported, never checked
  out to the default branch.
- **Only fast-forwards** (`git merge --ff-only`). A diverged branch is reported for manual
  handling. No merge commits are ever created, so signing rules are not engaged.
- **Skips repos with nothing to sync against.** No `origin`, no commits, or no
  `origin/<default>` after fetch: reported and skipped.
- **Submodules follow the superproject.** Synced to the commit the parent pins, not advanced.

## Why discovery instead of a repo list

Repos are found by scanning the workspace for `.git` entries and dropping submodules. There is
deliberately no second inventory file duplicating the paths already held in each domain's
`repos.yaml` and in `workspace.yml`. A hand-maintained list drifts; scanning reflects reality.
Use `--list` when you want the inventory as data.

Worktrees under `<workspace-root>/.worktrees/` and agent tools' own worktree folders are pruned
from discovery. They share a `.git` store with a primary checkout and belong to the session
working that branch. The demo's `.remotes/` folder (bare repos) is never discovered because bare
repos have no `.git` entry.

## Tunables

| Variable        | Default | Meaning |
|-----------------|---------|---------|
| `SYNC_JOBS`     | `4`     | Repos processed in parallel. |
| `SYNC_TIMEOUT`  | `300`   | Seconds cap per network op (needs `timeout` or `gtimeout`). |
| `SYNC_MAXDEPTH` | `8`     | How deep to scan for repos. |

On macOS, `timeout` is not built in; `brew install coreutils` provides `gtimeout`. Without it,
network ops run without a cap.
