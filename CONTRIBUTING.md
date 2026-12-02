# Contributing

This guide is for people changing the meta-repo itself: adding domains, teams, patterns,
workflows or org-wide rules. People *using* the setup should read [`README.md`](README.md) and
[`ONBOARDING.md`](ONBOARDING.md) instead.

For the public starter there is a second audience: people forking it. The "Forking" section at
the end is for them.

## Layout reminder

```
AGENTS.md                         Level 1 router
workspace.yml                     registry of domains, teams, unrouted repos
templates/
  org-rules.md                    org-wide rules loaded at Level 0
  patterns/                       reusable opt-in patterns
  local-level-0-agents-template.md  manual fallback for Level 0
  repo-agents-md-template.md      required sections of a repo AGENTS.md
scripts/                          bootstrap, sync, service scripts
workflows/                        org-level workflows (inboxes, locate code)
domains/<name>/                   per-domain content
teams/<name>/                     per-team content
```

## Org rules, patterns, domain or team content

Decide where new content belongs **before writing it**.

- `templates/org-rules.md`: rules that apply to **every** repo and **every** domain (signing, no
  AI attribution, writing style, commit discipline, customer data).
- `templates/patterns/`: rules that are useful but not universal. Opt-in per domain or team via
  `@`-import in their `templates/general-section.md`.
- `domains/<name>/`: domain-specific operating detail (architecture, conventions, workflows,
  repo inventory, active work, archive).
- `teams/<name>/`: team norms that cut across domains.

When in doubt, write a pattern. Promoting a pattern to an org rule later is easy; retracting an
org rule that turns out to be domain-specific is not.

## Cross-domain discipline

Each `domains/<name>/` and `teams/<name>/` folder is independent and loadable in isolation. Do
not `@`-import or link between sibling folders. If two domains need the same thing, promote it
up. A workspace with only Car cloned must never reach into Home content through a stray link.

## Adding a domain

1. Create `domains/<name>/` with the shape of `domains/car/`: `AGENTS.md`, `CLAUDE.md`
   (`@AGENTS.md`), `repos.yaml`, `conventions/`, `workflows/`, `templates/general-section.md`.
   Home shows the minimum.
2. `templates/general-section.md` holds only `@`-imports of the patterns the domain adopts and
   one orientation line. Domain orientation belongs in Level 1's `## Domains` section. The
   imports are relative to that file, not to the workspace root:
   `@../../../templates/patterns/<name>.md`. The agent drops a path that does not resolve
   without a warning; `init-workspace.sh verify` reports it.
3. Register it in `workspace.yml` under `domains` with `routing_path`, `marker_paths`,
   `ticket_prefixes`, `summary` and `keywords`. Avoid keywords that are common English words
   (see the comment on `home`).
4. Add a `## Domains` entry in `AGENTS.md`.
5. Anyone running `init-workspace.sh sync` picks the domain up as soon as a `marker_paths` folder
   exists locally.

## Adding a team

1. Create `teams/<name>/` with `AGENTS.md` and `templates/general-section.md`.
2. Register it in `workspace.yml` under `teams` with `routing_path` and `summary`.
3. Add a `## Teams` entry in `AGENTS.md`.
4. Members set `team: <name>` in `workspace.local.yml` or re-run `init`.

## Adding a pattern

1. Add `templates/patterns/<name>.md`. Name it by what the rule **is**, not who wrote it.
2. Each domain or team that adopts it adds an `@`-import line in its `general-section.md`,
   written relative to that file: `@../../../templates/patterns/<name>.md`.
3. Patterns are opt-in. Nothing is auto-applied.

Patterns that are **referenced** rather than `@`-included (the MR workflow is one) say so in
their first lines, so nobody pulls them into Level 0 by accident.

## Adding a workflow

- Org-level (works in every domain, reads the service scripts): `workflows/<name>.md`. Link it
  from `templates/org-rules.md` so it is discoverable from Level 0, and list the phrases that
  trigger it in its first lines.
- Domain-level: `domains/<name>/workflows/`. Link it from the domain `AGENTS.md`.
- Team-level: `teams/<name>/workflows/`. Link it from the team's `general-section.md`.

A workflow is a procedure, not a rule. It says what to read, in what order, and what the output
looks like. Fixed output shapes make results comparable between days and between people.

## Adding or changing a service script

Scripts under `scripts/jira/`, `scripts/gitlab/` and `scripts/slack/` are the agent's hands. Keep
the interface stable: a flag that changes breaks every workflow that names it. New capability is a
new script or a new flag, documented in the header comment with usage lines.

> Starter note. In this repo every script body goes through `scripts/services.sh` to the
> file-backed stand-in. A fork replaces `services.sh` and the bodies; the headers and the
> workflows stay.

## Anti-patterns

- Hardcoding paths in prompts when routing would resolve them. Name the ticket; let Level 1 route.
- Bypassing the integrity check. If the agent reports drift, run `sync` and review the change.
- Domain-specific content in `org-rules.md`.
- Editing the generated `<workspace-root>/AGENTS.md` by hand.
- Secrets, ticket details or long task notes in `workspace.local.yml`.
- Cross-domain or cross-team `@`-imports.
- A tracker that never gets archived, or an archive nobody emptied of its lessons first.

## Commits and merge requests

Commit rules are org-wide: one-line subject, ticket key, signed, no AI attribution
(`templates/org-rules.md`). Commits against this repo use the ticket prefix of the domain the
change touches:

| Change touches | Ticket prefix |
|---|---|
| `domains/car/` | `CAR` |
| `domains/home/` | `HOME` |
| shared root (`AGENTS.md`, `workspace.yml`, `templates/`, `scripts/`, `workflows/`, `teams/`) | no default; see "Attributing changes to the shared root" in `AGENTS.md` |

A new domain adds its row here when it registers its `ticket_prefixes`.

## Forking

The starter is meant to be forked. The order that works:

1. Delete `mock-repos/`, `mock-services/`, `demo/` and `talk/`. Delete the "Starter note"
   blockquotes as you meet them. `demo/claude-settings.json` is worth keeping as the seed of your
   own permission allowlist; move it somewhere under `templates/` first.
2. Rename Handback, Car and Home to your company and products: `workspace.yml`, `AGENTS.md`
   (`## Domains`), the domain folders, `templates/org-rules.md` (Customer Data), the clone URLs
   in each `workflows/workspace-setup.md`.
3. Set `meta_repo.dir_name` in `workspace.yml` to your repo's folder name and replace
   `agents-meta-repo-starter/` in every path with it (`grep -rl agents-meta-repo-starter .`).
4. Replace `scripts/services.sh` and the script bodies with calls to your Jira, GitLab or Slack.
   Keep the headers and the output shapes; the workflows depend on them.
5. Empty `domains/*/active-work/` and `archive/`. Keep the conventions that describe them.
6. Run `bash scripts/init-workspace.sh init` from a parent folder and read the render
   (`--render`). What you see is what every agent session will see.

Keep what you do not understand yet. The patterns earn their place one incident at a time;
`domains/car/archive/CAR-98.md` is there to show what that looks like.
