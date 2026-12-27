#!/usr/bin/env bash

set -o errexit
set -o nounset
set -o pipefail

: "${TOP:=$(git rev-parse --show-toplevel)}"
: "${GIT_DIR:=$(git rev-parse --path-format=absolute --git-dir)}"
: "${GIT_COMMON_DIR:=$(git rev-parse --path-format=absolute --git-common-dir)}"

build_args=(
)

image=$(docker build --quiet "${build_args[@]}" "$TOP/docker")

run_args=(
    --rm
    --volume "$GIT_COMMON_DIR:$GIT_COMMON_DIR:ro"
    --volume "$PWD:$PWD"
    --volume "$HOME/.cache/tectonic:/tmp/tectonic-cache:rw"
    --env "TECTONIC_CACHE_DIR=/tmp/tectonic-cache"
    --workdir "$PWD"
)

if [[ -t 0 ]]; then
    run_args+=( --interactive --tty )
fi

exec docker run "${run_args[@]}" "$image" "$@"
