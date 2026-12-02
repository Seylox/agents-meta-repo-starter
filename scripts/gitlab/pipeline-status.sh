#!/usr/bin/env bash
#
# Latest pipeline status for a branch.
#
# Usage:
#   scripts/gitlab/pipeline-status.sh --project <project> --branch <branch>
#
# Starter note: file-backed stand-in. See scripts/services.sh.

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/../services.sh"
services_run gitlab pipeline-status "$@"
