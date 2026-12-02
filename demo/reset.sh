#!/usr/bin/env bash
# reset.sh - remove everything the demo generated in the workspace (the parent folder).
#
# Removes: AGENTS.md, CLAUDE.md, workspace.local.yml, the copied product folders
# (core/, car/, home/), .services/, .remotes/, .worktrees/ and .claude/. Leaves this repo
# alone unless --meta-repo is given, which also drops the local tracker commits demo/land.sh
# made here (git reset --hard origin/main; refuses if there are uncommitted changes).
#
# Usage:
#   bash agents-meta-repo-starter/demo/reset.sh                # asks first
#   bash agents-meta-repo-starter/demo/reset.sh --yes
#   bash agents-meta-repo-starter/demo/reset.sh --yes --meta-repo

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
META_REPO="$(cd "$SCRIPT_DIR/.." && pwd)"
WORKSPACE="$(cd "$META_REPO/.." && pwd)"

yes=0; meta=0
for arg in "$@"; do
  case "$arg" in
    --yes) yes=1 ;;
    --meta-repo) meta=1 ;;
    *) echo "unknown argument: $arg" >&2; exit 2 ;;
  esac
done

paths=(AGENTS.md CLAUDE.md workspace.local.yml core car home .services .remotes .worktrees .claude)
present=()
for p in "${paths[@]}"; do [[ -e "$WORKSPACE/$p" ]] && present+=("$p"); done

ahead=0
if git -C "$META_REPO" rev-parse --verify -q origin/main >/dev/null; then
  ahead=$(git -C "$META_REPO" rev-list --count origin/main..HEAD)
fi

if [[ ${#present[@]} -eq 0 && ( $meta -eq 0 || $ahead -eq 0 ) ]]; then echo "nothing to reset in $WORKSPACE"; exit 0; fi

echo "workspace: $WORKSPACE"
[[ ${#present[@]} -gt 0 ]] && echo "will remove: ${present[*]}"
if [[ $meta -eq 1 && $ahead -gt 0 ]]; then
  if [[ -n "$(git -C "$META_REPO" status --porcelain)" ]]; then
    echo "error: $META_REPO has uncommitted changes; commit or stash them before --meta-repo" >&2; exit 1
  fi
  echo "will drop $ahead local commit(s) in $(basename "$META_REPO") (reset --hard origin/main)"
elif [[ $ahead -gt 0 ]]; then
  echo "note: $(basename "$META_REPO") is $ahead commit(s) ahead of origin/main (demo/land.sh tracker updates); add --meta-repo to drop them"
fi
if [[ $yes -eq 0 ]]; then
  read -r -p "continue? [y/N] " answer
  [[ "$answer" == "y" || "$answer" == "Y" ]] || { echo "aborted"; exit 1; }
fi
for p in "${present[@]}"; do rm -rf "${WORKSPACE:?}/$p"; done
[[ $meta -eq 1 && $ahead -gt 0 ]] && git -C "$META_REPO" reset -q --hard origin/main
echo "done"
