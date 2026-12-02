# AGENTS.md - Handback Level 1 Router

`agents-meta-repo-starter` is the shared workspace router for Handback. It is a repo with no
product code in it. It hosts:

- the Level 1 router (this file) and org-wide rules (`templates/org-rules.md`)
- per-domain Level 2 routing content under `domains/<name>/`
- per-team optional context under `teams/<name>/`
- the bootstrap script that generates the local Level 0
- the helper scripts and workflows every agent session may use

Its job is narrow:

- read the local Level 0 router first when present
- identify the active domain and team for the current task
- send the agent into the correct `domains/<name>/AGENTS.md`
- pass through to the repo-local `AGENTS.md` quickly

It is not a domain guide and not a repo handbook. Domain-specific operating detail lives under
`domains/<name>/`.

> Starter note. This repo is also a public template and the demo of a talk. `mock-repos/`,
> `mock-services/`, `demo/` and `talk/` exist for that; a fork deletes them. First run with no
> Level 0: do the steps under "First run, for the agent" in `demo/README.md`, then stop.

## Living Document

All routing files (Level 0, Level 1, Level 2, repo-local) are assumed stale until verified. The
codebase, tooling and conventions evolve; the docs lag.

When you find divergence between a routing file and reality, propose an update in the same
change rather than silently routing around it. This applies at every level and to this file.

The broader version of this rule, covering all agent documentation, is in
`templates/org-rules.md`. It is repeated here because Level 1 may be entered directly without
going through Level 0.

## Starting Point

An agent session must be started with the workspace root as cwd: the directory containing the
Level 0 `AGENTS.md`. This ensures:

- Level 0 is auto-loaded first by the agent harness
- workspace-root-relative paths in Level 0 and `workspace.yml` resolve downward from cwd
- the Read Order can be executed without climbing above cwd

Starting inside `agents-meta-repo-starter/` or any subdirectory skips Level 0 on auto-load and is
not supported. If the session was started elsewhere, relocate to the workspace root first.

## Read Order

Starting from the workspace root as cwd:

1. `./AGENTS.md` (Level 0): auto-loaded; run the Level 0 Integrity Check before proceeding
2. `./agents-meta-repo-starter/workspace.yml`: domain registry, team registry, ticket prefixes,
   disambiguation keywords
3. the matching Level 2 router, e.g. `./agents-meta-repo-starter/domains/car/AGENTS.md`
4. the repo-local `AGENTS.md` in the owning repo, e.g. `./car/sdks/car-sdk-android/AGENTS.md`

## Layout

```
agents-meta-repo-starter/
  AGENTS.md                         # this file (Level 1 router)
  ONBOARDING.md                     # human onboarding guide (not agent context)
  CONTRIBUTING.md                   # how to change this repo; forking notes (not agent context)
  workspace.yml                     # domain and team registry, routing rules
  templates/
    org-rules.md                    # org-wide rules (always loaded at L0)
    patterns/                       # opt-in patterns (worktrees, autonomy, ticket workflow, ...)
  scripts/
    init-workspace.sh               # Level 0 bootstrap
    sync-workspace.sh               # fetch and fast-forward every repo in the workspace
    jira/  gitlab/  slack/          # service helpers (file-backed stand-ins in this starter)
  workflows/                        # org-level workflows (inboxes, locate code)
  domains/
    car/                            # Handback Car
      AGENTS.md                     # Level 2 router
      templates/general-section.md  # @-loaded into Level 0 when the domain is active; its own
                                    # @-includes are relative to this file (../../../templates/...)
      repos.yaml, architecture/, conventions/, workflows/, active-work/, archive/
    home/                           # Handback Home (same shape, fewer files)
  teams/
    platform/                       # Platform Team (optional, loaded if team: platform)
      AGENTS.md  templates/general-section.md  workflows/
```

### Keep the Root Thin

Content that belongs at the repo root (Level 1):

- the Level 0 to Level 1 contract
- a minimal machine-readable registry of domains and teams (`workspace.yml`)
- reusable patterns domains and teams can opt into (`templates/patterns/`)
- org-wide rules (`templates/org-rules.md`)
- the bootstrap script for Level 0 generation (`scripts/`)
- lightweight routing workflows

Content that belongs in `domains/<name>/`:

- domain-specific operating detail (architecture, conventions, workflows)
- the domain's repo inventory (`repos.yaml`)
- domain-specific scripts and templates
- the domain's active work and archive

Content that does not belong anywhere here:

- build, test, release or API instructions for individual repos (those live in repo-local
  `AGENTS.md`)

### Cross-Domain Discipline

Each `domains/<name>/` folder is independent. The same applies to `teams/<name>/` folders.

- **No domain-to-domain references.** Car content does not `@`-import or link into Home content,
  or vice versa. If two domains need the same thing, promote it to `templates/patterns/` or
  `templates/org-rules.md` and have both opt in.
- **No team-to-team references.** Same rule, same reason.
- **Cross-domain work goes through Level 1.** Topics that span domains live at the root, not inside
  one domain's folder.

This keeps domains and teams loadable in isolation. Selective context loading depends on it.

## Level 0 Local Router

Level 0 is local-only and machine-specific. Expected location:

```text
<workspace-root>/AGENTS.md
```

Level 0 records what is **active** on this machine: which domain folders are detected via
`marker_paths`, which team is set, and which unrouted repos are cloned. It does not list repos
that "should" be there. A workspace is not missing anything; it just has not cloned it yet.

Level 0 answers:

- what the local workspace root is
- which domains are active (any of their `marker_paths` exists locally)
- which team is set (from `workspace.local.yml`'s `team` field)
- which unrouted repos (from `workspace.yml`'s `unrouted_repos`) are cloned
- where any local notes live (in `workspace.local.yml`)

Per-domain repo inventories are **not** in Level 0. They live in each domain's
`domains/<name>/repos.yaml`.

Use the bootstrap script `agents-meta-repo-starter/scripts/init-workspace.sh` to generate Level 0.
The template at `templates/local-level-0-agents-template.md` is the fallback when the script
cannot run.

### Level 0 Integrity Check

Before proceeding with any repo-level task, verify Level 0 against reality. Three states.

**Missing.** If `./AGENTS.md` does not exist at the workspace root, the agent **must not** guess
repo locations, search the filesystem, or proceed with any repo-level task. Instead:

1. Tell the user that Level 0 is missing and that without it you cannot resolve local paths for
   any repo listed in `workspace.yml`.
2. Ask one question: which team from `workspace.yml` (`teams:`) they are on, or none. The team
   is a decision the user makes, not something to detect or default. Then run
   `bash agents-meta-repo-starter/scripts/init-workspace.sh init --team <answer>` and show the
   three files it wrote. Without `--team` the script refuses when no terminal is attached, on
   purpose. A missing Level 0 usually means a first-time setup, so also point them to
   `ONBOARDING.md`.
3. Wait for the answer. Do not run `init` with a guessed team, and do not continue the original
   task until Level 0 exists.

**Present but diverges.** Any of:

- A domain in `workspace.yml` whose `marker_paths` exist locally is not reflected as active in
  Level 0, or vice versa
- An unrouted repo in `workspace.yml` is cloned locally but not listed in `workspace.local.yml`
- A path listed in `workspace.local.yml` does not exist on disk
- The `team` field in `workspace.local.yml` references a team key not in `workspace.yml`

Do not silently proceed on a stale Level 0. Tell the user which entries diverge, propose the
concrete patch (usually `bash agents-meta-repo-starter/scripts/init-workspace.sh sync`), and wait
for confirmation before continuing the original task.

**Valid.** Proceed.

The whole point of Level 0 is that it reflects this machine right now.

## New Users

`ONBOARDING.md` is the human onboarding guide: setup, prerequisites, day-to-day usage, a
first-week checklist. It is written for people, not agents; do not load it as context. Point the
user to it, once per session, when any of these signals shows up:

- The user says they are new, or asks how to use this setup, what it is, or how to get started.
- Level 0 is missing (see the Integrity Check above).
- `active_domains` in `workspace.local.yml` is empty: only this repo is cloned, so setup is
  probably not finished.
- The root `CLAUDE.md` is missing, or you notice per-machine agent memory in use. Both are setup
  steps the guide covers.

There is no reliable "new user" flag; these are hints. Mention the guide in one line and offer to
walk through its checklist. Do not repeat it in later turns, and do not block the task on it
unless Level 0 is missing.

## Inactive Domain: Hard Stop

Domain routing content lives inside `agents-meta-repo-starter/domains/<name>/`. Cloning this repo
brings in every domain folder, but a domain is only loaded into Level 0 if at least one of its
`marker_paths` exists.

If the user asks for work in a repo whose domain is **not active**, do not silently proceed.
Domain conventions (branching, commits, signing, ticket prefixes) come from the domain's
`AGENTS.md`. Without that domain being active, those conventions are not in context. Instead:

1. Stop. Do not proceed with any repo-level task in the inactive domain.
2. Tell the user which domain is inactive (e.g. `home`) and that it would normally be activated by
   having any of its `marker_paths` populated (e.g. cloning a Home repo into `home/`).
3. Ask the user how they want to proceed: clone a domain repo and re-run
   `bash agents-meta-repo-starter/scripts/init-workspace.sh sync`, or explicitly opt into reading
   the inactive domain's `AGENTS.md` for this one task.
4. Wait. Do not continue silently.

Consult `workspace.yml` to determine which domain a repo belongs to and what its `marker_paths` are.

## Repos Without a Domain Router

Only repos listed under `unrouted_repos` in `workspace.yml` may skip the domain layer. When
working in one of these, use the repo-local `AGENTS.md` directly.

The shared `handback-core` is one of them. Both products pin it. A change to it is cross-domain by
definition: see the "no by default" bucket in `templates/patterns/autonomy-boundaries.md`.

All other repos **must** go through their domain's `AGENTS.md`. See "Inactive Domain: Hard Stop".

## Workspace Maintenance (Cross-Cutting Ops)

Some operations span every cloned repo and are read or sync only: "update all repos to latest
main", "what is dirty across the workspace", "fetch everything". These do not touch domain
conventions, so the **inactive-domain hard stop does not apply** to them. Do not route them per
domain or stop on an inactive domain.

For these, use the workspace sync script instead of ad-hoc loops:

```bash
bash agents-meta-repo-starter/scripts/sync-workspace.sh            # fetch + ff-only + submodules, all repos
bash agents-meta-repo-starter/scripts/sync-workspace.sh --dry-run  # fetch + report behind-status, no changes
bash agents-meta-repo-starter/scripts/sync-workspace.sh --list     # print discovered repo inventory, no network
```

The script discovers repos by scanning the workspace, skips dirty repos, never switches branches,
and only fast-forwards. See `scripts/sync-workspace.md`.

## Domains

Short orientation per domain. Full content lives in each domain's `AGENTS.md`.

### Handback Car (`car`)

- **Product**: vehicle condition at pickup and return. Rental and fleet apps embed it; the
  comparison engine in `handback-core` tells them what changed between the two walk-arounds.
- **Architecture**: shared core, two native SDKs (Android, iOS), two cross-platform wrappers
  (Flutter, React Native). A change to the core lands core first, then SDKs, then wrappers.
- **Ticket prefix**: `CAR-XXX`
- **Router**: `agents-meta-repo-starter/domains/car/AGENTS.md`
- **Active when**: any of `marker_paths` exists (default: `car/`)

### Handback Home (`home`)

- **Product**: property condition at move-in and move-out. Property management and landlord apps
  embed it. Same core as Car; the objects are rooms, floors and walls instead of bumpers.
- **Architecture**: one multiplatform SDK plus a Flutter wrapper.
- **Ticket prefix**: `HOME-XXX`
- **Router**: `agents-meta-repo-starter/domains/home/AGENTS.md`
- **Active when**: any of `marker_paths` exists (default: `home/`)

### Service desk (`SUP`)

`SUP-XXX` is the support project, not a domain. A SUP ticket is where a customer request starts;
it links the engineering ticket that does the work. Read it, then route by that ticket.

## Teams

Teams add team-specific norms and tooling on top of any domain. Teams are activated explicitly via
the `team:` field in `workspace.local.yml`, not by filesystem detection.

### Platform Team (`platform`)

- **Routing**: `agents-meta-repo-starter/teams/platform/templates/general-section.md` (when active)
- **Active when**: `team: platform` in `workspace.local.yml`

If `team:` is unset or set to `none`, no team folder is loaded.

## Disambiguation

When the user input does not map cleanly to one domain:

1. **Ticket prefix match.** If the input contains a ticket key or URL (`CAR-142`, `HOME-31`, or a
   `/browse/...` link), match the prefix against `workspace.yml`'s `ticket_prefixes` per domain.
   An exact match is authoritative. A `SUP` key is not a domain; open the ticket and route by what
   it links.
2. **Keyword match.** If no ticket prefix is present, fall back to `workspace.yml`'s `keywords`
   per domain for fuzzy matching.
3. **Ask.** If a repo appears under multiple domains or none, ask the user which domain owns the
   task.

Do not guess. Routing to the wrong domain wastes more time than asking.

### Attributing changes to the shared root

The shared root (this file, `workspace.yml`, `templates/`, `scripts/`, `workflows/`) is org-wide
content consumed by every domain and is **not** owned by any single ticket prefix. For a change to
the shared root, ask which ticket to use, or whether to create one. If none fits and the user opts
to skip the ticket, surface the org-rules ticket-in-subject conflict explicitly and let them invoke
the exception. Do not guess a prefix.

## Agent Behavior: Context Before Heuristics

Before performing any task in a repo (including inspecting git history, reading source files, or
proposing changes), the agent **must** read every relevant routing level that exists for that repo:

1. Level 0 (`AGENTS.md`): already loaded at session start
2. Level 1 (`agents-meta-repo-starter/AGENTS.md`): this file
3. Level 2 (domain router, e.g. `agents-meta-repo-starter/domains/car/AGENTS.md`): if the repo
   belongs to a domain
4. Level 3 (repo-local `AGENTS.md`): in the target repo itself

Only after reading all available levels may the agent fall back to secondary sources such as
`git log`, `git branch` or file-system exploration to fill gaps not covered by the routing chain.

**Do not skip levels.** For domain repos, an inactive domain is a hard stop. Only unrouted repos
may skip the domain layer.

## Rule

If a page at the repo root starts helping an agent work inside a domain without opening that
domain's `AGENTS.md`, it is too detailed and should move into `domains/<name>/`.
