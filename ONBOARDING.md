# Onboarding (for humans)

This guide is for people using the meta-repo for the first time. It is not agent context: agents
only point you here. For the idea behind the repo, see [`README.md`](README.md). For changing the
repo itself, see [`CONTRIBUTING.md`](CONTRIBUTING.md).

The meta-repo makes every agent session (Claude Code, Codex and similar) start out knowing the org
rules, the product domain you work in and your team's norms. You stop re-explaining the same
things every session, and what one colleague teaches the agent, everyone's agent knows tomorrow.

## 1. The mental model

Context is layered. Each level only routes to the next:

| Level | File | What it holds |
|---|---|---|
| L0 | `<workspace-root>/AGENTS.md` | Generated, machine-local. Which domains and which team are active on *your* machine. |
| L1 | `agents-meta-repo-starter/AGENTS.md` and `templates/org-rules.md` | Org-wide routing and rules: signing, commit format, customer data, writing style. |
| L2 | `agents-meta-repo-starter/domains/<name>/AGENTS.md` | One product: `car` or `home`. Architecture, conventions, workflows, repo map, active work. |
| L3 | `<repo>/AGENTS.md` | Build, test, release for that one repo. |
| Team | `agents-meta-repo-starter/teams/<name>/` | Team norms and workflows. |

A domain is **active** only when its folder exists in your workspace (`car/`, `home/`). Clone only
what you work on, and the agent only loads that context.

The agent routes work by ticket prefix:

| Prefix | Goes to |
|---|---|
| `CAR` | the Car domain |
| `HOME` | the Home domain |
| `SUP` | the support project; the agent reads the ticket and routes by what it links |

## 2. Setup

Prerequisites:

- `yq` (`brew install yq`), Python 3, git
- commit signing configured (GPG or SSH) and `git config --global commit.gpgsign true`
- agent auto-memory turned off (section 6)

Create the workspace. The workspace is the **parent** folder of the clone:

```bash
mkdir -p ~/handback && cd ~/handback
git clone <this repo> agents-meta-repo-starter        # the folder name matters; the script checks it
bash agents-meta-repo-starter/scripts/init-workspace.sh init    # asks for your team; writes AGENTS.md, CLAUDE.md, workspace.local.yml
# or, without the prompt (this is what an agent runs after asking you):
# bash agents-meta-repo-starter/scripts/init-workspace.sh init --team platform
```

Then clone the repos you work on, following your domain's setup guide
(`domains/car/workflows/workspace-setup.md` or the Home one). After cloning or removing repos:

```bash
bash agents-meta-repo-starter/scripts/init-workspace.sh sync
bash agents-meta-repo-starter/scripts/init-workspace.sh verify   # "no drift detected" means you are set
```

> Starter note. There is no GitLab behind the clone URLs in the domain guides. Use
> `bash agents-meta-repo-starter/demo/setup-services.sh` and
> `bash agents-meta-repo-starter/demo/clone.sh car` to build the demo workspace from the mock
> repos and services inside this repo. `demo/reset.sh` takes it down again.

## 3. The one hard rule

**Always start the agent session in the workspace root**, the folder that contains `AGENTS.md`,
`CLAUDE.md` and `agents-meta-repo-starter/`. Not inside a repo, not inside the meta-repo.
Otherwise Level 0 is not loaded and the agent works without any of the rules.

## 4. Day-to-day usage

Describe the work in plain language, or name a ticket:

```
Look at CAR-140 and propose how to get it done.
```

The agent resolves the domain, reads the domain and repo `AGENTS.md`, reads the tracker if the
ticket has one, and proposes a plan before acting.

Things you can ask for:

| Ask | What happens |
|---|---|
| "Look at CAR-140 and propose a plan" | Supervised work, the default. The agent plans, you approve. |
| "Autonomously work on CAR-145" | The agent **proposes** an unattended run: scope, limits, budget. Nothing starts until you say yes. It works in a worktree, opens a draft MR, never merges. See `templates/patterns/work-ticket-workflow.md`. |
| "What is waiting on me?" | GitLab todos and Jira activity, one digest (`workflows/gitlab-inbox.md`, `workflows/jira-inbox.md`). |
| "Status of CAR-140" | Done, Open, Next, from the tracker and live checks. |
| "Update all repos to latest main" | `scripts/sync-workspace.sh`: fetch and fast-forward only, skips dirty repos. |
| "Remember this" | The agent proposes a diff to the right file in this repo. |

Your team folder may add more (for the Platform Team: the weekly report; see
`teams/platform/AGENTS.md`).

The scripts the agent uses are yours too: `scripts/jira/`, `scripts/gitlab/`, `scripts/slack/`.

## 5. Rules the agent follows

So you are not surprised when it pushes back. From `templates/org-rules.md`:

- **All commits signed**, also on rebase, cherry-pick and merge.
- **Commit message is one subject line**, at most 72 characters, with the ticket key:
  `fix(CAR-137): clamp sensitivity to 0..1`. No body.
- **No AI attribution** in commits, MRs or docs.
- **No customer data** in chat or files. Field names are fine, values are not.
- **Writing style:** short sentences, no em dashes, no filler.
- **Asks before acting** on anything hard to reverse: pushing, merging, posting, releasing.
- **Hard-stops** on a ticket whose domain is not cloned, and on a stale Level 0.

## 6. Turn off auto-memory

Agent auto-memory stores notes per machine and per start folder. Nobody else sees them, and they
drift. The org rule is to keep it off and put lasting knowledge into this repo instead.

For Claude Code: add `"autoMemoryEnabled": false` to `~/.claude/settings.json`, restart, and check
with `/memory`. Move anything useful from old memory files into this repo (section 7); keep
personal preferences in your own user-level config; customer data and HR topics go nowhere.

## 7. How knowledge is kept

- **Say "remember this".** The agent proposes a concrete diff to the right file. It lands via a
  normal MR, and everyone has it after their next pull.
- **Where it goes:** org-wide in `templates/org-rules.md`; one domain in `domains/<name>/`; one
  team in `teams/<name>/`; one repo's build and test in that repo's `AGENTS.md`; your machine
  only in `local_notes` of `workspace.local.yml`.
- **Docs are assumed stale.** When the agent finds a doc that disagrees with reality, it proposes
  a fix. Let it.
- **Never hand-edit** the generated `<workspace-root>/AGENTS.md`. Edit upstream, then `sync`.

### Active work and the archive

Multi-session work is tracked in `domains/<name>/active-work/<EPIC>.md`. Finished work moves to
`archive/`.

- **Active work is not loaded automatically.** The agent reads the tracker for the ticket at
  hand. When resuming, name the ticket.
- **Trackers may live on a branch.** Point the agent at it.
- **The archive is not read** unless you ask. Before archiving, lasting knowledge moves into
  `conventions/`, `workflows/` or a repo's `AGENTS.md`, or it is effectively lost.

## 8. Troubleshooting

| Symptom | Fix |
|---|---|
| Agent says Level 0 is missing or diverges | `bash agents-meta-repo-starter/scripts/init-workspace.sh sync` |
| Agent hard-stops on an "inactive domain" | Clone a repo of that domain and `sync`, or tell it to read that domain's `AGENTS.md` for this task only |
| Agent ignores the conventions | Check that you started in the workspace root and that `CLAUDE.md` exists there |
| `init-workspace.sh` refuses to run | The clone is not named `agents-meta-repo-starter`; rename the folder |
| Service scripts refuse to run | No `.services/` in the workspace; run `demo/setup-services.sh`, or point `MOCK_SERVICES_DIR` at one |
| Agent asks permission for every script call | Copy `demo/claude-settings.json` to `<workspace-root>/.claude/settings.json` and trust the folder once interactively; the rules allow the service scripts, the test runner and git |
| Commit fails on signing | Check `git config --get user.signingkey` and `commit.gpgsign` |
| Want to see the full loaded context | `bash agents-meta-repo-starter/scripts/init-workspace.sh --render` |

## 9. First-week checklist

- [ ] Setup from section 2 done, `init-workspace.sh verify` passes
- [ ] Auto-memory off (section 6)
- [ ] Start a session in the workspace root and ask: "Which domains and team are active, and what
      are the org rules?"
- [ ] Read [`README.md`](README.md) and your domain's `AGENTS.md`
- [ ] Do one small ticket in supervised mode, end to end through an MR
- [ ] Propose one improvement to this repo from something you learned
