# System settings (`system.nix`)

Reasons for the settings in `system.nix` that are not tied to the hardware.
The hardware notes are in [salz.md](salz.md).

## Base

- `~/temp` is a scratch directory. Its tmpfiles rule uses `D!`, so it is
  emptied at boot only. A plain `D` would also empty it on every switch,
  because the switch reruns tmpfiles (`systemd-tmpfiles-resetup`).
- `programs.nix-ld` lets unpatched dynamic binaries run, for example those
  that npm packages download.
- `programs.bandwhich` installs a capability wrapper, because bandwhich needs
  raw sockets.
- The `claude-code` overlay takes that one package from `nixpkgs-claude`, so it
  can be updated without moving `nixpkgs`.

## Desktop

- `services.xserver.enable` is still on under Wayland, because the xkb
  layout settings (`ch`, console `sg`) are set through it.
- `programs.dconf` is the backend for Home Manager's `dconf.settings`, which
  sets the dark-mode key.
- `services.gvfs` is required, because without it the GTK4 file chooser
  cannot list folders.

## Audio

- PipeWire's `module.x11.bell` is off. XWayland apps such as Unity Hub ring
  the X11 bell every few seconds.

## Module order

List options (packages, udev rules, tmpfiles) merge in reverse breadth-first
order of the import tree, so a module's depth decides where its entries land.
`hardware.nix` and `system.nix` keep the depths of the old `hosts/` layout:
small modules are `let`-bound and listed in `imports`, and Home Manager gets
`users.kuan.imports = [ ./home ]`. `pi`, `battery-saver` and
`orbitty` are imported from `hardware.nix`, one level above the other home
modules. When `calm/` was dissolved, two pieces kept their old position:
`theme.nix` puts its packages in a `let`-bound module, and the
`XF86Sleep` do-not-disturb bind is the first entry in `hyprland/binds.nix`.
kitty's `extraConfig` keeps the blank line between its two former
definitions. When restructuring, compare `drvPath` before and after.

## Hyprland (`home/hyprland/`)

- `configType = "lua"`: Hyprland 0.57 reads only `hyprland.lua`. Home Manager
  renders `settings` as `hl.<name>(...)` calls: `config` holds the options,
  `bind`, `window_rule`, `monitor` and friends are lists of calls, and
  dispatchers are `lib.generators.mkLuaInline` strings such as
  `hl.dsp.window.close()`. At runtime, `hyprctl keyword` is gone: scripts use
  `hyprctl eval 'hl.config({ ... })'`, and `hyprctl dispatch` takes a Lua
  dispatcher expression. Check a generated config with
  `Hyprland --verify-config -c <file>`; it rejects unknown keys and fields.
- `suppress-maximize` ignores every app's maximize request. Since 0.57,
  Hyprland honours them, so a second kitty on a workspace opened maximized
  over the first instead of tiling.
- The `screenshot` script calls slurp, grim and wl-copy directly. hyprshot
  exits before its background grim has written the file. Shots go to the
  clipboard and `~/Pictures/Screenshots`, which keeps the 5 newest.

## Terminal and tools

- kitty moves between windows with `ctrl+alt+hjkl`, so plain `ctrl+hjkl`
  stays with the shell and nvim's smart-splits. `allow_remote_control =
  "socket-only"` with a per-instance `listen_on` socket lets nvim drive kitty
  (smart-splits, `<leader>tv`/`<leader>th`).
- kitty ignores a plain middle click (three-finger tap), so it does not paste
  its own selection. Hyprland's `misc:middle_click_paste` only blocks pastes
  between apps; kitty pastes its own selection without the compositor.
  Shift+middle still pastes in apps that grab the mouse.
- `pass.nix` uses `pinentry-qt`, which opens its own window; the default
  pinentry falls back to curses outside GNOME. tessen is the picker, with
  fuzzel as menu and wtype for autotype.
- `ssh.nix` sets `enableDefaultConfig = false`; its `"*"` block repeats the
  values Home Manager used to set by default.
- fastfetch colours use kitty's ANSI slots (yellow, and 90 for gray) and
  Maple Mono NF glyphs. The right border is an absolute column (logo width +
  key width + widest value): adjust it when any of those change.

## LocalSend (`jocalsend`)

File exchange with the phone uses jocalsend, a terminal LocalSend client.
The GUI app was dropped: both bind port 53317, and neither runs a daemon,
so only one can be open at a time. `system.nix` opens 53317 (TCP and UDP).
Received files land in `~/jocalsend-downloads`; an incoming transfer waits
on the Receive screen (`r`) until it is accepted (`a`).

jocalsend 1.618033988 needs four patches (`patches/jocalsend-*.patch`) to
work with LocalSend 2.2 on iOS:

- `multicast-bind`: the discovery socket was bound to the Wi-Fi address.
  On Linux such a socket never receives multicast, so jocalsend never heard
  the phone's announcements. It now binds `0.0.0.0`.
- `client-cert`: LocalSend 2.2 requires a client certificate (mutual TLS;
  the phone answers `tlsv13 alert certificate required`). Requests now
  present jocalsend's own certificate, which needs reqwest's `native-tls`
  feature named explicitly; every crate it pulls in is already in
  `Cargo.lock`.
- `cert-fingerprint`: the fingerprint was `sha256` of the key PEM text, and
  the value saved in `~/.config/jocalsend.toml` overrode it. LocalSend
  checks it against `sha256` of the certificate DER and aborts the TLS
  handshake on a mismatch. It is now computed from the certificate on every
  start, and the saved value is ignored.
- `register-response`: `/register` echoed the caller's device back instead
  of jocalsend's own, so the phone saw its own fingerprint and never listed
  the laptop.

Diagnosed with `tcpdump -ni wlan0 port 53317` and `curl -k --cert/--key`
against the phone's `/api/localsend/v2/info`.
