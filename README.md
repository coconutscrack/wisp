# Wisp

A 100% barless, keyboard-first, OLED-native desktop shell for [Hyprland](https://hyprland.org), built with [Quickshell](https://quickshell.org) (Qt 6 QML / Vulkan).

Your screen stays completely clear until you summon Wisp. Instead of a persistent top bar, Wisp combines a **Helix-style OS leader key (`Super+,`)** with **standalone dynamic popups** that float over fullscreen apps.

## Architecture

### 1. OS Leader Key (`Super+,`) — `WhichKeyMenu` + `WidgetHost`

Pressing `Super+,` opens a compact, 1-column Helix-style leader menu in the bottom-right corner directly over your live workspace (no fullscreen blur or dim):

- **Telemetry header**: Clock, date, live wattage (laptops) or `AC` (desktops), reactive micro-bars (`BAT · CPU · RAM · TMP` on laptops; `CPU · RAM · TMP` on desktops), and a Now Playing strip (`Space` plays/pauses, auto-hides when silent).
- **Single-key chords (lowercase / left-click)**: Jump straight into a single focused widget.
- **Instant toggles (`Shift+key` / right-click)**: Run a quick action and close immediately (`W` Wi-Fi radio, `B` Bluetooth, `T` Dark ↔ Light theme, `N` DND).
- **Smart hybrid widget placement**: Compact control widgets morph in-place in the bottom-right corner; larger content widgets (`Wallpaper`, `Todo`) open centered.
- **`Esc`** closes the overlay (or dismisses an inline input like the Wi-Fi password drawer first). **`Super+,`** while inside a widget jumps back to the leader menu; pressing it on the leader menu closes it.

### 2. Dynamic Popups

Lightweight floating surfaces on `WlrLayer.Overlay` that follow the focused monitor and render over fullscreen windows:

- **App Launcher (`Super+Space`)**: Upper-center floating command palette with fuzzy search (`fuzzysort`), monogram squircle badges, keyboard (`↑`/`↓`, `Tab`/`Shift+Tab`, `↵`, `Esc`) and mouse navigation, and terminal app launching via `kitty -e`.
- **Workspace Indicator**: Top-center click-through pill showing occupied and focused workspaces on workspace switch (2s auto-hide, per-screen).
- **Volume & Brightness HUD (`SliderPopup`)**: Unified bottom-center click-through horizontal slider pill shared by volume and brightness keys (2s auto-hide, per-screen).

### 3. Reactive Theme Engine

`services/Theme.qml` provides semantic palettes (`vesper-oled`, `vesper-dark`, `vesper-light`) exposed through `config/Colors.qml` and persisted in `StateStore`. Switching themes syncs across:

- Wisp surfaces and tokens
- Hyprland borders (`hyprctl eval`)
- GTK / XDG desktop portal color scheme (`gsettings`)
- `hyprlock` variables (`~/.config/hypr/wisp-theme.conf`)

## What works so far

- **Dynamic Popups**: App Launcher (`LauncherModal`), Workspace HUD (`WorkspacePopup`), and unified Volume/Brightness HUD (`SliderPopup`).
- **Leader Menu (`WhichKeyMenu`)**: Telemetry bars (`SystemStats`, `Battery`, `Time`), live MPRIS Now Playing strip, all 10 chord entries, `Shift+key` / right-click quick toggles, and mouse navigation.
- **Wi-Fi Widget (`w` / `W`)**: Live scanning, pinned connected network card with disconnect action, sorted available networks with signal bars and security badges, inline password drawer for WPA/WPA2/WPA3 (`Sae`), forget (`x`), disconnect (`d`), and radio toggle (`t` or clickable header chip).
- **Theme & State Persistence**: `StateStore` (`JsonAdapter` at `Quickshell.statePath("state.json")`), reactive `Theme` engine, and zero-idle polling (`Time` and `SystemStats` pause whenever the overlay is closed).

## Leader Keymap (`Super+,`)

| Key | Widget | `Shift+key` / Right-click | Status |
| --- | --- | --- | --- |
| `w` | Wi-Fi | Toggle Wi-Fi radio | Implemented |
| `b` | Bluetooth | Toggle Bluetooth adapter | Planned |
| `e` | Battery *(laptops only)* | — | Planned |
| `p` | Power | — | Planned |
| `t` | Theme | Toggle OLED ↔ Light | Planned *(quick toggle works)* |
| `i` | Wallpaper | — | Planned |
| `d` | Todo | — | Planned |
| `n` | Alerts / Notifications | Toggle Do Not Disturb | Planned *(quick toggle works)* |
| `m` | Media | `Space` in menu plays/pauses | Planned *(menu strip works)* |
| `s` | System Stats | — | Planned *(header telemetry works)* |

## Roadmap

See [MIGRATION.md](./MIGRATION.md) for the full roadmap and build checklist:

- **Phase 3 (in progress)**: `BluetoothWidget`, `BatteryWidget`, `PowerWidget`, `MediaWidget`, `StatsWidget`.
- **Phase 4**: `ThemeWidget` picker and `WallpaperWidget` thumbnail grid (`awww img`).
- **Phase 5**: Native `NotificationServer` toasts (`NotificationPopups`) and `AlertsWidget` history.
- **Phase 6**: Persistent `TodoWidget` with categories, priorities, and inline quick-add.

## IPC Commands

Control Wisp directly from scripts or Hyprland bindings via `qs ipc`:

```bash
qs -c ~/Projects/wisp ipc call wisp toggleOverlay
qs -c ~/Projects/wisp ipc call wisp toggleLauncher
qs -c ~/Projects/wisp ipc call wisp openWidget wifi
qs -c ~/Projects/wisp ipc call wisp close
qs -c ~/Projects/wisp ipc call wisp toggleTheme
qs -c ~/Projects/wisp ipc call wisp setTheme vesper-oled
qs -c ~/Projects/wisp ipc call wisp toggleDnd
```

## Requirements

- Hyprland
- Quickshell (Qt 6, Vulkan RHI)
- PipeWire (volume)
- `brightnessctl` (brightness)
- NetworkManager (Wi-Fi)
- BlueZ (Bluetooth)
- UPower & `power-profiles-daemon` (battery)
- `kitty` (launching `Terminal=true` desktop entries)
- Fonts: **JetBrains Mono** and **Lucide**

### Hyprland setup

- **Global shortcuts**: Bind keys using the `global` dispatcher to:
  - `quickshell:toggle-overlay` (recommended: `Super+,`)
  - `quickshell:toggle-launcher` (recommended: `Super+Space`)
  - `quickshell:raise-volume`, `quickshell:lower-volume`, `quickshell:mute`
  - `quickshell:brightness-up`, `quickshell:brightness-down`
- **Layer animations**: Standard Hyprland layer `fade` animations work cleanly with Wisp's layer namespaces (`wisp-overlay`, `wisp-launcher`, `wisp-slider`, `wisp-workspace`). No fullscreen blur rules are needed.
- **Brightness minimum**: Keep `config/BrightnessControlsConfig.qml` (`minBrightness`) in sync with your `brightnessctl -n` Hyprland bind.

## Running

```bash
qs -c ~/Projects/wisp
qs log -c ~/Projects/wisp
```

## Project Layout

- `shell.qml`: Entry point (sets `QSG_RHI_BACKEND=vulkan` and mounts `ShellWrapper`).
- `surfaces/`: Wayland layer-shell windows and modal hosts.
  - `ShellWrapper.qml`: Mounts active-monitor modals (`Overlay`, `LauncherModal`) and per-screen HUD popups (`SliderPopup`, `WorkspacePopup`).
  - `Overlay.qml`: Fullscreen transparent click-outside backdrop + dynamic exclusive keyboard focus hosting `WhichKeyMenu` and `WidgetHost`.
  - `WhichKeyMenu.qml`: 1-column Helix leader menu with telemetry bars and MPRIS Now Playing strip.
  - `WidgetHost.qml`: Dynamic `Loader` switching between focused widgets.
  - `popups/`: `LauncherModal.qml`, `SliderPopup.qml`, `WorkspacePopup.qml`.
- `components/`:
  - `ui/`: Domain-agnostic primitives (`PopupSurface`, `WidgetShell`, `KeyList`, `TextField`, `SliderRow`).
  - `widgets/`: Focused v2 widgets (`WifiWidget`, with more Phase 3–6 widgets coming).
  - `overlay/`: Remaining v1 `*Expanded.qml` files kept temporarily as logic references until migrated (`BluetoothExpanded`, `BatteryExpanded`, `PowerExpanded`).
- `services/`: Singleton data and system integrations (`ShellState`, `StateStore`, `Theme`, `SystemStats`, `Time`, `FocusedWorkspace`, `Audio`, `Backlight`, `Battery`, `Wifi`, `BluetoothService`, `Power`).
- `config/`: Design tokens (`Colors`, `Fonts`, `Icons`, `Config`, `LayoutConfig`, `PopupConfig`, `MenuConfig`, `BrightnessControlsConfig`).
- `utils/`: `fuzzysort.mjs` for launcher fuzzy matching.
