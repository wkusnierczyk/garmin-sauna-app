#!/usr/bin/env bash
# make beta: the development build's store bundle under the application id of its store beta,
# Sauna Beta, a separate Connect IQ app, with every tracked file left as it is. Adapted from
# Heartrate Time's (wkusnierczyk/garmin-heartrate-time#40) and Matrix Time's tools/export-beta.sh;
# the playbook's reference/ci.md, "Exporting a store beta under its own id".
#
# The beta is the export of a copy of the tree whose manifest-dev.xml carries the beta id and whose
# development AppName is "Sauna Beta". The copy is the point: monkeyc takes the manifest from the
# jungle's project.manifest, will not let a later jungle set it again ("Attempting to reset project
# property 'manifest'"), and refuses -m alongside -f. Editing the tracked files in place and
# restoring them afterwards would leave the beta id in a manifest after an interrupted run, where a
# commit would pick it up, and an upload publishes to whichever app the id names at once. So the
# tree is copied, the copy's two files are rewritten, and monkeyc exports there with the options and
# jungles the Makefile's export uses (EXPORT_OPTS, JUNGLES), so that the two cannot drift apart.
# make export refuses the development build, so this script runs monkeyc itself.
#
# The name: every build on the owner's watch says what it is (playbook, reference/testing.md): the
# store's "Sauna" and "Sauna Premium", the sideloaded "Sauna Dev", and this, the internal hybrid,
# "Sauna Beta", never the product's name nor the sideload's.
#
# The About page's stamp (STAMP in the Makefile) is build output, which the copy leaves out: make
# writes it here first, with the commit, and it is copied across.
#
# The bundle is checked in a staging directory under the export directory -- read back whole, its
# id, then tools/check-dev-leak.py, which requires every string of the development build in it, its
# name "Sauna Beta" and not "Sauna Dev", and its file name to match its id -- and only then moved to
# its upload path, so that an interrupted run leaves nothing there.
#
# Usage, through the Makefile:
#   SDK_BIN=... DEV_KEY=... MANIFEST=manifest-dev.xml BETA_ID=<uuid> APP_VERSION=0.1.0 \
#   BETA_TYPED=0.1.0.1-beta JUNGLES="monkey.jungle;dev.jungle" EXPORT_OPTS="-e -r -w" APP_COMMIT=<commit> \
#   STAMP=dev/resources-stamp/strings/stamp.xml tools/export-beta.sh export/SaunaBeta-0.1.0.1-beta.iq
set -euo pipefail
cd "$(dirname "$0")/.."

# The development build's name, and the one its copy is given: the line that holds it is rewritten,
# and nothing else in the file.
NAMES=dev/resources-base/strings/strings.xml
DEV_NAME='Sauna Dev'
BETA_NAME='Sauna Beta'

if [ $# -ne 1 ]; then
    echo "usage: $0 <output .iq>" >&2
    exit 2
fi
output="$1"
case "$(basename "$output")" in
    SaunaBeta-*-beta.iq) ;;
    *) echo "The beta bundle is named SaunaBeta-<X.Y.Z.N>-beta.iq, not $output" >&2; exit 2 ;;
esac
# The previous beta bundles go first, before anything can fail, whatever version each was named for:
# a run that stops part way must not leave one beside the upload path, where it would pass for this
# run's.
rm -f "$output" "$(dirname "$output")"/SaunaBeta-*-beta.iq
: "${SDK_BIN:?SDK_BIN is not set; run this through \"make beta\"}"
: "${DEV_KEY:?DEV_KEY is not set; run this through \"make beta\"}"
: "${MANIFEST:?MANIFEST is not set}"
: "${BETA_ID:?BETA_ID is not set}"
: "${APP_VERSION:?APP_VERSION is not set}"
: "${BETA_TYPED:?BETA_TYPED is not set}"
# The bundle is named by the version typed at its upload (tools/beta_version.py), which starts with
# the development build's version: a name that says otherwise would have the wrong one typed.
count=${BETA_TYPED#"$APP_VERSION".}
count=${count%-beta}
[ "$BETA_TYPED" = "$APP_VERSION.$count-beta" ] && printf '%s\n' "$count" | grep -qxE '[1-9][0-9]*' ||
    { echo "The typed version $BETA_TYPED is not $APP_VERSION.N-beta, N counting from 1" >&2; exit 2; }
[ "$(basename "$output")" = "SaunaBeta-$BETA_TYPED.iq" ] ||
    { echo "The beta bundle for $BETA_TYPED is SaunaBeta-$BETA_TYPED.iq, not $output" >&2; exit 2; }
: "${JUNGLES:?JUNGLES is not set}"
: "${EXPORT_OPTS:?EXPORT_OPTS is not set}"
: "${APP_COMMIT:?APP_COMMIT is not set}"
: "${STAMP:?STAMP is not set}"

key="$(cd "$(dirname "$DEV_KEY")" && pwd)/$(basename "$DEV_KEY")"
test -f "$key" || { echo "Developer key not found: $DEV_KEY" >&2; exit 1; }
# Absolute too: monkeyc runs in the copy, where a relative SDK_BIN would lead nowhere.
sdk="$(cd "$SDK_BIN" 2> /dev/null && pwd)" || { echo "Connect IQ SDK not found at $SDK_BIN" >&2; exit 1; }
test -f "$STAMP" || { echo "No build stamp at $STAMP: run this through \"make beta\"" >&2; exit 1; }

# Every id is read by tools/manifest_id.py, the one parser the Python checks use too: the first
# <iq:application, its id in either quotes. Ids are compared as monkeyc writes them into a bundle:
# lower case, without the hyphens.
manifest_id() {  # [--normal] <manifest>
    python3 tools/manifest_id.py "$@"
}
beta="$(printf '%s' "$BETA_ID" | tr -d '-' | tr '[:upper:]' '[:lower:]')"
printf '%s' "$beta" | grep -qxE '[0-9a-f]{32}' || { echo "BETA_ID $BETA_ID is not a UUID" >&2; exit 1; }

# The beta id must be no manifest's here: a bundle under the development build's id, or a store
# edition's, would be that app's, and an upload of it publishes at once. make check-manifests says
# the same, in make check and CI.
for m in manifest*.xml; do
    id="$(manifest_id --normal "$m")" || exit 1
    test "$id" != "$beta" || {
        echo "$m carries the beta id $BETA_ID, which belongs in the Makefile alone." >&2
        echo "Put $m's own id back (tools/check-manifests.py pins it)." >&2
        exit 1; }
done
grep -qF "<string id=\"AppName\">$DEV_NAME</string>" "$NAMES" ||
    { echo "$NAMES does not name the development build \"$DEV_NAME\": nothing to rename" >&2; exit 1; }

# Uncommitted changes go into the beta, and are warned about, not refused: a beta of work in
# progress is a legitimate trial. The About page shows the commit, -dirty when it applies.
if [ -n "$(git -c safe.directory="$PWD" status --porcelain 2> /dev/null)" ]; then
    echo "WARNING: the tree has uncommitted changes, which go into the beta; its About page says $APP_COMMIT." >&2
    git -c safe.directory="$PWD" status --short >&2
fi

# The bundle is checked by reading its manifest back out, and an .iq is a 7-zip archive, which
# libarchive's tar reads: macOS's tar is bsdtar; on Linux, install bsdtar (Debian and Ubuntu:
# libarchive-tools). GNU tar cannot. Found before the build rather than after it.
untar=tar
command -v bsdtar > /dev/null && untar=bsdtar
"$untar" --version 2> /dev/null | grep -q libarchive ||
    { echo "Needs a tar that reads 7-zip (bsdtar, from libarchive) to check the bundle" >&2; exit 1; }

work=$(mktemp -d "${TMPDIR:-/tmp}/export-beta.XXXXXX")
stage=
trap 'rm -rf "$work" ${stage:+"$stage"}' EXIT
copy="$work/tree"
mkdir "$copy"

# What git would commit, as tools/check-lite-invariant.sh copies it: tracked and untracked files
# alike, ignored ones left out (so no build output and no key), a file deleted from the working
# tree skipped.
git -c safe.directory="$PWD" ls-files -z --cached --others --exclude-standard |
    while IFS= read -r -d '' f; do
        if [ -e "$f" ] || [ -L "$f" ]; then printf '%s\0' "$f"; fi
    done |
    tar --null -T - -cf - | tar -xf - -C "$copy"
mkdir -p "$copy/$(dirname "$STAMP")"
cp "$STAMP" "$copy/$STAMP"

# The two rewrites, each held to exactly the one line it changes.
manifest_id --replace "$BETA_ID" "$MANIFEST" > "$copy/$MANIFEST"
test "$(manifest_id "$copy/$MANIFEST")" = "$BETA_ID" ||
    { echo "Could not put the beta id into the copy of $MANIFEST" >&2; exit 1; }
sed "s|<string id=\"AppName\">$DEV_NAME</string>|<string id=\"AppName\">$BETA_NAME</string>|" \
    "$NAMES" > "$copy/$NAMES"
one_line() {  # <file> <what it must change>: the copy differs from the tree in exactly one line
    diff "$1" "$copy/$1" > "$work/diff" && { echo "The copy of $1 is unchanged: $2 failed" >&2; exit 1; }
    test "$(grep -c '^<' "$work/diff")" = 1 && test "$(grep -c '^>' "$work/diff")" = 1 ||
        { cat "$work/diff" >&2; echo "The copy of $1 differs by more than $2" >&2; exit 1; }
}
one_line "$MANIFEST" "its id"
one_line "$NAMES" "the name"
grep -q "^>.*<string id=\"AppName\">$BETA_NAME</string>" "$work/diff" ||
    { echo "The copy of $NAMES does not name the beta \"$BETA_NAME\"" >&2; exit 1; }

# monkeyc names the .prg files inside a bundle after the bundle, so it is built as SaunaBeta.iq.
# EXPORT_OPTS is split into words on purpose: it is the Makefile's options, "-e -r -w".
echo "Exporting the development build as its store beta, $BETA_NAME ($BETA_ID), from a copy of the tree..."
mkdir "$copy/stage"
# shellcheck disable=SC2086
(cd "$copy" && "$sdk/monkeyc" $EXPORT_OPTS -y "$key" -f "$JUNGLES" -o stage/SaunaBeta.iq)

# The bundle, not the copy's manifest, is what gets uploaded: check it, and only then give it its
# name. First the whole archive, every entry read, so that a bundle damaged past its manifest
# cannot pass on a good manifest; then the manifest, extracted to a file so that tar's own status
# is seen rather than lost in a pipe. It is monkeyc's rewrite of the manifest.
bundle="$copy/stage/SaunaBeta.iq"
"$untar" -xOf "$bundle" > /dev/null 2> "$work/untar.log" ||
    { cat "$work/untar.log" >&2; echo "The bundle does not read back whole" >&2; exit 1; }
"$untar" -xOf "$bundle" manifest.xml > "$work/manifest.xml" 2> "$work/untar.log" ||
    { cat "$work/untar.log" >&2; echo "Could not read manifest.xml from the bundle" >&2; exit 1; }
bundled="$(manifest_id --normal "$work/manifest.xml")" ||
    { echo "The bundle's manifest.xml names no application id" >&2; exit 1; }
test "$bundled" = "$beta" ||
    { echo "The bundle carries id $bundled, not the beta's $BETA_ID" >&2; exit 1; }
echo "The bundle carries the beta id: $bundled."

# Staged by its final name, which check-dev-leak.py holds against its id, and moved to the upload
# path only once every check has passed. check-dev-leak.py runs here, on the tracked sources, so
# the development build's strings it requires are the tree's, and the name the beta's.
mkdir -p "$(dirname "$output")"
stage="$(dirname "$output")/.stage/beta.$$"
mkdir -p "$stage"
staged="$stage/$(basename "$output")"
cp "$bundle" "$staged"
python3 tools/check-dev-leak.py --beta-id "$BETA_ID" "$staged" > "$work/leak.log" ||
    { cat "$work/leak.log" >&2; echo "The beta bundle failed tools/check-dev-leak.py: not uploadable" >&2; exit 1; }
grep '^  --' "$work/leak.log" || true
echo "tools/check-dev-leak.py: $(grep -c '^  OK' "$work/leak.log") checks passed. $(tail -1 "$work/leak.log")"
mv "$staged" "$output"
echo "Beta export complete: $output"
echo "  application id  $BETA_ID (the store beta, $BETA_NAME)"
echo "  version         $APP_VERSION, typed at upload as $BETA_TYPED"
echo "                  then add \"$BETA_TYPED  $APP_COMMIT\" to store/beta/uploads.txt"
echo "  commit          $APP_COMMIT, on its About page"
