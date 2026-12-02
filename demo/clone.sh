#!/usr/bin/env bash
# clone.sh - stand in for "git clone" of the product repos.
#
# Copies mock repos out of this repo into the workspace (the parent folder),
# turns each copy into a real git repo with a short fixed-date history, and
# gives it a local bare "origin" under <workspace>/.remotes/ so push, branches
# and worktrees work offline.
#
# Usage:
#   bash agents-meta-repo-starter/demo/clone.sh car          # core + the four Car repos
#   bash agents-meta-repo-starter/demo/clone.sh home         # core + the two Home repos
#   bash agents-meta-repo-starter/demo/clone.sh core         # the shared core only
#   bash agents-meta-repo-starter/demo/clone.sh all
#   bash agents-meta-repo-starter/demo/clone.sh car/sdks/car-sdk-ios   # one repo by path
#
# Afterwards: bash agents-meta-repo-starter/scripts/init-workspace.sh sync

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
META_REPO="$(cd "$SCRIPT_DIR/.." && pwd)"
WORKSPACE="$(cd "$META_REPO/.." && pwd)"
MOCK="$META_REPO/mock-repos"
REMOTES="$WORKSPACE/.remotes"

AUTHOR_NAME="Handback Dev"
AUTHOR_EMAIL="dev@handback.example"
FAKE_HOST="git@git.handback.example:handback"

CORE="core/handback-core"
CAR="car/sdks/car-sdk-android car/sdks/car-sdk-ios car/wrappers/car-wrapper-flutter car/wrappers/car-wrapper-reactnative"
HOME_REPOS="home/home-sdk home/home-wrapper-flutter"

[[ $# -ge 1 ]] || { grep '^#' "$0" | sed 's/^# \{0,1\}//' | sed -n '2,16p' >&2; exit 2; }

repos=()
for arg in "$@"; do
  case "$arg" in
    car)  repos+=($CORE $CAR) ;;
    home) repos+=($CORE $HOME_REPOS) ;;
    core) repos+=($CORE) ;;
    all)  repos+=($CORE $CAR $HOME_REPOS) ;;
    *)
      if [[ -d "$MOCK/$arg" ]]; then repos+=("$arg"); else echo "error: no mock repo at mock-repos/$arg" >&2; exit 1; fi ;;
  esac
done

# git commit without touching the user's config: fixed author, no signing for the fake history
gitc() { git -c user.name="$AUTHOR_NAME" -c user.email="$AUTHOR_EMAIL" -c commit.gpgsign=false "$@"; }

seen=" "
for rel in "${repos[@]}"; do
  [[ "$seen" == *" $rel "* ]] && continue
  seen="$seen$rel "
  name="$(basename "$rel")"
  src="$MOCK/$rel"
  dest="$WORKSPACE/$rel"
  echo "git clone $FAKE_HOST/$rel.git $rel"
  if [[ -e "$dest" ]]; then
    echo "  already present, skipping"
    continue
  fi
  mkdir -p "$(dirname "$dest")"
  cp -R "$src" "$dest"
  rm -f "$dest/.history"

  git -C "$dest" init -q -b main
  if [[ -f "$src/.history" ]]; then
    while IFS='|' read -r when msg paths; do
      [[ -z "$when" ]] && continue
      # shellcheck disable=SC2086
      git -C "$dest" add -- $paths
      GIT_AUTHOR_DATE="$when" GIT_COMMITTER_DATE="$when" gitc -C "$dest" commit -q -m "$msg"
    done < "$src/.history"
  fi
  if [[ -n "$(git -C "$dest" status --porcelain)" ]]; then
    git -C "$dest" add -A
    gitc -C "$dest" commit -q -m "chore: import remaining files"
  fi

  mkdir -p "$REMOTES"
  bare="$REMOTES/$name.git"
  if [[ ! -d "$bare" ]]; then
    git init -q --bare -b main "$bare"
  fi
  git -C "$dest" remote add origin "$bare"
  git -C "$dest" push -q -u origin main
  git -C "$dest" remote set-head origin main
  echo "  $(git -C "$dest" rev-list --count HEAD) commits, origin -> .remotes/$name.git"
done

echo
echo "next: bash $(basename "$META_REPO")/scripts/init-workspace.sh sync"
