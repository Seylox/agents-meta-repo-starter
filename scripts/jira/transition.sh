#!/usr/bin/env bash
#
# Move a ticket to a status, looked up by target status name (never by id).
#
# Usage:
#   scripts/jira/transition.sh TICKET-KEY "In Progress"
#   scripts/jira/transition.sh TICKET-KEY "In Review"
#
# Starter note: file-backed stand-in. See scripts/services.sh.

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/../services.sh"
services_run jira transition "$@"
