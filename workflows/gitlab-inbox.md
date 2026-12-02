# GitLab Inbox

**Invoked by:** `gitlab-inbox`, `gl-inbox`, "my open reviews", "what MRs are waiting on me",
"what happened in GitLab since X", with or without a time window.

Answers "what is waiting on me in GitLab, and what happened since X". Built on the todos API,
which is per user and returns exactly the backlog the user has not acted on.

This is a read-only cross-cutting op. It touches no repo, no branch, no commit. The Level 1
**Inactive Domain: Hard Stop** does not apply: report MRs from every project the todos return,
whether or not that domain is active locally, and do not stop to ask about domain activation.

## 1. Resolve the anchor

Accept a date, a relative phrase ("since Friday lunch"), or a link. Restate the resolved
absolute timestamp in the answer so the window is auditable. If no anchor is given, use the
start of the previous working day.

The anchor bounds *activity*, not todos. See step 2.

## 2. Read the todos

```bash
scripts/gitlab/todos.sh
```

Returns pending todos only. **Never filter todos by age.** A todo is a backlog entry, not an
event. The oldest open todo is usually the most actionable item in the digest, so a window
filter hides precisely what matters. Report todos in full, sorted by age.

Fields that matter: `action_name` (`review_requested`, `mentioned`, `assigned`), `project`,
`target_ref`, `target_state`, `author`.

`target_state` is the cheap half of the triage in step 5: a todo pointing at a merged MR costs no
extra call to recognise. Read it here; do not re-fetch the MR for it.

### What clears a todo

GitLab clears a todo only when *you* act on the target (comment, approve, push to it), or when a
review or assignment request is withdrawn. A merge or a close does **not** clear it. Someone
else resolving the thread you were named in does **not** clear it. So `review_requested` todos
self-clear on approval, while a `mentioned` todo outlives the work it points at. A weeks-old
mention on a merged MR is the normal case, not neglect. Triage it per step 5.

## 3. Find the MRs that moved

Todos say who is waiting on you. They do not say what happened.

```bash
scripts/gitlab/mr-list.sh --involving me --state opened --updated-after <anchor>
scripts/gitlab/mr-view.sh <iid> --project <project>
```

`mr-view` gives the state, draft flag, reviewers and the pipeline on the source branch. Read the
pipeline for every MR in "Needs you", with `scripts/gitlab/pipeline-status.sh`; a failed pipeline
on an MR that asks for review changes the action from "review" to "tell the author".

## 4. Read the merge state across MRs, not per MR

Why an MR is not merged is one of: not approved, blocked by another MR, pipeline failed or
running, discussions open, draft. A green pipeline on a blocked MR is the case worth surfacing:
nothing is broken and nothing is moving. It only shows when the statuses are read together. Four
blocked MRs can be two approval chains, where approving two MRs unblocks all four.

## 5. Report

Fixed shape, every run, so digests are comparable between days. Group per MR, never per note.

### Header

```
**Window:** 2026-11-03 08:00 to 2026-11-03 14:00 CET · 2 todos · 1 MR active
```

### Needs you

A table, one row per MR that is an open todo or waits only on your approval.

| Column | Contents |
|---|---|
| `MR` | `<repo>!<iid>`, shortened to the distinguishing part: `ios!41`, `core!39` |
| `Title` | MR title, about 45 characters, keep the `type(KEY):` prefix |
| `CI` | `success`, `failed`, `running`, or `none` |
| `Why` | plain words: "review requested", "blocked by core!39", "draft" |

Under the table, one or two sentences naming the **action**, not the state. "Review ios!41; its
pipeline is red, so ask Sam before reviewing" is the useful sentence.

### FYI

Prose, at most three bullets. Things that moved but are not waiting on you.

### Done elsewhere, clear it

Todos whose `target_state` is `merged` or `closed`: the work is finished and only the flag
survives. One line, with the todo ids, never a table row next to a live review.

```
**Done elsewhere, clear it:** core!39 (merged 10-23, mention answered in the README) · todo id 8877
```

Clearing a todo touches only the user's own inbox, but ask before doing it; never clear
unprompted.

### Stale, carried over

Open todos older than the window that survived the triage, oldest first: age, what, where, from.

### Verdict

One line. A judgement, not a summary: what kind of day this is and the single thing to do first.

### Table hygiene

- Below two rows, write prose. An empty section gets one line, never an empty table.
- At most four columns. Never put a comment body in a cell.

## Internal data

MR titles, branch names and comments are internal. This digest is for the user in their own
session. Do not post it to a channel, a ticket or any external service without asking first.
