# Quick Settings — development notes

`org.community.quicksettings` is a single Plasma 6 plasmoid: one panel icon opens a
GNOME-style popup with sliders, toggle tiles/detail pages, media, notifications and
system-tray items.

The [README](README.md) covers installation and user-facing features. This file keeps the
design rules, limitations, workflow and debugging notes that stay useful while changing
the code. Release-by-release history lives in [CHANGELOG.md](CHANGELOG.md).

Current release: **v0.13.3**.

## Design principles

- **`Backend.qml` owns system state.** The popup, tiles and pages bind to it; system
  access is isolated so a Plasma API change touches the backend, not every view.
- **Prefer public, stable interfaces.** D-Bus and command-line tools are preferred over
  `org.kde.plasma.private.*` where an equivalent public surface exists.
- **Reuse Plasma's own logic where it is the best match.** Detail pages wrap the same
  models/modules the stock applets use instead of re-implementing them. Private-module
  imports are confined to a few feature-specific files (mostly
  `contents/ui/backends/*.qml`), so the rest of the UI uses stable imports.
- **Optional features must degrade gracefully.** Backends are loaded through `Loader`s;
  a missing module or service disables only that tile/page.
- **Keep shell work in `qs.sh`.** Anything that needs a subprocess or D-Bus call lives
  in `contents/scripts/qs.sh` and is invoked through the single wrapper in `Backend.qml`.

## Reused Plasma components

| Area | Source used |
|---|---|
| Bluetooth | `org.kde.bluezqt` + BlueDevil's Bluetooth models |
| Battery / power | `BatteryControlModel` and `PowerProfilesControl` from the stock battery applet |
| Do Not Disturb | `org.kde.notificationmanager` `Settings` + `Server` |
| Media | `org.kde.plasma.private.mpris` `Mpris2Model` |
| Clipboard | `org.kde.plasma.private.clipboard` `HistoryModel` + `KlipperInterface` |
| KDE Connect | `org.kde.kdeconnect.DevicesModel` |
| Disks & Devices | Plasma5Support `soliddevice` + `hotplug` data engines |
| Wi-Fi hotspot | plasma-nm's `PlasmaNM.Handler` and toolbar toggle, copied from the stock network applet |
| Input Method / OSK | `KWinVirtualKeyboard` |
| Camera / mic indicators | kpipewire's `MediaMonitor` (`role: Camera` / `role: Communication`) |
| Tray & Background Apps | public `StatusNotifierWatcher` and `org.freedesktop.background.Monitor` D-Bus services |

Night Color, Dark Style, Airplane Mode, Wi-Fi connections, audio and brightness use `qs.sh` with the
same public D-Bus/CLI surfaces Plasma itself uses.  The Wi-Fi hotspot toggle is the
exception: it uses plasma-nm's `PlasmaNM.Handler`, exactly like the stock applet.

## Known limits

- **Command plumbing.** `org.kde.plasma.plasma5support` (executable engine) is deprecated
  in Plasma 6; it is isolated in `Backend.qml`.
- **Audio.** Needs PipeWire + WirePlumber (`wpctl`). Volume is polled (1 s while the popup
  is open, 3 s closed); the device picker and default-device switching use `pactl`.
- **Brightness.** Controls one display (the internal one when present). Per-monitor
  sliders are not implemented.
- **Wi-Fi.** A network counts as "saved" only when its NetworkManager profile name equals
  its SSID. Hidden and 802.1X/enterprise networks are left to Network settings. Passwords
  are passed to `nmcli` as an argument for a moment, so the user's own processes can see
  them in `ps`; nothing is logged or stored.
- **Bluetooth.** Only paired devices are listed; pairing new devices goes through
  Bluetooth settings. Presence is detected from `/sys/class/bluetooth/hci*`.
- **Power Mode.** Requires `power-profiles-daemon`; with TLP installed the tile is dimmed
  and explains why. Inhibition reasons/profile holds come from powerdevil.
- **Night Light.** On/off only; there is no "inhibit for an hour" mode.
- **Dark Style.** Pairs schemes by name (for example `Breeze` ↔ `Breeze Dark`). Custom
  pairs are not auto-detected; the tile is disabled if the partner scheme is missing.
- **Do Not Disturb.** Uses the stock "inhibited until a year from now" approach.
  Application-initiated inhibitions can be seen but not revoked here.
- **Airplane Mode.** Uses `rfkill block/unblock all`, touching Wi-Fi, Bluetooth and WWAN
  together. Hard-blocked radios can be reported but not changed.
- **Media / Clipboard / KDE Connect.** Need a running MPRIS player, klipper, and a paired
  KDE Connect device respectively. Advanced KDE Connect actions stay in its settings app.
- **Disks & Devices.** Mount/unmount/eject and "Open in File Manager" are exposed; the
  remaining per-device actions stay in System Settings → Device Auto-Mount.
- **Tray & Background Apps.** The stock systemtray is a `ContainmentItem` and cannot be
  embedded, so this is a parallel read-only view over the same public services. Some
  legacy SNI apps have no context menu. Background-app "Stop" uses the app id, not a
  per-instance PID.
- **Camera / mic indicators.** Require kpipewire. The mic indicator uses the
  `Communication` role, so it lights up for conferencing/VoIP apps, not every raw capture.

## Workflow rules

- Commit + tag a point release for every verified iteration; never skip versions.
- Real-shell testing only for notifications (`plasmoidviewer` cannot own the bus name).
- User restarts plasmashell; the assistant never restarts the user's session.
- Keep this file and `CHANGELOG.md` updated in the working directory.

## Test harness

- **Deploy:** `cp -r contents/. <target>/contents/`, copy `metadata.json`, then
  `diff -r contents <target>/contents` must print nothing (`SYNC-OK`). Do not rely on
  `rsync -a --checksum` on this machine; it silently skips files.
- **Static checks:** `xmllint --noout contents/config/main.xml`, `sh -n
  contents/scripts/qs.sh`, and `pyside6-qmllint` for QML syntax.
- **Popup smoke test:** `plasmoidviewer -a org.community.quicksettings`. To see logs,
  write them through a `Plasma5Support.DataSource` (`engine: "executable"`) to
  `/tmp/opencode/probe.log`; `console.log` is swallowed there.
- **Notifications:** test in a real plasmashell. A quick action-notification sender is
  `python3 /tmp/opencode/actnotify.py` (dbus, non-blocking).
- **Screenshots:** `spectacle -b -n -o /tmp/opencode/shot.png`.

## Implementation notes

- **No `file://` XHR.** On this Qt build `send()` succeeds but `readyState` never reaches
  4. Use `Plasma5Support.DataSource` instead.
- **`StatusNotifierModel`.** It is exported to QML and is the stock event-driven SNI
  list. Never read `effectiveStatus` from the default-constructed model (null
  `SystemTraySettings` → segfault); `status` is safe. Pass `Icon`/`IconName` straight to
  `Kirigami.Icon`.
- **Battery icons.** Do not use `isMask: true` for Breeze battery icons; it flattens the
  coloured charging bolt.
- **Notification dialogs.** `PlasmaCore.Dialog`'s default property is `mainItem`, so
  `Connections` cannot be a direct child. Never add `WindowStaysOnTopHint` — it rewrites
  the dialog type to `Dock`. Use one window per toast (`Instantiator`), not a shared
  dialog.
- **Wayland placement.** `plasmoidviewer` has no plasma-shell integration, so dialog
  positions snap to 0; test placement in a real plasmashell.
- **Imports.** Any file using `Plasmoid.*` needs `import org.kde.plasma.plasmoid`.
- **Another applet's QML module is not importable.** `import
  plasma.applet.org.kde.plasma.devicenotifier` fails with "module … is not installed"
  even though the stock devicenotifier applet itself works. Its `DeviceFilterControl` is
  registered only inside that applet. Use the underlying public backends instead — for
  devices, the Plasma5Support `hotplug` + `soliddevice` data engines.
- **`Kirigami.PlaceholderMessage` inside a layout.** It is itself a `ColumnLayout`, and
  as a direct child of another layout its `Layout.fillHeight` is not honoured on this Qt
  build. The page then centres its whole content, so the header drifts down and a footer
  button drifts up when the page is empty. Wrap it in a plain `Item` with
  `Layout.fillWidth/Height: true` and centre the placeholder inside that.
- **`busctl` output.** Newlines in titles arrive as literal `\n` (take the first line).
  Pixmap icons need the ARGB32→PNG cache helper in `qs.sh`.
