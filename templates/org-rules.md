# Org-Wide Rules

These rules apply to every Handback repo and every domain. Always loaded at session start via the
Level 0 `@`-include chain.

## Living Document

All `AGENTS.md` files and agent documentation should be treated as potentially outdated. The
codebase, tooling and conventions evolve; the docs lag.

- **Verify** information against the actual repository state before relying on it.
- **Update** documentation when you discover inaccuracies or missing information.
- **Suggest** improvements based on session experiences.

This applies at every level (workspace, org, domain, repo) and to this file. When you find
divergence between a rules file and reality, propose an update in the same change rather than
silently routing around it.

## Where Knowledge Lives

This repo is the only persistent memory that is shared and loaded in every session. Anything
learned in a session that should outlive it goes here, or it is lost when the session ends.

- **Do not use local agent memory.** Per-machine memory stores are tied to one machine and one
  start directory, and nobody else sees them. Keep them off.
- **Propose in the same session.** When the user says "remember this", or the session surfaces
  something that would help next time (a gotcha, a correction, a decision, a non-obvious fact),
  propose a change to this repo right then: target file, section, diff. Do not defer it. Either it
  lands on a branch in this session, or the user explicitly drops it.
- **Pick the location by scope:**

  | Scope | Location |
  |---|---|
  | Every repo, every domain | `templates/org-rules.md` |
  | Useful but not universal | `templates/patterns/<name>.md` |
  | One domain | `domains/<name>/` (conventions, workflows, active-work, archive) |
  | One team | `teams/<name>/` |
  | One repo's build, test, release | that repo's `AGENTS.md` |
  | This machine only (paths, routing aids) | `workspace.local.yml`, `local_notes` |
  | Personal preferences | the user's own agent config, not shared |
  | HR, personnel, individual performance | nowhere in the repo |

- **Check before proposing.** Everyone with repo access can read it. No personal data, no customer
  field values (see Customer Data), no credentials, no HR content. State who will be able to see it
  when you propose the change.

## Commit Signing Required

All commits must be signed. GPG and SSH signatures are both accepted.

```bash
git commit -S -m "..."
```

Org policy. No exceptions.

### Signing in Rebase, Cherry-Pick and Merge

Signing applies to **all operations that create commits**. Rebasing, cherry-picking and merging
re-create commits without signatures unless told to sign.

```bash
git rebase --gpg-sign origin/main
git cherry-pick -S <commit>
git merge -S feature-branch
```

If you forget, re-sign the top commit: `git commit --amend -S --no-edit`.

With `git config --global commit.gpgsign true`, Git signs automatically for all commit-creating
operations.

## No AI Attribution

Do not add co-author tags, "Generated with..." footers, or other AI attribution to commits, MR
descriptions or documentation.

Org policy. Commit messages and changes stand on their own.

## Commit Discipline

Every human-authored commit follows these rules. Auto-generated commits (subtree squash,
fast-forward merge commits) are exempt.

- **Subject line is the entire commit message.** No body. The subject fits on one line.
- **Subject length:** aim for 50 characters or fewer; hard cap 72.
- **Ticket reference required:** include the ticket key in the subject (`CAR-142`, `HOME-31`).
- **Exceptions to the no-body rule:** only the spec-defined `BREAKING CHANGE:` footer and revert
  footers. Nothing else.
- **If the change needs explaining,** split it. Rationale, context and migration notes belong in
  the MR description, not in the commit body.

Format conventions (Conventional Commits, type vocabulary) are domain-specific and live in
`templates/patterns/conventional-commits.md`. Most Handback repos opt into that pattern.

### Anti-example

```
feat(CAR-142): add compare timeout to the Android SDK

- read compare_timeout_ms from CompareConfig
- pass it to the walk-around session
- ...
```

The body breaks the rule. Subject only:

```
feat(CAR-142): add compare timeout to the Android SDK
```

## Writing Style

When drafting human-facing output (ticket comments, chat messages, MR descriptions, docs):

- Avoid em dashes. Use commas, periods, semicolons or parentheses instead.
- Avoid filler phrases like "It's worth noting that", "Essentially", "In order to".
- Write short, direct sentences. If a sentence has three clauses, split it.
- Match the tone of the channel: terse for internal notes, more polished for customer-facing text.

## Status Reports

When the user asks for "status" (or "where are we", "what's left"), answer in three sections,
built from the active tracking doc and live checks (MR, pipeline, ticket), not from memory:

- **Done**: finished and verified, with commit or MR references.
- **Open**: started or waiting (review, pipeline, a decision), and who or what it waits on.
- **Next**: the next concrete steps, in order.

One line per item. Say which items were not re-checked.

## Customer Data

Handback products photograph customers' cars and homes. Those photos, and the records around them,
contain personal data: license plates, addresses, names, booking and tenancy identifiers, device
identifiers, locations. When working with production data, logs, analytics or support tickets:

- Discuss fields by **name**, never by **value**. `booking.customerId is a string` is fine; the
  actual id is not.
- Aggregates are fine: counts, distinct counts, ratios, percentages, bucket sizes.
- Never echo customer-identifying values into chat, working files, commit messages or this repo.
  That includes attachments on support tickets.
- Test fixtures use obviously fake values (`PLATE-0000`, `Example Street 1`).
- If a value slips through, treat it like a leaked credential: stop, redact, move on.

## AGENTS.md / CLAUDE.md File Convention

Each repo uses `AGENTS.md` as the main agent guidance file, with `CLAUDE.md` containing only
`@AGENTS.md` as a redirect. `templates/repo-agents-md-template.md` defines the required sections.

When you encounter a repository with only `CLAUDE.md`, consider migrating it.

## Service Scripts

For Jira, GitLab and Slack, use the scripts under `scripts/jira/`, `scripts/gitlab/` and
`scripts/slack/`. They wrap auth, pagination and output formatting, and they are the same for
every session. Prefer them over hand-rolled API calls and over MCP tools; the scripts are
deterministic and their output is shaped for reading in a terminal.

> Starter note. In this repo the scripts are file-backed stand-ins that read and write under
> `MOCK_SERVICES_DIR`. The interfaces are the real ones; the bodies are not. A fork replaces the
> bodies with calls to its own Jira, GitLab or Slack and keeps the interfaces.

Two workflows build on them:

- "What is waiting on me in GitLab" and "what happened in GitLab since X":
  [`workflows/gitlab-inbox.md`](../workflows/gitlab-inbox.md)
- "What happened on my Jira tickets since X": [`workflows/jira-inbox.md`](../workflows/jira-inbox.md)

Treat `gitlab-inbox`, `gl-inbox`, `my open reviews`, `jira-inbox`, or any clear phrasing of the
same question as a request to run them.
