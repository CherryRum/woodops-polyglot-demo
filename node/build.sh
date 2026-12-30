#!/bin/sh
set -eu
# shellcheck source=build-common.sh
. "$(dirname "$0")/../build-common.sh"
node --version
node --check server.js
cp server.js "$stage/dist/"
publish
