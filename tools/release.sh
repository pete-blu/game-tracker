#!/usr/bin/env bash
# Build a release of the Game Tracker watch app.
#
#   tools/release.sh             version = today's date, YYYY-MM-DD. Another
#                                release the same day adds a letter:
#                                2026-12-24a, 2026-12-24b...
#   tools/release.sh 2026-12-24b a specific version
#
# What it does:
#   1. Checks the git working tree is clean and CHANGELOG.md has a section
#      "## <version>".
#   2. Writes the version into the app (shown at the bottom of the sport list).
#   3. Builds, into dist/<version>/:
#        GameTracker-<version>.iq    upload this to the Connect IQ Store
#        GameTracker-<version>.prg   for sideloading onto your own watch
#   4. Commits "Release <version>", tags it <version>, and pushes both to GitHub.
#
# Settings (environment variables):
#   GARMIN_KEY   your developer key (.der)  default: ~/.garmin/developer_key.der
#   DEVICE       watch for the .prg         default: fenix847mm
#   MONKEYC      the SDK compiler           default: found on PATH or in the
#                                           SDK Manager's folder
#   NO_PUSH=1    commit and tag, but don't push

set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
APP="$ROOT/watchapp"
STRINGS="$APP/resources/strings/strings.xml"
KEY="${GARMIN_KEY:-$HOME/.garmin/developer_key.der}"
DEVICE="${DEVICE:-fenix847mm}"

die() { echo "error: $*" >&2; exit 1; }

# --- find the compiler -------------------------------------------------------
if [[ -z "${MONKEYC:-}" ]]; then
    if command -v monkeyc >/dev/null 2>&1; then
        MONKEYC="$(command -v monkeyc)"
    else
        # Newest SDK installed by the SDK Manager (Mac, then Linux/Windows paths)
        for base in "$HOME/Library/Application Support/Garmin/ConnectIQ/Sdks" \
                    "$HOME/.Garmin/ConnectIQ/Sdks" \
                    "${APPDATA:-/nonexistent}/Garmin/ConnectIQ/Sdks"; do
            if [[ -d "$base" ]]; then
                cand="$(ls -d "$base"/*/bin/monkeyc 2>/dev/null | sort | tail -1 || true)"
                [[ -n "$cand" ]] && MONKEYC="$cand" && break
            fi
        done
    fi
fi
[[ -n "${MONKEYC:-}" && -x "$MONKEYC" ]] || die "can't find monkeyc. Set MONKEYC=/path/to/sdk/bin/monkeyc"
[[ -f "$KEY" ]] || die "developer key not found at $KEY. Set GARMIN_KEY=/path/to/developer_key.der"

cd "$ROOT"

# --- pick the version --------------------------------------------------------
if [[ $# -ge 1 ]]; then
    VERSION="$1"
    git rev-parse -q --verify "refs/tags/$VERSION" >/dev/null && die "tag $VERSION already exists"
else
    base="$(date +%Y-%m-%d)"
    VERSION="$base"
    for letter in "" a b c d e f g h i j k l m n o p q r s t u v w x y z; do
        VERSION="$base$letter"
        git rev-parse -q --verify "refs/tags/$VERSION" >/dev/null || break
    done
    git rev-parse -q --verify "refs/tags/$VERSION" >/dev/null && die "too many releases today"
fi
[[ "$VERSION" =~ ^[0-9]{4}-[0-9]{2}-[0-9]{2}[a-z]?$ ]] || die "version must look like 2026-12-24 or 2026-12-24a"

# --- checks ------------------------------------------------------------------
[[ -z "$(git status --porcelain)" ]] || die "uncommitted changes; commit or stash them first"
grep -q "^## $VERSION\$" CHANGELOG.md || die "add a '## $VERSION' section to CHANGELOG.md (and commit it) first"

echo "Releasing Game Tracker $VERSION"

# --- stamp the version into the app ------------------------------------------
sed -i.bak "s|<string id=\"AppVersion\">[^<]*</string>|<string id=\"AppVersion\">$VERSION</string>|" "$STRINGS"
rm -f "$STRINGS.bak"
grep -q "<string id=\"AppVersion\">$VERSION</string>" "$STRINGS" || die "couldn't set the version in $STRINGS"

# --- build -------------------------------------------------------------------
OUT="$ROOT/dist/$VERSION"
mkdir -p "$OUT"
cd "$APP"
echo "Building $DEVICE .prg..."
"$MONKEYC" -f monkey.jungle -d "$DEVICE" -o "$OUT/GameTracker-$VERSION.prg" -y "$KEY" -r
echo "Building store .iq for every supported watch (takes a few minutes)..."
"$MONKEYC" -e -f monkey.jungle -o "$OUT/GameTracker-$VERSION.iq" -y "$KEY" -r
# The compiler leaves debug and settings files next to the .prg; keep just the app.
find "$OUT" -mindepth 1 ! -name "GameTracker-$VERSION.prg" ! -name "GameTracker-$VERSION.iq" -exec rm -rf {} +
cd "$ROOT"

# --- commit, tag, push -------------------------------------------------------
git add "$STRINGS"
git commit -q -m "Release $VERSION"
git tag -a "$VERSION" -m "Game Tracker $VERSION"
if [[ "${NO_PUSH:-}" != "1" ]]; then
    git push -q origin HEAD
    git push -q origin "$VERSION"
fi

cat <<EOF

Done: Game Tracker $VERSION
  Store upload:  dist/$VERSION/GameTracker-$VERSION.iq
  Sideload:      dist/$VERSION/GameTracker-$VERSION.prg  ($DEVICE)

In the Connect IQ developer dashboard, upload the .iq as an update and enter
version: $VERSION
Paste the "## $VERSION" section of CHANGELOG.md into "What's new".
EOF
