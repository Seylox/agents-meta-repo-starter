#!/usr/bin/env bash
#
# List merge requests.
#
# Usage:
#   scripts/gitlab/mr-list.sh --project handback/car/sdks/car-sdk-ios
#   scripts/gitlab/mr-list.sh --involving me --state all --updated-after 2026-10-20
#   scripts/gitlab/mr-list.sh ... --json
#
# Starter note: file-backed stand-in. See scripts/services.sh.

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/../services.sh"
services_run gitlab mr-list "$@"
