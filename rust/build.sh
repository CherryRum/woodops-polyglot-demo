#!/bin/sh
set -eu
# shellcheck source=build-common.sh
. "$(dirname "$0")/../build-common.sh"
RUSTC_VERSION=$(rustc --version)
export RUSTC_VERSION
echo "$RUSTC_VERSION"
rustc --edition=2021 -O -C strip=symbols main.rs -o "$stage/dist/app"
publish
