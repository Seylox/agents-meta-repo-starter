# Abstract

**Title:** git clone your team: the agents meta repo pattern

**Length:** 25 minutes plus Q&A

**Short version (for the listing)**

A coding agent is good at the task in front of it, and it forgets everything overnight. On a
team that gets expensive: every morning somebody explains the same things again, every person
keeps their own cheat sheet, and the cheat sheets drift apart. This talk is about what happens
when a team writes that knowledge down once, in a git repo with no product code in it, and every
agent starts from the same clone.

The talk tells it as a story of two rooms, then shows one working day on a made-up company, cut
from recorded sessions: the agent finds the right repos from a ticket key, picks up where the
last session stopped, follows rules nobody repeated, asks before it touches the shared core,
refuses to merge, and finishes a small ticket while the human is away.

Then the numbers from our own history, handled with care: about 40% more finished tickets and
70% more merge requests per engineer, the same releases at the same quality, and the extra work
going into the list every team has and never gets to. The talk ends with the questions a sceptic
would ask: what it costs, who should build one, whether the tools will do this soon, how to
start, and what can and cannot be copied.

**Audience**

People who use coding agents every day, above all in a team and across several repos. The habits
at the end apply without the repo.

**Takeaways**

- What a team's shared context is made of: house rules, a map, recipes, a notebook, a toolbox.
- Why it belongs in one git repo that every agent starts from, and what that looks like in use.
- What changed for one team, what did not, and why engineering metrics need care.
- Five habits you already have for code, applied to context, and three files to start with.
- A starter repo with a demo that runs offline.

**Speaker**

Bernd Kampl leads the platform team at a computer vision company in Vienna, where five engineers
ship ten SDKs across native and cross-platform frameworks. The team has worked with the agents
meta repo pattern since early 2026. He has written about it three times:

- https://blog.rubbad.uk/2026/03/05/blog-agents-meta-repo-pattern.html
- https://blog.rubbad.uk/2026/10/01/blog-measuring-software-engineering-before-and-after-agents.html
- https://blog.rubbad.uk/2026/10/15/blog-agents-meta-repo-pattern-october-2026-update.html

**One-line version**

Agents forget every night. Write down what your team knows once, in a repo every agent starts
from.
