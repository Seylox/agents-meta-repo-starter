# Commit Conventions

Conventional Commits on top of the org-wide rules in `templates/org-rules.md` (signing, one-line
subject, ticket key, no AI attribution) and the format in
`templates/patterns/conventional-commits.md`.

```
type(HOME-<n>): short description
```

Types accepted: `feat`, `fix`, `docs`, `test`, `refactor`, `chore`, `build`. Same vocabulary as
Car; Home adds nothing.

Examples from the history:

```
feat(HOME-12): room-by-room inspection on top of core compare
test(HOME-15): pin test and inspection coverage
feat(HOME-18): forward app options to home-sdk
```

A pin bump is part of the feature commit when the same commit adopts the new field, and its own
`chore` commit otherwise. A changed default or a removed option is breaking: `!` after the scope
plus the `BREAKING CHANGE:` footer, and "no by default" for agents.
