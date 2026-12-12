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
| System monitor: CPU per thread, GPU (NVML or amdgpu), memory with 60 s graphs; drives with mount and unmount; temperatures and fans | `wlui-sysmon` |
| Wi-Fi and Bluetooth in one tray button: networks with password, current connection details, devices with battery, audio profile, connect, disconnect, forget | `wlui-network` (nmcli, bluetoothctl, pactl) |
| Settings app: Appearance, Taskbar, Start and search, Now playing, System monitor, Wallpaper, Shortcuts, About; › advanced options inline, right-click Reset / Copy config key | `wlui-settings` |
| Software: installed apps from Flatpak, apt, Snap, AppImage and home-folder installs with size, Uninstall and Undo; unused runtimes; updates (apt via pkexec, Flatpak, Snap, fwupd) and nightly Flatpak updates | `wlui-software` |
| Search: unit conversions (`5 ft to cm`), `:` emoji grid (Super+.), `?` shortcuts list (Super+/); drop-down terminal on Super+` with kitty 0.42+ | `cosmic-panel-button`, install.sh |
| Software: own password sheet (sudo, no separate prompt), Storage tab, categorised updates with Safe updates and Keep version | `wlui-software` |
| Lock screen for COSMIC 1.10, 1.11 and 1.12 | `lockscreen/`, CI matrix |
| Own tray: every background app behind one ^ button in a glass grid (COSMIC's status area, patched) instead of Status Hub; higher-contrast glass; Get apps in Software; Game mode tile; settings with aligned controls, segmented switches, page cards | `cosmic-applet-status-area`, `wlui-*` |
| Popups fade (and overlay panels slide) in and out with shared timings; Start, tray and keyboard popups fade | `wlui-common::anim` |
| Drop-down terminal (Super+`): our own app in the glass, neon tabs, + button, hint bar, slides in and out; terminal view from COSMIC Terminal | `wlui-terminal` |
| Lock screen in the shared glass: big clock, avatar, pill password field with a round unlock button, network/layout/suspend | `lockscreen/` |
| Search: `@` lists open windows and switches to one | `cosmic-panel-button` |
| Jump lists: recent projects (JetBrains), SSH hosts (terminals), recent folders (file managers) and files; pin any of them | `cosmic-app-list/src/jumplist.rs` |
| Unread counts and progress on taskbar icons (Unity LauncherEntry) | `cosmic-app-list/src/badges.rs` |
| First-run setup in Settings: layout, look, taskbar, extras | `wlui-settings/src/firstrun.rs` |
| Mounting internal drives asks for the password in the system monitor's own sheet | `wlui-sysmon` |
| Snapping: no gap between snapped windows, solid taskbar while a window is snapped (patched cosmic-panel), suggestions for the other half (wtype) | install.sh, `panel/`, `cosmic-app-list/src/snap.rs` |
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

Everything planned so far is built. Ideas for later:

1. **Snap layouts on the maximize button** (the design's hover menu) need the
   compositor; snap suggestions after snapping are done from the taskbar instead.
2. **Recently closed browser tabs** in Firefox's jump list (its session file is
   compressed with mozlz4).

## Not planned here

These belong to COSMIC itself (the compositor or its own daemons), so the clean
way is to suggest them upstream rather than patch around them:
Alt+Tab previews, snap layouts on the maximize button, the workspace view,
the notification centre and the volume/brightness pop-ups. COSMIC's frosted
glass already gives them the matching look.
