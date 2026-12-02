#!/usr/bin/env bash
#
# Add a comment to a ticket. Markdown body.
#
# Usage:
#   scripts/jira/add-comment.sh TICKET-KEY "comment text"
#   scripts/jira/add-comment.sh TICKET-KEY --from-file path/to/file.md
#   scripts/jira/add-comment.sh TICKET-KEY "text" --internal     # not visible to the customer
#
# Starter note: file-backed stand-in. See scripts/services.sh.

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/../services.sh"
services_run jira comment "$@"
