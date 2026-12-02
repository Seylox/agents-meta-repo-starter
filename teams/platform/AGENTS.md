# Platform Team

Team norms and tooling on top of any domain. Loaded into Level 0 only when `team: platform` is
set in `workspace.local.yml`. Teams are orthogonal to domains: a Platform engineer works in Car
one day and Home the next, and this folder follows them.

## Scope

The Platform Team owns the shared core, both Car SDKs and wrappers, and both Home repos. It also
owns this meta-repo. There is no other engineering team at Handback today, which is why the
domain folders say "Owned by the Platform Team" everywhere; the split into domains is about
context size, not ownership.

## Norms

- **One ticket, one tracker, one MR chain.** Multi-session work is tracked in the domain's
  `active-work/`, never in chat history. Status questions are answered from the tracker and live
  checks (see Status Reports in `templates/org-rules.md`).
- **Supervised by default.** An unattended run is proposed by the agent and confirmed by the
  user, per ticket. Typical candidates: the wrapper tickets at the tail of an epic. See
  `templates/patterns/autonomy-boundaries.md`.
- **The archive is compost.** When an epic closes, lasting knowledge moves into conventions or
  a repo `AGENTS.md`. The tracker then goes to `archive/` and is not read again unless asked.
- **Improvements land the same day.** A script fix, a new gotcha, a corrected workflow: branch,
  MR, merge. Everyone's next session has it.

## Workflows

- [`workflows/weekly-report.md`](workflows/weekly-report.md): the weekly report for the team
  channel, built from the tickets that moved and the open reviews. Output is text in chat; the
  author posts it.

## Tools

None beyond the org-level scripts under `scripts/`. A team-specific tool would live under
`tools/` here with its own README.

## Rule

Cross-team references are not allowed. If two teams need the same thing, promote it to
`templates/patterns/` or `templates/org-rules.md` at the repo root.
