#!/bin/sh
# Build the Windows-like lock screen: COSMIC's cosmic-greeter with
# cosmic-greeter-lockscreen.patch applied.
#
#   GREETER_VERSION=1.11 lockscreen/build.sh
#                                pick the COSMIC version (1.10, 1.11, 1.12; default 1.10)
#   lockscreen/build.sh          build with the host toolchain (cargo, libpam0g-dev,
#                                libclang-dev, libxkbcommon-dev, libudev-dev, libinput-dev)
#   lockscreen/build.sh --sdk    build inside the Flatpak SDK (installs what it needs, no root)
#
# Prints the path of the built binary on the last line.
set -eu

# The cosmic-greeter release matching the COSMIC version Pop!_OS ships. The
# patch applies to 1.10 and 1.11 as is; later versions have their own.
VERSION=${GREETER_VERSION:-1.10}
REV=epoch-$VERSION.0
HERE=$(cd "$(dirname "$0")" && pwd)
PATCH=$HERE/patches/$VERSION.patch
[ -f "$PATCH" ] || PATCH=$HERE/cosmic-greeter-lockscreen.patch
WORK=${LOCKSCREEN_BUILD_DIR:-$HOME/.cache/windows-like-ui-lockscreen}
SRC=$WORK/cosmic-greeter-$VERSION
mkdir -p "$WORK"

# Source at the pinned commit. The repo keeps its images in Git LFS; skip
# that and fetch the one image the build embeds.
if [ ! -d "$SRC/.git" ]; then
    # Clone without checkout next to $SRC and move .git in: $SRC may already
    # hold a cached target/ dir (CI restores it before this runs).
    rm -rf "$SRC.clone"
    git clone -q --no-checkout https://github.com/pop-os/cosmic-greeter "$SRC.clone"
    mkdir -p "$SRC"
    mv "$SRC.clone/.git" "$SRC/.git"
    rm -rf "$SRC.clone"
fi
git -C "$SRC" config filter.lfs.process ""
git -C "$SRC" config filter.lfs.smudge cat
git -C "$SRC" config filter.lfs.clean cat
git -C "$SRC" config filter.lfs.required false
git -C "$SRC" clean -qfd src
git -C "$SRC" fetch -q --tags origin 2>/dev/null || true
git -C "$SRC" checkout -qf "$REV"
git -C "$SRC" apply "$PATCH"
# The one image the build embeds (background.jpg up to 1.11, background.png from 1.12).
image=$(sed -n 's|.*include_bytes!("\.\./\(res/background\.[a-z]*\)").*|\1|p' "$SRC/src/common.rs" | head -n 1)
curl -fsSL -o "$SRC/${image:-res/background.jpg}" \
    "https://media.githubusercontent.com/media/pop-os/cosmic-greeter/$REV/${image:-res/background.jpg}"

if [ "${1:-}" != "--sdk" ]; then
    (cd "$SRC" && { cargo build --release --locked --bin cosmic-greeter || cargo build --release --bin cosmic-greeter; } >&2)
    echo "$SRC/target/release/cosmic-greeter"
    exit 0
fi

# Flatpak SDK build. pam-sys needs libclang (LLVM extension) and the PAM
# headers, which the SDK lacks: take those from Ubuntu's libpam0g-dev and
# link against the host's libpam.
flatpak remote-add --user --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo
flatpak install --user -y --noninteractive flathub org.freedesktop.Sdk//25.08 \
    org.freedesktop.Sdk.Extension.rust-stable//25.08 org.freedesktop.Sdk.Extension.llvm21//25.08 >&2
PAM=$WORK/pam
if [ ! -f "$PAM/root/usr/include/security/pam_appl.h" ]; then
    mkdir -p "$PAM/lib"
    (cd "$PAM" && apt-get download libpam0g-dev >&2 && dpkg-deb -x libpam0g-dev_*.deb root)
    for lib in libpam libpam_misc; do
        cp -L "/usr/lib/x86_64-linux-gnu/$lib.so.0" "$PAM/lib/"
        ln -sf "$lib.so.0" "$PAM/lib/$lib.so"
    done
fi
# The SDK has no libinput; it isn't used, so an empty stub satisfies the linker.
if [ ! -f "$WORK/stub/libinput.so" ]; then
    mkdir -p "$WORK/stub"
    flatpak run --filesystem="$WORK" --command=sh org.freedesktop.Sdk//25.08 -c \
        "echo | cc -shared -x c - -o '$WORK/stub/libinput.so'"
fi
flatpak run --share=network --filesystem="$WORK" --command=sh org.freedesktop.Sdk//25.08 -c "
    export PATH=/usr/lib/sdk/rust-stable/bin:/usr/lib/sdk/llvm21/bin:\$PATH CARGO_HOME='$WORK/cargo'
    export LIBCLANG_PATH=/usr/lib/sdk/llvm21/lib
    export BINDGEN_EXTRA_CLANG_ARGS='-I$PAM/root/usr/include'
    export RUSTFLAGS='-L $PAM/lib -L $WORK/stub'
    cd '$SRC' && { cargo build --release --locked --bin cosmic-greeter || cargo build --release --bin cosmic-greeter; }" >&2
echo "$SRC/target/release/cosmic-greeter"
