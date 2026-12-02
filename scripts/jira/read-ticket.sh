#!/usr/bin/env bash
#
# Read a ticket: metadata, description, comments and status history.
#
# Usage:
#   scripts/jira/read-ticket.sh TICKET-KEY
#   scripts/jira/read-ticket.sh TICKET-KEY --comments-only
#
# Starter note: file-backed stand-in. See scripts/services.sh.

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/../services.sh"
services_run jira read "$@"
