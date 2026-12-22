#!/bin/sh
# Build the book with a chosen LilyPond generation. Two branches carry the
# two toolchains: `podman-containerfile` builds with LilyPond 2.24.1 and
# `lilypond-2.26` builds with LilyPond 2.26.0. This script checks the
# matching branch out of a clean tree and runs the container build with a
# tag that names the version, so the two generations never collide.
#
# Usage: build_with_lilypond.sh 2.24|2.26 [extra podman build arguments]
set -eu

VERSION=${1:?Usage: build_with_lilypond.sh 2.24|2.26 [extra podman build arguments]}
shift || true

case $VERSION in
    2.24) BRANCH=podman-containerfile ;;
    2.26) BRANCH=lilypond-2.26 ;;
    *) echo "Unsupported LilyPond version: $VERSION" >&2; exit 2 ;;
esac

ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
cd "$ROOT"

if ! git diff --quiet || ! git diff --cached --quiet ||
   [ -n "$(git ls-files --others --exclude-standard)" ]; then
    echo "Working tree is not clean; commit or stash first." >&2
    exit 1
fi

git checkout "$BRANCH"
echo "Building with LilyPond $VERSION from branch $BRANCH."
exec podman build -t "localhost/eog-build:lilypond-$VERSION" "$@" .