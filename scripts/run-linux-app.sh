#!/usr/bin/env bash
# Launch the local consumer checkouts against this OmniKit tree.
set -euo pipefail
root="$(cd "$(dirname "$0")/.." && pwd)"
case "${1:-}" in
    repoprompt)
        checkout="$root/.build/repoprompt-linux/repoprompt-ce"
        product=RepoPrompt
        ;;
    igopher)
        checkout="${IGOPHER_CHECKOUT:-$root/../../Personal/iGopherBrowser}"
        export OMNIKIT_PATH="${OMNIKIT_PATH:-$root}"
        product=iGopherBrowserAdwaita
        ;;
    *)
        echo "Usage: $0 {repoprompt|igopher} [app arguments...]" >&2
        exit 2
        ;;
esac
shift
# On newer Ubuntu releases the installed Swiftly toolchain can need libxml2.so.2.
compat="$HOME/.local/share/swiftly/compat/noble/usr/lib/x86_64-linux-gnu"
if [[ -d "$compat" ]]; then
    export LD_LIBRARY_PATH="$compat${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"
fi
if [[ "$product" == RepoPrompt ]]; then
    "$root/scripts/build-repoprompt-linux.sh"
else
    cd "$checkout"
    if [[ -x "$HOME/.local/share/swiftly/toolchains/6.3.3/usr/bin/swift" ]]; then
        export PATH="$HOME/.local/share/swiftly/toolchains/6.3.3/usr/bin:$PATH"
    fi
    swift build --product "$product"
fi
cd "$checkout"
export GSK_RENDERER="${GSK_RENDERER:-cairo}"
exec ".build/debug/$product" "$@"
