# Active Work

How multi-session work is tracked in `active-work/` and retired to `archive/`.

## Why

An agent session ends and its memory ends with it. A tracker file in this repo does not. The
tracker, not the agent, carries decisions, progress and next steps from one session to the next
and from one person to the next. It is also where "status" answers come from (see Status Reports
in `templates/org-rules.md`).

## Layout

```
active-work/
  CAR-140.md          tracker for the epic, named after the epic key
  CAR-140/            supporting documents for that epic
    plan.md
    ...
archive/
  CAR-98.md           finished epic, same shape, frozen
  CAR-98/
```

One tracker per epic, at the root of `active-work/`. Everything else about the epic goes into the
folder with the same name: plans, analyses, drafts of ticket text, review notes.

## When to create a tracker

Create one when any of these holds:

- the work spans more than one session
- more than one repository is involved
- a decision needs someone else's approval before implementation
- investigation comes before implementation

Do not create one for a single-session fix, a typo, or a task that is already fully described in
its ticket.

## Tracker structure

```markdown
# CAR-140: Configurable compare timeout across the Car stack

**Status**: In progress | Blocked | Completed <date>
**Ticket**: CAR-140 (sub-tickets: CAR-141 to CAR-145)
**Repositories**: list, in landing order

## Overview
Two or three sentences: the problem, the shape of the change.

## Landing order and state
One table row per sub-ticket: key, repo, state, MR.

## Progress log
### <date>, session N
What happened, what was decided, what was learned.

## Next steps
- [ ] checklist, in order

## Decisions
Decisions with their reason. The reason is the part the next session needs.

## Open questions
Who is being asked what.
```

Keep the progress log append-only. Rewrite Next steps freely.

## What goes where

| Content | Location |
|---|---|
| progress, decisions, open questions | the tracker |
| an implementation plan | `<EPIC>/plan.md` |
| analysis of current behavior | `<EPIC>/analysis.md` |
| text drafted for a ticket or MR | `<EPIC>/<KEY>-<purpose>.md` |
| a gotcha that will outlive the epic | `conventions/` or the repo's `AGENTS.md`, not the tracker |

## Reading discipline

Trackers are not loaded into Level 0 and not read by default. An agent reads the tracker for the
ticket at hand, and only that one. When resuming, the user names the tracker (or the ticket) and
possibly the branch it lives on: an in-progress tracker is often on the epic's MR branch, not on
`main`.

## Archiving

When the last MR is merged and the ticket is Done:

1. Set Status to `Completed <date>` and write a closing entry: what landed, where, in what order.
2. Move lasting knowledge out. Gotchas go to the repo's `AGENTS.md` Gotchas section or a
   convention file. If it stays in the tracker it is, in practice, lost.
3. `git mv active-work/<EPIC>.md archive/` and `git mv active-work/<EPIC> archive/`.

The archive is compost: full history, never read unless someone asks for it. `active-work/` holds
in-progress epics only.
