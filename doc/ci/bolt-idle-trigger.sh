#!/usr/bin/env bash
# Dispatch the bolt performance run once the shared runners are idle.
#
# The dedicated runners are serialised by the workflow concurrency group
# "dedicated-performance-runners": a dispatch made while they are busy only
# queues behind other runs. This helper is meant to run from cron every few
# minutes: it asks the GitHub API whether any self-hosted runner is executing a
# job and whether any workflow run is queued/in progress, and dispatches only
# when everything is free. State lives outside the repository so a redeploy
# cannot re-trigger a run it already queued.
#
# Setup (root on a host that can reach api.github.com, e.g. the ARM runner):
#   install -d -m 700 /opt/ci-bolt/state
#   printf '%s' "$GH_TOKEN" > /opt/ci-bolt/gh-token && chmod 600 /opt/ci-bolt/gh-token
#   install -m 755 bolt-idle-trigger.sh /opt/ci-bolt/bolt-idle-trigger.sh
#   cat >/etc/cron.d/bolt-idle-trigger <<'EOF'
#   */10 * * * * root /opt/ci-bolt/bolt-idle-trigger.sh >>/var/log/bolt-idle-trigger.log 2>&1
#   EOF
#
# Environment overrides (or /opt/ci-bolt/config, sourced below):
#   REPO=owner/repo BRANCH=codex/adapter-bolt-spark-3.5.2 ARCH=x86_64
#   VARIANT=base COOLDOWN_HOURS=6 WORKFLOW=performance-test-blue.yml
#   STATE_DIR=/opt/ci-bolt/state DISABLE_FILE=<state dir>/disabled
#   DRY_RUN=1 -> print the decision and the payload, never dispatch
set -uo pipefail

[[ -r /opt/ci-bolt/config ]] && . /opt/ci-bolt/config

REPO="${REPO:-mryanzhicong/boostkit-performance-evaluation}"
BRANCH="${BRANCH:-codex/adapter-bolt-spark-3.5.2}"
WORKFLOW="${WORKFLOW:-performance-test-blue.yml}"
SOFTWARE="${SOFTWARE:-bolt}"
VERSION="${VERSION:-1.0.0-SNAPSHOT}"
ARCH="${ARCH:-x86_64}"          # x86_64 | aarch64 | all
VARIANT="${VARIANT:-base}"
COOLDOWN_HOURS="${COOLDOWN_HOURS:-6}"
STATE_DIR="${STATE_DIR:-/opt/ci-bolt/state}"
DISABLE_FILE="${DISABLE_FILE:-${STATE_DIR}/disabled}"
TOKEN_FILE="${TOKEN_FILE:-/opt/ci-bolt/gh-token}"
API="https://api.github.com/repos/${REPO}"

log() { printf '%s %s\n' "$(date '+%F %T')" "$*"; }
die() { log "ERROR: $*"; exit 1; }

[[ -r "$TOKEN_FILE" ]] || die "missing token file $TOKEN_FILE"
TOKEN="$(tr -d '[:space:]' < "$TOKEN_FILE")"
[[ -n "$TOKEN" ]] || die "empty token in $TOKEN_FILE"
mkdir -p "$STATE_DIR"
DRY_RUN="${DRY_RUN:-0}"
if [[ -e "$DISABLE_FILE" ]]; then
    log "disabled by $DISABLE_FILE; nothing to do"
    exit 0
fi

# One scheduler at a time.
exec 9>"${STATE_DIR}/lock"
flock -n 9 || { log "another instance holds the lock; skipping"; exit 0; }

api() {
    curl -fsS --retry 2 --connect-timeout 10 --max-time 40 \
        -H "Authorization: Bearer ${TOKEN}" \
        -H "Accept: application/vnd.github+json" \
        -H "X-GitHub-Api-Version: 2022-11-28" "$@"
}

# 1. Any queued/in-progress/waiting workflow run (any workflow)?  The runners
# are dedicated to this repository, so an active run is the authoritative
# "not idle" signal. (The runners endpoint needs an admin token the CI token
# does not carry, so it is not consulted.)
active=0
for status in queued in_progress waiting; do
    listing="$(api "${API}/actions/runs?per_page=100&status=${status}")" ||
        die "cannot list ${status} runs"
    n="$(python3 -c 'import json,sys; print(len(json.load(sys.stdin).get("workflow_runs", [])))' <<< "$listing")" ||
        die "cannot parse ${status} runs"
    active=$((active + n))
done
if [[ "${active}" -gt 0 ]]; then
    log "pipeline busy: ${active} run(s) queued or in progress"
    exit 0
fi

# 3. Cooldown: do not hammer the runners with back-to-back bolt runs.
last_dispatch="${STATE_DIR}/last-dispatch"
if [[ -f "$last_dispatch" ]]; then
    last_epoch="$(cut -d' ' -f1 "$last_dispatch")"
    now_epoch="$(date +%s)"
    if [[ "$last_epoch" =~ ^[0-9]+$ ]] &&
        (( now_epoch - last_epoch < COOLDOWN_HOURS * 3600 )); then
        log "cooldown: last dispatch $(date -d "@${last_epoch}" '+%F %T') is within ${COOLDOWN_HOURS}h"
        exit 0
    fi
fi

# 4. Dispatch.
payload="$(python3 - "${BRANCH}" "${SOFTWARE}" "${VERSION}" "${ARCH}" "${VARIANT}" <<'PY'
import json, sys
ref, software, version, arch, variant = sys.argv[1:6]
print(json.dumps({
    "ref": ref,
    "inputs": {
        "software": software,
        "version": version,
        "architecture": arch,
        "variant": variant,
        "update_baseline": "false",
    },
}))
PY
)" || die "cannot build dispatch payload"
if [[ "$DRY_RUN" != "0" ]]; then
    log "dry run: would dispatch ${WORKFLOW} on ${BRANCH} with ${payload}"
    exit 0
fi
api -X POST -H 'Content-Type: application/json' --data "$payload" \
    "${API}/actions/workflows/${WORKFLOW}/dispatches" ||
    die "dispatch failed for ${SOFTWARE} ${VERSION} ${ARCH} ${VARIANT}"
printf '%s %s %s/%s/%s/%s\n' "$(date +%s)" "$(date '+%F %T')" \
    "${SOFTWARE}" "${VERSION}" "${ARCH}" "${VARIANT}" > "$last_dispatch"
log "dispatched ${SOFTWARE} ${VERSION} arch=${ARCH} variant=${VARIANT} on ${BRANCH}"
