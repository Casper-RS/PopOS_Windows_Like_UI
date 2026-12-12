#!/bin/sh
# Build COSMIC's panel (cosmic-panel) with cosmic-panel-snapped.patch: the
# taskbar turns solid when a window is snapped against it, as it already does
# for maximized windows.
#
#   PANEL_VERSION=1.11 panel/build.sh
#                          pick the COSMIC version (1.10, 1.11, 1.12; default 1.11)
#   panel/build.sh         build with the host toolchain (cargo, libwayland-dev, libxkbcommon-dev)
#   panel/build.sh --sdk   build inside the Flatpak SDK (installs what it needs, no root)
#
# Prints the path of the built binary on the last line.
set -eu

VERSION=${PANEL_VERSION:-1.11}
REV=epoch-$VERSION.0
HERE=$(cd "$(dirname "$0")" && pwd)
PATCH=$HERE/patches/$VERSION.patch
[ -f "$PATCH" ] || PATCH=$HERE/cosmic-panel-snapped.patch
WORK=${PANEL_BUILD_DIR:-$HOME/.cache/windows-like-ui-panel}
SRC=$WORK/cosmic-panel-$VERSION
mkdir -p "$WORK"

if [ ! -d "$SRC/.git" ]; then
    # Clone next to $SRC and move .git in: $SRC may already hold a cached target/.
    rm -rf "$SRC.clone"
    git clone -q --no-checkout https://github.com/pop-os/cosmic-panel "$SRC.clone"
    mkdir -p "$SRC"
    mv "$SRC.clone/.git" "$SRC/.git"
    rm -rf "$SRC.clone"
fi
git -C "$SRC" clean -qfd cosmic-panel-bin
git -C "$SRC" fetch -q --tags origin 2>/dev/null || true
git -C "$SRC" checkout -qf "$REV"
git -C "$SRC" apply "$PATCH"

if [ "${1:-}" != "--sdk" ]; then
    (cd "$SRC" && { cargo build --release --locked --bin cosmic-panel || cargo build --release --bin cosmic-panel; } >&2)
    echo "$SRC/target/release/cosmic-panel"
    exit 0
fi

flatpak remote-add --user --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo
flatpak install --user -y --noninteractive flathub org.freedesktop.Sdk//25.08 \
    org.freedesktop.Sdk.Extension.rust-stable//25.08 >&2
flatpak run --share=network --filesystem="$WORK" --command=sh org.freedesktop.Sdk//25.08 -c "
    export PATH=/usr/lib/sdk/rust-stable/bin:\$PATH CARGO_HOME='$WORK/cargo'
    cd '$SRC' && { cargo build --release --locked --bin cosmic-panel || cargo build --release --bin cosmic-panel; }" >&2
echo "$SRC/target/release/cosmic-panel"
