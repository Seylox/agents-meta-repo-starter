# Pattern: Git Worktrees

Two parts with different scope.

- **Conventions** (location, naming, create, lifecycle) apply whenever a worktree is used for any
  reason. Domains opt in by `@`-importing this file from their `templates/general-section.md`.
- **Unattended-run rules** apply only in an unattended run the user has confirmed (see Modes in
  [`autonomy-boundaries.md`](./autonomy-boundaries.md)). In supervised sessions the user decides
  where work happens, and working directly in the primary checkout is fine.

It extends [`multi-repo-workspace.md`](./multi-repo-workspace.md).

## Why

A clone has one checked-out branch. In a shared workspace that branch is whatever the last person
or session left there, often a half-finished feature branch. Switching it disrupts that work; not
switching it means committing to the wrong branch.

Worktrees make a clean branch the default instead of a workaround. Each branch gets its own
directory sharing one `.git` store. Several tickets can be worked in parallel, the primary
checkout is never disturbed, and a stale checkout can no longer be mistaken for `main`.

## Rules in Unattended Runs

From the moment the user confirms the run until the agent reports done:

1. **The primary checkout is read-only.** No `checkout`, `switch`, `pull`, `rebase` or commit in a
   repo's primary directory. Read, grep and `git log` there freely.
2. **One worktree per branch, one branch per ticket.** All writes for the ticket happen in that
   ticket's worktree. Reuse an existing worktree for the branch; never create a second one.
3. **State the worktree before every write.** `pwd`, `git remote get-url origin` and
   `git rev-parse --show-toplevel` must point at the intended worktree. Prefer `git -C <worktree>`
   and absolute paths over `cd`.
4. **Record the worktree path** in the ticket worklog so the next session finds it instead of
   creating another.

## Conventions (Always)

- **Worktrees live outside the repo folders**, under one workspace-level directory (see Location).
  Never inside a domain folder; the workspace tooling would treat it as a repo.
- **Operate from the workspace root.** All workspace-relative paths assume cwd is the root. If a
  tool moves the session into a worktree, say so, keep every path absolute, and re-read the
  repo-local `AGENTS.md` from the worktree.
- **Do not touch worktrees you did not create** in the current session without asking.
- **No fixed scratch paths.** Short-lived worktrees use the convention path too. A fixed path such
  as `/tmp/wt` collides as soon as two sessions run the same workflow.
- **Multi-repo tickets** get one worktree per repo, all with the same branch slug:

  ```text
  .worktrees/car-sdk-android/feature-CAR-142-compare-timeout/
  .worktrees/car-sdk-ios/feature-CAR-143-compare-timeout/
  ```

## Location

```text
<workspace-root>/.worktrees/<repo-name>/<branch-slug>/
```

- `<repo-name>` is the directory name of the primary checkout.
- `<branch-slug>` is the branch name with `/` replaced by `-`.

The directory is hidden and sits beside the domain folders. `sync-workspace.sh` skips it during
repo discovery, and it is not listed in `workspace.local.yml`. One `ls .worktrees/*/` shows every
active worktree on the machine.

Some agent tools create worktrees at their own default location inside the repo. Prefer the
convention path above and enter it with the tool's path argument; keep the tool's default location
in the global gitignore so it never shows up as untracked files.

## Create

```bash
repo=/abs/path/to/<repo>                      # primary checkout
wt=/abs/path/to/.worktrees/<repo-name>/<branch-slug>
base=origin/main

git -C "$repo" fetch --quiet --prune origin
git -C "$repo" worktree add -b <branch> "$wt" "$base"
git -C "$wt" status -sb                            # verify: on <branch>, clean
```

Base branch and branch naming come from the domain's `conventions/branching.md`. Default is
`<type>/<TICKET>-short-slug` from `origin/main`.

Resuming a ticket whose branch exists: omit `-b` and pass the branch name instead of `$base`. If
the worktree already exists, use it. `git -C "$repo" worktree list` shows what is registered.

## Lifecycle

- **Reuse** while the branch is open. A worktree is cheap to keep.
- **Remove** after the MR is merged and the branch is deleted on `origin`. Remove the worktree
  before deleting the branch; `git branch -d` refuses while a worktree holds it:

  ```bash
  git -C "$repo" worktree remove "$wt"
  git -C "$repo" branch -d <branch>
  git -C "$repo" worktree prune
  ```

- **Never remove** a worktree that has uncommitted changes without asking, and when the user does
  ask, preserve the uncommitted files first (a WIP commit on the local branch is enough).
- **Stale worktrees** (weeks old, far behind, uncommitted files nobody remembers) are the common
  failure. Report them with branch, age and dirty state. Do not rebase, clean or remove them on
  your own.

## Quick Reference

```bash
git -C <repo> worktree list                          # what exists for this repo
ls <workspace-root>/.worktrees/*/                    # what exists workspace-wide
git -C <wt> rev-parse --show-toplevel                # confirm which tree you are in
git -C <repo> worktree add -b <branch> <wt> origin/main
git -C <repo> worktree remove <wt>
```
