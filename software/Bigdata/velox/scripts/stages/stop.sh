#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../common.sh"
stop_velox_runtime() { remove_case_container; }
