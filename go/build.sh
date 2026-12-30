#!/bin/sh
set -eu
# shellcheck source=build-common.sh
. "$(dirname "$0")/../build-common.sh"
go version
CGO_ENABLED=0 go build -trimpath -ldflags='-s -w' -o "$stage/dist/app" main.go
publish
