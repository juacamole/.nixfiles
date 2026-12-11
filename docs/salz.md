# salz: MacBook Pro M1 Max on Asahi

## Kernel, firmware, boot

- `inputs.apple-silicon` provides the Asahi kernel, Mesa and firmware
  handling. It sets `boot.kernelPackages` itself.
  It has no `inputs.nixpkgs.follows`: upstream pins the nixpkgs its prebuilt
  kernel cache was built from, and overriding it means compiling the kernel
  locally for hours.
- `hardware.asahi.avd.enable = false`: the video-decoder firmware module
  (added upstream late 2026) expects `avd-fw` from nixpkgs, which the
  held-back `nixpkgs` does not have yet. Re-enable it when `nixpkgs` moves.
- Wi-Fi and Bluetooth calibration firmware is per-machine data that the Asahi
  installer left in `/boot/vendorfw`. It is read at build time and never
  committed (the repo is public), so every build needs `--impure`.
  `peripheralFirmwareDirectory` is set explicitly because the module's own
  lookup uses `builtins.pathExists`, which returns null under pure evaluation
  and then fails with a misleading "firmware location appears incorrect".
- U-Boot chainloads systemd-boot from the EFI partition.
  `canTouchEfiVariables` stays false.
- `hardware.nix` mutes the boot chime through the `system:StartupMute`
  NVRAM key. It reads before it writes, because the tool rewrites the entry
  on every write and NVRAM is NOR flash with a finite number of erase cycles.
- NetworkManager uses the iwd backend, which handles the Broadcom chip's WPA3.

## Keyboard

- `hid_apple fnmode=2`: the top row sends media and brightness keys, and
  Fn+F-key sends the plain F-key. Hyprland can therefore bind the XF86
  symbols directly:

  | Keys        | Keysym        | Action                                          |
  | ----------- | ------------- | ----------------------------------------------- |
  | Fn+F3       | `XF86LaunchA` | input panel in the bar                          |
  | Fn+F4       | `XF86Search`  | trackpad on/off; off also hides the cursor      |
  | Fn+F6       | `XF86Sleep`   | do-not-disturb                                  |
  | Super+Fn+F6 | `XF86Sleep`   | notification history                            |

  The input panel lists trackpad, disable-while-typing, Ctrl+click = right
  click and three-finger-tap paste with their state; keys 1-4 toggle, Esc or
  Fn+F3 closes. Below the toggles is a keyboard backlight slider (drag, or
  Left/Right in 10% steps). It runs `brightnessctl -d kbd_backlight`, which
  writes the LED through logind and so needs no root. While one write is
  still running, only the newest value is kept, so dragging does not queue up
  processes. Every boot starts the backlight at 1% (`kbdBacklight` in
  `hardware.nix`): `systemd-backlight` would otherwise restore the level saved
  at shutdown, so the service runs after it and writes 3 of 255, which
  `brightnessctl` reports as 1%. The toggles and Fn+F4 call `input-toggles`
  (`home/hyprland/binds.nix`). The panel's QML is
  `quickshell/InputPanel.qml`.
- F6 sends `KEY_SLEEP`, which logind would act on by suspending; logind
  ignores it (`HandleSuspendKey`) and Hyprland binds it instead.
  A switch does not restart logind, so a change to its settings takes
  effect only after `sudo systemctl kill -s HUP systemd-logind` or a reboot.
- With the trackpad off and no external mouse, the cursor is hidden: it could
  not move anyway. A Hyprland reload brings it back while the trackpad stays
  off, and plugging in a mouse does not unhide it; Fn+F4 twice does.
  The trackpad's ctrl-click clone (`apple-spi-trackpad-(ctrl-click)`) and
  `ctrl-click-right-button` do not count as an external mouse.
- `input-toggles status` prints one line such as
  `touchpad=1 dwt=1 ctrlclick=0 paste=0` (1 = on), which the panel parses. The
  panel calls the script by name, so it is in `home.packages`.
  Disable-while-typing and the paste toggle are set with `hyprctl keyword` and
  last until the next config reload. Fn+F4 has no panel, so it reports with a
  short notification.

- The power button is the Touch ID key next to F12 and easy to hit, so logind
  ignores it. `hardware.nix` runs a small evdev daemon instead: Fn+Power held
  for 3 seconds powers off, Power alone types Space. A compositor bind cannot
  do this, because Fn and Power are on two different evdev devices (the SPI
  keyboard and the SMC). The daemon watches the SMC device and reads the
  keyboard's live key state when Power goes down. Holding the button long
  enough still forces a firmware power-off.

## Trackpad

- **Disabling it (Fn+F4)** writes the kernel `inhibited` flag of the input
  device. Hyprland's per-device `enabled = false` only detached the pointer:
  the physical click still counted as held and swallowed mouse clicks. A udev
  rule in `hardware.nix` gives the user write access to the flag.
- **Ctrl+click = right click** (`ctrlClick` in `hardware.nix`), like macOS, off by
  default. Only the built-in trackpad is affected; external mice are
  untouched.
  - A Ctrl+tap is a right click too. libinput synthesises taps from the
    clone, so there is no button event to swap: the daemon detects the tap
    itself. While Ctrl is held, a one-finger touch is held back from the
    clone. Lifted within 180 ms (libinput's tap timeout), it becomes a right
    click and the clone never sees it. Moving more than 1.5 mm or adding a
    finger replays the held frames, so Ctrl+drag and Ctrl+two-finger zoom
    still work, at the cost of a tiny delay before a Ctrl+drag starts. A
    longer stationary touch is dropped, so it cannot turn into a late tap.
  - To swallow the left click the daemon has to grab the trackpad, so it
    replays everything through a uinput clone. The clone keeps the bus type
    and vendor/product IDs, so libinput still applies its Apple touchpad
    quirks and disable-while-typing pairing.
  - The right click comes from a second, tiny virtual mouse. The trackpad is
    a clickpad, and libinput drops any non-left button from a clickpad.
  - Ctrl is still held when the right click lands, so apps see
    Ctrl+right-click. That is why Hyprland also binds `SUPER CTRL, mouse:273`
    for resizing.
  - The toggle is the file `/var/lib/ctrl-click/on`, checked on every press,
    in a user-owned directory so it survives reboots and needs no root.
  - Fn+F4 still works: it inhibits the physical device by name, which
    silences the grab and with it the clone.
  - If the daemon crashes the grab is released and the trackpad behaves
    normally until systemd restarts it.

## Bluetooth

- The controller (bcm4377) and its firmware come from the Asahi side;
  `system.nix` only adds BlueZ.
- `Experimental = true` turns on the BlueZ battery provider. Without it
  UPower sees no charge level for headphones or mice.
- `FastConnectable` keeps the adapter listening for AirPods, which drop the
  link when idle, so they reconnect on their own. It costs a little idle power.
- `blueman-manager` is used because it is a normal window; the Quickshell bar
  has no system tray. The NixOS module does not autostart the tray applet.
- `adwaita-icon-theme` is installed because Blueman asks for freedesktop
  device icons that the bare `hicolor` theme does not have.

## Battery

- A udev rule caps charging at 90% through `charge_control_end_threshold`
  on `macsmc-battery`. The laptop mostly runs on the charger, and the cap
  slows battery wear.

## Other

- The Glorious Model O udev rule is shipped as a package rather than through
  `extraRules`: `uaccess` is applied in `73-seat-late`, and `extraRules`
  lands in `99-local`, which is too late.
- SDDM runs its greeter on Wayland with the `pixel-hollowknight` theme. The
  theme repo is ~570 MB, so only that theme is fetched (sparse checkout).
- `xwayland.force_zero_scaling` is off here: it collides with Steam's own
  `-forcedesktopscaling` and glitches the web helper windows.
