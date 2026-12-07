#!/bin/sh
# Work on the applets without hand-editing the patch file.
#
#   ./scripts/dev.sh prepare   check out the pinned cosmic-applets in .build/ and apply the patch
#   ./scripts/dev.sh check     cargo check every applet this repo builds
#   ./scripts/dev.sh save      write your changes in .build/cosmic-applets back into the patch
#
# The commit and the list of applets are read from the Flatpak manifest, so they
# can't drift apart.
set -eu

HERE=$(cd "$(dirname "$0")/.." && pwd)
MANIFEST="$HERE/flatpak/io.github.casper_rs.PopOSWindowsLikeUI.yml"
PATCH="$HERE/flatpak/patches/cosmic-applets-windows-like.patch"
SRC="$HERE/.build/cosmic-applets"
COMMIT=$(awk '/url: https:\/\/github.com\/pop-os\/cosmic-applets.git/ { getline; print $2; exit }' "$MANIFEST")
# The binaries the manifest installs, as cargo -p flags.
PACKAGES=$(sed -n 's/.*for bin in \(.*\); do/\1/p' "$MANIFEST" | head -n 1 | sed 's/[^ ]*/-p &/g')

prepare() {
    if [ -d "$SRC/.git" ]; then
        echo "$SRC already exists; remove it to start over." >&2
        exit 1
    fi
    mkdir -p "$SRC"
    git -C "$SRC" init -q
    git -C "$SRC" remote add origin https://github.com/pop-os/cosmic-applets.git
    git -C "$SRC" fetch -q --depth 1 origin "$COMMIT"
    git -C "$SRC" checkout -q FETCH_HEAD
    git -C "$SRC" tag upstream
    # The patch also adds an empty stub/libinput.so, which git can't apply from a text patch.
    git -C "$SRC" apply --exclude=stub/libinput.so "$PATCH"
    mkdir -p "$SRC/stub"
    cc -shared -o "$SRC/stub/libinput.so" -x c /dev/null
    echo "Ready: $SRC"
}

check() {
    cd "$SRC"
    # shellcheck disable=SC2086 # PACKAGES is a list of -p flags
    RUSTFLAGS="-L $SRC/stub" cargo check --locked $PACKAGES
}

save() {
    cd "$SRC"
    git add -A
    # Everything but the libinput stub (the manifest builds it) and build output.
    git diff --cached upstream -- . ':!stub' ':!target' > "$PATCH.new"
    git reset -q
    mv "$PATCH.new" "$PATCH"
    echo "Wrote $PATCH"
}

case ${1:-} in
    prepare) prepare ;;
    check) check ;;
    save) save ;;
    *) sed -n '2,9p' "$0" >&2; exit 2 ;;
esac
