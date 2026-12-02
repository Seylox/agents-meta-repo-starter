# Pattern: Plan Before Acting

Apply this pattern when the domain wants the agent to outline its approach before executing
multi-step tasks. Domains opt in by `@`-importing this file.

## Rule

Before executing multi-step tasks (cross-repo changes, releases, refactors, anything with several
dependent steps), briefly outline the plan and get confirmation. Do not start executing without
explaining the approach first.

For single-file edits, typo fixes, renames and other low-impact changes, trust the user's intent
and just do it. Planning a one-line change wastes everyone's time.

## Sanity Check Before Proposing the Plan

For non-trivial work, the plan answers four questions before it goes back to the user:

- **State**: where does the relevant state live, and who owns the source of truth?
- **Feedback**: how will we know it worked (logs, tests, observable signals)?
- **Blast radius**: what else depends on this, and what breaks if we get it wrong?
- **Ordering**: are there timing, sequence or dependency constraints (pins, releases, migrations)?

If any of these is unclear, flag the gap in the plan rather than guessing.

## Task Tracking

For multi-session work, use the domain's active-work tracker if it has one (see the domain's
`conventions/active-work.md`). The tracker, not the agent's memory, carries state between sessions.
