#!/usr/bin/env bash
# services.sh - the one place that knows the service scripts are stand-ins.
#
# Source it from scripts/jira/*, scripts/gitlab/*, scripts/slack/*:
#
#   SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
#   source "$SCRIPT_DIR/../services.sh"
#   services_run jira read "$@"
#
# In this starter the scripts read and write files under MOCK_SERVICES_DIR.
# Resolution order:
#   1. $MOCK_SERVICES_DIR, if set
#   2. <workspace-root>/.services, if it exists (created by demo/setup-services.sh)
#   3. refuse, with an explanation
#
# A fork replaces services_run with calls to its real Jira, GitLab or Slack
# and keeps every script's command-line interface.

_SERVICES_SH_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
_META_REPO="$(cd "$_SERVICES_SH_DIR/.." && pwd)"

services_resolve_dir() {
  if [[ -n "${MOCK_SERVICES_DIR:-}" ]]; then
    echo "$MOCK_SERVICES_DIR"; return 0
  fi
  local candidate="$_META_REPO/../.services"
  if [[ -d "$candidate" ]]; then
    (cd "$candidate" && pwd); return 0
  fi
  cat >&2 <<'MSG'
error: no service backend configured.

These scripts are file-backed stand-ins. They need MOCK_SERVICES_DIR to point at a copy of
mock-services/ (run demo/setup-services.sh, which creates <workspace>/.services), or you are
looking at a fork that has not yet replaced scripts/services.sh with its real integrations.
MSG
  return 1
}

services_run() {
  local dir
  dir="$(services_resolve_dir)" || exit 1
  MOCK_SERVICES_DIR="$dir" exec python3 -I "$_SERVICES_SH_DIR/mock/services.py" "$@"
}
