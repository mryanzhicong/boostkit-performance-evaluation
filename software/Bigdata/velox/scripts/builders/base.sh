#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../common.sh"
source "$(dirname "${BASH_SOURCE[0]}")/container.sh"
build_velox_base() {
    initialize_runtime || return $?
    [[ "$(uname -m)" == "$EXPECTED_ARCH" ]] || return 20
    require_velox_docker || return 30
    python3 "$SCRIPT_DIR/scripts/assets.py" preflight --variant base || return 30
    python3 "$SCRIPT_DIR/scripts/assets.py" download --variant base || return 30
    provision_velox_build_container base || return 30
    container_exec install || return 30
}
