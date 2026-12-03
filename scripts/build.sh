#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
swift build -c release --product BrowserRouter
app="$PWD/dist/Browser Router.app"
mkdir -p "$app/Contents/MacOS"
cp .build/release/BrowserRouter "$app/Contents/MacOS/BrowserRouter"
cp scripts/Info.plist "$app/Contents/Info.plist"
revision=""
commit_timestamp=""
if git_prefix=$(git rev-parse --show-prefix 2>/dev/null) && [[ -z "$git_prefix" ]] &&
    revision=$(git rev-parse --verify HEAD 2>/dev/null); then
    commit_timestamp=$(git show -s --format=%ct "$revision")
    if [[ -n "$(git status --porcelain)" ]]; then
        revision+="-dirty"
    fi
fi
bash scripts/stamp-version.sh "$app/Contents/Info.plist" "$commit_timestamp" "$revision"
codesign --force --sign - "$app"
echo "Built $app"
