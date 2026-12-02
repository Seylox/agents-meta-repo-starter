#!/usr/bin/env bash
#
# Search tickets and print one line per ticket.
#
# Usage:
#   scripts/jira/search.sh --project CAR --status "To Do"
#   scripts/jira/search.sh --assignee me
#   scripts/jira/search.sh --parent CAR-140
#   scripts/jira/search.sh --updated-after 2026-10-20 --text timeout
#   scripts/jira/search.sh ... --json          # raw array for programmatic use
#
# Starter note: file-backed stand-in. See scripts/services.sh.

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/../services.sh"
services_run jira search "$@"
