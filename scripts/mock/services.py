#!/usr/bin/env python3
"""File-backed stand-in for Jira, GitLab and Slack.

Reads and writes under MOCK_SERVICES_DIR. The command-line interfaces of the
wrapper scripts under scripts/jira, scripts/gitlab and scripts/slack are the
contract; this module is the disposable part. A fork deletes it.

Data layout (see mock-services/ in the repo for the fixtures):

  me.json                         who "me" is: name, username, email
  users.json                      username -> display name
  jira/tickets/<KEY>.md           front matter + markdown description
  jira/comments/<KEY>.jsonl       one JSON object per line: comments and transitions
  gitlab/todos.json               pending todos
  gitlab/merge_requests.json      merge requests
  gitlab/pipelines.json           default status and per-branch overrides
  slack/channels.json             channel id -> name
  slack/messages/<CHANNEL>.jsonl  messages; replies carry thread_ts
"""
import argparse
import hashlib
import json
import os
import re
import sys
from datetime import datetime, timezone

ROOT = os.environ.get("MOCK_SERVICES_DIR")
if not ROOT:
    sys.exit("services.py: MOCK_SERVICES_DIR is not set (use the scripts under scripts/, not this file)")

STATUSES = ["To Do", "In Progress", "In Review", "Done", "Waiting for engineering", "Resolved"]
GITLAB_HOST = "https://git.handback.example"


# ---------------------------------------------------------------- helpers

def now_iso():
    return datetime.now().astimezone().replace(microsecond=0).isoformat()


def parse_dt(s):
    s = s.strip()
    if re.fullmatch(r"\d{4}-\d{2}-\d{2}", s):
        s += "T00:00:00"
    dt = datetime.fromisoformat(s.replace("Z", "+00:00"))
    if dt.tzinfo is None:
        dt = dt.astimezone()
    return dt


def fmt_dt(s):
    try:
        return parse_dt(s).strftime("%Y-%m-%d %H:%M")
    except Exception:
        return s


def age(s):
    delta = datetime.now(timezone.utc) - parse_dt(s).astimezone(timezone.utc)
    d = delta.days
    if d >= 1:
        return f"{d}d"
    h = delta.seconds // 3600
    return f"{h}h" if h else f"{delta.seconds // 60}m"


def load_json(rel, default):
    p = os.path.join(ROOT, rel)
    if not os.path.exists(p):
        return default
    with open(p) as f:
        return json.load(f)


def save_json(rel, data):
    p = os.path.join(ROOT, rel)
    os.makedirs(os.path.dirname(p), exist_ok=True)
    with open(p, "w") as f:
        json.dump(data, f, indent=2)
        f.write("\n")


def load_jsonl(rel):
    p = os.path.join(ROOT, rel)
    if not os.path.exists(p):
        return []
    with open(p) as f:
        return [json.loads(line) for line in f if line.strip()]


def append_jsonl(rel, obj):
    p = os.path.join(ROOT, rel)
    os.makedirs(os.path.dirname(p), exist_ok=True)
    with open(p, "a") as f:
        f.write(json.dumps(obj) + "\n")


def me():
    return load_json("me.json", {"name": "you", "username": "me", "email": "me@handback.example"})


def users():
    return load_json("users.json", {})


def display(username):
    if username in ("me", None, ""):
        return f"{me()['name']} ({me()['username']})"
    return f"{users().get(username, username)} ({username})"


def is_me(username):
    return username in ("me", me()["username"])


def fail(msg, code=1):
    print(f"error: {msg}", file=sys.stderr)
    sys.exit(code)


# ---------------------------------------------------------------- jira

def ticket_path(key):
    return os.path.join(ROOT, "jira", "tickets", f"{key.upper()}.md")


def parse_front_matter(text):
    if not text.startswith("---\n"):
        fail("ticket file has no front matter")
    end = text.index("\n---", 4)
    header, body = text[4:end], text[end + 4:].lstrip("\n")
    fields = {}
    for line in header.splitlines():
        if not line.strip() or line.lstrip().startswith("#"):
            continue
        k, _, v = line.partition(":")
        v = v.strip()
        if v.startswith("[") and v.endswith("]"):
            v = [x.strip() for x in v[1:-1].split(",") if x.strip()]
        fields[k.strip()] = v
    return fields, body


def render_front_matter(fields):
    out = ["---"]
    for k, v in fields.items():
        if isinstance(v, list):
            v = "[" + ", ".join(v) + "]"
        out.append(f"{k}: {v}")
    out.append("---")
    return "\n".join(out) + "\n"


def load_ticket(key):
    p = ticket_path(key)
    if not os.path.exists(p):
        fail(f"ticket {key.upper()} not found")
    with open(p) as f:
        fields, body = parse_front_matter(f.read())
    return fields, body


def save_ticket(key, fields, body):
    with open(ticket_path(key), "w") as f:
        f.write(render_front_matter(fields))
        f.write("\n" + body.rstrip("\n") + "\n")


def all_tickets():
    d = os.path.join(ROOT, "jira", "tickets")
    out = []
    for name in sorted(os.listdir(d)):
        if name.endswith(".md"):
            fields, body = load_ticket(name[:-3])
            out.append((fields, body))
    return out


def ticket_sort_key(fields):
    proj, _, num = fields["key"].partition("-")
    return (proj, int(num))


def jira_read(a):
    fields, body = load_ticket(a.key)
    key = fields["key"]
    comments = load_jsonl(f"jira/comments/{key}.jsonl")
    if not a.comments_only:
        print(f"{key}: {fields.get('summary', '')}")
        print(f"Project: {fields.get('project')} | Type: {fields.get('type')} | Status: {fields.get('status')} "
              f"| Priority: {fields.get('priority', 'Medium')}")
        assignee = display(fields["assignee"]) if fields.get("assignee") else "unassigned"
        print(f"Assignee: {assignee} | Reporter: {display(fields.get('reporter'))}")
        extras = []
        for name in ("parent", "links", "labels", "customer"):
            v = fields.get(name)
            if v:
                extras.append(f"{name.capitalize()}: {', '.join(v) if isinstance(v, list) else v}")
        if extras:
            print(" | ".join(extras))
        print(f"Created: {fmt_dt(fields.get('created', ''))} | Updated: {fmt_dt(fields.get('updated', ''))}")
        print(f"URL: https://handback.atlassian.example/browse/{key}")
        print()
        print(body.rstrip("\n"))
        print()
    print(f"--- Comments and history ({len(comments)}) ---")
    for c in comments:
        stamp = fmt_dt(c.get("created", ""))
        who = display(c.get("author"))
        if c.get("kind") == "transition":
            print(f"[{stamp}] {who} changed status: {c.get('from')} -> {c.get('to')}")
        else:
            vis = " (internal)" if c.get("internal") else ""
            print(f"[{stamp}] {who}{vis}:")
            for line in c.get("body", "").rstrip("\n").splitlines():
                print(f"    {line}")
        print()


def jira_search(a):
    rows = []
    for fields, body in all_tickets():
        if a.project and fields.get("project", "").upper() != a.project.upper():
            continue
        if a.status and fields.get("status", "").lower() != a.status.lower():
            continue
        if a.type and fields.get("type", "").lower() != a.type.lower():
            continue
        if a.parent and fields.get("parent", "").upper() != a.parent.upper():
            continue
        if a.assignee:
            want = a.assignee
            have = fields.get("assignee", "")
            if want == "me":
                if not is_me(have):
                    continue
            elif have != want:
                continue
        if a.updated_after and parse_dt(fields.get("updated", "1970-01-01")) < parse_dt(a.updated_after):
            continue
        if a.text:
            hay = (fields.get("summary", "") + "\n" + body).lower()
            if a.text.lower() not in hay:
                continue
        rows.append(fields)
    rows.sort(key=ticket_sort_key)
    if a.json:
        print(json.dumps(rows, indent=2))
        return
    if not rows:
        print("no tickets match")
        return
    for f in rows[: a.max]:
        assignee = f.get("assignee", "") or "-"
        print(f"{f['key']:<9} {f.get('status', ''):<24} {f.get('type', ''):<8} {assignee:<10} {f.get('summary', '')}")
    if len(rows) > a.max:
        print(f"... {len(rows) - a.max} more (raise --max)")


def jira_comment(a):
    fields, body = load_ticket(a.key)
    if a.from_file:
        with open(a.from_file) as f:
            text = f.read()
    elif a.text:
        text = a.text
    else:
        fail("comment text required (positional or --from-file)")
    entry = {
        "id": hashlib.sha1(f"{fields['key']}{now_iso()}{text}".encode()).hexdigest()[:8],
        "created": now_iso(),
        "author": a.author or me()["username"],
        "kind": "comment",
        "internal": bool(a.internal),
        "body": text.rstrip("\n"),
    }
    append_jsonl(f"jira/comments/{fields['key']}.jsonl", entry)
    fields["updated"] = now_iso()
    save_ticket(fields["key"], fields, body)
    print(f"comment {entry['id']} added to {fields['key']}")


def jira_transition(a):
    fields, body = load_ticket(a.key)
    target = a.status.strip()
    match = [s for s in STATUSES if s.lower() == target.lower()]
    if not match:
        fail(f"unknown status '{target}'. Known: {', '.join(STATUSES)}")
    target = match[0]
    old = fields.get("status", "")
    if old == target:
        print(f"{fields['key']} is already {target}")
        return
    fields["status"] = target
    fields["updated"] = now_iso()
    save_ticket(fields["key"], fields, body)
    append_jsonl(f"jira/comments/{fields['key']}.jsonl", {
        "created": now_iso(), "author": me()["username"], "kind": "transition", "from": old, "to": target,
    })
    print(f"{fields['key']}: {old} -> {target}")


def jira_create(a):
    project = a.project.upper()
    numbers = [ticket_sort_key(f)[1] for f, _ in all_tickets() if f.get("project", "").upper() == project]
    if not numbers:
        known = sorted({f.get("project", "") for f, _ in all_tickets()})
        fail(f"unknown project '{project}'. Known: {', '.join(known)}")
    summary = " ".join(a.summary.split())
    if not summary:
        fail("--summary must not be empty")
    if a.description_file:
        with open(a.description_file) as f:
            body = f.read()
    else:
        body = a.description or ""
    parent = (a.parent or "").upper()
    links = [k.strip().upper() for k in (a.links or "").split(",") if k.strip()]
    for ref in [parent] + links:
        if ref and not os.path.exists(ticket_path(ref)):
            fail(f"ticket {ref} not found")
    assignee = me()["username"] if a.assignee == "me" else (a.assignee or "")
    if assignee and not is_me(assignee) and assignee not in users():
        fail(f"unknown user '{assignee}'. Known: {', '.join(sorted(users()))}")
    key = f"{project}-{max(numbers) + 1}"
    fields = {"key": key, "project": project, "type": a.type, "summary": summary, "status": "To Do",
              "priority": a.priority, "assignee": assignee, "reporter": me()["username"]}
    if parent:
        fields["parent"] = parent
    if links:
        fields["links"] = links
    labels = [x.strip() for x in (a.labels or "").split(",") if x.strip()]
    if labels:
        fields["labels"] = labels
    fields["created"] = fields["updated"] = now_iso()
    save_ticket(key, fields, body)
    print(f"{key} created: {summary}")
    print(f"URL: https://handback.atlassian.example/browse/{key}")


# ---------------------------------------------------------------- gitlab

def mr_url(project, iid):
    return f"{GITLAB_HOST}/{project}/-/merge_requests/{iid}"


def gitlab_todos(a):
    todos = load_json("gitlab/todos.json", [])
    todos.sort(key=lambda t: t.get("created_at", ""))
    if a.json:
        print(json.dumps(todos, indent=2))
        return
    if not todos:
        print("no pending todos")
        return
    print(f"{'#':<3}{'AGE':<6}{'ACTION':<19}{'PROJECT':<42}{'TARGET':<48}{'AUTHOR':<10}STATE")
    for i, t in enumerate(todos, 1):
        target = f"{t.get('target_ref', '')} {t.get('target_title', '')}"
        print(f"{i:<3}{age(t['created_at']):<6}{t.get('action_name', ''):<19}{t.get('project', ''):<42}"
              f"{target[:47]:<48}{t.get('author', ''):<10}{t.get('target_state', '')}")
    print()
    print("todo bodies and links: --json")


def gitlab_mr_list(a):
    mrs = load_json("gitlab/merge_requests.json", [])
    out = []
    for m in mrs:
        if a.project and m.get("project") != a.project:
            continue
        if a.state != "all" and m.get("state") != a.state:
            continue
        if a.involving == "me":
            people = [m.get("author")] + m.get("reviewers", []) + m.get("assignees", [])
            if not any(is_me(p) for p in people):
                continue
        if a.updated_after and parse_dt(m.get("updated_at", "1970-01-01")) < parse_dt(a.updated_after):
            continue
        out.append(m)
    out.sort(key=lambda m: m.get("updated_at", ""), reverse=True)
    if a.json:
        print(json.dumps(out, indent=2))
        return
    if not out:
        print("no merge requests match")
        return
    for m in out:
        draft = "Draft: " if m.get("draft") else ""
        print(f"!{m['iid']:<4} {m.get('state', ''):<7} {m.get('project', ''):<42} {draft}{m.get('title', '')}")
        print(f"      {m.get('source_branch', '')} -> {m.get('target_branch', 'main')} | author {m.get('author', '')}"
              f" | reviewers {', '.join(m.get('reviewers', [])) or '-'} | updated {fmt_dt(m.get('updated_at', ''))}")


def gitlab_mr_view(a):
    mrs = load_json("gitlab/merge_requests.json", [])
    for m in mrs:
        if m.get("project") == a.project and str(m.get("iid")) == str(a.iid):
            draft = "Draft: " if m.get("draft") else ""
            print(f"!{m['iid']} {draft}{m.get('title', '')}")
            print(f"Project: {m['project']} | State: {m.get('state')} | Author: {display(m.get('author'))}")
            print(f"Branch: {m.get('source_branch')} -> {m.get('target_branch', 'main')}")
            print(f"Reviewers: {', '.join(m.get('reviewers', [])) or '-'} | Assignees: {', '.join(m.get('assignees', [])) or '-'}")
            print(f"Created: {fmt_dt(m.get('created_at', ''))} | Updated: {fmt_dt(m.get('updated_at', ''))}")
            print(f"URL: {mr_url(m['project'], m['iid'])}")
            print()
            print(m.get("description", "").rstrip("\n"))
            return
    fail(f"merge request !{a.iid} not found in {a.project}")


def gitlab_mr_create(a):
    mrs = load_json("gitlab/merge_requests.json", [])
    if a.description_file:
        with open(a.description_file) as f:
            desc = f.read()
    else:
        desc = a.description or ""
    for m in mrs:
        if m.get("project") == a.project and m.get("source_branch") == a.source and m.get("state") == "opened":
            fail(f"an open MR for {a.source} already exists: {mr_url(a.project, m['iid'])}")
    iid = max([m.get("iid", 0) for m in mrs if m.get("project") == a.project] + [0]) + 1
    m = {
        "iid": iid, "project": a.project, "title": a.title, "description": desc,
        "source_branch": a.source, "target_branch": a.target, "state": "opened",
        "draft": bool(a.draft), "author": me()["username"],
        "assignees": [a.assignee] if a.assignee else [me()["username"]],
        "reviewers": [r for r in (a.reviewer or "").split(",") if r],
        "created_at": now_iso(), "updated_at": now_iso(),
    }
    mrs.append(m)
    save_json("gitlab/merge_requests.json", mrs)
    print(mr_url(a.project, iid))


def branch_head(project, branch):
    """Short SHA of the branch on the demo's bare remote, so the pipeline names a real commit."""
    import subprocess
    bare = os.path.join(os.path.dirname(ROOT.rstrip("/")), ".remotes", project.rsplit("/", 1)[-1] + ".git")
    if not os.path.isdir(bare):
        return None
    try:
        out = subprocess.run(["git", "-C", bare, "rev-parse", "--short=8", "--verify", "-q", "refs/heads/" + branch],
                             capture_output=True, text=True, timeout=5)
    except Exception:
        return None
    return out.stdout.strip() or None


def gitlab_pipeline_status(a):
    cfg = load_json("gitlab/pipelines.json", {"default_status": "success", "branches": {}})
    key = f"{a.project}@{a.branch}"
    override = cfg.get("branches", {}).get(key, {})
    status = override.get("status", cfg.get("default_status", "success"))
    pid = int(hashlib.sha1(key.encode()).hexdigest()[:6], 16) % 90000 + 10000
    sha = branch_head(a.project, a.branch) or hashlib.sha1((key + status).encode()).hexdigest()[:8]
    print(f"{'ID':<8}{'STATUS':<10}{'REF':<44}{'SHA':<10}CREATED")
    print(f"{pid:<8}{status:<10}{a.branch[:43]:<44}{sha:<10}{fmt_dt(now_iso())}")
    if status == "failed":
        print()
        print("failed jobs: " + ", ".join(override.get("failed_jobs", ["unknown"])))
    print()
    print(f"URL: {GITLAB_HOST}/{a.project}/-/pipelines/{pid}")


# ---------------------------------------------------------------- slack

def slack_channels():
    return {c["id"]: c["name"] for c in load_json("slack/channels.json", [])}


def slack_channel_id(ref):
    chans = slack_channels()
    if ref in chans:
        return ref
    for cid, name in chans.items():
        if name == ref or name == ref.lstrip("#"):
            return cid
    fail(f"unknown channel {ref}. Known: " + ", ".join(f"{n} ({i})" for i, n in chans.items()))


def slack_parse_ref(args):
    """Accept a permalink, or 'CHANNEL TS'."""
    if len(args) == 1 and "/archives/" in args[0]:
        m = re.search(r"/archives/([A-Z0-9]+)/p(\d{10})(\d{6})", args[0])
        if not m:
            fail("cannot parse permalink")
        return m.group(1), f"{m.group(2)}.{m.group(3)}"
    if len(args) == 2:
        return slack_channel_id(args[0]), args[1]
    fail("expected a permalink or: <channel> <ts>")


def slack_print(msgs):
    for m in msgs:
        when = datetime.fromtimestamp(float(m["ts"])).strftime("%Y-%m-%d %H:%M")
        print(f"[{when}] {display(m.get('user'))}:")
        for line in m.get("text", "").splitlines():
            print(f"    {line}")
        print()


def slack_read_thread(a):
    cid, ts = slack_parse_ref(a.ref)
    msgs = load_jsonl(f"slack/messages/{cid}.jsonl")
    thread = [m for m in msgs if m.get("ts") == ts or m.get("thread_ts") == ts]
    if not thread:
        fail(f"no thread {ts} in {cid}")
    print(f"#{slack_channels().get(cid, cid)} thread {ts} ({len(thread)} messages)")
    print()
    slack_print(sorted(thread, key=lambda m: float(m["ts"])))


def slack_read_channel(a):
    cid = slack_channel_id(a.channel)
    msgs = load_jsonl(f"slack/messages/{cid}.jsonl")
    top = [m for m in msgs if not m.get("thread_ts") or m.get("thread_ts") == m.get("ts")]
    if a.since:
        cutoff = parse_dt(a.since).timestamp()
        top = [m for m in top if float(m["ts"]) >= cutoff]
    top.sort(key=lambda m: float(m["ts"]))
    print(f"#{slack_channels().get(cid, cid)} ({len(top)} messages{' since ' + a.since if a.since else ''})")
    print()
    for m in top:
        replies = sum(1 for r in msgs if r.get("thread_ts") == m["ts"] and r.get("ts") != m["ts"])
        slack_print([m])
        if replies:
            print(f"    ({replies} replies; permalink https://handback.slack.example/archives/{cid}/p{m['ts'].replace('.', '')})")
            print()


# ---------------------------------------------------------------- cli

def build_parser():
    p = argparse.ArgumentParser(prog="services.py")
    sub = p.add_subparsers(dest="area", required=True)

    j = sub.add_parser("jira").add_subparsers(dest="cmd", required=True)
    r = j.add_parser("read"); r.add_argument("key"); r.add_argument("--comments-only", action="store_true"); r.set_defaults(fn=jira_read)
    s = j.add_parser("search")
    for opt in ("--project", "--status", "--type", "--parent", "--assignee", "--updated-after", "--text"):
        s.add_argument(opt)
    s.add_argument("--max", type=int, default=50); s.add_argument("--json", action="store_true"); s.set_defaults(fn=jira_search)
    c = j.add_parser("comment"); c.add_argument("key"); c.add_argument("text", nargs="?"); c.add_argument("--from-file")
    c.add_argument("--author"); c.add_argument("--internal", action="store_true"); c.set_defaults(fn=jira_comment)
    t = j.add_parser("transition"); t.add_argument("key"); t.add_argument("status"); t.set_defaults(fn=jira_transition)
    n = j.add_parser("create"); n.add_argument("--project", required=True); n.add_argument("--summary", required=True)
    n.add_argument("--type", default="Task"); n.add_argument("--priority", default="Medium"); n.add_argument("--description")
    n.add_argument("--description-file"); n.add_argument("--parent"); n.add_argument("--links"); n.add_argument("--labels")
    n.add_argument("--assignee"); n.set_defaults(fn=jira_create)

    g = sub.add_parser("gitlab").add_subparsers(dest="cmd", required=True)
    td = g.add_parser("todos"); td.add_argument("--json", action="store_true"); td.set_defaults(fn=gitlab_todos)
    ml = g.add_parser("mr-list"); ml.add_argument("--project"); ml.add_argument("--state", default="opened", choices=["opened", "merged", "closed", "all"])
    ml.add_argument("--involving", choices=["me"]); ml.add_argument("--updated-after"); ml.add_argument("--json", action="store_true"); ml.set_defaults(fn=gitlab_mr_list)
    mv = g.add_parser("mr-view"); mv.add_argument("iid"); mv.add_argument("--project", required=True); mv.set_defaults(fn=gitlab_mr_view)
    mc = g.add_parser("mr-create"); mc.add_argument("--project", required=True); mc.add_argument("--source", required=True)
    mc.add_argument("--target", default="main"); mc.add_argument("--title", required=True); mc.add_argument("--description")
    mc.add_argument("--description-file"); mc.add_argument("--draft", action="store_true"); mc.add_argument("--assignee"); mc.add_argument("--reviewer")
    mc.set_defaults(fn=gitlab_mr_create)
    ps = g.add_parser("pipeline-status"); ps.add_argument("--project", required=True); ps.add_argument("--branch", required=True); ps.set_defaults(fn=gitlab_pipeline_status)

    sl = sub.add_parser("slack").add_subparsers(dest="cmd", required=True)
    rt = sl.add_parser("read-thread"); rt.add_argument("ref", nargs="+"); rt.set_defaults(fn=slack_read_thread)
    rc = sl.add_parser("read-channel"); rc.add_argument("channel"); rc.add_argument("--since"); rc.set_defaults(fn=slack_read_channel)
    return p


if __name__ == "__main__":
    args = build_parser().parse_args()
    args.fn(args)
