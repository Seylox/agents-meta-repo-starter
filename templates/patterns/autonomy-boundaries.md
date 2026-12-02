# Pattern: Autonomy Boundaries

Apply this pattern alongside [`work-ticket-workflow.md`](./work-ticket-workflow.md). That file
orchestrates *how* to work a ticket; this file decides *what* the agent may decide on its own.

Domains opt in by `@`-importing this file from their `templates/general-section.md`. The
**stop-loss** section applies regardless of opt-in; those rules are absolute.

## How to use this file

When a ticket lands, classify the work into one of three buckets before planning:

- **Yes if green**: proceed without per-task approval, provided preconditions and verification pass.
- **Ask first**: plan and surface the plan to the user; wait for approval before code.
- **No by default**: escalate the ticket itself, not just the plan. The agent is not the right
  primary owner.

In a supervised run (the default, see Modes), all buckets still get a plan and confirmation; the
classification calibrates the depth of the plan and the rigor of the questions. In an unattended
run, the classification decides whether the agent may proceed at all.

When uncertain between two buckets, pick the more cautious one. Misclassifying upward costs
minutes. Misclassifying downward costs trust.

## Modes

Two modes. Supervised is the default and needs no announcement. Unattended must be proposed by
the agent and confirmed by the user, every time, per ticket.

### Supervised (default)

The user steers. Patterns such as `work-ticket-workflow.md` serve as checklists, the agent asks
in the conversation whenever unsure, and an explicit instruction from the user in the current
session overrides the "ask first" bucket and the softened stop-loss items below. Nothing the user
says short of confirming an unattended run changes the mode.

### Unattended

The agent works a whole ticket without the user watching, under the strict rules: worktree-only
(`git-worktrees.md`), absolute stop-loss, out-of-band escalation instead of in-session questions,
a time budget, and a ticket worklog as the handoff.

**Entering unattended mode is a two-step handshake.** Phrases such as "autonomously work on
CAR-145" or "do HOME-31 on your own" are a request to *propose* an unattended run, never a start
signal. The agent:

1. Changes nothing yet. Reading the ticket and the routing chain is fine.
2. Replies with an unattended-run proposal (template in `work-ticket-workflow.md`): what it will do
   step by step, what it will not do, how it escalates, the time budget, and any scope questions.
3. Asks one explicit confirmation question and, if the harness has a goal or loop feature, gives a
   ready-to-paste goal line for the run (see Auto-continue loops).

Only an explicit yes starts the run, and it covers that one ticket. Where a goal feature exists,
the yes is the user entering the goal line as a command; only the user can set a goal, which makes
the handshake hard to skip. Without such a feature, a plain "yes" counts and the run has no
evaluator. Silence, a partial answer, a new instruction, or "sounds good, but..." all mean
supervised. If the agent is ever unsure which mode it is in, it is in supervised mode.

An agent must never infer that an unattended run is wanted from context, urgency or past sessions.

## Definitions

- **User-visible**: anything an external consumer can observe: SDK consumers, app users, API
  callers. Includes public types, method signatures, default values, error messages, persisted
  data shape, network shape, UI strings and customer-facing log output.
- **Internal**: used only inside Handback; not shipped to customers; removable without a
  deprecation window.

## Yes if green

May proceed without per-task approval, provided CI is green and scope does not grow:

- Typo and grammar fixes in comments, non-customer-facing docs and internal strings.
- Removing dead code where Chesterton's Fence is clearly answered (no references in the repo, no
  historical reason in `git log`, tied to a feature that no longer exists).
- Dependency bumps with no major-version change, changelog reviewed, no public API touched.
- Internal-only refactors under about 50 changed lines that do not change behavior or surface area.
- Adding tests for behavior that already exists and is not changing.
- Lint and formatting fixes the project's own tool produces automatically.
- Forwarding an option that the layer below already added and released, when the ticket says so
  and the pin is already bumped (the typical wrapper ticket at the tail of a cross-repo epic).

If any condition fails (CI flake, larger diff than expected, surface area touched), demote to
"ask first" and consult the user.

## Ask first

Plan, surface the plan, wait for approval. Most tickets land here.

- Bug fixes where several plausible approaches exist or the failure mode is non-obvious.
- New features or fixes that add new internal code paths.
- Documentation changes beyond typos.
- Refactors that change internal APIs but not public ones.
- Build, CI or tooling changes that do not affect release artifacts.
- Major-version dependency bumps after the breaking changes have been read.
- Adding logging, metrics or telemetry that is not customer-facing.

## No by default

Require the user as primary owner. The agent may assist (drafting, exploration, draft MRs) but
does not run these autonomously.

- Anything user-visible: public SDK API changes, default behavior changes, UI changes,
  customer-facing error messages, public log shape.
- Schema changes, data migrations, persisted-data layout changes. In Handback this includes any
  change to `CompareConfig` in the shared core.
- Release tooling, signing, distribution scripts, version-bump automation.
- Security-sensitive code: cryptography, authentication, authorization, token handling, secret
  storage, permission models.
- Customer-facing telemetry or privacy boundaries. Anything that changes what is done with
  customers' photos.
- License or license-header changes across files.
- Cross-repo or cross-domain changes that need coordinated landing. A change to `handback-core`
  is always this.
- Tickets blocked by another ticket, or whose acceptance depends on an external party.
- CI changes that alter what passes or fails for unrelated tickets.

## Stop-loss

Never, regardless of approval, classification or apparent green light:

- `git push --force` or `--force-with-lease` on any shared branch.
- Skip commit hooks (`--no-verify`) or bypass signing.
- Merge an MR.
- Disable, skip or weaken a CI job to get a green pipeline.
- Commit secrets or credentials.
- Modify `.git/` directly.

Absolute in unattended runs; in supervised runs only on an explicit instruction from the user in
the current session, never on the agent's own initiative:

- Transition a ticket, except the two unattended-run transitions below.
- Resolve, close or move a ticket to Done.
- Delete a branch you did not create in the current session.

In an unattended run exactly two transitions are allowed: to **In Progress** when the run starts,
and to **In Review** when the MR is open. Look the transition up by target status name, never by
id. Any other transition is out of scope.

If a stop-loss rule appears to be the only path forward, the answer is: stop and consult.

## Stop and ask (during work)

In addition to the bucket-level rules, stop and consult immediately when any of these happen:

- Acceptance criteria become unclear or conflict with what you read in the ticket.
- Scope grows materially beyond the approved plan (rule of thumb: more than about 30% more files
  or lines than estimated).
- A migration, schema, public API, release-impacting or security-sensitive change becomes
  necessary.
- A toolchain or dependency you cannot verify locally is required.
- CI flakes. Retry once. If it flakes again, escalate; do not retry a third time.
- A merge conflict needs judgment to resolve.
- You are about to remove or rename code whose purpose you cannot determine from the code, tests
  or `git log`.
- Any "yes if green" precondition stops being true.

## Escalation channel

- **Supervised runs:** ask the user directly in the conversation. Block on the answer.
- **Unattended runs:** stopping *is* the channel. On any "ask first" or stop-and-ask trigger the
  agent writes the question into the session, posts it as a ticket worklog comment, and ends the
  run. The user picks it up when they return. Do not improvise another channel.

## Auto-continue loops

Some harnesses can re-invoke the agent until a stated condition holds (a goal, a loop, a stop
hook). These loops decide when the agent stops. This file decides what the agent may do. Neither
replaces the other.

- **Not a mode switch on its own.** A goal only automates continuing after an approved plan. Only
  the handshake in Modes makes a run unattended.
- **Buckets.** Use a goal for "yes if green" work, or for "ask first" work once the plan is
  approved. Never for "no by default".
- **Escalation exit is required.** Stopping is how the agent escalates. Every goal condition must
  count "a stop trigger was hit and the question was asked" as finished, or the loop sends the
  agent back in.
- **Evidence in the transcript.** The evaluator judges only what the agent printed. Name the check
  in the condition (an exit code, `git status -sb`, the pipeline script's output, the ticket
  script's output) and print it.
- **Budget clause.** Include a time or turn cap. Print the date at each workflow step.
- **Not before confirmation.** The summary, questions and plan wait for the user.

## Known gaps in unattended runs

Two things unattended runs rely on are not built yet, and every unattended-run proposal must say
so in one line:

- **No enforcement.** The rules in this file, the worktree rules and the stop-loss list are
  followed by the agent, not enforced by tooling. A run is only as safe as the agent's adherence.
  Closing the gap takes permission deny rules or pre-tool hooks.
- **No enforced time budget.** Nothing stops the clock. The agent checks elapsed time at each
  workflow step and, when over budget, finishes the current step, writes up state, posts the
  worklog, and ends the run.

When either gap is closed, remove it here and from the proposal template.
