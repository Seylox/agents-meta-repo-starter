#!/usr/bin/env bash
#
# Show one merge request.
#
# Usage:
#   scripts/gitlab/mr-view.sh 41 --project handback/car/sdks/car-sdk-ios
#
# Starter note: file-backed stand-in. See scripts/services.sh.

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/../services.sh"
services_run gitlab mr-view "$@"
