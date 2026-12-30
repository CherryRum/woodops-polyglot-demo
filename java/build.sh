#!/bin/sh
set -eu
# shellcheck source=build-common.sh
. "$(dirname "$0")/../build-common.sh"
javac -version
mkdir "$stage/classes"
javac -d "$stage/classes" Main.java
jar cfe "$stage/dist/app.jar" Main -C "$stage/classes" .
publish
