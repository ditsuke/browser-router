#!/bin/bash
set -euo pipefail

plist="$1"
commit_timestamp="${2:-}"
revision="${3:-}"

if [[ "$commit_timestamp" =~ ^[1-9][0-9]*$ ]]; then
    # Split Unix minutes into the 4.2.2 digit format accepted by macOS.
    minutes=$((commit_timestamp / 60))
    major=$((minutes / 10000))
    if (( major > 4 && major <= 9999 )); then
        build="$major.$((minutes / 100 % 100)).$((minutes % 100))"
        /usr/bin/plutil -replace CFBundleVersion -string "$build" "$plist"
    fi
fi

if [[ -n "$revision" ]]; then
    /usr/bin/plutil -insert BrowserRouterRevision -string "$revision" "$plist"
fi
