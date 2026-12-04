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
  can be updated without moving the held-back `nixpkgs`.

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
`users.kuan.imports = [ ./modules/home ]`. `pi`, `battery-saver` and
`orbitty` are imported from `hardware.nix`, one level above the other home
modules. When restructuring, compare `drvPath` before and after.

## Hyprland (`modules/home/hyprland/`)

- `configType = "hyprlang"`: Home Manager's default Hyprland generator is now
  Lua, and this config is written for hyprlang.
- `setWallpaper` (classic) loops on `awww query` before `awww img`, which does
  nothing until the daemon's socket is up.
- The `screenshot` script calls slurp, grim and wl-copy directly. hyprshot
  exits before its background grim has written the file. Shots go to the
  clipboard and `~/Pictures/Screenshots`, which keeps the 5 newest.
- Blur (classic) runs a single pass: kitty is the only translucent window,
  and one pass keeps the GPU cost low.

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
