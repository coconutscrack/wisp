# Wisp v2 — Step-by-Step Migration Guide

A reference handbook for migrating Wisp to the v2 **Helix Leader-Key (`WhichKey`) + Single Focused Widget + Dynamic Popups** architecture—100% barless, keyboard-first (with natural mouse support), and OLED-native.

---

## Design Thesis

1. **Zero persistent bar:** Your screen stays 100% clean until you summon Wisp.
2. **OS Leader Key (`Super+,`):** Opens a compact, 1-column Helix-style `WhichKey` popup (~340–360px) in the bottom-right corner over your live workspace (no fullscreen blur or dim):
   - **Telemetry Bars header:** Clock, date, wattage (laptop) or `AC` (desktop—no uptime), plus visual micro-bars for `BAT · CPU · RAM · TMP` on laptops (auto-omitting `BAT` into 3 equal `CPU · RAM · TMP` bars on desktops via `Battery.isLaptopBattery`), and a Now Playing strip (`Space` plays/pauses, auto-hides when silent).
   - **Single-key chords (lowercase):** 1-column list showing keycap + Lucide icon + label + live status (`w` Wi-Fi, `b` Bluetooth, `e` Battery on laptops only, `p` Power, `t` Theme, `i` Wallpaper, `d` Todo, `n` Alerts, `m` Media, `s` Stats). Clicking any row opens the same widget.
   - **Instant toggles (`Shift+key` / right-click):** Toggle & close in two strokes (`W` Wi-Fi radio, `B` Bluetooth, `T` Dark ↔ Light theme, `N` DND)—no inline Shift badges, hinted cleanly in the footer.
   - **Focused widget modal (smart hybrid placement, clean over live apps—no blur or scrim):** Compact widgets (`Wi-Fi`, `Bluetooth`, `Battery`, `Power`, `Theme`, `Alerts`, `Media`, `Stats`) morph seamlessly **in-place bottom-right**; bigger content widgets (`Wallpaper`, `Todo`) open **centered** (~440px). Single `Esc` always closes everything; `Super+,` re-opens `WhichKeyMenu`.
3. **Dynamic Popups:** Standalone floating pills/modals that follow the focused monitor and appear over fullscreen apps:
   - App Launcher (`Super+Space`), Workspace indicator, Volume pill, Brightness pill, and Notification toasts.

---

## Core Architecture Rules

1. **One-way module imports (prevent circular dependencies):**
   - `StateStore` → `Theme` → `Colors` → UI components.
   - `qs.services` never imports `qs.config` (never read `Colors` inside `Theme`).
2. **Semantic tokens everywhere:**
   - Typography uses `Colors.text` / `Colors.textMuted`; tracks/containers use `Colors.surface` / `Colors.border`; active focus rings use `Colors.borderFocused`; selected rows use `Colors.selection`; hover fills use `Colors.surfaceHover`.
   - Shared spacing/radii live in `Config.layout`, popup geometry/timeouts in `Config.popup`, and leader menu / widget dimensions in `Config.menu`.
3. **Zero idle battery waste:**
   - Timers, clocks, and polling processes (`Time`, `SystemStats`, future `Authenticator` countdowns) bind `enabled` / `running` to `ShellState.overlayOpen` (or the specific widget being active) so idle draw stays flat.
4. **Type-safe state & explicit IPC signatures:**
   - Prefer QML `enum` over magic strings (`ShellState.Modal`, `ShellState.Widget`) with zero impossible state combinations.
   - Every function inside `IpcHandler` must declare explicit QML parameter and return types (`(): void`, `(id: string): void`), otherwise Quickshell skips it.
5. **No `sh -c` unless shell features are actually required:**
   - Pass direct `argv` arrays to `Quickshell.execDetached([...])` (one element per argument).

---

## Phase 1 — Foundation (State, Tokens, Theme, IPC, UI Primitives)

### 1.1 Cleanup & Performance — Done
- [x] Vulkan backend (`QSG_RHI_BACKEND=vulkan`) in `shell.qml` for smooth 120Hz rendering.
- [x] Removed unused fullscreen `MultiEffect` in `surfaces/Frame.qml` and `layer.samples: 4` in `components/overlay/Card.qml`.
- [x] Paused `SystemClock` in `services/Time.qml` when overlay is closed.
- [x] Added `.qmlls.ini` at repo root for Helix LSP support.
- [x] Fixed null/edge guards in `services/BluetoothService.qml`, `services/Battery.qml`, `components/overlay/PowerExpanded.qml`, `components/overlay/WifiExpanded.qml`, and `components/overlay/BatteryExpanded.qml`.

### 1.2 Persistent Store & Layout Tokens — Done
- [x] `services/StateStore.qml` (`Singleton` + `FileView` + `JsonAdapter` at `Quickshell.statePath("state.json")` with `blockLoading: true`, `atomicWrites: true`, `watchChanges: true`, `onFileChanged: reload()`, `onAdapterUpdated: writeAdapter()`, and `onLoadFailed` seeding `FileNotFound`).
- [x] `config/LayoutConfig.qml` and `config/PopupConfig.qml` registered on `config/Config.qml`.
- [x] Replaced `config/BentoConfig.qml` with `config/MenuConfig.qml` (exposed as `Config.menu` on `Config.qml`) holding `menuWidth`, `widgetWidth`, `centeredWidth`, and `columns`.
- [x] Flipped `PopupConfig.sliderWidth` / `sliderHeight` to horizontal dimensions (`240` × `40`) and added `trackHeight: 8` for the bottom-center slider HUD.

### 1.3 Reactive Theme Engine — Done
- [x] `services/Theme.qml` with `vesper-oled` (`#000000`), `vesper-dark` (`#101010`), and `vesper-light` (`#F5EFE6`), plus `currentId`, `current`, `isDark`, `themeIds`, `setTheme(id)`, `toggleMode()`.
- [x] `config/Colors.qml` refactored into a `readonly` reactive facade over `Theme.current.palette`; deleted `config/Colors1.qml`.
- [x] `syncSystem()` wired to `onCurrentChanged` + `Component.onCompleted`:
  - Hyprland borders via `hyprctl eval` (`hl.config`).
  - GTK/XDG portal scheme via `gsettings set org.gnome.desktop.interface color-scheme`.
  - `hyprlock` variables written to `~/.config/hypr/wisp-theme.conf` (write-only `FileView` with `preload: false`, `atomicWrites: true`) and sourced in `~/.config/hypr/hyprlock.conf`.

### 1.4 Central Modal State & IPC — Done (`services/ShellState.qml`)
- [x] Created `enum Modal` and `enum Widget` + `activeModal` / `activeWidget`.
- [x] Refined enums (`Modal { Closed, Overlay, Launcher }`, `Widget { Menu, Wifi, Bluetooth, Power, Battery, Theme, Wallpaper, Alerts, Media, Stats, Volume, Brightness, Clock, Todo }`).
- [x] Derived `readonly property bool` getters (`overlayOpen`, `menuOpen`, `widgetOpen`, `launcherOpen`, `centeredWidget`) and methods (`toggle`, `openWidget`, `close`, `widgetMap`).
- [x] Moved `GlobalShortcut`s (`toggle-overlay`, `toggle-launcher`) into `ShellState.qml` and added typed `IpcHandler` (`target: "wisp"`).
- [x] Migrated callers off `OverlayStatus` / `AppLauncherStatus`, deleted both files, and verified all 7 IPC commands live.

### 1.5 Shared UI Primitives (`components/ui/`) — Done
Build four small reusable building blocks so Phases 2–6 stay consistent and DRY:
- [x] **`components/ui/PopupSurface.qml`** — `Rectangle` with `Colors.background`, `Config.layout.borderWidth` (`Colors.border`), `Config.layout.radiusOuter`, `Config.layout.padding`, and `default property alias content` (instant/snappy, no open/close animation).
- [x] **`components/ui/KeyList.qml`** — reusable `ListView` supporting `J`/`K`/`Down`/`Up`, wrapping, mouse hover + click selection, consistent `Colors.selection` highlight pill (`Config.layout.radiusInner`, `Config.layout.rowHeight`), `activated(index: int)` signal, and empty-state placeholder label.
- [x] **`components/ui/TextField.qml`** — shared pill `TextInput` (`Colors.surface`, `Colors.border` / `Colors.borderFocused`, `Colors.text` + `Colors.textMuted` placeholder, optional leading icon, password echo mode) reused by App Launcher, Wi-Fi PSK, and Todo quick-add.
- [x] **`components/ui/WidgetShell.qml`** — standard wrapper for every focused widget modal (title header + optional right status/action chip + `default property alias content` body + bottom hotkey hint bar driven by a `hints` array, plus `Esc` wired to `ShellState.close()`).

---

## Phase 2 — Remove Frame Panels & Migrate to Dynamic Popups — Done

Goal: Replace the permanent edge-anchored `Frame` window with lightweight, standalone floating popups that render over fullscreen apps (`WlrLayershell.layer: WlrLayer.Overlay`). HUD popups (`SliderPopup`, `WorkspacePopup`) mount per-screen via `Variants`, while interactive modals (`LauncherModal`, `Overlay`) mount on the focused monitor only.

### 2.1 Build Standalone Popups (`surfaces/popups/`) — Done
- [x] **Workspace Indicator (`surfaces/popups/WorkspacePopup.qml`):** Top-center click-through pill (`anchors { top: true; left: true; right: true }`, `margins.top: Config.popup.margin`, `implicitHeight: Config.popup.pillHeight`), showing occupied + focused workspaces (`ws.id > 0 && (ws.focused || ws.toplevels.values.length > 0)`) sorted by ID in concentric `radiusInner: 8` pills, opening on `FocusedWorkspace.onWsIdChanged` and auto-hiding after `Config.popup.timeout`.
- [x] **Volume & Brightness HUD (`surfaces/popups/SliderPopup.qml` + `components/ui/SliderRow.qml`):**
  - Added reactive `readonly property string icon` (Lucide) to `services/Audio.qml` and `services/Backlight.qml`, plus `config/Icons.qml`.
  - `SliderRow.qml` is a display-only `RowLayout` (`icon`, `iconColor`, `fillColor`, `value`, `label`, `TextMetrics` for `"100%"`, `Colors.surface` track + clamped `0..1` fill `Rectangle`).
  - `SliderPopup.qml` is a unified bottom-center click-through `PanelWindow` (`mask: Region {}`, `anchors.bottom: true`, `margins.bottom: Config.popup.margin`, `sliderWidth × pillHeight`, macOS-style non-interactive HUD) using `enum Kind { Volume, Brightness }` + `sources[kind]` → `current`, switching on `Audio.volumeKeyPressed` / `Backlight.brightnessKeyPressed` and auto-hiding after `Config.popup.timeout`.
- [x] **App Launcher Modal (`surfaces/popups/LauncherModal.qml`):** Upper-center clean-float modal (zero dimmed backdrop, top-pinned at `parent.height * 0.22` so the search bar never shifts vertically, dynamic `WlrKeyboardFocus.Exclusive` when visible, fullscreen transparent click-outside `MouseArea`, `visible: ShellState.launcherOpen`, built on `WidgetShell` with flat `TextField` + result-count pill and monogram squircle badges).

### 2.2 Polish App Launcher Logic — Done
- [x] Clears query, resets `currentIndex = 0`, and calls `searchField.focusInput()` every time `visible` flips `true`.
- [x] Replaced `ScriptModel` with a plain reactive JS array `filteredApps` and `launch(app)` via `TextField.onAccepted` / `Enter` / mouse click, guarding against 0 results.
- [x] Handles `app.runInTerminal` entries by launching `["kitty", "-e", ...app.command]` via `Quickshell.execDetached`.
- [x] Supports `Tab`/`Down` & `Shift+Tab`/`Up` wrapping navigation without stealing typing keys, with leading letter badge aligned to the search icon.

### 2.3 Retire Legacy Frame Files — Done
- [x] Simplified `surfaces/ShellWrapper.qml` to mount active-monitor modals (`Overlay`, `LauncherModal`) on the outer `Scope` and per-screen HUD popups (`SliderPopup`, `WorkspacePopup`) inside `Variants`.
- [x] Deleted `surfaces/Frame.qml`, `surfaces/Spacer.qml`, `components/frame/`, `legacy/`, and unused v1 frame configs (`FrameConfig`, `WorkspacesConfig`, `ClockConfig`, `VolumeControlsConfig`, `AnimsConfig`).
- [x] **Verified:** Volume, Brightness, Workspace, and App Launcher all live with zero Quickshell warnings.

---

## Phase 3 — Helix Leader-Key Menu & Focused Widget Host (In Progress)

Goal: Replace the v1 `Carousel` with the **Helix `WhichKey` leader menu** (bottom-right popup over your live workspace) + **smart hybrid `WidgetHost`** (`Loader`) for whichever single widget you jump to.

- [x] Build **`services/SystemStats.qml`** reading `/proc/stat`, `/proc/meminfo`, and dynamically discovered CPU thermal zone (`/sys/class/thermal/`) on a 2s `Timer` running **only** while `ShellState.overlayOpen` is true.
- [x] Build **`surfaces/WhichKeyMenu.qml`** (visible when `ShellState.menuOpen`, 1-column `340px`, anchored bottom-right with `Config.popup.margin`):
  - **Telemetry Bars header:** Clock + date + wattage (`Battery.isLaptopBattery`) or `AC` (desktop, no uptime), plus a reactive `RowLayout` of micro-bars (`BAT · CPU · RAM · TMP` on laptops; `BAT` omitted → 3 equal `CPU · RAM · TMP` bars on desktops).
  - **Now Playing strip** (`Quickshell.Services.Mpris`): shows track/artist when active, auto-hides when silent; `Space` toggles play/pause right from the menu.
  - **Data-driven 1-column keymap list:** Driven by a declarative array of `{ key, label, icon, status, widget, quickAction }` entries (auto-omitting `e` Battery on desktops), displaying keycap + Lucide icon + label + full live status with no Shift badges.
    - Pressing a lowercase key (`w`, `b`, `e`, `p`, `t`, `i`, `d`, `n`, `m`, `s`) calls `ShellState.openWidget(entry.widget)`.
    - Pressing `Shift+key` (`W`, `B`, `T`, `N`) or right-clicking a toggleable row runs `entry.quickAction()` and calls `ShellState.close()`.
    - Clicking any row with the mouse calls `ShellState.openWidget(entry.widget)`.
    - `Esc` always calls `ShellState.close()`.
  - **Footer hint line:** Shows `⇧key toggle` + `Esc close`.
- [x] Build **`surfaces/WidgetHost.qml`** & update **`surfaces/Overlay.qml`** (visible when `ShellState.widgetOpen`, clean over live apps with no fullscreen blur/scrim; dynamic `WlrKeyboardFocus.Exclusive` + fullscreen transparent click-outside `MouseArea`):
  - Smart hybrid anchoring: compact widgets (`Wifi`, `Bluetooth`, `Battery`, `Power`, `Theme`, `Alerts`, `Media`, `Stats`) morph **in-place bottom-right** (`380px`); big content widgets (`Wallpaper`, `Todo`) open **centered** (`440px`).
  - `Loader` mapping `ShellState.activeWidget` to its widget component in `components/widgets/` wrapped in `WidgetShell`.
  - Pressing `Esc` calls `ShellState.close()` (while allowing inline fields like Wi-Fi PSK to handle `Esc` first); `Super+,` returns to `WhichKeyMenu`.
- [ ] Migrate & polish existing widgets into `components/widgets/` onto `WidgetShell` + `KeyList` + mouse clicks:
  - [x] **Wi-Fi (`components/widgets/WifiWidget.qml`, `w` / `W` toggle radio)** — connected card + disconnect, live scan, pure-QML `SignalBars`, inline PSK drawer (WPA/WPA2/WPA3 `Sae`), `x` forget, `d` disconnect, `t` / clickable chip radio toggle.
  - [ ] **Bluetooth (`components/widgets/BluetoothWidget.qml`, `b` / `B` toggle adapter)** — reference `components/overlay/BluetoothExpanded.qml`.
  - [ ] **Battery (`components/widgets/BatteryWidget.qml`, `e`)** — reference `components/overlay/BatteryExpanded.qml`.
  - [ ] **Power (`components/widgets/PowerWidget.qml`, `p`)** — reference `components/overlay/PowerExpanded.qml`.
  - [ ] **Media (`components/widgets/MediaWidget.qml`, `m` / `Space` play-pause)** — full MPRIS controls + optional mouse-draggable Volume & Brightness sliders.
  - [ ] **System Stats (`components/widgets/StatsWidget.qml`, `s`)** — detailed CPU, RAM, temp, and uptime view backed by `SystemStats` and `Time`.
- [x] Deleted retired v1 `Carousel.qml`, `Card.qml`, `*Neutral.qml`, `*Card.qml`, `WifiExpanded.qml`, and redundant `*CardConfig.qml` files *(keeping only `BluetoothExpanded.qml`, `BatteryExpanded.qml`, and `PowerExpanded.qml` in `components/overlay/` until their Phase 3 migrations finish)*.

---

## Phase 4 — Theme Switcher (`t` / `T`) & Wallpaper Switcher (`i`)

- [ ] **Theme Switcher (`t` opens picker · `T` instant OLED ↔ Light flip):**
  - [ ] `components/widgets/ThemeWidget.qml` inside `WidgetShell` using `KeyList` over `Theme.themeIds`, displaying each theme's name, mode badge, and 3 color dots; `Enter`/click calls `Theme.setTheme(id)`.
  - [x] Registered `{ key: "t", widget: ShellState.Widget.Theme, quickAction: () => Theme.toggleMode() }` in `WhichKeyMenu`.
- [ ] **Wallpaper Switcher (`i` opens thumbnail grid):**
  - [ ] Create `services/Wallpaper.qml` scanning your wallpaper directory (`Process` running `find`/`ls` filtered to `.png/.jpg/.jpeg/.webp`) and applying selections with `Quickshell.execDetached(["awww", "img", path, "--transition-type", ...])`.
  - [ ] Save selected path to `StateStore.wallpaper` and restore on startup if desired.
  - [ ] `components/widgets/WallpaperWidget.qml` inside `WidgetShell` rendering a keyboard (`h/j/k/l`) + mouse thumbnail `GridView` with `Image { asynchronous: true; sourceSize.width: 240; fillMode: Image.PreserveAspectCrop }`.
  - [ ] *(Optional future)* Add `syncThemeWallpaper` toggle to `StateStore` and `Theme.qml` if you later want themes to swap wallpapers automatically.

---

## Phase 5 — Notification System (`n` / `N`)

- [ ] Stop/disable `dunst` (remove from Hyprland autostart if present) so Wisp claims `org.freedesktop.Notifications` on D-Bus.
- [ ] Create `services/Notifications.qml` wrapping `NotificationServer` (`Quickshell.Services.Notifications`):
  - [ ] Keep incoming notifications alive (`notification.tracked = true`), maintain active toasts + history list.
  - [ ] Per-notification auto-dismiss timers (skip auto-dismiss for `NotificationUrgency.Critical`), action invocation, and DND gating via `StateStore.dnd`.
- [ ] Build **Notification Toasts (`surfaces/popups/NotificationPopups.qml`):** top-right floating stack using `PopupSurface`, suppressed while `StateStore.dnd` is true (optionally still allowing `Critical`), click to dismiss or invoke actions.
- [ ] Build **`components/widgets/AlertsWidget.qml`** (`n` opens history · `N` instant toggles DND): scrollable `KeyList` with per-item dismiss (`x`) and clear-all (`X`).

---

## Phase 6 — Rich Todo App (`d`)

- [ ] Create `services/Todos.qml` backed by `Quickshell.dataPath("todos.json")` using `FileView` + manual `JSON.parse()` / `JSON.stringify(data, null, 2)` + `setText()` (inside `try/catch`, always reassigning array references so QML bindings update).
- [ ] Task schema: `id`, `title`, `done`, `category`, `priority` (`"low" | "medium" | "high"`), `dueDate` (optional ISO date), `createdAt`.
- [ ] Build **`components/widgets/TodoWidget.qml`** inside `WidgetShell` (`KeyList` + `TextField`):
  - [ ] Filter by status or category (`Tab` / filter pills) and sort by priority / due date.
  - [ ] `J`/`K` navigate, `Space`/`Enter` toggle done, `a` inline quick-add (parsing `#category`, `!high`/`!med`/`!low`, `@today`/`@tomorrow`), `e` edit, `x` delete / `X` clear completed.
  - [ ] Optional `Shift+D` chord in `WhichKeyMenu` to open Todo directly in quick-add input mode!

---

## Phase 7 — Far Future: Desktop 2FA / Auth Codes (`2` or `k`)

- [ ] Pick an encrypted TOTP secret backend (`pass-otp`, `keepassxc-cli`, `rbw`, or encrypted vault + `oathtool`—never plaintext seeds in JSON).
- [ ] Create `services/Authenticator.qml` computing 6-digit TOTP codes + 30s countdown **only while active**.
- [ ] Build **`components/widgets/AuthWidget.qml`** inside `WidgetShell`: live 30s progress bar, `Enter`/click copies code via `wl-copy` and closes Wisp.

---

## Final Polish
- [x] Update `README.md` with the Helix leader-key shell architecture, keymap table, and IPC commands (`qs -c ~/Projects/wisp ipc call wisp ...`).
- [ ] Add screenshots/GIFs to `README.md` once remaining Phase 3–6 widgets land.
