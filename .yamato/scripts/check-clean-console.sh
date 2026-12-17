#!/usr/bin/env bash
# Opens a project in batch mode and fails on console errors or warnings.
# Usage: check-clean-console.sh EDITOR_BINARY PROJECT_PATH
set -u
editor="$1"
project="$2"
log="clean-console-logs/$(basename "$project").log"
mkdir -p "$(dirname "$log")"

"$editor" -batchmode -nographics -quit -projectPath "$project" -logFile "$log"
status=$?
if [ "$status" -ne 0 ]; then
    echo "Editor exited with code $status. See $log."
    exit "$status"
fi

# C# compiler diagnostics, exceptions and error lines
pattern='(error|warning) CS[0-9]+|^[A-Za-z0-9_.]+Exception|^(Error|\[Error\])|Assertion failed'
# The Mac bundle has a .meta file but no asset on other platforms
exempt='importing asset at path .*abci\.bundle'
if grep -E "$pattern" "$log" | grep -vE "$exempt" | grep .; then
    echo "The console is not clean. See $log."
    exit 1
fi
echo "The console is clean."
