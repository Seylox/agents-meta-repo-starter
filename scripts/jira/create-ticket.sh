#!/usr/bin/env bash
#
# Create a ticket. Prints the new key and its URL. The reporter is you; the status is "To Do".
#
# Usage:
#   scripts/jira/create-ticket.sh --project HOME --summary "Adopt core schema 1.5.0 in home-sdk"
#   scripts/jira/create-ticket.sh --project CAR --summary "..." --description "markdown body"
#   scripts/jira/create-ticket.sh --project CAR --summary "..." --description-file path/to/file.md
#   scripts/jira/create-ticket.sh ... --type Task --priority High --assignee me
#   scripts/jira/create-ticket.sh ... --parent CAR-140 --links SUP-77,CAR-141 --labels schema,home
#
# Without --assignee the ticket is unassigned.
#
# Starter note: file-backed stand-in. See scripts/services.sh.

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/../services.sh"
services_run jira create "$@"
