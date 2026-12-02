#!/usr/bin/env bash
# setup-services.sh - copy the mock services out of this repo into the workspace.
#
# Creates <workspace>/.services from mock-services/. The service scripts find
# it on their own (see scripts/services.sh), so the demo can mutate tickets
# and merge requests without dirtying this repo.
#
# Usage:
#   bash agents-meta-repo-starter/demo/setup-services.sh
#   bash agents-meta-repo-starter/demo/setup-services.sh --force          # replace an existing copy
#   bash agents-meta-repo-starter/demo/setup-services.sh --me "Your Name" # who "me" is in the mock

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
META_REPO="$(cd "$SCRIPT_DIR/.." && pwd)"
WORKSPACE="$(cd "$META_REPO/.." && pwd)"
TARGET="$WORKSPACE/.services"

force=0; me_name=""
while [[ $# -gt 0 ]]; do
  case "$1" in
    --force) force=1; shift ;;
    --me) me_name="${2:-}"; shift 2 ;;
    *) echo "unknown argument: $1" >&2; exit 2 ;;
  esac
done

# --me: check the name before anything is touched. The fixtures refer to the default persona by
# username and by first name; a name that is already in the cast would merge two people.
if [[ -n "$me_name" ]]; then
  python3 - "$META_REPO/mock-services" "$me_name" <<'PY'
import json, pathlib, re, sys
src, name = pathlib.Path(sys.argv[1]), sys.argv[2].strip()
user = re.sub(r"[^a-z]", "", name.lower())[:12]
old = json.loads((src / "me.json").read_text())
cast = json.loads((src / "users.json").read_text())
if not user or '"' in name or "\\" in name:
    sys.exit("error: --me needs a plain name with at least one letter a to z")
others = {u: n for u, n in cast.items() if u != old["username"]}
if user in others or name.lower() in {n.lower() for n in others.values()}:
    sys.exit(f"error: '{name}' is already in the cast ({', '.join(sorted(cast.values()))}). Pick another name.")
PY
fi

if [[ -e "$TARGET" ]]; then
  if [[ $force -eq 1 ]]; then rm -rf "$TARGET"; else
    echo "error: $TARGET exists. Use --force to replace it (this discards demo changes)." >&2; exit 1
  fi
fi

cp -R "$META_REPO/mock-services" "$TARGET"

if [[ -n "$me_name" ]]; then
  # rewrite username and first name as whole words, so "me" still matches everywhere
  python3 - "$TARGET" "$me_name" <<'PY'
import json, pathlib, re, sys
target, name = pathlib.Path(sys.argv[1]), sys.argv[2].strip()
user = re.sub(r"[^a-z]", "", name.lower())[:12]
old = json.loads((target / "me.json").read_text())
rules = [(rf"\b{re.escape(old['username'])}\b", user), (rf"\b{re.escape(old['name'])}\b", name)]
for p in sorted(target.rglob("*")):
    if not p.is_file():
        continue
    try:
        s = p.read_text(encoding="utf-8")
    except UnicodeDecodeError:
        continue
    out = s
    for pat, new in rules:
        out = re.sub(pat, lambda m, new=new: new, out)
    if out != s:
        p.write_text(out, encoding="utf-8")
(target / "me.json").write_text(json.dumps({"name": name, "username": user, "email": f"{user}@handback.example"}) + "\n")
PY
fi

echo "wrote $TARGET"
echo "me: $(python3 -c 'import json,sys; d=json.load(open(sys.argv[1])); print(d["name"], "(" + d["username"] + ")")' "$TARGET/me.json")"
echo
echo "The scripts under scripts/jira, scripts/gitlab and scripts/slack use this folder automatically."
echo "To point them elsewhere: export MOCK_SERVICES_DIR=/path/to/copy"
