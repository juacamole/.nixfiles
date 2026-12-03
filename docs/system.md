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
