#!/usr/bin/env bash
#
# Read the top-level messages of a channel or DM, optionally since a date.
#
# Usage:
#   scripts/slack/read-channel.sh jirabot --since 2026-10-20
#   scripts/slack/read-channel.sh support-escalations
#
# Starter note: file-backed stand-in. See scripts/services.sh.

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/../services.sh"
services_run slack read-channel "$@"
