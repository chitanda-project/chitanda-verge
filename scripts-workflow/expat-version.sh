#!/usr/bin/env bash
set -euo pipefail

# Multi-Arch: same requires identical versions. The host and ports mirrors
# can publish updates at different times. Never downgrade the runner.
target=${1:?missing target architecture}
installed=$(dpkg-query -W -f='${Version}' libexpat1:amd64)
versions() {
  apt-cache madison "$1" | awk '{print $3}' | sort -u
}

common=$(comm -12 <(versions libexpat1:amd64) <(versions "libexpat1:$target") |
  comm -12 - <(versions libexpat1-dev:amd64))
best=$installed
match=
for version in $common; do
  if dpkg --compare-versions "$version" ge "$best"; then
    best=$version
    match=$version
  fi
done
if [ -z "$match" ]; then
  apt-cache policy libexpat1:amd64 libexpat1-dev:amd64 "libexpat1:$target" >&2
  exit 1
fi
echo "$match"
