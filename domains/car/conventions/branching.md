# Branch Naming

All Handback Car repositories use the same branch patterns.

## Patterns

```
feature/CAR-<n>-short-slug      new behavior or a new option
fix/CAR-<n>-short-slug          bug fix
docs/CAR-<n>-short-slug         documentation only
chore/CAR-<n>-short-slug        tooling, pins, housekeeping
release/X.Y.Z                   release preparation (SDKs and wrappers)
hotfix/CAR-<n>-short-slug       urgent fix on a released version
```

The type prefix matches the commit type the branch will mostly carry (see `commits.md`).

## Rules

- **Ticket key always.** `feature/CAR-142-compare-timeout`, never `feature/compare-timeout`.
- **Lowercase, hyphens.** No underscores, no capitals after the key.
- **Short slug.** Two to four words that say what, not why. The ticket has the why.
- **Branch from `origin/main`** after a fetch. In an unattended run, in a worktree (see
  `templates/patterns/git-worktrees.md`).

## Cross-repo branches

When one epic touches several repos, each repo gets its own branch named after its own ticket,
not after the epic:

```
car-sdk-android:          feature/CAR-142-compare-timeout
car-sdk-ios:              feature/CAR-143-compare-timeout
car-wrapper-flutter:      feature/CAR-144-compare-timeout
car-wrapper-reactnative:  feature/CAR-145-compare-timeout
```

The slug is shared, the key is per repo. Searching for the slug finds the whole epic; searching
for the key finds the one MR.

## Protected branches

`main` and `release/*` are protected. Nothing is pushed to them directly; everything goes through
a merge request.
