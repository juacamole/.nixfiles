# .nixfiles

NixOS and Home Manager configuration for `kuan` on one machine, `salz`: a
MacBook Pro M1 Max running Asahi (aarch64). Hyprland, a hand-written
Quickshell desktop shell, nixvim, zsh and kitty, with SDDM as the login screen.

The old multi-host layout (`hosts/<name>/`, `modules/system/`) is kept on the
[`multi-host`](../../tree/multi-host) branch.

## Layout

[AGENTS.md](AGENTS.md) has the file layout and the rules for changing it.

## Apply

```bash
sudo nixos-rebuild switch --impure --flake ~/.nixfiles#salz
```

Once applied, `nix-switch` does the same through `nh`. `--impure` is needed
because the Asahi firmware is read from `/boot/vendorfw` at build time.

## First install

```bash
git clone https://github.com/juacamole/.nixfiles ~/.nixfiles
cd ~/.nixfiles
nixos-generate-config --show-hardware-config > hardware-configuration.nix
sudo nixos-rebuild switch --impure --flake .#salz
```

## Update

```bash
nix flake update <input>
nix flake update nixpkgs-claude    # only bumps claude-code
```

Update inputs one at a time. `nixpkgs` is held back on purpose, and
`apple-silicon` is pinned to match its prebuilt kernel.

## Dev-shell templates

`rust`, `c`, `cpp`, `java`, `python`, `generic`.

```bash
template rust my-project     # creates the dir, runs nix flake init, allows direnv
nix flake init -t ~/.nixfiles#c
```

## Notes

- [docs/salz.md](docs/salz.md): Asahi hardware, keyboard and trackpad, battery, Bluetooth
- [docs/system.md](docs/system.md): base, desktop and audio settings; module order
- [docs/llm.md](docs/llm.md): local inference and its measurements
- [docs/steam-muvm.md](docs/steam-muvm.md): Steam workarounds
- [docs/shell.md](docs/shell.md): the Quickshell desktop shell
