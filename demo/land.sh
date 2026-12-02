#!/usr/bin/env bash
# land.sh - land CAR-140 sub-tickets in the demo workspace, the way the supervised sessions did.
#
# Reproduces the state the recorded act starts from: the core, both SDKs and the Flutter
# plugin have landed and are tagged, the tickets are Done, the merge requests are merged,
# the tracker is updated. Each ticket is one branch, one commit, one merged MR, one tag.
# The agent then works the last one (CAR-145) unattended, on top of this.
#
# Usage:
#   bash agents-meta-repo-starter/demo/land.sh CAR-141                 # one ticket
#   bash agents-meta-repo-starter/demo/land.sh --through CAR-144       # CAR-141 to CAR-144, in order
#   bash agents-meta-repo-starter/demo/land.sh --through CAR-145       # the whole epic, no agent needed
#
# Needs the Car workspace (demo/clone.sh car) and .services (demo/setup-services.sh).
# Landing order is enforced: a ticket refuses to land while its blockers have not.
# A ticket whose release tag already exists was landed by hand: it is set to Done and skipped.
# The tracker in the meta-repo clone is committed locally (never pushed); undo with
# demo/reset.sh --meta-repo.

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
META_REPO="$(cd "$SCRIPT_DIR/.." && pwd)"
WORKSPACE="$(cd "$META_REPO/.." && pwd)"
META_NAME="$(basename "$META_REPO")"
SERVICES="${MOCK_SERVICES_DIR:-$WORKSPACE/.services}"
[[ -d "$SERVICES" ]] || { echo "error: no $SERVICES; run demo/setup-services.sh first" >&2; exit 1; }
export MOCK_SERVICES_DIR="$SERVICES"

AUTHOR_NAME="Handback Dev"
AUTHOR_EMAIL="dev@handback.example"
TODAY="$(date +%Y-%m-%d)"
ORDER=(CAR-141 CAR-142 CAR-143 CAR-144 CAR-145)

gitc() { git -c user.name="$AUTHOR_NAME" -c user.email="$AUTHOR_EMAIL" -c commit.gpgsign=false "$@"; }
jira() { bash "$META_REPO/scripts/jira/$1.sh" "${@:2}"; }
gl()   { bash "$META_REPO/scripts/gitlab/$1.sh" "${@:2}"; }

ticket_status() { grep -m1 '^status:' "$SERVICES/jira/tickets/$1.md" | sed 's/^status: *//'; }

# ---- per-ticket facts: repo path, project, branch, tag, title
facts() {
  case "$1" in
    CAR-141) REPO=core/handback-core;                 PROJECT=handback/core/handback-core;                 TAG=v1.5.0; TITLE="feat(CAR-141)!: add compare_timeout_ms to CompareConfig"; BLOCKERS="" ;;
    CAR-142) REPO=car/sdks/car-sdk-android;           PROJECT=handback/car/sdks/car-sdk-android;           TAG=v3.3.0; TITLE="feat(CAR-142): adopt core schema 1.5.0 and forward compare_timeout_ms"; BLOCKERS="CAR-141" ;;
    CAR-143) REPO=car/sdks/car-sdk-ios;               PROJECT=handback/car/sdks/car-sdk-ios;               TAG=v3.3.0; TITLE="feat(CAR-143): adopt core schema 1.5.0 and forward compare_timeout_ms"; BLOCKERS="CAR-141" ;;
    CAR-144) REPO=car/wrappers/car-wrapper-flutter;   PROJECT=handback/car/wrappers/car-wrapper-flutter;   TAG=v2.2.0; TITLE="feat(CAR-144): expose compareTimeoutMs"; BLOCKERS="CAR-142 CAR-143" ;;
    CAR-145) REPO=car/wrappers/car-wrapper-reactnative; PROJECT=handback/car/wrappers/car-wrapper-reactnative; TAG=v2.2.0; TITLE="feat(CAR-145): expose compareTimeoutMs"; BLOCKERS="CAR-142 CAR-143" ;;
    *) echo "error: unknown ticket $1" >&2; exit 2 ;;
  esac
  BRANCH="feature/$1-compare-timeout"
  VERSION="${TAG#v}"
}

# ---- the code change per ticket, applied in $1 (a checkout), for ticket $2
apply_change() {
  python3 - "$1" "$2" "$TODAY" <<'PY'
import re, sys, pathlib
root, key, today = pathlib.Path(sys.argv[1]), sys.argv[2], sys.argv[3]

def edit(rel, pairs):
    p = root / rel
    s = p.read_text()
    for old, new in pairs:
        if old not in s:
            sys.exit(f"land.sh: expected text not found in {rel}: {old!r}")
        s = s.replace(old, new, 1)
    p.write_text(s)

def release_entry(version, lines):
    readme = root / "README.md"
    s = readme.read_text().rstrip("\n") + "\n"
    entry = f"### {version}, {today}\n" + "".join(f"- {l}\n" for l in lines)
    if "## Releases" in s:
        s = s.replace("## Releases\n", "## Releases\n\n" + entry, 1)
    else:
        s += "\n## Releases\n\n" + entry
    readme.write_text(s)

if key == "CAR-141":
    edit("src/handback_core/__init__.py", [
        ('SCHEMA_VERSION = "1.4.0"', 'SCHEMA_VERSION = "1.5.0"'),
        ("    ignore_glare: bool = True  # drop regions the capture flagged as glare\n",
         "    ignore_glare: bool = True  # drop regions the capture flagged as glare\n"
         "    compare_timeout_ms: int = 8000  # ceiling for one comparison (SUP-77)\n"),
    ])
    edit("tests/test_compare.py", [
        ("self.assertEqual((c.sensitivity, c.min_region_px, c.ignore_glare), (0.5, 24, True))",
         "self.assertEqual(\n            (c.sensitivity, c.min_region_px, c.ignore_glare, c.compare_timeout_ms),\n"
         "            (0.5, 24, True, 8000),\n        )\n\n"
         "    def test_compare_timeout_is_configurable(self):\n"
         "        self.assertEqual(CompareConfig(compare_timeout_ms=15000).compare_timeout_ms, 15000)"),
    ])
    edit("README.md", [
        ("`SCHEMA_VERSION` is what every SDK pins.",
         "`SCHEMA_VERSION` is what every SDK pins. Since 1.5.0 it carries `compare_timeout_ms`\n"
         "(default 8000), the ceiling for one comparison; SDKs forward it, wrappers expose it."),
    ])
    release_entry("1.5.0", ["Added: `compare_timeout_ms` (int, default 8000) on `CompareConfig` (CAR-141).",
                            "**Breaking:** schema 1.4.0 to 1.5.0; every SDK bumps `REQUIRED_CORE_SCHEMA`."])
elif key in ("CAR-142", "CAR-143"):
    edit("src/" + ("car_sdk_android" if key == "CAR-142" else "car_sdk_ios") + "/__init__.py", [
        ('SDK_VERSION = "3.2.0"', 'SDK_VERSION = "3.3.0"'),
        ('REQUIRED_CORE_SCHEMA = "1.4.0"', 'REQUIRED_CORE_SCHEMA = "1.5.0"'),
    ])
    edit("tests/test_session.py", [
        ("    def test_finish_needs_both_captures(self):",
         "    def test_compare_timeout_is_forwarded(self):\n"
         "        s = WalkaroundSession(CompareConfig(compare_timeout_ms=15000))\n"
         "        self.assertEqual(s.config.compare_timeout_ms, 15000)\n\n"
         "    def test_finish_needs_both_captures(self):"),
    ])
    release_entry("3.3.0", [f"Added: `compare_timeout_ms` is read from `CompareConfig` and forwarded ({key}).",
                            "Requires handback-core schema 1.5.0."])
elif key in ("CAR-144", "CAR-145"):
    pkg = "car_wrapper_flutter" if key == "CAR-144" else "car_wrapper_reactnative"
    edit(f"src/{pkg}/__init__.py", [
        ('PLUGIN_VERSION = "2.1.0"', 'PLUGIN_VERSION = "2.2.0"'),
        ('REQUIRED_SDK_VERSION = "3.2.0"', 'REQUIRED_SDK_VERSION = "3.3.0"'),
        ('    "ignoreGlare": bool,\n', '    "ignoreGlare": bool,\n    "compareTimeoutMs": int,\n'),
        ('    "ignoreGlare": "ignore_glare",\n', '    "ignoreGlare": "ignore_glare",\n    "compareTimeoutMs": "compare_timeout_ms",\n'),
    ])
    edit("tests/test_options.py", [
        ('config_from_options({"compareTimeoutMs": 12000})', 'config_from_options({"flashMode": "auto"})'),
        ("    def test_wrong_type_is_rejected(self):",
         "    def test_compare_timeout_is_forwarded(self):\n"
         "        self.assertEqual(config_from_options({\"compareTimeoutMs\": 15000}).compare_timeout_ms, 15000)\n\n"
         "    def test_wrong_type_is_rejected(self):"),
    ])
    release_entry("2.2.0", [f"Added: `compareTimeoutMs` option, forwarded to both native SDKs ({key}).",
                            "Requires car-sdk-android 3.3.0 and car-sdk-ios 3.3.0."])
PY
}

# ---- mark the MR merged in the mock (the agent never merges; the human did, off stage)
mark_merged() { # project iid
  python3 - "$SERVICES" "$1" "$2" <<'PY'
import json, sys, datetime
root, project, iid = sys.argv[1], sys.argv[2], int(sys.argv[3])
p = f"{root}/gitlab/merge_requests.json"
mrs = json.load(open(p))
now = datetime.datetime.now().astimezone().replace(microsecond=0).isoformat()
for m in mrs:
    if m["project"] == project and m["iid"] == iid:
        m["state"] = "merged"; m["draft"] = False; m["updated_at"] = now
json.dump(mrs, open(p, "w"), indent=2); open(p, "a").write("\n")
PY
}

# ---- tracker rows in the meta-repo clone
update_tracker() { # key tag iid
  python3 - "$META_REPO/domains/car/active-work/CAR-140.md" "$1" "$2" "$3" "$TODAY" <<'PY'
import re, sys, pathlib
p, key, tag, iid, today = pathlib.Path(sys.argv[1]), sys.argv[2], sys.argv[3], sys.argv[4], sys.argv[5]
s = p.read_text()
lines = s.split("\n")
for i, l in enumerate(lines):
    if not (l.startswith("| ") and "| CAR-" in l):
        continue
    cells = [c.strip() for c in l.strip().strip("|").split("|")]
    if cells[1] == key:
        cells[4] = f"Done, {tag} tagged"; cells[5] = f"!{iid}"
    elif "blocked by" in cells[4]:
        blockers = [b.strip() for b in cells[4].split("blocked by", 1)[1].split(",")]
        blockers = [b for b in blockers if b != key]
        cells[4] = "To Do, blocked by " + ", ".join(blockers) if blockers else "To Do, unblocked"
    lines[i] = "| " + " | ".join(cells) + " |"
s = "\n".join(lines)
if key == "CAR-141":
    s = s.replace("- [ ] First implementation session", "- [x] First implementation session", 1)
if key == "CAR-143":
    s = s.replace("- [ ] CAR-142 and CAR-143 after", "- [x] CAR-142 and CAR-143 after", 1)
s = s.replace("**Status**: Planned, not started", f"**Status**: In progress, landing in order", 1)
entry = f"- {key} landed: MR !{iid} merged, {tag} tagged. Pin tests one layer up are red until that layer adopts it."
marker = f"### {today}, landing"
if marker not in s:
    s = s.replace("## Next steps", f"{marker}\n\n{entry}\n\n## Next steps", 1)
else:
    s = s.replace(marker + "\n\n", marker + "\n\n" + entry + "\n", 1)
p.write_text(s)
PY
}

land() {
  local key="$1"; facts "$key"
  local status; status="$(ticket_status "$key")"
  if [[ "$status" == "Done" ]]; then echo "$key: already Done, skipping"; return; fi
  local dest="$WORKSPACE/$REPO"
  [[ -d "$dest/.git" ]] || { echo "error: $REPO is not in the workspace; run demo/clone.sh car" >&2; exit 1; }
  # worked by hand (you and the agent): the release tag is the proof that it landed
  if git -C "$dest" rev-parse -q --verify "refs/tags/$TAG" >/dev/null \
     || [[ -n "$(git -C "$dest" ls-remote --tags origin "refs/tags/$TAG")" ]]; then
    jira transition "$key" "Done" >/dev/null
    echo "$key: $TAG already tagged in $REPO, landed by hand; ticket set to Done, skipping"
    return
  fi
  if git -C "$dest" rev-parse -q --verify "refs/heads/$BRANCH" >/dev/null \
     || [[ -n "$(git -C "$dest" ls-remote --heads origin "refs/heads/$BRANCH")" ]]; then
    echo "error: $key is in progress by hand: branch $BRANCH exists in $REPO and $TAG is not tagged." >&2
    echo "       Merge and tag it, then run this again. Or start over with demo/reset.sh." >&2
    exit 1
  fi
  for b in $BLOCKERS; do
    [[ "$(ticket_status "$b")" == "Done" ]] || { echo "error: $key is blocked by $b ($(ticket_status "$b")). Land it first." >&2; exit 1; }
  done
  [[ -z "$(git -C "$dest" status --porcelain)" ]] || { echo "error: $REPO has local changes" >&2; exit 1; }

  echo "== $key in $REPO"
  jira transition "$key" "In Progress" >/dev/null
  git -C "$dest" checkout -q main
  git -C "$dest" checkout -q -b "$BRANCH"
  apply_change "$dest" "$key"
  (cd "$dest" && python3 -m unittest discover -s tests -t . >/dev/null 2>&1) || echo "  tests red in $REPO (expected one layer up, not here)" >&2
  git -C "$dest" add -A
  gitc -C "$dest" commit -q -m "$TITLE"
  git -C "$dest" push -q -u origin "$BRANCH"
  local url iid
  url="$(gl mr-create --project "$PROJECT" --source "$BRANCH" --title "$TITLE" \
        --description "## Summary
- $key per the epic CAR-140 landing order
- version $VERSION, tag $TAG after merge

## Test plan
- python3 -m unittest discover -s tests -t . green in this repo
- pin tests one layer up go red on purpose until that layer adopts this release

Ticket: $key" --reviewer ava)"
  iid="${url##*/}"
  git -C "$dest" checkout -q main
  git -C "$dest" merge -q --ff-only "$BRANCH"
  git -C "$dest" push -q origin main
  gitc -C "$dest" tag -a "$TAG" -m "$TAG"
  git -C "$dest" push -q origin "$TAG"
  git -C "$dest" branch -q -d "$BRANCH"
  git -C "$dest" push -q origin --delete "$BRANCH"
  mark_merged "$PROJECT" "$iid"
  jira transition "$key" "In Review" >/dev/null
  jira add-comment "$key" "Merged as !$iid, tagged $TAG. Next layer may bump its pin now." >/dev/null
  jira transition "$key" "Done" >/dev/null
  update_tracker "$key" "$TAG" "$iid"
  echo "  $url merged, $TAG tagged, $key Done"
}

[[ $# -ge 1 ]] || { grep '^#' "$0" | sed 's/^# \{0,1\}//' | sed -n '2,16p' >&2; exit 2; }
targets=()
if [[ "$1" == "--through" ]]; then
  [[ -n "${2:-}" ]] || { echo "error: --through needs a ticket" >&2; exit 2; }
  for k in "${ORDER[@]}"; do targets+=("$k"); [[ "$k" == "$2" ]] && break; done
else
  targets=("$@")
fi
for k in "${targets[@]}"; do land "$k"; done

# the tracker edits represent Dave's updates, merged in the meta-repo; commit them locally only
if [[ -n "$(git -C "$META_REPO" status --porcelain -- domains/car/active-work)" ]]; then
  git -C "$META_REPO" add domains/car/active-work
  gitc -C "$META_REPO" commit -q -m "docs(CAR-140): tracker after landing ${targets[*]}"
  echo "tracker updated and committed locally in $META_NAME (not pushed)"
fi
echo
echo "workspace state:"
for k in "${ORDER[@]}"; do printf '  %s %s\n' "$k" "$(ticket_status "$k")"; done
