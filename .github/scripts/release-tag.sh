#!/usr/bin/env bash
#
# Prints the release tag of the current commit: v<upstream version>-pg.<N>
#
# The upstream version is the first one of CHANGELOG.md, which is kept identical
# to upstream, and N goes up with each release of that version. A commit that is
# already tagged keeps its tag, so a failed release can be run again.
set -euo pipefail

version=$(sed -nE '/^## v[0-9]/{s/^## (v[0-9]+\.[0-9]+\.[0-9]+).*/\1/p;q}' CHANGELOG.md)
if [ -z "$version" ]; then
    echo "no upstream version found in CHANGELOG.md" >&2
    exit 1
fi

# largest_n reads tags and prints the largest N, if any (pg.10 is after pg.9)
largest_n() {
    sed -nE 's/^.*-pg\.([0-9]+)$/\1/p' | sort -n | tail -n 1
}

current=$(git tag --points-at HEAD --list "$version-pg.*" | largest_n)
if [ -n "$current" ]; then
    echo "$version-pg.$current"
    exit 0
fi

last=$(git tag --list "$version-pg.*" | largest_n)
echo "$version-pg.$((${last:-0} + 1))"
