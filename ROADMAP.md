# Roadmap

Everything from the glass redesign, what is built, and the plan for the rest.
The rule for all of it: **keep it simple**. Reuse what COSMIC and the host already
have (nmcli, bluetoothctl, wpctl, udisksctl, flatpak, apt), keep settings as one
small file per value in `~/.config/windows-like-ui/` so scripts and applets can
share them, and put shared look and helpers in `wlui-common`.

## Done

| Feature | Where |
|---|---|
| Glass panels: one see-through style with a hairline border, used by search, the clock flyout, clipboard history and the music card | `wlui-common::glass()` |
| Taskbar colour (neutral, accent, wallpaper, custom), strength and opacity | `scripts/wlui-tint` |
| Geist (interface) and JetBrains Mono (code) fonts, restored on uninstall | `scripts/install.sh` |
| Now playing chip (cover, title over artist, bars) and music card (shuffle, repeat, round play button) | `wlui-nowplaying` |
| Windows 11 style Start menu: search, Pinned / All apps, A–Z, footer with you, Settings, Lock and Power; Start button in a soft square | `cosmic-applet-power` |
| Synced lyrics behind the mic button, cached on disk | `wlui-nowplaying/src/lyrics.rs` (LRCLIB) |
| Identify song behind the sound wave button | `wlui-nowplaying` (SongRec on the host) |
| Search: calculator (`12 * 8 + 4`, Enter copies) and `> command` | `cosmic-panel-button/src/calc.rs`, `search.rs` |
| Working on the patch as normal code | `scripts/dev.sh` |

## Decisions

- **Stayed with the patch on cosmic-applets.** All applets share one libcosmic
  build, so the Flatpak builds once. `dev.sh` takes away the pain of editing a
  patch file.
- **Fonts are set for all of COSMIC**, through `com.system76.CosmicTk`. Setting
  them only inside the applets would need a font override on every widget.
- **Taskbar colour is a panel setting** (`background: Color(...)`), so COSMIC
  draws it and nothing has to run in the background. Run `wlui-tint` again after
  changing the wallpaper or accent colour.
- **Lyrics come from LRCLIB**, which is free and needs no account. Spotify's own
  lyrics need your login cookie and break its terms. The Flatpak gets
  `--share=network` for this and for cover art.
- **Song recognition uses SongRec's command line** instead of reimplementing
  Shazam's protocol. It listens to the default input: pick the "Monitor of …"
  source to identify what the PC plays.

## Next, in order

1. **Settings app** (`wlui-settings`, a libcosmic app). Pages from the design:
   Appearance, Taskbar, Start and search, Now playing, System monitor, Wallpaper,
   Shortcuts, About. Each control reads and writes one file in
   `~/.config/windows-like-ui/` (or calls `wlui-tint`). Rows with more options get
   a › that opens them inline; right-click shows Reset and Copy config key.
   Open it from Start and from a right-click on the taskbar.
2. **Wi-Fi + Bluetooth panel.** Extend the clock flyout: the Wi-Fi and Bluetooth
   tiles open lists (`nmcli -t dev wifi list`, `bluetoothctl devices Connected`,
   battery from `bluetoothctl info`). Connect, disconnect and a password field,
   nothing more.
3. **Software** (`wlui-software`). Installed: `flatpak list --app`,
   `apt-mark showmanual` that have a launcher, `snap list`, `~/Applications/*.AppImage`,
   launchers in `~/.local/share/applications`. Updates: `apt list --upgradable`,
   `flatpak remote-ls --updates`, `fwupdmgr get-updates`. Removing goes through
   `pkexec` (system) or `flatpak uninstall`. Packages Pop!_OS needs (anything
   `pop-desktop` depends on) show "Part of the system" and can't be removed.
4. **System monitor** in
   [PopOS_Cosmic-DE_System_Analysis](https://github.com/Casper-RS/PopOS_Cosmic-DE_System_Analysis):
   glass popup, temperatures from `/sys/class/hwmon` (already readable),
   drives from `lsblk -J`, mount and unmount with `udisksctl`.
5. **Lock screen restyle** with the same glass (clipboard and Start are done).
6. **Search, more modes**: units (`5 ft to cm`) with a small table of units,
   `@` for open windows (COSMIC's toplevel list the taskbar already has),
   `:` for emoji.
7. **Emoji picker** on `Super+.`: an overlay like clipboard history, reading the
   Unicode emoji list that ships with the runtime's fonts package.
8. **Jump lists**: recent items in the taskbar's right-click menu. Read them from
   what apps already store: `recently-used.xbel` (files), PyCharm's
   `recentProjects.xml`, hosts in `~/.ssh/config` for kitty.
9. **Progress and badges** on taskbar icons from the `com.canonical.Unity.LauncherEntry`
   D-Bus signal that Steam, Discord and file managers already send.
10. **Shortcuts overlay**: `Super+/` opens it (holding a key needs the compositor).
11. **Drop-down terminal**: kitty's own `kitten quick-access-terminal` on ``Super+` ``,
    no new code.
12. **First-run setup**: the Settings app's first launch, with the four steps from
    the design (layout, look, taskbar, extras incl. driftpaper).
13. **Game mode**: a flyout tile that turns on `gamemoded`, Do not disturb and
    MangoHud.

## Not planned here

These belong to COSMIC itself (the compositor or its own daemons), so the clean
way is to suggest them upstream rather than patch around them:
Alt+Tab previews, snap layouts on the maximize button, the workspace view,
the notification centre and the volume/brightness pop-ups. COSMIC's frosted
glass already gives them the matching look.
