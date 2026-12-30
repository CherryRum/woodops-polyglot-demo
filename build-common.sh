# shellcheck shell=sh
# Sourced by <language>/build.sh. WoodOps removes .git before compiling.
set -eu
cd "$(dirname "$0")"
revision=${1:-${WOODOPS_COMMIT_SHA:-${COMMIT_SHA:-}}}
if [ -z "$revision" ]; then
    revision=$(git rev-parse --verify HEAD)
fi
case "$revision" in
    *[!0-9a-f]*|'') echo 'Expected a lowercase Git commit SHA' >&2; exit 1 ;;
esac
if [ "${#revision}" != 40 ] && [ "${#revision}" != 64 ]; then
    echo 'Expected a full Git commit SHA' >&2
    exit 1
fi
stage=$(mktemp -d .stage.XXXXXXXX)
trap 'rm -rf "$stage"' EXIT
mkdir "$stage/dist"
printf '%s\n' "$revision" > "$stage/dist/COMMIT"

publish() {
    rm -rf dist
    mv "$stage/dist" dist
    printf '%s built from %s\n' "${PWD##*/}" "$revision"
}
