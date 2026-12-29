#!/usr/bin/env bash
set -euo pipefail
root=$(cd "$(dirname "$0")/.." && pwd)
cache="$root/.build/repoprompt-linux"
mkdir -p "$cache"
exec 9>"$cache/build.lock"
flock 9
python3 "$root/DropIn/RepoPrompt/Linux/prepare.py"
cd "$cache/repoprompt-ce"
if [[ -x "$HOME/.local/share/swiftly/toolchains/6.3.3/usr/bin/swift" ]]; then
    export PATH="$HOME/.local/share/swiftly/toolchains/6.3.3/usr/bin:$PATH"
fi
compat="$HOME/.local/share/swiftly/compat/noble/usr/lib/x86_64-linux-gnu"
if [[ -d "$compat" ]]; then
    export LD_LIBRARY_PATH="$compat${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"
fi
for product in repoprompt-mcp RepoPrompt; do
    swift build --product "$product" --disable-automatic-resolution -j "${SWIFT_JOBS:-6}"
done
install -Dm644 Info.plist .build/debug/Resources/Info.plist
