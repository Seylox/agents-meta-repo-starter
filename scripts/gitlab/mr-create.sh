#!/usr/bin/env bash
#
# Create a merge request. Prints its URL.
#
# Usage:
#   scripts/gitlab/mr-create.sh --project <project> --source <branch> --title "type(KEY-1): ..." \
#       [--description-file desc.md | --description "..."] [--draft] [--target main] \
#       [--assignee <user>] [--reviewer <user>[,<user>]]
#
# Starter note: file-backed stand-in. See scripts/services.sh.

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/../services.sh"
services_run gitlab mr-create "$@"
