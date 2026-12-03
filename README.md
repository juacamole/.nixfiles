# .nixfiles

NixOS and Home Manager configuration for `kuan`: Hyprland, a hand-written
Quickshell desktop shell, nixvim, zsh and kitty, on a MacBook (Asahi).

| Host     | Machine                    | Login           |
| -------- | -------------------------- | --------------- |
| `salz`   | MacBook Pro M1 Max (Asahi) | SDDM            |

## Layout

```
flake.nix                    inputs and the salz system
hardware.nix                 everything tied to this machine
hardware-configuration.nix   generated
system.nix                   the rest of the NixOS config
llm/  steam-muvm.nix         local LLMs, Steam
modules/home/                Home Manager modules, one per program
templates/                   dev-shell flakes: rust, c, cpp, java, python, generic
docs/                        why the non-obvious settings are what they are
```

[AGENTS.md](AGENTS.md) describes the structure and its rules in more detail.

## Apply

```bash
sudo nixos-rebuild switch --impure --flake ~/.nixfiles#salz   
```

Once applied, the alias `nix-switch` does the same. `--impure` is needed on
salz, where the Asahi firmware is read from `/boot`.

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
```

Update inputs one at a time. `nixpkgs` is held back on purpose, and
`apple-silicon` is pinned to match its prebuilt kernel.

## Dev-shell templates

```bash
template rust my-project     # or: c, cpp, java, python, generic
```
