# Branch Naming

Handback Home repositories use the same patterns as the rest of the org, with the `HOME` key.

```
feature/HOME-<n>-short-slug      new behavior or a new option
fix/HOME-<n>-short-slug          bug fix
docs/HOME-<n>-short-slug         documentation only
chore/HOME-<n>-short-slug        tooling, pins, housekeeping
release/X.Y.Z                    release preparation
```

- Ticket key always. Lowercase, hyphens. Two to four words of slug.
- Branch from `origin/main` after a fetch; in an unattended run, in a worktree.
- A change that touches both repos uses one slug and the per-repo ticket key:
  `feature/HOME-32-no-access-rooms` in the SDK, `feature/HOME-33-no-access-rooms` in the wrapper.
- `main` and `release/*` are protected.
