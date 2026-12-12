# Changelog

Versions are git tags (`git tag -l 'v*'`); one point release per verified iteration, and
versions are never skipped. Latest: **v0.13.4**.

Older milestone numbers were internal; v0.9.0 was the first tagged baseline.

## Version history

### v0.13.4 — Wi-Fi hotspot and empty-page layout

- ~~No hotspot control in the Wi-Fi page~~ — the page now has the stock network applet's
  **Hotspot** toggle. It uses plasma-nm's own `PlasmaNM.Handler`, so the hotspot name,
  password and connection handling are exactly the stock applet's.
- ~~Empty pages pushed their header down and their footer up~~ — every detail page now
  keeps its header and footer fixed while the placeholder stays centered.

### v0.13.3 — Disks & Devices

- ~~The Devices pill stayed disabled and the page was empty~~ — the backend now reads the
  public Plasma5Support `hotplug` + `soliddevice` data engines, so attached USB drives and
  other removable media are listed with their mount state and free space.
- ~~The Devices gear opened an empty System Settings page~~ — it now opens
  **Device Auto-Mount** (`kcm_device_automounter`), the same page the stock devicenotifier
  uses.

### v0.13.2 — Audio pickers and footer visibility

- ~~The speaker/mic device list stays open after the applet closes~~ — the lists now
  collapse with the popup, so reopening starts shut.
- ~~Selecting another device leaves the old default highlighted~~ — the active flag moves
  immediately, then the list is re-read from `pactl`.
- ~~No shortcut to the system sound settings~~ — a gear button at the right of the volume
  percentage closes the popup and opens `kcm_pulseaudio`.
- ~~Hiding Tray & Background Apps also hides Notifications~~ — the two footer entries now
  have separate visibility settings; hiding an open page falls back to the main page.

### v0.13.1 — Speed graph visible by default

- ~~Job speed graph requires a Details click~~ — it now starts expanded in toasts and
  history rows; the Details button still collapses it.

### v0.13.0 — Job progress and toast tooltips

- ~~No file-transfer progress in notifications~~ — toasts and history rows now render the
  stock job footer: progress bar/percentage, speed graph, Pause/Resume, Cancel and
  Open/Open Containing Folder.
- ~~Toast header tooltips clipped at the top edge~~ — real `ToolTip` children now open
  below their buttons.
- Running-job popups follow the stock permanent-job-popup setting.

### v0.12.9 — Keyboard layout

- ~~No keyboard-layout indicator~~ — stock `KeyboardLayout` module available as both a
  panel icon and a popup pill, with independent visibility settings.
- ~~Layout switching needed a custom menu~~ — clicking either place opens the native
  layout menu (left or right click on the panel icon); the wheel switches layouts.
- Panel hover feeds the layout's long name into the applet tooltip; display styles 0/1/2
  match the stock applet.

### v0.12.8 — Stock-style notification popups

- ~~First toast missing after a fresh session~~ — fresh `NotificationPopup` window per
  row via an `Instantiator`, matching the stock architecture.
- ~~Shared pre-created toast dialog~~ — one borderless window per notification, stacked
  bottom-right with the stock 2 px timeout bar and hover pause.
- ~~Plain toast content~~ — app icon/origin, relative age, configure/minimize/close,
  summary, rich-text body, artwork, actions, left-click default action and middle-click
  close.

### v0.12.7 — Event-driven tray

- ~~Tray icon updates lagged behind the stock tray~~ — live `StatusNotifierModel`
  bridge; no polling for SNI items.
- ~~Charging battery icon lost its bolt~~ — battery icons are no longer masked.
- ~~No stock press-bounce or menu-only click fallback~~ — both added to panel icons,
  Tray page rows and SNI pills.
- ~~Resident tray-watch daemon~~ — retired; background apps use `qs.sh bgpoll` on a slow
  timer, with the old `traypoll` path kept as a fallback.

### v0.12.6 — Toast row layout

- ~~Overlapping toast rows~~ — full-width content, boxed rows, no overlap.

### v0.12.5 — Panel tray icon polish

- ~~Small tray glyphs and slow updates~~ — full-size artwork fills the tile and polling is
  faster. The polling part is superseded by v0.12.7's event-driven model.

### v0.12.4 — Panel tray icon polish

- ~~Tray icons on the wrong side / inconsistent size~~ — moved left of the applet icons,
  unified size, per-icon show/hide config in the Panel Icons tab.

### v0.12.3 — History action semantics

- ~~History action buttons closed/reopened at the wrong time~~ — they now follow the stock
  applet's `InvokeBehavior.Close` semantics.

### v0.12.2 — Tray poll lifetime

- ~~Panel tray icons stopped updating when the popup closed~~ — the poll keeps running for
  panel icons.

### v0.12.1 — Toast load fixes

- ~~Toast dialog failed to load~~ — fixed the `Connections` child in the dialog and the
  missing `Plasmoid` import.

### v0.12.0 — System tray and notifications series

- First tray/background-apps page, per-app panel tray icons with activate/context-menu,
  and notification toasts/history.

### v0.11.5 — M11.5

- Tray pills update in place; the poll signature includes the icon so layouts such as
  IBus repaint correctly.

### v0.11.4 — M11.4

- Pixmap SNI icons are rendered to the PNG cache when `IconName` is empty; titles use the
  first line to avoid `busctl` escaped newlines.

### v0.11.3 — M11.3

- Preferred settings baked in as package defaults (media below pills, all-tray pills on,
  six optional tiles off) and the export build refreshed.

### v0.11.2 — M11.2

- Media-card position became a three-way setting: top, below the header, or below all
  pills.

### v0.11.1 — M11.1

- Tray-pill fixes (required `modelData`, parity with Tray page rows), the missing
  media-position checkbox, the DND-switch binding, the broom icon, and pills moved below
  the tiles.

### v0.11.0 — M11

- All-tray-apps-as-pills setting, "above everything" media placement, and notifications
  header cleanup (trash on the heading bar, optional DND switch).

### v0.10.2 — M10.2

- Device-picker dropdown animates with height + fade; main↔detail pages cross-fade with a
  scale settle; media card slides in.

### v0.10.1 — M10.1

- Audio device-picker arrow uses the pills' `go-next` icon and rotates when expanded.

### v0.9.0 — Milestones 1–9 baseline

First tagged baseline for the early milestones (earlier numbers were internal).

- ~~**M1 — Skeleton:** panel icon cluster, popup, tiles, sliders, detail-page navigation,
  resizable popup.~~
- ~~**M2 — Core controls:** volume/mic (`wpctl`), brightness (PowerDevil, sysfs/logind
  fallback), battery, lock, shutdown, Spectacle, System Settings, scroll-to-change.~~
- ~~**M3 — Network and Bluetooth:** Wi-Fi and Bluetooth toggles; scan/connect/disconnect
  pages using `nmcli` and `bluetoothctl`.~~
- ~~**M4 — System toggles:** power profiles, Night Light, dark/light style, Do Not
  Disturb, Airplane Mode, plus the power-profile detail page.~~
- ~~**M5 — Extras:** media card, clipboard, KDE Connect, Disks & Devices, Input
  Method/OSK.~~
- ~~**M6 — Camera and tray:** camera/mic-in-use indicators and the Tray & Background Apps
  page over public D-Bus services.~~
- ~~**M7 — Polish and additions:** battery detail page, SNI pills, notifications page,
  screenshot modes/backends, and the first configuration tabs.~~
- ~~**M8–M9:** SNI native menus, plugin backends, monochrome icons, audio device picker,
  and media time fix.~~
