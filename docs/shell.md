# The desktop shell (`modules/home/quickshell/`)

A Quickshell configuration named `kuan`: bar, launcher, notifications and
volume/brightness OSD.

## How it runs

- The QML in `config/` is copied into the store, so there is no hot reload.
  Edit, then `nix-switch`.
- It runs as the systemd user unit `quickshell`, not as a Hyprland
  `exec-once`. The unit restarts on a switch whenever `config/` changed.
- Widgets call `nmcli`, `wpctl`, `allam`, `idle-lock`, `battery-saver` and
  `kitty`. The unit sets `PATH` itself, because the user manager's PATH does
  not include the profiles.
- `qsctl <target> <function>` is the IPC entry point used by the Hyprland
  binds. Targets are declared in `shell.qml`: `launcher`, `notifications`,
  `osd`, `battery-saver`, `input`.
- `ExecStartPre` kills any bar left over from the old `exec-once` autostart
  (`pkill -f -- '-c kuan -d$'`), so a switch never leaves two bars running.

## Files

| File | Role |
| --- | --- |
| `shell.qml` | Entry point and IPC handlers. |
| `Theme.qml` | Colours, sizes, fonts, icon codepoints, animation timings. |
| `Slab.qml` | The one surface style: flat face, ink outline, hard shadow. |
| `StatusItem.qml`, `Icon.qml` | Building blocks for the status pill. |
| `Bar.qml` | Three clusters: workspaces + allam, clock, status pill. |
| `Workspaces`, `Clock`, `Memory`, `Volume`, `Network`, `Battery`, `IdleLockToggle`, `AllamWidget` | Bar widgets. |
| `BatterySaver`, `IdleLock`, `Allam` | Singletons that mirror state owned by a script or daemon. |
| `Launcher`, `Notifications`, `OSD`, `InputPanel` | Overlays. `InputPanel` is identical in both looks. |

A new component must be added to `qmldir`.

## Look

Flat and opaque: solid surfaces, near-black outlines, hard offset shadows,
no blur or translucency. Fredoka is the only text face and tabler-icons
supplies the glyphs. Neither is in nixpkgs, so `default.nix` fetches pinned
files. The icon codepoints in `Theme.qml` belong to that exact tabler
version and are invisible in most tools; do not retype those lines.

The colours come from the wallpaper and are duplicated in
`modules/home/palette.nix` (`night`) for the lock screen.

Colour roles in `Theme.qml`: `base` overlay backdrop; `surface` pills, cards,
panels; `raised` workspace dots, chips; `track` slider and ring tracks; `sep`
row separators; `ink` outlines and hard shadows; `text` labels and icons at
rest; `bright` values and emphasis; `muted` off/disabled; `accent` focus,
"on", in progress; `green` running, charging; `red` muted, low battery,
errors. `shadow` is the pill shadow, `cardShadow` the card shadow;
`pillGap` separates icons inside a pill, `widgetGap` separates pills.

`Slab.qml` draws its shadow outside the item's bounds, so layouts size by
the face alone. The drawn glyphs (RAM ring, battery) are authored for a 20px
icon and scaled by `glyphScale = iconSize / 20`. The tabler codepoints are
for webfont 3.42.0.

## Flicker rules for the bar

These fix real glitches and apply to every bar widget.

- `renderType: Text.NativeRendering` on bar text.
- Never assign a property its current value. Guard every update from a poll
  (`if (x !== next) x = next`), and commit multi-part state once, after the
  process exits.
- Keep widths stable. Give text a fixed width from `TextMetrics` of its
  widest string; proportional digits otherwise resize the pill.
- Animate opacity, colour, position and width. Never animate the scale of
  NativeRendering text.
- Keep delegates alive. The workspace row always has ten slots and collapses
  the dead ones, instead of rebuilding the list.
- The clock is anchored to the centre of the panel, not placed by a layout,
  so the side clusters cannot push it.

## Notifications

- Remove a notification from `live` and `history` before its object is
  destroyed. A dead QObject left in a JS-array model crashes Qt.
- Assigning a new array to `live` recreates every card, so only the card
  matching `lastAdded` plays the entrance animation.
- Critical notifications stay until dismissed. `battery-warn` relies on that.
- The card uses a plain `Column`. A `ColumnLayout` there creates a size
  cycle and the wrapped text collapses to zero height.
- A delegate component must declare `required property var modelData`, or
  every binding on the notification is undefined.
- The `toggle-saver` action is handled inside the card, because most senders
  exit before the action signal could reach them.

## State scripts

`battery-saver` and `idle-lock` follow the same pattern. A shell script owns
a state file under `$XDG_STATE_HOME/quickshell/` and offers
`enable|disable|toggle|status|apply`. A oneshot user unit runs `apply` at
login. The QML singleton only calls the script and re-reads `status`, with a
30 second poll for changes made elsewhere.

- **battery-saver** (salz only) forces every monitor to 60 Hz with explicit
  mode strings, since Hyprland's `preferred` accepts no refresh override.
  Turning it off runs `hyprctl reload`, which restores the configured modes.
  Widgets also poll more slowly while it is on.
- **idle-lock** (`modules/home/hypridle.nix`) is the coffee cup in the bar.
  On: hypridle runs and locks after 10 minutes, and closing the lid
  suspends. Off (the default): hypridle is stopped and the `lid-awake` unit
  holds a lid-switch inhibitor, so closing the lid does nothing. hypridle
  must never be started from `exec-once`, or the toggle cannot see it.
  The `hypridle` and `lid-awake` units have no `Install` section on purpose:
  only the `idle-lock` script starts and stops them, and enabling either at
  login would bypass the toggle.

## battery-warn (`modules/home/battery.nix`)

A timer checks the battery every minute and warns at 20, 10 and 5 percent.

- Each level closes the previous toast and sends a new one. Using
  `replaces_id` would update the toast in place without showing it again.
- It talks to D-Bus with `gdbus`. `notify-send --action` blocks until the
  toast closes, and critical toasts never close by themselves.
- The 20% warning waits while a window is fullscreen. The critical ones
  always show.
- When battery-saver exists and is off, the toast offers a button for it.
- The battery's sysfs name differs per machine, so each host sets
  `services.battery-warn.device` (default `BAT1`, salz `macsmc-battery`).

## Allam and the OSD

- `Allam.qml` mirrors the allam daemon through its CLI, one JSON line per
  command. No JSON line means the daemon is not running, and the singleton
  resets to `phase: "off"`, `modelState: "unloaded"`. `phase` is off |
  starting | running | restarting | stopping; `modelState` is unloaded |
  loading | loaded | sleeping; `models` is a list of `{ index, id, status }`;
  `refusedSlider` is "" | "ubatch" | "batch".
- Only allam's fit check can be forced, so a refused change is offered as an
  override only when the error mentions `force`.
- `OSD.qml` parses `brightnessctl -m`, which prints
  `device,class,current,percent%,max`.

## askpass (`quickshell/askpass/`)

`kuan-askpass` is both `SUDO_ASKPASS` and `SSH_ASKPASS`, so `sudo -A` and
ssh key passphrases ask through a popup in the active look.

- It is a separate Quickshell config run once per prompt (`qs -p`), not part
  of the bar, so a prompt works even when the bar is down. Its store
  directory copies `Theme.qml` and `Slab.qml` from the active look's bar, so
  the popup follows classic and calm without a QML tree of its own.
- The script's parent is the program asking (sudo, ssh, ssh-add). Its
  `/proc/$PPID/cmdline` is shown in the popup, so you see exactly which
  command the password approves.
- The reply goes to a file in a fresh `0700` directory under
  `$XDG_RUNTIME_DIR/kuan-askpass/`, which the script prints and deletes.
  Quickshell's own stdout carries log lines, so it cannot carry the reply.
- sudo calls askpass again from the same process after a wrong password.
  The script remembers the last parent PID and shows "Wrong password" when
  it repeats.
- It is a normal `FloatingWindow` titled `kuan-askpass`, not a layer-shell
  overlay, so it stays on the workspace it opened on instead of following
  you. `hyprland/rules.nix` floats and centres it and drops Hyprland's
  border, rounding, shadow and blur, since `Slab` draws its own.
- Esc, or closing the popup, exits non-zero, and sudo or ssh fails cleanly.
- `programs.ssh.enableAskPassword = false` in `system.nix` drops the X11
  askpass NixOS would otherwise put in `SSH_ASKPASS`.
- Agents run `sudo -k -A …`: `-k` skips the cached timestamp, so every
  command gets its own popup.
