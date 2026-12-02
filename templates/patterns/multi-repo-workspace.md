# Pattern: Multi-Repo Workspace

Apply this pattern when working in a workspace that contains multiple independent Git
repositories side by side. Domains opt in by `@`-importing this file from their
`templates/general-section.md`.

## Repository Structure

The workspace contains multiple repositories checked out as siblings. This is **not a monorepo**.
Each repo has its own development lifecycle, CI and release process.

Key implications:

- Changes must be committed in individual repositories.
- Always confirm which repo you are in before making changes.
- A change that spans repos lands in dependency order, one MR per repo, and the version pins
  between them are part of the change. See the domain's `architecture/dependency-graph.md`.

## Working Directory Safety

Running a command in the wrong repo is the most common agent mistake.

Before any git or build operation:

1. Verify you are in the correct repository with `pwd` and `git remote get-url origin`.
2. When switching repos, state which repo you are now operating in.
3. Prefer `git -C <absolute-path>` for git commands when feasible.

Never assume your shell working directory is correct from earlier commands.

## Commit Discipline

- Run `git status` before committing to confirm only expected files are staged.
- Each repo gets its own commit flow. Never batch operations across repos.
- After committing, verify the commit landed in the right repo.
