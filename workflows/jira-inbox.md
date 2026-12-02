# Jira Inbox

**Invoked by:** `jira-inbox`, "what happened on my tickets since X", "what is new in Jira",
"what is waiting on me", with or without a time window. "What is waiting on me" without a
system named means this workflow **and** [`gitlab-inbox.md`](gitlab-inbox.md), one answer.

Answers "what happened on my Jira tickets since X". The source is the Jira bot's direct messages
in Slack, enriched with the real ticket content from the ticket scripts. Jira's own notification
feed is not readable with an API token, which is why the bot feed is the index.

Read-only cross-cutting op: the inactive-domain hard stop does not apply. Report tickets from
every project, whether or not the domain is active locally.

## 1. Resolve the anchor

The user supplies a starting point. Accept any of:

- a Slack permalink to a bot message (the trailing `p1792512000000100` is the message timestamp
  `1792512000.000100`)
- a ticket comment link
- a date or a relative phrase ("since Friday lunch")

No anchor given: start of the previous working day. Restate the resolved absolute timestamp in
the answer so the window is auditable.

## 2. Read the bot feed

```bash
scripts/slack/read-channel.sh jirabot --since <anchor>
```

The feed is an index, not content. Messages truncate mid-sentence and quote nothing reliably
except the ticket key. **Never quote feed text as ticket content.** Drop automation-only
transitions; they carry no information.

## 3. Reduce to ticket keys

One list of keys mentioned in the window. Eleven messages about one ticket are one key.

## 4. Fetch the content

```bash
scripts/jira/read-ticket.sh <KEY>                  # summary, status, assignee, description, comments
scripts/jira/read-ticket.sh <KEY> --comments-only  # when only the new comments matter
```

Keep only comments and transitions dated after the anchor. For a ticket that links a support
ticket or a Slack thread, read those too when the question is "what do they actually want":

```bash
scripts/slack/read-thread.sh <permalink>
```

Do not trust a ticket's `updated` field. It moves for reasons that are not events. Filter real
events by their own timestamps.

## 5. Optional completeness check

Off by default. Run it when asked, or when a missed ticket would be costly: the bot feed is a
per-ticket subscription, not a mirror, and can miss a ticket entirely.

```bash
scripts/jira/search.sh --assignee me --updated-after <anchor>
```

Report only the keys the feed did not mention, as one appended line.

## 6. Report

Group per ticket, never per notification. Three buckets, in this order:

- **Needs you**: someone is waiting, or a decision is open. Say what the action is.
- **FYI**: relevant to your domain, no action.
- **Ignore**: resolved, automation, or another team's.

One line per ticket: key, summary, what happened, who. Close with a one-line verdict.

When combined with the GitLab inbox, the GitLab table comes first (reviews block people), the
ticket list second, one verdict for both.

## Customer data

`SUP` tickets carry customer content. Never echo customer-identifying values (names, plates,
addresses, booking ids, email addresses) into the answer. Refer to the customer by role
("a rental customer", "the integrator"). The Customer Data rule in `templates/org-rules.md`
applies in full.
