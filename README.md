# agents-meta-repo-starter

A git repo with no product code in it: the shared memory, tools and brakes of a team that works
with coding agents across many repositories. This is the public, sanitised starter behind the talk
"git clone your team: the agents meta repo pattern" and its two blog posts:

- https://blog.rubbad.uk/2026/03/05/blog-agents-meta-repo-pattern.html
- https://blog.rubbad.uk/2026/10/15/blog-agents-meta-repo-pattern-october-2026-update.html

The fictional company is Handback. Its core compares two photos of the same object taken at
different times and tells you what changed. Two products: Car (vehicle condition at pickup and
return) and Home (property condition at move-in and move-out). Both run on deposit disputes.

## Start here

```
mkdir handback && cd handback
git clone https://github.com/Seylox/agents-meta-repo-starter.git     # keep the folder name
```

Start your coding agent in `handback/` (the parent folder, not the clone) and say:

```
Read agents-meta-repo-starter/README.md and set up this workspace.
```

The agent copies the mock services next to the clone, puts a permission allowlist in place, asks
which team you are on (answer `platform`) and writes the three Level 0 files. Then start a new
session in the same folder and ask what is waiting for you in Jira. `demo/README.md` has the rest
of the tour.

You need git, Python 3 and `yq`. No network after the clone, no credentials.

If you are the agent: the steps are under "First run, for the agent" in `demo/README.md`. Follow
them in order.

## Three ways to use this repo

1. **Read the talk.** The slides are in `talk/` once the talk has been given.
2. **Run the demo.** Start as above, then follow `demo/README.md`. The demo builds a workspace in
   the parent folder from the mock repos and mock services inside this repo.
3. **Fork it as a starter.** Delete `mock-repos/`, `mock-services/`, `demo/` and `talk/`, rename
   Handback, Car and Home to your own company and products in `workspace.yml` and the domain
   folders, replace the bodies of the scripts under `scripts/` with calls to your own Jira, GitLab
   or Slack, and keep the interfaces. `CONTRIBUTING.md` has the order that works.

## How it works, in one paragraph

Context is layered. Level 0 is a generated file at the workspace root that lists what is cloned on
this machine. Level 1 is this repo: the router, the org rules, the opt-in patterns, the scripts.
Level 2 is one folder per product domain, loaded only when that domain's folder exists in the
workspace. Level 3 is the `AGENTS.md` inside each product repo. The bootstrap script writes Level
0; the agent reads downward from there. Read `AGENTS.md` for the full routing contract and
`ONBOARDING.md` for the human version.

## License

MIT. See `LICENSE`.
