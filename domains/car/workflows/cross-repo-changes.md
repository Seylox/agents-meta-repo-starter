# Cross-Repository Changes

For a change that touches two or more Car repositories. The typical case is a new option that
starts in the core and ends in both wrappers.

There is no atomic cross-repo commit. The change is a sequence of merge requests, and the version
pins between the repos are part of the change. The sequence is what this workflow is about.

## 1. Write the landing order down before touching anything

Read `architecture/dependency-graph.md`. Then produce the plan as a table, one row per repo, in
landing order, with the ticket that covers each row. For an epic the tickets exist already; for
a smaller change, say which single ticket covers all rows.

| Order | Repo | Ticket | Change | Blocked by |
|---|---|---|---|---|
| 1 | handback-core | CAR-141 | field + schema bump | |
| 2 | car-sdk-android | CAR-142 | pin + forward | CAR-141 tagged |
| 2 | car-sdk-ios | CAR-143 | pin + forward | CAR-141 tagged |
| 3 | car-wrapper-flutter | CAR-144 | pin + option | CAR-142 and CAR-143 tagged |
| 3 | car-wrapper-reactnative | CAR-145 | pin + option | CAR-142 and CAR-143 tagged |

Same order number means independent. Put the table into the epic's tracker in `active-work/`.

This plan is "no by default" territory when row 1 is the core (see
`templates/patterns/autonomy-boundaries.md`): the agent drafts, the user owns.

## 2. Work one row at a time

For each row:

1. Branch per `conventions/branching.md`; shared slug, per-repo key.
2. Make the change. In the SDK and wrapper rows, the pin bump and the adoption are one commit.
3. Run the repo's Quick Verify. The pin test must be green **against the dependency's tagged
   version**, see step 3.
4. Open the MR with `scripts/gitlab/mr-create.sh`. The description names the dependency tag it
   relies on and links the epic.
5. Do not start the next order number until this one is merged and tagged.

Rows with the same order number can be worked in parallel, in separate worktrees.

## 3. The gate between layers is the tag

A local workspace has every repo's source, so pin tests pass as soon as the dependency's branch is
checked out next door. That is not what integrators see. Before an MR that bumps a pin is marked
ready for review:

- the pinned version's tag exists on the dependency's `origin`
- the MR description says so

If the tag is missing, the MR stays a draft and the tracker says what it waits on. See
`conventions/release-notes.md`, "Release order".

## 4. Keep the tracker current

After every merged MR: update the row in the tracker, add a progress-log line, and move the
"Next steps" pointer. The next session, possibly someone else's, starts from the tracker.

## 5. Finishing

When the last row is merged: release notes in every touched repo (see
`conventions/release-notes.md`), the epic ticket to Done (the user's transition, not the
agent's), and the tracker archived per `conventions/active-work.md`.

## Checklist

- [ ] landing order written into the tracker before the first commit
- [ ] one branch per repo, shared slug, per-repo ticket key
- [ ] pin bump and adoption in the same commit
- [ ] each MR names the dependency tag it relies on
- [ ] no layer started before the layer below is tagged
- [ ] Home adoption of a core change tracked, or explicitly deferred with a reason
- [ ] tracker updated after every merge
