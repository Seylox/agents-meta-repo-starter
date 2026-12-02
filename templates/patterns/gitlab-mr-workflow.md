# Pattern: Merge Request Workflow

Generic mechanics for creating and managing merge requests. Domain-agnostic: fill the placeholders
from the opting-in domain.

- `<project>`: the project path (see the domain's `repos.yaml`)
- `<TICKET-XXX>`: the domain's ticket key

This is a **referenced** pattern (linked on demand), not an `@`-included one; do not pull it into
Level 0. Each domain links to it from its own `workflows/merge-request-management.md`, which keeps
only the domain-specific project table.

## Scripts

Use the scripts under `scripts/gitlab/`. They wrap the CLI or API and print the same shape every
time:

```bash
scripts/gitlab/mr-create.sh --project <project> --source <branch> --title "..." --description-file desc.md [--draft]
scripts/gitlab/mr-view.sh <mr_id> --project <project>
scripts/gitlab/pipeline-status.sh --project <project> --branch <branch>
scripts/gitlab/todos.sh
```

> Starter note. In this repo these are file-backed stand-ins. See `templates/org-rules.md`,
> Service Scripts.

## Before Creating an MR, Ask the User

Always ask, unless the run is unattended and the proposal already fixed the answers:

1. **Assignee**: who should be assigned? (usually themselves)
2. **Reviewers**: who should review? (one or two people)
3. **Draft status**: ready for review or still a draft?

An MR opened in an unattended run is always a draft.

## MR Content

- **Title**: `type(<TICKET-XXX>): short action phrase`, same vocabulary as the commit subject.
- **Description**: summary, test plan, risk notes, ticket link. Rationale that would not fit the
  one-line commit subject belongs here.
- No AI attribution, per `org-rules.md`.

## Complete Flow

```bash
git push -u origin feature/<TICKET-XXX>-slug
scripts/gitlab/mr-create.sh --project <project> --source feature/<TICKET-XXX>-slug \
  --title "feat(<TICKET-XXX>): describe change" --description-file desc.md --draft
scripts/gitlab/pipeline-status.sh --project <project> --branch feature/<TICKET-XXX>-slug
```

## Comments

A general MR comment and an inline, diff-anchored comment are different API calls. Inline comments
need a nested position object; flattened form fields silently produce a general comment instead.
Verify the response type before assuming an inline comment landed. The scripts handle this; if you
call the API by hand, check.

## Never

Merge. Merging is the user's call, in every mode. See the stop-loss list in
`autonomy-boundaries.md`.
