# Pattern: Conventional Commits

Apply this pattern when the domain follows
[Conventional Commits](https://www.conventionalcommits.org/en/v1.0.0/). Domains opt in by
`@`-importing this file.

The org-wide commit rules (one-line subject, ticket reference, signing, no AI attribution) live in
[`org-rules.md`](../org-rules.md). This pattern adds the format and type vocabulary on top.

## Format

```bash
git commit -S -m "type(TICKET-XXX): description"
```

## Types

`feat`, `fix`, `docs`, `refactor`, `test`, `chore`, `build`

Each domain's `conventions/commits.md` lists the types accepted in that domain.
