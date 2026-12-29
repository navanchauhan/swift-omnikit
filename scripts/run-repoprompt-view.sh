#!/usr/bin/env bash
set -euo pipefail
root=$(cd "$(dirname "$0")/.." && pwd)
checkout=${REPOPROMPT_CHECKOUT:-"$root/../repoprompt-ce"}
revision=$(git -C "$checkout" rev-parse --verify --end-of-options "${1:-origin/main}^{commit}")
view=Sources/RepoPrompt/Features/AgentMode/Views/Components/AgentSessionRenameSheet.swift
cd "$root"
swift build --target OmniUIAdwaita -j "${SWIFT_JOBS:-4}"
bin=$(swift build --show-bin-path)
work="$root/.build/repoprompt-view/$revision"
mkdir -p "$work"
git -C "$checkout" show "$revision:$view" > "$work/AgentSessionRenameSheet.swift"
objects=()
for target in OmniUIAdwaita OmniUIAdwaitaRenderer OmniUICore UniformTypeIdentifiers OmniFoundationExtras AppKit Combine OmniWebKit Security; do
    while IFS= read -r source; do
        objects+=("$bin/$target.build/${source##*/}.o")
    done < "$bin/$target.build/sources"
done
read -ra libs <<< "$(pkg-config --libs-only-L --libs-only-l libadwaita-1 webkitgtk-6.0)"
swiftc -swift-version 5 -module-alias SwiftUI=OmniUIAdwaita \
    -I "$bin/Modules" -Xcc "-fmodule-map-file=$bin/CAdwaita.build/module.modulemap" \
    DropIn/RepoPrompt/RenameSheetSmoke.swift "$work/AgentSessionRenameSheet.swift" \
    "${objects[@]}" "$bin/CAdwaita.build/shim.c.o" "${libs[@]}" -o "$work/RenameSheetSmoke"
exec "$work/RenameSheetSmoke"
