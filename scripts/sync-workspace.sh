#!/usr/bin/env bash
#
# sync-workspace.sh: fetch + fast-forward every git repo in the
# workspace to its default branch, then sync submodules.
#
# Safe by design:
#   - never touches a repo with uncommitted changes (reports and skips)
#   - never switches branches (a repo on a feature branch is fetched, not merged)
#   - only fast-forwards (--ff-only), so it never creates a merge commit and
#     never rewrites history; GPG signing is therefore not involved
#   - submodules are synced to the commit the superproject pins, not advanced
#     independently
#
# Repos are discovered by scanning the workspace, so there is no second repo
# list to keep in sync with domains/<name>/repos.yaml or with what is actually
# cloned. Use --list to print the discovered inventory.
#
# Usage:
#   bash agents-meta-repo-starter/scripts/sync-workspace.sh            # sync everything
#   bash agents-meta-repo-starter/scripts/sync-workspace.sh --dry-run  # fetch + report only
#   bash agents-meta-repo-starter/scripts/sync-workspace.sh --list     # print inventory, no network
#   bash agents-meta-repo-starter/scripts/sync-workspace.sh --no-submodules
#
# Env overrides:
#   SYNC_JOBS=4              # repos processed in parallel (default 4)
#   SYNC_TIMEOUT=300         # seconds cap per network op, if `timeout` is available
#   SYNC_MAXDEPTH=8          # how deep to scan for repos
#
set -uo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
WORKSPACE_ROOT="$(cd "$SCRIPT_DIR/../.." && pwd)"

JOBS="${SYNC_JOBS:-4}"
NET_TIMEOUT="${SYNC_TIMEOUT:-300}"
MAXDEPTH="${SYNC_MAXDEPTH:-8}"

DRY_RUN=0
LIST_ONLY=0
DO_SUBMODULES=1

for arg in "$@"; do
  case "$arg" in
    --dry-run)        DRY_RUN=1 ;;
    --list)           LIST_ONLY=1 ;;
    --no-submodules)  DO_SUBMODULES=0 ;;
    -h|--help)
      grep '^#' "$0" | sed 's/^# \{0,1\}//' | sed -n '2,40p'
      exit 0 ;;
    *)
      echo "unknown argument: $arg (try --help)" >&2; exit 2 ;;
  esac
done

# Use a timeout wrapper for network ops when one is available (gtimeout on macOS
# via coreutils). Falls back to running the command directly.
TIMEOUT_CMD=""
if command -v timeout >/dev/null 2>&1; then
  TIMEOUT_CMD="timeout ${NET_TIMEOUT}"
elif command -v gtimeout >/dev/null 2>&1; then
  TIMEOUT_CMD="gtimeout ${NET_TIMEOUT}"
fi

# --- discover top-level repos --------------------------------------------------
# Find .git entries, prune heavy/irrelevant trees, then drop anything that is a
# submodule (its superproject working tree is non-empty).
discover_repos() {
  find "$WORKSPACE_ROOT" -maxdepth "$MAXDEPTH" \
      \( -name node_modules -o -name Pods -o -name DerivedData -o -name .build -o -name .worktrees -o -path "*/.claude/worktrees" \) -prune -o \
      -name .git -print -prune 2>/dev/null \
    | while IFS= read -r gitpath; do
        repodir="$(dirname "$gitpath")"
        sp="$(git -C "$repodir" rev-parse --show-superproject-working-tree 2>/dev/null)"
        [ -n "$sp" ] && continue   # skip submodules; the superproject syncs them
        echo "$repodir"
      done \
    | sort -u
}

default_branch() {
  local d="$1" db
  db="$(git -C "$d" symbolic-ref --short refs/remotes/origin/HEAD 2>/dev/null)"
  if [ -n "$db" ]; then echo "${db#origin/}"; return; fi
  for cand in main master; do
    if git -C "$d" show-ref --verify --quiet "refs/remotes/origin/$cand"; then
      echo "$cand"; return
    fi
  done
  echo "main"
}

rel_path() { echo "${1#"$WORKSPACE_ROOT"/}"; }

# --- per-repo work -------------------------------------------------------------
# Emits one tab-separated result line to stdout:
#   relpath \t branch \t status \t before->after \t submodule-note
process_repo() {
  local d="$1"
  local rel branch db before after status subnote
  rel="$(rel_path "$d")"
  branch="$(git -C "$d" rev-parse --abbrev-ref HEAD 2>/dev/null)"
  db="$(default_branch "$d")"
  before="$(git -C "$d" rev-parse --short HEAD 2>/dev/null)"
  subnote="-"

  # Guard: nothing to sync against. Report these plainly instead of letting
  # them fall through to a misleading BEHIND/DIVERGED/FEATURE BRANCH status.
  if ! git -C "$d" rev-parse --verify --quiet HEAD >/dev/null; then
    printf '%s\t%s\t%s\t%s\t%s\n' "$rel" "$branch" "NO COMMITS (skipped)" "-" "-"
    return
  fi
  if ! git -C "$d" remote get-url origin >/dev/null 2>&1; then
    printf '%s\t%s\t%s\t%s\t%s\n' "$rel" "$branch" "NO REMOTE (skipped)" "$before" "-"
    return
  fi

  # Guard: dirty working tree -> never touch it.
  if [ -n "$(git -C "$d" status --porcelain 2>/dev/null)" ]; then
    printf '%s\t%s\t%s\t%s\t%s\n' "$rel" "$branch" "DIRTY (skipped)" "$before" "-"
    return
  fi

  # Fetch (always, even off the default branch, so reporting is accurate).
  if [ "$DRY_RUN" -eq 1 ] || [ "$LIST_ONLY" -eq 0 ]; then
    $TIMEOUT_CMD git -C "$d" fetch --quiet --prune origin 2>/dev/null
  fi

  if ! git -C "$d" show-ref --verify --quiet "refs/remotes/origin/$db"; then
    printf '%s\t%s\t%s\t%s\t%s\n' "$rel" "$branch" "NO origin/$db (fetch failed?; skipped)" "$before" "-"
    return
  fi

  if [ "$branch" != "$db" ]; then
    # Don't switch branches silently. Report how far behind the default branch is.
    local behind
    behind="$(git -C "$d" rev-list --count "HEAD..origin/$db" 2>/dev/null || echo '?')"
    printf '%s\t%s\t%s\t%s\t%s\n' "$rel" "$branch" "ON FEATURE BRANCH (origin/$db is $behind ahead; skipped)" "$before" "-"
    return
  fi

  if [ "$DRY_RUN" -eq 1 ]; then
    local behind
    behind="$(git -C "$d" rev-list --count "HEAD..origin/$db" 2>/dev/null || echo '?')"
    if [ "$behind" = "0" ]; then status="up-to-date"; else status="BEHIND by $behind (dry-run)"; fi
    printf '%s\t%s\t%s\t%s\t%s\n' "$rel" "$branch" "$status" "$before" "-"
    return
  fi

  # Fast-forward only. A diverged branch fails here and is reported, not forced.
  if git -C "$d" merge --ff-only "origin/$db" >/dev/null 2>&1; then
    status="ok"
  else
    printf '%s\t%s\t%s\t%s\t%s\n' "$rel" "$branch" "DIVERGED from origin/$db (manual)" "$before" "-"
    return
  fi

  after="$(git -C "$d" rev-parse --short HEAD 2>/dev/null)"

  if [ "$DO_SUBMODULES" -eq 1 ] && [ -f "$d/.gitmodules" ]; then
    if $TIMEOUT_CMD git -C "$d" submodule update --init --recursive --quiet 2>/dev/null; then
      local outofsync
      outofsync="$(git -C "$d" submodule status --recursive 2>/dev/null | grep -cE '^[+-]')"
      if [ "$outofsync" -eq 0 ]; then subnote="submodules ok"; else subnote="submodules: $outofsync out-of-sync"; fi
    else
      subnote="submodule sync FAILED/timed out"
    fi
  fi

  if [ "$before" = "$after" ]; then
    printf '%s\t%s\t%s\t%s\t%s\n' "$rel" "$branch" "$status (already current)" "$before" "$subnote"
  else
    printf '%s\t%s\t%s\t%s\t%s\n' "$rel" "$branch" "$status (updated)" "$before -> $after" "$subnote"
  fi
}

# --- main ----------------------------------------------------------------------
echo "workspace: $WORKSPACE_ROOT"
repos=()
while IFS= read -r r; do [ -n "$r" ] && repos+=("$r"); done < <(discover_repos)

if [ "${#repos[@]}" -eq 0 ]; then
  echo "no git repositories found under the workspace root" >&2
  exit 1
fi

if [ "$LIST_ONLY" -eq 1 ]; then
  echo "discovered ${#repos[@]} repo(s):"
  for d in "${repos[@]}"; do
    sm="no"; [ -f "$d/.gitmodules" ] && sm="yes"
    printf '  %-52s default-branch=%-8s submodules=%s\n' "$(rel_path "$d")" "$(default_branch "$d")" "$sm"
  done
  exit 0
fi

mode="sync"; [ "$DRY_RUN" -eq 1 ] && mode="dry-run"
echo "mode: $mode | repos: ${#repos[@]} | parallel: $JOBS | submodules: $([ "$DO_SUBMODULES" -eq 1 ] && echo on || echo off)"
[ -z "$TIMEOUT_CMD" ] && echo "note: no 'timeout'/'gtimeout' found; network ops run without a cap (brew install coreutils for gtimeout)"
echo

tmpdir="$(mktemp -d)"
trap 'rm -rf "$tmpdir"' EXIT

# Simple portable job pool (works on macOS bash 3.2): launch in batches of $JOBS.
i=0
for d in "${repos[@]}"; do
  process_repo "$d" > "$tmpdir/$(printf '%03d' "$i").out" &
  i=$((i + 1))
  if [ $((i % JOBS)) -eq 0 ]; then wait; fi
done
wait

# Print aligned summary table.
{
  printf 'REPO\tBRANCH\tSTATUS\tHEAD\tSUBMODULES\n'
  cat "$tmpdir"/*.out 2>/dev/null
} | column -t -s "$(printf '\t')"
