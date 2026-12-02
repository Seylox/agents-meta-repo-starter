#!/usr/bin/env bash
#
# Read a Slack thread by permalink, or by channel and message timestamp.
#
# Usage:
#   scripts/slack/read-thread.sh https://handback.slack.example/archives/C01SUPPORT/p1792486000000100
#   scripts/slack/read-thread.sh support-escalations 1792486000.000100
#
# Starter note: file-backed stand-in. See scripts/services.sh.

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/../services.sh"
services_run slack read-thread "$@"
