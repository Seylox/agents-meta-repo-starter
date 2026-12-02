# Commit Conventions

Handback Car repositories follow Conventional Commits on top of the org-wide commit rules.

## Org-wide rules (pointer)

Signing, one-line subject, ticket key in the subject, no AI attribution: all in
`templates/org-rules.md`, loaded at Level 0. The format and type vocabulary come from
`templates/patterns/conventional-commits.md`. This file adds what is specific to Car.

## Format

```
type(CAR-<n>): short description
```

## Types accepted in this domain

| Type | Use for | Example |
|---|---|---|
| `feat` | new behavior or a new option | `feat(CAR-144): expose compareTimeoutMs` |
| `fix` | bug fix | `fix(CAR-137): clamp sensitivity to 0..1` |
| `docs` | documentation only | `docs(CAR-98): document ignore_glare and the release order` |
| `test` | tests only | `test(CAR-84): reject unknown options and check SDK pins` |
| `refactor` | no behavior change | `refactor(CAR-120): extract region filtering` |
| `chore` | pins, tooling, housekeeping | `chore(CAR-142): pin core schema 1.5.0` |
| `build` | build or CI changes | `build(CAR-101): cache test dependencies` |

## Pin bumps

A pin bump is part of the feature commit when the same commit adopts the new field. It is its own
`chore` commit when the bump is all the change does (a wrapper re-pinning after an SDK patch
release).

## Breaking changes

A change to a default an integrator relies on, or the removal of an option, is breaking. Mark it
with `!` after the scope and add the spec-defined footer. This is the one case where a commit has
more than a subject line.

```
feat(CAR-150)!: drop ignoreGlare option

BREAKING CHANGE: ignoreGlare is always on; remove it from app options.
```

Breaking changes in a wrapper are "no by default" (see `templates/patterns/autonomy-boundaries.md`).
