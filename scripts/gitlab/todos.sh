#!/usr/bin/env bash
#
# List pending GitLab todos (review requests, mentions, assignments), oldest first.
#
# Usage:
#   scripts/gitlab/todos.sh
#   scripts/gitlab/todos.sh --json
#
# Starter note: file-backed stand-in. See scripts/services.sh.

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/../services.sh"
services_run gitlab todos "$@"
