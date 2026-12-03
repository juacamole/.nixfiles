# The calm look: flat, quiet, light/dark at runtime. Every module here only
# applies when `kuan.look = "calm"`; the classic modules step aside then.
{
  imports = [
    ./theme.nix
    ./kitty.nix
    ./gazelle.nix
    ./hyprland.nix
    ./hyprlock.nix
    ./nvim.nix
    ./starship.nix
    ./apps.nix
    ./zen.nix
  ];
}
