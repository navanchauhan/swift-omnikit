#!/usr/bin/env bash
set -euo pipefail
root=$(cd "$(dirname "$0")/.." && pwd)
checkout=${REPOPROMPT_CHECKOUT:-"$root/../repoprompt-ce"}
revision=$(git -C "$checkout" rev-parse --verify --end-of-options "${1:-origin/main}^{commit}")
package="$root/.build/repoprompt-components/$revision"
mkdir -p "$package"
if [[ ! -d "$package/Upstream" ]]; then
    staging=$(mktemp -d "$package/export.XXXXXXXX")
    git -C "$checkout" archive "$revision" -- Sources/{RepoPromptShared,RepoPromptRegexCore,RepoPromptWorkspaceCore,CSwiftPCRE2} \
        Tests/{RepoPromptRegexCoreTests,RepoPromptWorkspaceCoreTests} Packages/RepoPromptAgentProviders | tar -x -C "$staging"
    mv -T "$staging" "$package/Upstream"
fi
for target in OmniDarwin CDarwinPOSIX; do
    ln -sfn "$root/Sources/$target" "$package/$target"
done
cp "$root/DropIn/RepoPrompt/Package.swift" "$package/Package.swift"
printf 'Testing RepoPrompt CE components from %s\n' "$revision"
exec swift test --package-path "$package" -j "${SWIFT_JOBS:-4}"
