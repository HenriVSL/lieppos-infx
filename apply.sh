#!/usr/bin/env bash
#
# Prepare a synced LieppOS + Infinity X tree for a build. Run from the top of
# the Android tree, after repo sync with local_manifests/lieppos-infx.xml:
#
#   <path to lieppos-infx>/apply.sh <gapps|personal|semi|vanilla> <device dir>
#
#   e.g. ../lieppos-infx/apply.sh gapps device/ulefone/gq5012bf1
#
# 1. Runs the usual LieppOS patch scripts: vendor/lieppos lieppos-prepare.sh,
#    then <device dir>/tools/apply-patches.sh (if the device has one). Some
#    LieppOS patches touch code that Infinity X changed; overrides/ holds their
#    Infinity X versions, picked up through LIEPPOS_PATCH_OVERRIDES
#    (overrides/lineage-24/ for vendor/lieppos; a device or mediatek-common
#    patch would go in overrides/<its override key>/).
# 2. Applies patches/<project>/: *.patch files, and delete.list (paths removed
#    from the checkout). <project> is the path with '/' written as '_'.
#
# Idempotent: what is already applied is skipped; anything that does not apply
# stops the script.
#
set -euo pipefail

HERE=$(cd "$(dirname "$0")" && pwd)
TOP=$(pwd)
FLAVOR=${1:-}
DEVICE=${2:-}
case "$FLAVOR" in gapps|personal|semi|vanilla) ;; *)
    echo "usage: $0 <gapps|personal|semi|vanilla> <device dir, e.g. device/ulefone/gq5012bf1>" >&2; exit 2 ;;
esac
DEVICE=${DEVICE%/}
[ -n "$DEVICE" ] && [ -d "$TOP/$DEVICE" ] || {
    echo "usage: $0 <gapps|personal|semi|vanilla> <device dir, e.g. device/ulefone/gq5012bf1>" >&2; exit 2; }
[ -f "$TOP/vendor/lieppos/tools/lieppos-prepare.sh" ] || {
    echo "run from the Android tree top" >&2; exit 1; }
[ -d "$TOP/packages/apps/InfinitySuite" ] || {
    echo "Infinity X sources missing: add local_manifests/lieppos-infx.xml and repo sync" >&2; exit 1; }

# --- 1. LieppOS patches -------------------------------------------------------
export LIEPPOS_PATCH_OVERRIDES="$HERE/overrides"
"$TOP/vendor/lieppos/tools/lieppos-prepare.sh" "$FLAVOR"
if [ -x "$TOP/$DEVICE/tools/apply-patches.sh" ]; then
    "$TOP/$DEVICE/tools/apply-patches.sh"
else
    echo "device   $DEVICE has no tools/apply-patches.sh, skipped"
fi

# --- 2. Infinity X adjustments -------------------------------------------------
for dir in "$HERE"/patches/*/; do
    project=$(basename "$dir" | tr _ /)
    [ -d "$TOP/$project" ] || { echo "patch target $project missing" >&2; exit 1; }
    if [ -f "$dir/delete.list" ]; then
        while read -r path; do
            [ -n "$path" ] || continue
            if [ -e "$TOP/$project/$path" ]; then
                rm -rf "${TOP:?}/$project/$path"
                echo "delete   DONE     $project: $path"
            else
                echo "delete   done     $project: $path"
            fi
        done < "$dir/delete.list"
    fi
    for p in "$dir"*.patch; do
        [ -f "$p" ] || continue
        if git -C "$TOP/$project" apply --check -R "$p" 2>/dev/null; then
            echo "patch    applied  $project: $(basename "$p")"
        elif git -C "$TOP/$project" apply --check "$p" 2>/dev/null; then
            git -C "$TOP/$project" apply "$p"
            echo "patch    APPLIED  $project: $(basename "$p")"
        else
            echo "patch    CONFLICT $project: $(basename "$p")" >&2
            exit 1
        fi
    done
done
echo "lieppos-infx: tree ready for the $FLAVOR flavor ($DEVICE)"
