# Weekly Report

Prepares the Platform Team's weekly report for the team channel: what moved this week, what is
open, what comes next. Treat "prepare the weekly report", "weekly report" or "what did we ship
this week" as a request to run it.

**Output is text in chat, not a post.** The author copies it into the channel, edits it, and
posts it. Never send, schedule or draft a message anywhere without explicit confirmation in the
current session.

## 1. Determine the week

ISO calendar week (`date +%V`). Thursday to Sunday: the current week. Monday to Wednesday: the
previous one (late report). Restate the week as "CW NN (YYYY-MM-DD to YYYY-MM-DD)" and get a
confirmation before collecting.

## 2. Collect

Work from the service scripts, in parallel, into the scratchpad (not the repo):

```bash
scripts/jira/search.sh --project CAR --updated-after <monday>
scripts/jira/search.sh --project HOME --updated-after <monday>
scripts/jira/search.sh --project SUP --updated-after <monday>
scripts/gitlab/mr-list.sh --state merged --updated-after <monday>
scripts/gitlab/mr-list.sh --state opened --involving me
```

Then read every active-work tracker in the active domains (`domains/<name>/active-work/*.md`)
for the "Progress log" entries dated this week. Trackers are the richer source: a ticket that
moved to Done says less than the tracker line that says why.

Use the status category, not the status name, to decide "done". Read the previous report if the
author can point you at it; its Next section is what the team said it would do.

## 3. Ask the author

One message, three questions:

1. Anything for the intro? (team news, an event, a thank-you)
2. Anything about the week's shape? (holiday, absences, an incident)
3. Anything that should stay out? (customer names in a public channel, half-decided things)

If the author wants a blind draft, skip this and list the assumptions you made.

## 4. Compose

```
Weekly report, CW NN

<optional intro, one or two sentences>

Shipped
- <KEY> <outcome in one line>, <who>
- ...

In progress
- <EPIC> <where it stands, what it waits on>
- ...

Next week
- <focus topic>
- ...

<closing line>
```

Rules:

- **One bullet per epic**, not per sub-ticket. Fold sub-tickets into the epic line.
- **Done means done.** A ticket in review is "in progress", with what it waits on.
- **Outcomes, not ticket titles.** "Integrators can raise the compare timeout" beats "CAR-140".
- **Key matches text.** Check every key against its summary before sending the draft back.
- Org writing style: short sentences, no em dashes, no filler. Upbeat and honest.
- No attribution line. If the author wants one, they add it.

## 5. Present

Give the author:

1. The report in one fenced block, ready to paste.
2. Add-ons: bullets left out for length (smaller tickets, kudos, metrics).
3. Notes for the author: planned items from last week that did not move, keys you were unsure
   about, trackers that look stale.

> Starter note. With the mock services this produces a report about the Handback fixtures. The
> shape is the deliverable; the content is whatever your Jira says.
