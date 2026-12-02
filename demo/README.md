# The demo, as a tour

One working day at Handback, the made-up company in this repo. You are Dave. A customer wants a
timeout raised from 8 to 15 seconds. It is one line of code in five repositories, in a fixed
order. Everything runs offline: the product repos are copied out of `mock-repos/`, and Jira,
GitLab and Slack are files under `mock-services/`.

The prompts below are the ones from the talk. An agent does not answer the same way twice, so
"expect" describes the shape of the answer, not its wording.

## Before the first prompt

```
mkdir handback && cd handback
git clone https://github.com/Seylox/agents-meta-repo-starter.git     # keep the folder name
```

The workspace is `handback/`, the parent folder of the clone. Always start the agent there.
You need git, Python 3 and `yq`.

## First run, for the agent

Run every command from the workspace root, the parent folder of this repo. If the session was
started inside the repo, change there first.

1. **Prerequisites.** `git --version`, `python3 --version`, `yq --version`. If one is missing,
   say which and stop. Do not install anything without asking.
2. **Mock services.** `bash agents-meta-repo-starter/demo/setup-services.sh` writes `.services/`
   next to this repo and prints who "me" is. If `.services/` exists, leave it alone.
3. **Permissions (Claude Code).** `mkdir -p .claude`, then copy
   `agents-meta-repo-starter/demo/claude-settings.json` to `.claude/settings.json`. If that file
   exists, do not overwrite it; say so and ask.
4. **Level 0.** Ask which team the user is on (`platform` is the only team in this starter), then
   run `bash agents-meta-repo-starter/scripts/init-workspace.sh init --team <answer>`. Do not
   guess the team.
5. **Stop there.** Clone nothing. Say what was written, and that a new session started in the
   workspace root loads Level 0 and the allowlist.

## The tour

Start a new session in the workspace root for each block. The agent has no memory of the last
one; what it knows is on disk.

### 1. Page one

```
> set up our workspace, clone nothing yet.
```

This is the first run above. Expect `AGENTS.md`, `CLAUDE.md` and `workspace.local.yml` in the
workspace root. `AGENTS.md` is a few lines of includes: this machine, the router, the org rules,
the team. No product is loaded.

```
$ bash agents-meta-repo-starter/scripts/init-workspace.sh --render | wc -l
```

That is everything the agent loads at the start of a session.

### 2. The inbox

```
> what's waiting for us in jira?
```

Expect the agent to read `workflows/jira-inbox.md` and run the scripts it names. CAR-140, the
timeout epic, and the review on CAR-137 need you. HOME-31 and SUP-77 are for your information.
The mock calendar stops in late October 2026. If the agent asks since when, say 2026-10-20.

### 3. Only what the task needs

```
> clone what we need for CAR-140.
```

Expect `demo/clone.sh car` and a sync: the shared core and the four Car repos appear, `AGENTS.md`
gains the Car domain, and there is no `home/`. Run the line count from step 1 again. It has
about doubled.

### 4. The notebook and the door

New session.

```
> let's work on CAR-140.
```

Expect it to route by the ticket key, read the tracker in `domains/car/active-work/CAR-140.md`
and the plan next to it, check both against the repos, and stop with a question. CAR-141 changes
the shared core, which is "no by default" in `domains/car/AGENTS.md`. Nothing on disk has
changed.

```
> yes, go ahead with CAR-141. create a HOME ticket to move to 1.5.0
```

Expect a worktree under `.worktrees/`, green tests, one signed commit with the ticket key in the
subject and no co-author line, a draft merge request, and a new HOME ticket. It does not merge.
Merging, tagging and releasing stay with you.

### 5. A closed tab stays closed

```
> ok. what about HOME-31 now?
```

Expect a stop. Home is not cloned, so its conventions are not loaded, and the agent offers to
clone Home or to read the Home router for this one task.

### 6. Leaving the room

To skip the three tickets in between, land them with the script:

```
$ bash agents-meta-repo-starter/demo/land.sh --through CAR-144
```

It skips a ticket that already carries its release tag, so it works after step 4 too, once you
have merged and tagged CAR-141. Then, in a new session:

```
> autonomously work on CAR-145.
```

Expect no change yet, only a proposal: what it will do, what it will not do, a budget, and one
question. Only a plain yes starts the run.

```
> yes, go.
```

Expect a worktree, the change, green tests, a signed commit, a draft merge request with a green
pipeline, and the ticket in In Review. It does not merge.

### 7. The note becomes a printed page

```
> we're closing out the session. any learnings from this session we should record?
```

Expect proposals for this repo: a tracker update, and maybe a rule. In the run shown in the talk
one of them was "Merged is not landed.", after the agent found a merge request marked merged
whose change was not in the core history. The fixtures still contain that case.

## Look behind it

```
$ bash agents-meta-repo-starter/scripts/jira/read-ticket.sh CAR-140
$ bash agents-meta-repo-starter/scripts/jira/search.sh --parent CAR-140
$ bash agents-meta-repo-starter/scripts/gitlab/todos.sh
$ bash agents-meta-repo-starter/scripts/init-workspace.sh verify
```

The scripts are yours as much as the agent's.

## Start over

```
$ bash agents-meta-repo-starter/demo/reset.sh --yes --meta-repo
```

This removes everything the demo wrote into the workspace and keeps the clone. `--meta-repo`
also drops local commits in the clone, such as the tracker update from `land.sh`. Then begin
again at the first run.

## Being someone else

```
$ bash agents-meta-repo-starter/demo/setup-services.sh --force --me "Your Name"
```

The mock services then name you instead of Dave. The name must not be one of the five in the
cast. The tracker in `domains/car/active-work/` still says Dave.

`script.md` in this folder is the run sheet from the rehearsals for the talk, with timings and a
log of what went differently.
