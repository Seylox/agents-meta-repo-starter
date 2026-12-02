# Repo AGENTS.md Template

This template defines the **required sections and ordering** for repository-level `AGENTS.md`
files. Use it when creating a new one or auditing an existing one.

## Template

```markdown
# AGENTS.md

> Living Document: verify against actual repo state, update when inaccurate.
<!-- Last verified: YYYY-MM-DD -->

## Overview
<!-- 1-3 sentences: what this repo is, what it produces, who owns it -->

## Quick Verify
<!-- MUST be near the top so agents find it immediately -->
| Action | Command | Notes |
|--------|---------|-------|
| **Lint** | `command` or "None, rely on CI" | |
| **Test** | `command` or "None, rely on CI" | |
| **Build** | `command` or "N/A" | |
| **Format** | `command` or "N/A" | |
| **Pre-commit hooks** | "Yes: runs X" or "None" | |

## Project Structure
<!-- Key directories and their purposes, not an exhaustive file listing -->

## Architecture
<!-- Key components, entry points, dependency flow. Keep it scannable. -->

## Development Setup
<!-- Prerequisites, environment check -->

## Common Tasks
<!-- Version bumps, release prep, dependency pins: whatever agents do most -->

## Git & Release
<!-- Commit format, branch naming, release process specifics for THIS repo -->

## Gotchas
<!-- Non-obvious pitfalls that have caused real issues. "None known" is acceptable. -->
```

## Guidelines

- **Quick Verify is always section 2.** Agents must find it within the first twenty lines.
  Table format, commands runnable from the repo root, "None, rely on CI" is a valid answer.
- **Keep it short.** A repo `AGENTS.md` is read on every task in that repo. Link to deeper docs
  instead of inlining them.
- **No version numbers in prose.** They rot. Point at the file that holds them.
- **Date the verification.** The `Last verified` comment is the cheapest drift signal there is.
- **Gotchas are earned.** Only things that cost someone real time. Delete them when the cause is
  fixed.
