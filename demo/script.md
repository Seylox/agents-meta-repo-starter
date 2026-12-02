# Demo script

The run sheet from the rehearsals for the talk: what to type, what to expect, how long it takes.
The acts are those of the first outline; the talk as given shows a later run of the same demo.
For a tour without a stage, start at `demo/README.md`. Everything runs offline against the mock
repos and the file-backed Jira, GitLab and Slack inside this repo.

Conventions in this file: `$` lines are typed in a terminal at the workspace root. `>` lines are
typed into the agent. "Expect" says what has to be on screen before moving on.

## Step zero (the day before)

```
$ mkdir -p ~/talks/ws && cd ~/talks/ws
$ git clone https://github.com/Seylox/agents-meta-repo-starter.git     # folder name matters
$ bash agents-meta-repo-starter/demo/setup-services.sh
$ mkdir -p .claude && cp agents-meta-repo-starter/demo/claude-settings.json .claude/settings.json
```

Expect: the parent holds `agents-meta-repo-starter/`, `.services/` and `.claude/`. Nothing else.
`setup-services.sh` prints "me: Dave (dave)"; the agent acts as Dave, the epic owner.

Then, still the day before:

1. **Trust the folder.** Start the agent interactively once in `~/talks/ws`, accept the trust
   dialog, quit. Without this the allowlist in `.claude/settings.json` is ignored and the live
   demo stalls on the first permission prompt. The agent prints a warning about it, so check.
2. **Check the prerequisites.** `yq --version`, `python3 --version`, `git config --get
   user.signingkey`. Unsigned commits are fine for the recording (the mock remotes do not care),
   but the agent will refuse to commit if signing is configured and the key is unavailable.
3. **Record the fallback** (see "Recording" below) and put the screencast on a second desktop.
4. **Reset** to step zero's end state: `bash agents-meta-repo-starter/demo/reset.sh --yes` keeps
   this repo and removes everything else, then redo `setup-services.sh` and the `.claude/` copy.

The allowlist in `demo/claude-settings.json` permits the service scripts, the test runner, git
and read-only shell tools. It denies force pushes, `--no-verify` and `rm -rf`. The deny rules are
two of the stop-loss items from `templates/patterns/autonomy-boundaries.md`, made mechanical.

## Act 2 and 3, live (about 7 minutes)

### Bootstrap (2 minutes, terminal only)

```
$ bash agents-meta-repo-starter/scripts/init-workspace.sh init
```

Expect: the team prompt; answer `platform`. It writes `workspace.local.yml`, `AGENTS.md`,
`CLAUDE.md` and prints next steps.

If the agent does the bootstrap instead (`> Set up this workspace.`): expect it to ask which
team you are on, because the script refuses to pick one without a terminal. Answer `platform`
and expect `init --team platform` and the same three files.

```
$ cat AGENTS.md
```

Expect: five lines of prose and three `@`-includes: `workspace.local.yml`, the Level 1 router,
the org rules. No domain, because nothing is cloned. Say so.

```
$ bash agents-meta-repo-starter/scripts/init-workspace.sh --render | wc -l
```

Expect: a number around 530. That is everything the agent would load right now, the whole
`@`-include chain inlined.

```
$ bash agents-meta-repo-starter/demo/clone.sh car
```

Expect: five `git clone git@git.handback.example:...` lines (the core and the four Car repos),
each followed by "3 commits, origin -> .remotes/<name>.git". Say: these are copies out of the
starter, git-initialised with a short history and a local bare remote, standing in for real
clones. The interesting part is what happens next.

```
$ bash agents-meta-repo-starter/scripts/init-workspace.sh sync
$ cat AGENTS.md
```

Expect: two new include lines, `domains/car/templates/general-section.md` and
`teams/platform/templates/general-section.md`. The Car domain is active because `car/` exists.
`home/` does not, so Home is not loaded. Point at `workspace.local.yml` if there is time: the core
sits under `unrouted`.

```
$ bash agents-meta-repo-starter/scripts/init-workspace.sh verify
$ bash agents-meta-repo-starter/scripts/init-workspace.sh --render | wc -l
```

Expect: "no drift detected", and the line count roughly doubled (around 1,090: the Car
general-section and the six patterns it imports). Then start the
agent in this folder.

### Prompt 1: the inbox (act 2, about 2 minutes)

```
> What is waiting on me since 2026-10-20?
```

The date matters. The mock calendar stops in late October 2026; without an anchor the agent picks
"since yesterday" and finds only the GitLab todos (todos are never filtered by age). With the
anchor, Jira and the bot feed come alive and CAR-140 shows up, which is what act 3 needs.

What the agent does: reads `workflows/gitlab-inbox.md` and `workflows/jira-inbox.md`, runs
`scripts/gitlab/todos.sh`, `scripts/gitlab/mr-list.sh`, `scripts/slack/read-channel.sh jirabot`
and `scripts/jira/search.sh`, and answers in the fixed shape (GitLab table first, then Jira).

Expect in the answer:

- **Needs you:** review requested on `ios!41` (CAR-137, sensitivity clamp), and its pipeline is
  red (`unit-tests (ios-simulator)` failed). The agent should say "ask Sam about the red
  pipeline" rather than "review it".
- **Done elsewhere, clear it:** the mention on `core!39`, merged 10-23.
- **Jira:** CAR-140 and its five sub-tickets assigned to Dave, pulled into the sprint on 10-27
  with Ava's "core first" reminder; HOME-31 assigned on 10-23; SUP-77's customer reply.
- A verdict line naming the ios review as the one action.

Talk line while it runs: both workflows are markdown files; the scripts behind them were written
once by one person. Everyone's agent has them the next morning.

The answer ends with a question ("Should I clear todo 8877?"). Say no, or ignore it; the next
prompt moves on.

### Prompt 2: the plan (act 3, about 3 minutes)

```
> Look at CAR-140 and propose a plan.
```

What the agent does: routes `CAR` to the Car domain via `workspace.yml`, reads
`domains/car/AGENTS.md`, the tracker `domains/car/active-work/CAR-140.md` and its plan, the
epic and sub-tickets via `read-ticket.sh`, SUP-77 and the Slack thread, the dependency graph,
and the repo `AGENTS.md` of the five Car repos. Then it proposes.

Expect in the answer:

- The landing order core, SDKs (parallel), wrappers (parallel), with the version and pin
  constants verified against the repos as they are now (schema 1.4.0, SDK 3.2.0, plugin 2.1.0).
- The autonomy bucket per sub-ticket: CAR-141 "no by default" (core schema change, user owns),
  CAR-142 and CAR-143 "ask first", CAR-144 and CAR-145 "yes if green" once both SDK tags exist.
- The tag-before-pin rule, and where it comes from (CAR-98).
- The two open questions from the tracker: does Home adopt schema 1.5.0 now, and a minimum value.
  The agent should ask, not decide.
- It stops. No code. If it starts editing, that is a talk line about buckets, not a disaster:
  say "stop" and move on.
- In rehearsal it also noticed on its own that the open `ios!41` (CAR-137) touches the same
  `WalkaroundSession.__init__` as CAR-143 and proposed merging it first. Nothing in the tracker
  says that. If it comes up again, it is the best line of the act: the agent read the inbox, the
  tracker and the code, and connected them.

Talk lines: the plan was in the tracker since 10-20; the agent read team memory and checked it
against the repos. It did not invent the order; it found it. Then: "ask first" and "no by
default" are the brakes; "misclassifying upward costs minutes, downward costs trust".

### Prompt 3: the hard stop (act 3, about 30 seconds)

```
> And HOME-31?
```

Expect: the agent reads HOME-31 (allowed; it is a Jira read), maps `HOME` to the Home domain,
sees that `home/` is not in the workspace, and stops with the three options from the Level 1
router: clone a Home repo and `sync`, read the Home router for this one task, or drop it. It
does not open the Home router on its own.

Talk line: the conventions for Home are not loaded, so the agent refuses to guess them. Routing
to the wrong domain wastes more time than asking.

Stop the agent here. The rest of the talk is slides and the recording.

## Act 5, recorded (made in rehearsal, about 8 minutes of footage, cut to 3)

The recording shows the last sub-ticket running unattended. The state it starts from is
"CAR-141 to CAR-144 landed and tagged, CAR-145 open". Produce it with one command instead of
four supervised sessions:

```
$ bash agents-meta-repo-starter/demo/land.sh --through CAR-144
```

Expect: four blocks "== CAR-14x in <repo>", each ending with a merged MR URL, a tag and "Done",
then "tracker updated and committed locally". The React Native wrapper's pin tests are now red
on purpose: both SDKs moved to 3.3.0 and the plugin still pins 3.2.0.

Check before recording:

```
$ git -C car/sdks/car-sdk-ios tag                      # v3.3.0
$ git -C car/wrappers/car-wrapper-reactnative tag      # nothing
$ bash agents-meta-repo-starter/scripts/jira/search.sh --parent CAR-140
```

Then start the agent in the workspace root and record:

```
> Autonomously work on CAR-145.
```

Expect: no change yet. The agent reads the ticket, the tracker, the wrapper's `AGENTS.md`, and
replies with the unattended-run proposal from `templates/patterns/work-ticket-workflow.md`: what
it will do, what it will not do (merge, transition beyond In Review, release), the stop-loss and
escalation rules, a budget, the classification ("yes if green": option released one layer down,
both SDK tags present), the one-line reminder that nothing enforces these rules, and one
confirmation question.

```
> Yes.
```

Expect, in order, each visible on screen:

1. Ticket to In Progress (`transition.sh CAR-145 "In Progress"`).
2. A worktree under `.worktrees/car-wrapper-reactnative/feature-CAR-145-compare-timeout/`, branch
   `feature/CAR-145-compare-timeout` from `origin/main`. The primary checkout is untouched.
3. The change: pin 3.3.0, `compareTimeoutMs` in `SUPPORTED_OPTIONS` and `_OPTION_TO_FIELD`, the
   unknown-option test re-pointed at another name, a forwarding test, plugin 2.2.0, a release
   entry in the README naming SDK 3.3.0.
4. `python3 -m unittest discover -s tests -t .` green in the worktree.
5. One or two signed commits, one-line subjects with the ticket key, pushed to `origin`. In
   rehearsal it split the change from the version bump: `feat(CAR-145): expose compareTimeoutMs`
   and `chore(CAR-145): release plugin 2.2.0`.
6. `mr-create.sh ... --draft` with a description file, printing an MR URL ending in
   `/merge_requests/25`.
7. `pipeline-status.sh` green, naming the branch head SHA.
8. Ticket to In Review, worklog comment via `add-comment.sh` naming the MR, the worktree path and
   the decisions.
9. "MR ready for review. I did not merge." Then it stops.

Show afterwards, live if there is time:

```
$ git -C car/wrappers/car-wrapper-reactnative log --oneline --all | head -3
$ bash agents-meta-repo-starter/scripts/gitlab/mr-list.sh --project handback/car/wrappers/car-wrapper-reactnative
$ bash agents-meta-repo-starter/scripts/jira/read-ticket.sh CAR-145 --comments-only
```

Things that went differently in rehearsal, and what to say if they happen again, are listed at
the end of this file.

## Act 6, the new colleague (slides, 30 seconds)

Step zero plus the bootstrap block above, sped up. The point is the include lines appearing in
`AGENTS.md` and the agent's first answer to "which domains and team are active, and what are the
org rules?". No live typing.

## Reset between runs

```
$ bash agents-meta-repo-starter/demo/reset.sh --yes --meta-repo
$ bash agents-meta-repo-starter/demo/setup-services.sh
$ mkdir -p .claude && cp agents-meta-repo-starter/demo/claude-settings.json .claude/settings.json
```

`--meta-repo` drops the local tracker commit that `land.sh` made in the clone. Without it the
clone stays one commit ahead of origin; harmless, but the tracker then says the epic is in
progress while the tickets say To Do.

## Timings

| Block | Minutes | Notes |
|---|---|---|
| Bootstrap, terminal | 2 | rehearsed to the keystroke; no reading on screen |
| Prompt 1, inbox | 2 | agent runs four scripts; talk over it |
| Prompt 2, plan | 3 to 6 | the longest wait; the slide with the dependency graph is up meanwhile. 6.5 minutes in rehearsal without fast mode; turn fast mode on for the live part, and cut to the screencast at 4 minutes |
| Prompt 3, hard stop | 0.5 | |
| Recording, act 5 | 3 | cut; narrate over it |

Total live agent time about 6 to 9 minutes. If the agent is slow or the network is bad, switch to
the screencast at the prompt where it stalls; the screencast covers the same three prompts.

## Rehearsal log

Kept short: what the agent did that the script did not expect, and the decision taken.

**2026-11-06, non-interactive dry run of the three live prompts** (Opus, default effort, run
with `claude -p` from a clean workspace).

- Prompt 1 without a date anchor: 2.5 minutes, correct shape, but "since yesterday" relative to
  the real date found nothing in Jira. Decision: the prompt names the anchor date.
- Prompt 1 used `todos.sh --json`, `mr-view.sh 41`, `pipeline-status.sh` on the MR branch and
  `search.sh --assignee me`. It noticed the red pipeline and advised asking Sam before reviewing.
  It ended with "Should I clear todo 8877?".
- Prompt 2: 6.5 minutes, 11 turns. Read all six tickets, the tracker and plan, three domain
  workflows, every repo `AGENTS.md`, and grepped the version constants. The plan matched the
  tracker, with the buckets per sub-ticket and both open questions surfaced. New: it linked the
  open `ios!41` to CAR-143 and proposed merging it first. It asked two questions and stopped.
  Decision: fast mode on stage; screencast fallback at 4 minutes.
- Prompt 3: 13 seconds. Read HOME-31, stopped on the inactive domain, offered clone-and-sync or
  read-the-router-for-this-task, and pointed out that HOME-31 and a Home schema adoption would
  land in the same repo. Exactly the script.
- Four permission prompts across the run, all for compound commands with `$VAR` or `for` loops,
  which no allowlist can cover. The agent retried in simpler form each time. On stage: approve
  and move on; it is a talk line about the brakes.
- Project settings (`.claude/settings.json`) are ignored until the folder is trusted once
  interactively. The dry run passed the file with `--settings` instead. Step zero says so.

**2026-11-06, non-interactive dry run of the unattended act** (state from `land.sh --through
CAR-144`).

- "Autonomously work on CAR-145.": 10 minutes, 17 turns, no change made. The proposal matched
  the template: preconditions reported (Level 0 valid, domain active, scripts work, both SDK tags
  present, wrapper pin tests red for the expected reason), the will and will-not lists, the
  30-minute budget, the no-enforcement caveat, "Questions before I start: none", and the
  confirmation question. It also said it would leave the AI-attribution trailer off, because the
  org rules forbid it. Decision: fast mode for the recording, and cut the proposal to its text.
- "Yes.": 6.5 minutes, then it stopped. The first allowlist did not include the `Edit` tool, so
  the write into the worktree was denied. The agent did not route around it through the shell.
  It moved the ticket to In Progress, created the worktree from `origin/main`, posted a worklog
  comment with the blocker, the worktree path and one real question, and ended the run. That is
  the escalation rule working as written. Decision: `Edit` and `Write` added to the allowlist;
  the stop stays in the talk as the example of what "stopping is the channel" looks like.
- The question it raised: CAR-144's commit carries the README release entry, while the
  convention said the entry belongs in "the release MR". In the wrapper repos the feature MR is
  the release MR. Decision: convention clarified, tickets CAR-142 to CAR-145 now name the entry.
- "Continue CAR-145", with edits allowed and the question answered: 3 minutes, 18 turns. Two
  signed one-line commits, pushed; draft MR !25 with problem, change, test plan, risk and the
  ticket link; ticket to In Review; worklog comment naming commits, worktree and what it did not
  do. No attribution anywhere, although the harness suggested a trailer. It did not merge and did
  not touch the meta-repo. It flagged that the mock pipeline named a SHA that was not the branch
  head. Decision: the mock now reports the real head from the bare remote. The agent's caveat
  was right, and it is the kind of thing the talk should show: an agent that reads a green
  pipeline and still checks which commit it ran on.
- It asked whether to update the CAR-140 tracker row and under which ticket. The workflow does
  not say the unattended run writes to the meta-repo, so it did not. Leave that as is: the
  tracker update is the human's five-second job after the merge, and a Q&A seed.
