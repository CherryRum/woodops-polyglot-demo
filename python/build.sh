#!/bin/sh
set -eu
# shellcheck source=build-common.sh
. "$(dirname "$0")/../build-common.sh"
python3 --version
python3 -c 'import py_compile, sys; py_compile.compile("main.py", cfile=sys.argv[1], doraise=True)' "$stage/main.pyc"
cp main.py "$stage/dist/"
publish
