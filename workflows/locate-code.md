# Locate Code

How to get from a task to the file that needs changing, without reading the whole workspace.

1. Read the local Level 0 (`./AGENTS.md`) when present. It says which domains are active.
2. Read `agents-meta-repo-starter/workspace.yml`. Match the ticket prefix, then the keywords.
3. Open the Level 2 router it names (`domains/<name>/AGENTS.md`) and its `repos.yaml`. Pick the
   repo from the map.
4. Move into that repo and read its `AGENTS.md`. Its Project Structure section names the files
   that matter.

Only then fall back to `grep`, `git log` and directory listings.

Do not stay in Level 1 longer than needed. Do not search the filesystem for a repo whose path
`repos.yaml` already gives. If the path is not there, the repo is not cloned; say so instead of
looking elsewhere.
