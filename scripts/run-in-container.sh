#!/usr/bin/env bash

set -euo pipefail

: "${GIT_COMMON_DIR:=$(git rev-parse --git-common-dir)}"
: "${GIT_DIR:=$(git rev-parse --git-dir)}"
: "${RUNNER:=${DOCKER:-${PODMAN:-podman}}}"
: "${SHARED_PATH:=/tmp/host-shared}"

if [[ -t 0 ]]; then
    tty_flag="--tty"
fi

flags=(
    --volume "$GIT_COMMON_DIR:$GIT_COMMON_DIR:ro"
    --volume "$GIT_DIR:$GIT_DIR:ro"
    --volume "$PWD:$PWD:rw"
    --workdir "$PWD"
)

$RUNNER run --rm --interactive $tty_flag \
    "${flags[@]}" \
    "$@"
