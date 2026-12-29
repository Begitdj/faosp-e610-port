#!/bin/sh
# Copy this port overlay into an existing F-AOSP 5.1 checkout.
#
# Usage:
#   ./setup-port.sh /path/to/faosp
#
# This does not sync any repositories or build anything.

set -e

if [ -z "$1" ]; then
    echo "Usage: $0 /path/to/faosp" >&2
    exit 1
fi

SRC=$(readlink -f "$(dirname "$0")")
TARGET=$(readlink -f "$1")

if [ ! -d "$TARGET/build/core" ]; then
    echo "error: '$TARGET' does not look like an AOSP/F-AOSP source tree" >&2
    exit 1
fi

echo "Installing device tree..."
cp -a "$SRC/device" "$TARGET/"

echo "Installing vendor blobs..."
cp -a "$SRC/vendor" "$TARGET/"

echo "Installing local manifest..."
mkdir -p "$TARGET/.repo/local_manifests"
cp -a "$SRC/local_manifests/." "$TARGET/.repo/local_manifests/"

echo "Applying source patches..."
sh "$SRC/patches/apply.sh" "$TARGET"

cat <<EOF

Port installed into $TARGET.

Next steps:
  cd "$TARGET"
  . build/envsetup.sh
  lunch aosp_e610-userdebug
  make -j\$(nproc) bacon

See README.md for details.
EOF
