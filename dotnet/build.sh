#!/bin/sh
set -eu
# shellcheck source=build-common.sh
. "$(dirname "$0")/../build-common.sh"
export DOTNET_CLI_TELEMETRY_OPTOUT=1 DOTNET_NOLOGO=1
dotnet --version
dotnet publish app.csproj --configuration Release --no-self-contained \
    --configfile NuGet.Config --output "$stage/dist" --nologo
publish
