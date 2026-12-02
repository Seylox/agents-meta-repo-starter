# Pattern: Work a Ticket Autonomously

Apply this pattern for an unattended run on a ticket, after the user has confirmed it (see Modes
in `autonomy-boundaries.md`). In supervised sessions it is a checklist, not a mandate. Domains opt
in by `@`-importing this file from their `templates/general-section.md`.

This is the **orchestration layer**: what to do, in what order. The **policy layer** is
[`autonomy-boundaries.md`](./autonomy-boundaries.md): what is "yes if green", "ask first", "no by
default", plus the stop-loss rules. Load both.

## Trigger

Recognize the request from phrasing like:

- "Autonomously work on CAR-145"
- "Do HOME-31 on your own"
- "Take CAR-144 end to end"

Any clear "work this whole ticket without me" intent counts. The phrase triggers a **proposal**,
never the work itself. Without the confirmation below, the session stays supervised.

## Proposal and Confirmation

Before any change, reply with a proposal along these lines, filled in for the ticket:

> I intend to work CAR-145 unattended. I will: read the ticket and linked issues, write a plan,
> make sure the owning repo is present, move the ticket to In Progress, create a worktree and
> branch `feature/CAR-145-slug`, implement in small signed commits, run the documented
> verification, push, open a draft MR, move the ticket to In Review, post a worklog comment, and
> report back here with the MR reference and what happened.
> I will not: merge, move the ticket to Done or any other status, release, touch other branches,
> or work outside the listed repo.
> If I hit an "ask first" case, a stop-loss, or an unclear acceptance criterion, I stop, write the
> question here and on the ticket, and end the run.
> Budget: 45 minutes, self-checked, not enforced. Classification: yes if green (forwarding an
> option the SDK already released; pin already bumped).
> Reminder: unattended-run rules are not enforced by tooling yet; this run relies on me following
> them.
> Questions before I start: none.
> Confirm the unattended run?

Adjust the scope to the ticket, keep the "will not" list honest, and ask real questions where the
ticket is ambiguous. If the harness has a goal feature, append a goal line built from the Done
section plus the escalation and budget exits; the user enters it as the confirmation. Wait. Only
an explicit yes starts the run. Any other answer means supervised; continue normally.

When a goal will drive the run, do the reading, summary, questions and plan (workflow steps 1 to
4) while preparing the proposal, before confirmation. Nothing changes before confirmation: the
move to **In Progress** at the end of step 4 is the first action of the run.

## Preconditions

Before any ticket-specific action, verify and report:

1. Level 0 integrity check passes (see the Level 1 router).
2. The owning domain (resolved via `workspace.yml` ticket prefixes) is active. If not, hard-stop.
3. Service scripts work: `scripts/jira/read-ticket.sh <KEY>` returns the ticket; signing key
   configured.
4. The owning repo is present at its `repos.yaml` path. The primary checkout's branch and dirty
   state do not matter; work happens in a worktree (see [`git-worktrees.md`](./git-worktrees.md)).
   If a worktree for the ticket branch already exists, reuse it.

Any failure: report which check failed and stop.

## Workflow

1. **Read the routing chain.** Level 2 (domain) and Level 3 (repo-local) `AGENTS.md` before
   anything else.
2. **Fetch the ticket** via `scripts/jira/read-ticket.sh`. Read linked tickets, parents and
   blockers. If the ticket links a support ticket or a chat thread, read those too; that is where
   the actual customer problem is described.
3. **Summarize back to the user**: problem statement, acceptance criteria, ambiguities, autonomy
   classification per `autonomy-boundaries.md`, blocking questions. Stop and wait for answers
   before any code.
4. **Plan.** Files likely touched, tests to run, expected MR size, risks, and what you are *not*
   doing. Wait for approval if the work is "ask first" or if the plan exceeds the original
   summary. Then move the ticket to **In Progress** (`scripts/jira/transition.sh <KEY> "In Progress"`).
5. **Branch** from latest `origin/main` in a dedicated worktree, never in the primary checkout.
   Branch naming per domain convention; default `<type>/<TICKET>-short-slug`. Push on first commit
   so CI engages early.
6. **Implement** in small, green-at-each-commit increments. Commit discipline per `org-rules.md`.
   Defaults: fix only what was asked, no surrounding cleanup, no premature abstraction,
   Chesterton's Fence before deletions. If scope grows beyond the approved plan, stop and reconfirm.
7. **Verify.** Run the repo's Quick Verify commands from its `AGENTS.md`. If none are documented,
   say so explicitly; do not claim success.
8. **Open the MR** with `scripts/gitlab/mr-create.sh`. Mark it **draft** in an unattended run.
   Title: short action verb plus ticket key. Description: problem, change, test plan, risk notes,
   ticket link. No AI attribution. Then move the ticket to **In Review**.
9. **Worklog.** Post a ticket comment via `scripts/jira/add-comment.sh`: decisions made, open
   questions, MR reference, the worktree path, anything the next session needs to know. The
   ticket worklog is the cross-session source of truth; agent memory is a cache.
10. **Stop and notify.** Tell the user the MR is ready for review. Do not merge. No further ticket
    transitions.

## Stop and ask

Stop and consult immediately when any of:

- Acceptance criteria become unclear during implementation.
- Scope grows materially beyond the approved plan.
- A migration, schema, public API, release-impacting or security-sensitive change becomes
  necessary.
- A toolchain or dependency you cannot verify is required.
- CI flakes. Retry once, then escalate.
- A merge conflict needs judgment to resolve.
- You are about to remove code whose purpose you cannot determine.

See `autonomy-boundaries.md` for the full list.

## Done

An unattended run is done when:

1. The MR is open (draft) and the pipeline is green (`scripts/gitlab/pipeline-status.sh`).
2. The ticket is In Review and the worklog comment is posted.
3. The user has been notified.

Merging, moving the ticket to Done, and releases are the user's call. Never the agent's.

## After Merge

Once the user has merged and deleted the remote branch, the cleanup is one checklist, on request:

1. Remove the ticket's worktree and local branch per `git-worktrees.md`.
2. Ticket to Done is the user's transition; the agent may draft the closing comment.
