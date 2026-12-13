#!/bin/sh
# Install the Windows-like UI Flatpak and switch the COSMIC panel layout to it.
#
#   ./scripts/install.sh                 install the latest release bundle
#   ./scripts/install.sh --bundle FILE   install a local .flatpak bundle
#   ./scripts/install.sh --build         build from source with flatpak-builder
#   ./scripts/install.sh --layout-only   only apply the panel layout and shortcuts
#
# Search style (remembered for the next run; combine with any option above):
#   --search box|shortcut   box: search box on the taskbar (default)
#                           shortcut: no box, Super+R opens the centered search panel
#
# Also installs the lock screen (a patched cosmic-greeter in ~/.local/bin; skip it with
# NO_LOCKSCREEN=1) and sets Geist and JetBrains Mono as the interface and code fonts
# (skip with NO_FONTS=1), SongRec for song recognition (skip with NO_SONGREC=1), and a panel that turns solid for snapped windows (skip with NO_PANEL=1).
# Autologin is separate: ./scripts/autologin.sh
#
# The taskbar colour is set with wlui-tint afterwards, e.g. `wlui-tint accent`.
set -eu

APP=io.github.casper_rs.PopOSWindowsLikeUI
REPO=Casper-RS/PopOS_Windows_Like_UI
CFG="$HOME/.config/cosmic"
BACKUP="$HOME/.config/cosmic-windows-like-ui-backup"
HERE=$(cd "$(dirname "$0")/.." && pwd)

mode=release
bundle=""
SETTINGS="$HOME/.config/windows-like-ui"
mkdir -p "$SETTINGS"
search=$(cat "$SETTINGS/search-mode" 2>/dev/null || echo box)
while [ $# -gt 0 ]; do
    case $1 in
        --bundle) mode=bundle; bundle=${2:?--bundle needs a file}; shift ;;
        --build) mode=build ;;
        --layout-only) mode=none ;;
        --search) search=${2:?--search needs box or shortcut}; shift ;;
        *) echo "Unknown option: $1" >&2; exit 2 ;;
    esac
    shift
done
case $search in box|shortcut) ;; *) echo "--search must be box or shortcut" >&2; exit 2 ;; esac
echo "$search" > "$SETTINGS/search-mode"

flatpak remote-add --user --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo

case $mode in
    release)
        tmp=$(mktemp -d)
        trap 'rm -rf "$tmp"' EXIT
        echo "Downloading the latest release..."
        curl -fL -o "$tmp/$APP.flatpak" \
            "https://github.com/$REPO/releases/latest/download/$APP.flatpak"
        flatpak install --user -y --noninteractive "$tmp/$APP.flatpak"
        # Settings → About shows it and offers newer releases.
        mkdir -p "$SETTINGS"
        curl -fsSL "https://api.github.com/repos/$REPO/releases/latest" 2>/dev/null \
            | sed -n 's/.*"tag_name": *"\([^"]*\)".*/\1/p' | head -n 1 > "$SETTINGS/installed-version" || true
        ;;
    bundle)
        flatpak install --user -y --noninteractive "$bundle"
        ;;
    build)
        flatpak install --user -y --noninteractive flathub org.flatpak.Builder
        build="$HOME/.cache/$APP-build"
        mkdir -p "$build"
        flatpak run --filesystem="$HERE" --filesystem="$build" \
            --env=FLATPAK_USER_DIR="$HOME/.local/share/flatpak" --command=sh org.flatpak.Builder -c \
            "cd '$HERE/flatpak' && flatpak-builder --user --install --install-deps-from=flathub \
             --force-clean --state-dir='$build/state' '$build/builddir' $APP.yml"
        ;;
esac

# Keep the original panel and shortcut configuration once, for uninstall.sh.
if [ ! -d "$BACKUP" ]; then
    mkdir -p "$BACKUP"
    for d in com.system76.CosmicPanel com.system76.CosmicPanel.Dock com.system76.CosmicPanel.Panel \
             com.system76.CosmicSettings.Shortcuts; do
        [ -d "$CFG/$d" ] && cp -a "$CFG/$d" "$BACKUP/"
    done
    echo "Backed up your panel configuration to $BACKUP"
fi
# Your font choice too (also when upgrading from a version without the fonts).
if [ ! -d "$BACKUP/fonts" ]; then
    mkdir -p "$BACKUP/fonts"
    for f in interface_font monospace_font; do
        if [ -f "$CFG/com.system76.CosmicTk/v1/$f" ]; then cp "$CFG/com.system76.CosmicTk/v1/$f" "$BACKUP/fonts/"; fi
    done
fi

# One bottom taskbar.
mkdir -p "$CFG/com.system76.CosmicPanel/v1" "$CFG/com.system76.CosmicPanel.Dock/v1"
printf '[\n    "Dock",\n]' > "$CFG/com.system76.CosmicPanel/v1/entries"

# Common panel settings; the panel name is the first argument.
panel_base() {
    d="$CFG/com.system76.CosmicPanel.$1/v1"
    set_key() { printf '%s' "$2" > "$d/$1"; }
    set_key name "\"$1\""
    set_key anchor "$2"
    set_key anchor_gap false
    set_key autohide Never
    set_key background ThemeDefault
    set_key border_radius 0
    set_key exclusive_zone true
    set_key expand_to_edges true
    set_key margin 0
    set_key opacity 1.0
    set_key output All
    set_key padding 2
    set_key spacing 0
    set_key keep_style_on_maximize false
}
panel_base Dock Bottom
dock="$CFG/com.system76.CosmicPanel.Dock/v1"
[ -f "$dock/size" ] || printf M > "$dock/size"

battery=""
if ls /sys/class/power_supply/BAT* >/dev/null 2>&1; then
    battery='    "com.system76.CosmicAppletBattery",
'
fi
# The search applet always runs (it hosts the Super+R panel); in shortcut mode
# it draws nothing, so it goes last where its 1px leaves no gap.
if [ "$search" = box ]; then
    search_start="    \"$APP.Search\","; search_end=""
else
    search_start=""; search_end="    \"$APP.Search\","
fi
printf 'Some([])' > "$dock/plugins_center"
# Like Windows 11: one button for the network and quick settings, and the clock
# button for the calendar and notifications, with a "show desktop" strip at the far right.
cat > "$dock/plugins_wings" <<WINGS
Some(([
    "$APP.Start",
$search_start
    "$APP.Taskbar",
], [
    "$APP.NowPlaying",
    "$APP.Tray",
    "$APP.SystemMonitor",
    "$APP.Network",
${battery}    "$APP.Keyboard",
    "$APP.Flyout",
    "$APP.Desktop",
$search_end
]))
WINGS

# Glass taskbar: see-through enough for COSMIC's frosted glass (Settings →
# Appearance) to show, tinted by wlui-tint (from the wallpaper by default).
# It hides until you hover the screen edge; windows use the whole screen
# (no reserved space) and the bar slides over them.
install -D -m 755 "$HERE/scripts/wlui-tint" "$HOME/.local/bin/wlui-tint"
"$HOME/.local/bin/wlui-tint"
printf Always > "$dock/autohide"
printf false > "$dock/exclusive_zone"
printf '(\n    wait_time: 1000,\n    transition_time: 180,\n    handle_size: 4,\n    unhide_delay: 0,\n)' > "$dock/autohide_behavior"
# Windows snapped side by side touch, like on Windows (COSMIC leaves 8 px between them).
# Settings → Appearance → Gaps between snapped windows turns them back on.
for theme in Dark Light; do
    for part in "" .Builder; do
        mkdir -p "$CFG/com.system76.CosmicTheme.$theme$part/v1"
        printf '(0, 0)' > "$CFG/com.system76.CosmicTheme.$theme$part/v1/gaps"
    done
done

# Windows-style shortcuts, added to any custom shortcuts you already have.
sc="$CFG/com.system76.CosmicSettings.Shortcuts/v1"
mkdir -p "$sc"
[ -s "$sc/custom" ] || printf '{\n}\n' > "$sc/custom"
add_shortcut() {
    grep -qF "$1" "$sc/custom" && return
    # Insert before the closing brace of the map.
    awk -v line="    $1" '{ lines[NR] = $0 } END {
        last = NR; while (last > 0 && lines[last] !~ /}/) last--
        for (i = 1; i <= NR; i++) { if (i == last) print line; print lines[i] } }' \
        "$sc/custom" > "$sc/custom.new" && mv "$sc/custom.new" "$sc/custom"
}
add_shortcut '(modifiers: [Super], key: "i"): Spawn("cosmic-settings"),'
add_shortcut '(modifiers: [Super], key: "l"): System(LockScreen),'
add_shortcut '(modifiers: [Super, Shift], key: "l"): System(LogOut),'
# Search used Ctrl+Super+F before; move it to Super+R (this replaces COSMIC's Super+R resize).
sed -i '/modifiers: \[Ctrl, Super\], key: "f"): Spawn("gdbus emit/d' "$sc/custom"
add_shortcut "(modifiers: [Super], key: \"r\"): Spawn(\"gdbus emit --session \
--object-path /$(echo "$APP.Search" | tr . /) --signal $APP.Search.Open\"),"
# Super+. emoji and Super+/ shortcuts open the same search panel in those modes.
for mode in "period:Emoji" "slash:Shortcuts"; do
    add_shortcut "(modifiers: [Super], key: \"${mode%%:*}\"): Spawn(\"gdbus emit --session \
--object-path /$(echo "$APP.Search" | tr . /) --signal $APP.Search.${mode#*:}\"),"
done
# Real monitor brightness over DDC/CI (used by these keys and the bar's slider).
install -D -m 755 "$HERE/scripts/wlui-brightness" "$HOME/.local/share/windows-like-ui/brightness"
add_shortcut '(modifiers: [Super], key: "Page_Up"): Spawn("sh -c '"'"'exec sh ~/.local/share/windows-like-ui/brightness up'"'"'"),'
add_shortcut '(modifiers: [Super], key: "Page_Down"): Spawn("sh -c '"'"'exec sh ~/.local/share/windows-like-ui/brightness down'"'"'"),'
# Snap suggestions (pick a window for the other half after snapping) press
# COSMIC's shortcut with wtype.
if ! command -v wtype >/dev/null; then
    echo "Installing wtype for snap suggestions (needs your password)..."
    sudo apt-get install -y wtype || echo "Note: wtype could not be installed; picking a window only focuses it (sudo apt install wtype)."
fi
command -v ddcutil >/dev/null || echo "Note: brightness needs ddcutil (sudo apt install ddcutil) and i2c access:" \
    "echo 'KERNEL==\"i2c-[0-9]*\", TAG+=\"uaccess\"' | sudo tee /etc/udev/rules.d/60-i2c-uaccess.rules"
add_shortcut "(modifiers: [Super], key: \"v\"): Spawn(\"gdbus call --session --dest $APP.Clipboard \
--object-path /$(echo "$APP.Clipboard" | tr . /) --method org.freedesktop.DbusActivation.ActivateAction show [] {}\"),"

# Clipboard history runs from login, so it sees everything copied.
# COSMIC 1.10 hides layer-shell, data-control and virtual-keyboard from Flatpak's
# sandboxed Wayland socket, so the launcher hands it the real compositor socket.
# It goes through a hard link in a private dir: exposing xdg-run/wayland-N itself
# leaves a stub where the panel applets (same app ID) expect their socket, and
# Start then crashes with NoCompositor when the clipboard starts first.
LAUNCHER="$HOME/.local/share/windows-like-ui/clipboard-start"
mkdir -p "$(dirname "$LAUNCHER")"
cat > "$LAUNCHER" <<LAUNCHER
#!/bin/sh
display=\${WAYLAND_DISPLAY:-wayland-0}
dir=\$XDG_RUNTIME_DIR/windows-like-ui
mkdir -p "\$dir" && ln -f "\$XDG_RUNTIME_DIR/\$display" "\$dir/\$display" || exit 1
# At login the compositor may not be ready yet, so retry a few times.
for i in 1 2 3 4 5 6 7 8 9 10; do
    flatpak run --nosocket=wayland --filesystem=xdg-run/windows-like-ui --command=sh $APP \\
        -c "WAYLAND_DISPLAY=windows-like-ui/\$display exec wlui-clipboard" && exit 0
    sleep 3
done
exit 1
LAUNCHER
chmod +x "$LAUNCHER"
mkdir -p "$HOME/.config/autostart"
cat > "$HOME/.config/autostart/$APP.Clipboard.desktop" <<DESKTOP
[Desktop Entry]
Type=Application
Name=Clipboard history (Windows-like)
Exec=$LAUNCHER
X-GNOME-Autostart-enabled=true
NoDisplay=true
DESKTOP

# Drop-down terminal (Super+`): our own app, wlui-terminal, in the same glass with neon
# tabs. Like clipboard history it runs from login (tabs keep running while it is hidden)
# and draws over everything, so it gets the same compositor socket. Super+` asks the
# running one to show or hide; if it isn't running, it starts and shows.
# Older versions used kitty's quick-access terminal: drop that binding.
sed -i -e '/Spawn("kitten quick-access-terminal")/d' -e '/local\/bin\/wlui-terminal/d' "$sc/custom"
rm -f "$HOME/.local/bin/wlui-terminal"
rm -rf "$HOME/.config/windows-like-ui/terminal"
TERMINAL="$HOME/.local/share/windows-like-ui/terminal-start"
cat > "$TERMINAL" <<TERMINAL
#!/bin/sh
display=\${WAYLAND_DISPLAY:-wayland-0}
dir=\$XDG_RUNTIME_DIR/windows-like-ui
mkdir -p "\$dir" && ln -f "\$XDG_RUNTIME_DIR/\$display" "\$dir/\$display" || exit 1
for i in 1 2 3 4 5 6 7 8 9 10; do
    flatpak run --nosocket=wayland --filesystem=xdg-run/windows-like-ui --command=sh $APP \\
        -c "WAYLAND_DISPLAY=windows-like-ui/\$display exec wlui-terminal \$*" && exit 0
    sleep 3
done
exit 1
TERMINAL
cat > "$HOME/.local/share/windows-like-ui/terminal-toggle" <<TOGGLE
#!/bin/sh
gdbus call --session --dest $APP.Terminal --object-path /$(echo "$APP.Terminal" | tr . /) \\
    --method org.freedesktop.DbusActivation.ActivateAction show [] {} >/dev/null 2>&1 \\
    || exec sh "$TERMINAL" show
TOGGLE
chmod +x "$TERMINAL" "$HOME/.local/share/windows-like-ui/terminal-toggle"
cat > "$HOME/.config/autostart/$APP.Terminal.desktop" <<DESKTOP
[Desktop Entry]
Type=Application
Name=Drop-down terminal (Windows-like)
Exec=$TERMINAL
X-GNOME-Autostart-enabled=true
NoDisplay=true
DESKTOP
add_shortcut '(modifiers: [Super], key: "grave"): Spawn("sh -c '"'"'exec sh ~/.local/share/windows-like-ui/terminal-toggle'"'"'"),'

# Song recognition in the music card (the sound wave button) uses SongRec from Flathub.
# Skip with NO_SONGREC=1.
if [ "${NO_SONGREC:-}" != 1 ] && ! flatpak info re.fossplant.songrec >/dev/null 2>&1; then
    echo "Installing SongRec for song recognition..."
    flatpak install --user -y --noninteractive flathub re.fossplant.songrec >/dev/null 2>&1 \
        || echo "Note: SongRec could not be installed; song recognition stays off (flatpak install flathub re.fossplant.songrec)."
fi

# Fonts: Geist for the interface, JetBrains Mono for code, both from the Google
# Fonts repository (open font licence). COSMIC apps and the applets pick them up.
FONTS="$HOME/.local/share/fonts/windows-like-ui"
if [ "${NO_FONTS:-}" != 1 ]; then
    mkdir -p "$FONTS"
    for f in geist/Geist geistmono/GeistMono jetbrainsmono/JetBrainsMono; do
        out="$FONTS/${f#*/}.ttf"
        [ -s "$out" ] || curl -fsL -o "$out" "https://raw.githubusercontent.com/google/fonts/main/ofl/$f%5Bwght%5D.ttf" \
            || { rm -f "$out"; echo "Couldn't download ${f#*/}; keeping your fonts." >&2; }
    done
    if [ -s "$FONTS/Geist.ttf" ] && [ -s "$FONTS/JetBrainsMono.ttf" ]; then
        fc-cache -f "$FONTS" >/dev/null 2>&1 || true
        tk="$CFG/com.system76.CosmicTk/v1"
        mkdir -p "$tk"
        printf '(\n    family: "Geist",\n    weight: Normal,\n    stretch: Normal,\n    style: Normal,\n)' > "$tk/interface_font"
        printf '(\n    family: "JetBrains Mono",\n    weight: Normal,\n    stretch: Normal,\n    style: Normal,\n)' > "$tk/monospace_font"
        echo "Fonts: Geist (interface) and JetBrains Mono (code)."
    fi
fi

# Lock screen: cosmic-session starts `cosmic-greeter` from PATH, so a copy in
# ~/.local/bin replaces the stock lock screen for this user only (the login
# screen is untouched). Only for the COSMIC version the patch was made for.
greeter_version=$(dpkg-query -W -f='${Version}' cosmic-greeter 2>/dev/null || true)
# "1.11.0~1765..." → 1.11
greeter_series=$(printf '%s' "$greeter_version" | sed -n 's/^\([0-9]*\.[0-9]*\).*/\1/p')
case " 1.10 1.11 1.12 " in
    *" $greeter_series "*) greeter_supported=1 ;;
    *) greeter_supported= ;;
esac
if [ "${NO_LOCKSCREEN:-}" = 1 ] || [ "$mode" = none ]; then
    :
elif [ -z "$greeter_supported" ]; then
    echo "Skipping the lock screen: it is made for COSMIC 1.10 to 1.12, this system has cosmic-greeter ${greeter_version:-(none)}."
else
    mkdir -p "$HOME/.local/bin"
    dest="$HOME/.local/bin/cosmic-greeter"
    # Prefer the release binary for this COSMIC version; build it (a few minutes) when there is none.
    if [ "$mode" = build ] || ! curl -fsL -o "$dest.new" \
            "https://github.com/$REPO/releases/latest/download/cosmic-greeter-lockscreen-$greeter_series"; then
        echo "Building the lock screen for COSMIC $greeter_series..."
        bin=$(GREETER_VERSION=$greeter_series "$HERE/lockscreen/build.sh" --sdk | tail -n 1)
        cp "$bin" "$dest.new"
    fi
    chmod 755 "$dest.new"
    # Never swap in a binary that can't even start (missing libraries etc.).
    if "$dest.new" --help >/dev/null 2>&1; then
        mv "$dest.new" "$dest"
        mkdir -p "$HOME/.local/share/windows-like-ui"
        touch "$HOME/.local/share/windows-like-ui/lockscreen-installed"
        # cosmic-session restarts it right away with the new binary.
        pkill -x -u "$(id -un)" cosmic-greeter || true
        echo "Installed the lock screen."
    else
        rm -f "$dest.new"
        echo "The lock screen doesn't run on this system; keeping the stock one." >&2
    fi
fi

# Solid taskbar for snapped windows: COSMIC's panel only turns solid for maximized
# windows, so a patched cosmic-panel in ~/.local/bin (cosmic-session starts it from
# PATH, like the lock screen) also counts windows snapped against it. Skip with
# NO_PANEL=1. Only for the COSMIC versions the patch was made for.
panel_version=$(dpkg-query -W -f='${Version}' cosmic-panel 2>/dev/null || true)
panel_series=$(printf '%s' "$panel_version" | sed -n 's/^\([0-9]*\.[0-9]*\).*/\1/p')
case "$panel_series" in 1.10|1.11|1.12) panel_supported=1 ;; *) panel_supported= ;; esac
if [ "${NO_PANEL:-}" = 1 ] || [ "$mode" = none ]; then
    :
elif [ -z "$panel_supported" ]; then
    echo "Skipping the solid-taskbar panel: it is made for COSMIC 1.10 to 1.12, this system has cosmic-panel ${panel_version:-(none)}."
else
    # The patched binary lives per COSMIC version; ~/.local/bin/cosmic-panel only
    # runs it while that version is installed, and the stock panel after a COSMIC
    # upgrade (until install.sh runs again), so an update never breaks the taskbar.
    dir="$HOME/.local/share/windows-like-ui/panel/$panel_series"
    mkdir -p "$dir" "$HOME/.local/bin"
    dest="$dir/cosmic-panel"
    if [ "$mode" = build ] || ! curl -fsL -o "$dest.new" \
            "https://github.com/$REPO/releases/latest/download/cosmic-panel-snapped-$panel_series"; then
        echo "Building the panel for COSMIC $panel_series..."
        bin=$(PANEL_VERSION=$panel_series "$HERE/panel/build.sh" --sdk | tail -n 1)
        cp "$bin" "$dest.new"
    fi
    chmod 755 "$dest.new"
    # `--help` exits with 1 once the binary has loaded; anything else (missing
    # libraries) means it can't run here, so the stock panel stays.
    rc=0
    "$dest.new" --help >/dev/null 2>&1 || rc=$?
    if [ "$rc" = 1 ]; then
        mv "$dest.new" "$dest"
        cat > "$HOME/.local/bin/cosmic-panel" <<'PANEL'
#!/bin/sh
# Windows-like UI: COSMIC's panel, patched to turn solid for snapped windows, while
# the installed COSMIC is the version it was built for; the stock panel otherwise.
v=$(dpkg-query -W -f='${Version}' cosmic-panel 2>/dev/null | sed -n 's/^\([0-9]*\.[0-9]*\).*/\1/p')
p="$HOME/.local/share/windows-like-ui/panel/$v/cosmic-panel"
[ -n "$v" ] && [ -x "$p" ] && exec "$p" "$@"
exec /usr/bin/cosmic-panel "$@"
PANEL
        chmod 755 "$HOME/.local/bin/cosmic-panel"
        touch "$HOME/.local/share/windows-like-ui/panel-installed"
        # cosmic-session restarts it right away, now through the wrapper.
        pkill -x -u "$(id -un)" cosmic-panel || true
        echo "Installed the panel (solid taskbar for snapped windows)."
    else
        rm -f "$dest.new"
        echo "The patched panel doesn't run on this system; keeping the stock one." >&2
    fi
fi

# First install: open Settings, which starts with the four-step setup.
if [ ! -f "$SETTINGS/first-run-done" ] && [ -n "${WAYLAND_DISPLAY:-}" ]; then
    (flatpak run --command=wlui-settings "$APP" >/dev/null 2>&1 &)
fi

echo
echo "Done. Log out and back in to finish (the notifications icon needs a fresh session)."
echo "To skip the login password after unlocking the disk, run ./scripts/autologin.sh"
