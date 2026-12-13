# <img src="assets/logo.svg" width="48" alt="" align="center"> PopOS Windows-Like UI

A Windows-style taskbar for the COSMIC desktop on Pop!_OS, with a glass look: see-through panels, a taskbar tinted to your wallpaper, and Geist and JetBrains Mono as the fonts. Your theme, light/dark mode and accent color stay as they are.

All applets come in one Flatpak.

## What you get

- **Glass look**: the taskbar, Start, search, the clock flyout, clipboard history and the music card share one see-through glass style with a hairline border. Turn on **Frosted glass** in Settings → Appearance (COSMIC 1.3 or newer) to blur what shows through
- **Taskbar colour** with `wlui-tint`: `neutral`, `accent`, `wallpaper` (the main colour of your [driftpaper](https://github.com/Casper-RS/driftpaper) picture) or `custom '#e8a283'`, plus `strength 22` and `opacity 70`
- **Fonts**: Geist for the interface and JetBrains Mono for code, set for all COSMIC apps (your own fonts come back on uninstall)
- **Now playing** next to the tray: the song from Spotify, a browser or any player. Click it for a music card with the cover, a seek bar and the controls. The **mic** button shows synced lyrics (from [LRCLIB](https://lrclib.net), cached for offline use); the **sound wave** button identifies a song with [SongRec](https://github.com/marin-m/SongRec), which install.sh installs from Flathub
- **Search sums and commands**: type `12 * 8 + 4` and Enter copies the answer; type `> flatpak update` to run it in a terminal

- **One bottom taskbar** that hides until you hover the screen edge (right-click an app icon to switch auto-hide off), so windows use the whole screen
- **Start menu** in Windows 11 style: type to search your apps, your pinned apps in a grid with your most used apps below, an All apps list from A to Z (click a letter to jump), and you, Settings, Lock/Log out and Power at the bottom. The Start button shows the Pop!_OS logo, an app grid, or any icon from your theme (Windows-like UI Settings → Taskbar)
- **Search panel** on `Super+R`: a compact, high-contrast panel centered above the taskbar, with app results and your recent apps. Show a search box on the taskbar too, or leave it out (`--search box|shortcut`)
- **Taskbar** that shows window previews on hover, or the app name when it has no windows. Right-click an app for its **jump list**: recent projects in JetBrains IDEs, SSH hosts in terminals, recent folders in file managers and recent files elsewhere, each with a pin. Apps that report it (Steam, Discord, file copies) show an **unread count or a progress bar** on their icon
- **Keyboard layout** shown in two lines, like `EN` / `US`
- Panels slide up as they open, and the Now playing chip's bars bounce while music plays
- Clean tray like Windows: apps running in the background sit behind one ^ button that opens them in a glass grid (click opens the app, right-click its menu), plus battery (laptops only)
- **Windows-like UI Settings** (in your app list, or the Taskbar and Start settings button in Start): fonts, accent colour, frosted glass and corners; taskbar colour, auto-hide and which tray icons show; what Start and search show; lyrics and song recognition; the system monitor; updates and uninstall. Rows with › have more options, and right-click resets a setting or copies where it's stored
- **Software** (in your app list): Get apps searches Flathub, the Snap Store and Ubuntu at once, shows more about a result when you click it and installs with one click, or installs a downloaded .deb, .flatpak or AppImage; every installed app in one list, whether it came from Flatpak, apt, Snap, an AppImage or was unpacked into your home folder, with its size and Uninstall (with Undo). A Storage tab shows what takes the most space and where, and cleans up unused Flatpak runtimes and downloaded packages. Updates are grouped (gaming, drivers, desktop, apps, development, system, firmware) and include new releases of this project from GitHub; sources that could not be checked are listed; with Safe updates on, new major versions, games and drivers wait until you tick them, and Keep version holds an app where it is. When it needs your password it asks in its own window
- **Wi-Fi and Bluetooth** in one tray pill (both icons): switch each on or off, connect to networks (password right in the list), see the current connection's speed, ping and address; connected devices with battery, High quality or Calls + mic for headphones, and connect, disconnect or forget
- **System monitor**: the pulse icon in the tray opens CPU, GPU, memory and disk at a glance, with tabs for Performance (CPU per thread, GPU for NVIDIA and AMD, and memory, each folding open to a live graph), Storage (every drive, mount and unmount the ones that aren't; internal drives ask for your password right there) and Sensors (temperatures by processor, graphics, drives and mainboard, and fans)
- **Clock flyout**: click the clock for a calendar and your notifications. A thin strip right of it shows the desktop
- **Brightness**: a slider in quick settings that sets the real monitor backlight over DDC/CI (needs `ddcutil`), and `Super+PageUp` / `Super+PageDown` to change it by 10
- **Clipboard history** on `Super+V`: your last 25 copies (text and screenshots), pin the ones you want to keep
- **Search** finds apps, settings pages and folders, grouped so you can tell them apart; `Super+R` opens it on the monitor you're working on. It also does sums, unit conversions (`5 ft to cm`, `70 f in c`), emoji (`:` or `Super+.`), lists the shortcuts (`?` or `Super+/`), switches to an open window (`@`) and runs commands (`> …`)
- **Lock screen** (COSMIC 1.10 to 1.12): a big clock, then your picture, name and a pill password field with a round unlock button on a blurred glass card; network, keyboard layout and suspend in the corner; over your wallpaper with drifting sparks (matches [driftpaper](https://github.com/Casper-RS/driftpaper) if you use it)
- **Snapping like Windows**: windows snapped side by side touch (no gap), the taskbar turns solid while one is snapped (as it does for maximized windows), and after you snap a window to one half a glass picker offers your other windows for the other half (needs `wtype`: `sudo apt install wtype`)
- **First-run setup**: the first time Settings opens it walks you through layout, look, taskbar and extras (About → Run setup again)
- **Drop-down terminal** on ``Super+` ``: our own terminal in the same glass, dropping from the top centre with neon tabs. `+` or Ctrl+Shift+T opens a tab, Ctrl+Tab switches, Ctrl+Shift+W closes one; right-click copies the selection or pastes. Tabs keep running while it is hidden, and your shell runs on the host as usual. Click outside to hide
- **Fits any screen:** the search panel and clipboard history scale with the monitor, and window previews and the lock screen card stay within the screen
- Shortcuts: `Super+R` search, `Super+.` emoji, `Super+/` shortcuts, `Super+V` clipboard history, `Super+I` Settings, `Super+L` lock, `Super+Shift+L` log out, and ``Super+` `` for the drop-down terminal

## Screenshots

### Taskbar & Start button
<img width="258" height="59" alt="image" src="https://github.com/user-attachments/assets/11876eab-23ec-4859-a461-6aaf391b1cb6" />

<hr>

### Window previews on hover
<img width="2557" height="373" alt="Window previews on hover" src="https://github.com/user-attachments/assets/fdae5b7a-08b2-4b1a-8403-1a8fb27afc81" />

<hr>

### Start menu
<img width="387" height="445" alt="image" src="https://github.com/user-attachments/assets/0da5ec37-ef43-4f67-b963-5f7e61bd936e" />

<hr>

### All apps
<img width="387" height="445" alt="image" src="https://github.com/user-attachments/assets/defd89b9-de70-4621-af2e-2f4550a07c31" />

<hr>

### Search
<img width="444" height="620" alt="image" src="https://github.com/user-attachments/assets/8d27dace-7adc-46b3-82ea-728ca057aca1" />
<img width="439" height="350" alt="image" src="https://github.com/user-attachments/assets/a6b29457-14d6-41bf-b8cf-abcbe4bf296c" />


## Using it

- **Pin apps:** right-click an app in Start (Pinned or All apps) or in the searchbar to pin or unpin it. Until you pin something, Start shows the apps pinned to your taskbar.
- **Find an app:** open Start and start typing; Enter opens the first match.
- **Search:** press `Super+R` and type. Results are grouped into Apps, Settings and Folders; Enter opens the selected one (a settings page opens in COSMIC Settings, a folder in your file manager). Use the arrow keys to move, Esc or a click outside to close.
- **Clipboard history:** press `Super+V`, then click an item (or use the arrow keys and Enter) to paste it into the window you were in. Pin items to keep them after logging out; Delete removes the selected item. Copies that password managers mark as secret are never recorded, and the rest is kept in memory only.

## Install

```sh
git clone https://github.com/Casper-RS/PopOS_Windows_Like_UI.git
cd PopOS_Windows_Like_UI
./scripts/install.sh
```

Then log out and back in.

### Optional: only type a password once per boot

If your disk is encrypted, run this to log in automatically after the disk password:

```sh
./scripts/autologin.sh
```

It asks for your password once (sudo), then opens a dialog to remove the keyring password: type your current password and leave the new one empty, so Chrome and other apps stop asking for it. It refuses to run if the disk isn't encrypted. Undo with `./scripts/autologin.sh --undo`.

Keep your own fonts with `NO_FONTS=1 ./scripts/install.sh`. The taskbar takes its colour from your wallpaper (or accent colour) by default; change it any time with `wlui-tint`, e.g. `wlui-tint accent` or `wlui-tint opacity 85`.

Pick the search style with `--search box|shortcut`, for example `./scripts/install.sh --search shortcut`. Your choice is remembered for the next run, and everything adapts to the screen size, so it works on laptops too. Restart the panel (`pkill -f '^cosmic-notifications$'`, which brings the panel and notifications back together) or log out and in after changing it.

Brightness needs `sudo apt install ddcutil` plus access to the I2C devices: `echo 'KERNEL=="i2c-[0-9]*", TAG+="uaccess"' | sudo tee /etc/udev/rules.d/60-i2c-uaccess.rules`.

To build from source instead of downloading the release, run `./scripts/install.sh --build`.

The lock screen is a patched copy of COSMIC's `cosmic-greeter` installed in `~/.local/bin` (your login screen stays as it is). It's made for COSMIC 1.10 and skipped on other versions; skip it yourself with `NO_LOCKSCREEN=1 ./scripts/install.sh`. If it ever won't unlock, press `Ctrl+Alt+F3`, log in and run `rm ~/.local/bin/cosmic-greeter; pkill -x cosmic-greeter; loginctl unlock-sessions`.

## Developing

The applets are a patch on top of a pinned [cosmic-applets](https://github.com/pop-os/cosmic-applets). Work on it as normal code:

```sh
./scripts/dev.sh prepare   # checks out cosmic-applets in .build/ and applies the patch
./scripts/dev.sh check     # cargo check every applet the Flatpak builds
./scripts/dev.sh save      # writes your changes back into flatpak/patches/
```

Shared look and helpers live in the `wlui-common` crate. What's planned next, and how, is in [ROADMAP.md](ROADMAP.md).

## Uninstall

```sh
./scripts/uninstall.sh
```

This restores your previous panel and shortcuts.

## Credits

- Built on [COSMIC applets](https://github.com/pop-os/cosmic-applets) by System76; the drop-down terminal's terminal view comes from [COSMIC Terminal](https://github.com/pop-os/cosmic-term)
- Lyrics from [LRCLIB](https://lrclib.net), song recognition by [SongRec](https://github.com/marin-m/SongRec)
- Fonts: [Geist](https://github.com/vercel/geist-font) and [JetBrains Mono](https://github.com/JetBrains/JetBrainsMono), both under the SIL Open Font License
- [COSMIC Greeter](https://github.com/pop-os/cosmic-greeter) by System76 (lock screen)

Licensed under GPL-3.0.
