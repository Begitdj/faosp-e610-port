#!/bin/sh
# Apply the source patches required by the F-AOSP LG Optimus L5 (e610/m4) port.
#
# Usage:
#   sh patches/apply.sh /path/to/faosp
# or, if the script is inside an AOSP tree:
#   sh patches/apply.sh
#
# The script is idempotent: patches which are already applied are skipped.

set -e

PATCHBASE=$(readlink -f "$(dirname "$0")")

if [ -n "$1" ]; then
    ROOT=$(readlink -f "$1")
elif [ -d "$PWD/build/core" ]; then
    ROOT="$PWD"
elif [ -d "$PATCHBASE/../build/core" ]; then
    ROOT=$(readlink -f "$PATCHBASE/..")
else
    echo "Usage: $0 /path/to/faosp" >&2
    exit 1
fi

if [ ! -d "$ROOT/build/core" ]; then
    echo "error: '$ROOT' does not look like an AOSP/F-AOSP source tree" >&2
    exit 1
fi

apply_one() {
    target="$1"
    patch="$2"

    if git -C "$target" apply --reverse --check "$patch" >/dev/null 2>&1; then
        echo "[skip]  ${patch#$ROOT/}"
        return 0
    fi

    if git -C "$target" apply --check "$patch" >/dev/null 2>&1; then
        git -C "$target" apply "$patch"
        echo "[apply] ${patch#$ROOT/}"
        return 0
    fi

    # Some patches may need a 3-way merge against the F-AOSP baseline.
    git -C "$target" -c user.name="F-AOSP Port" -c user.email="port@localhost" \
        am -3 "$patch" >/dev/null
    echo "[apply] ${patch#$ROOT/} (3-way)"
}

apply_dir() {
    name="$1"
    target="$2"

    if [ ! -d "$target" ]; then
        echo "warning: missing project directory $target (skipping $name)" >&2
        return 0
    fi

    for patch in "$PATCHBASE/$name"/*.patch; do
        [ -e "$patch" ] || continue
        apply_one "$target" "$patch"
    done
}

apply_dir build "$ROOT/build"
apply_dir bionic "$ROOT/bionic"
apply_dir frameworks_native "$ROOT/frameworks/native"
apply_dir frameworks_av "$ROOT/frameworks/av"

# Optional HAL projects added through local_manifests/lge_e610.xml.
apply_dir hardware_qcom_gps "$ROOT/hardware/qcom/gps"
apply_dir hardware_qcom_media_msm7x27a "$ROOT/hardware/qcom/media-caf/msm7x27a"

echo "All patches applied."
