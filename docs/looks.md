# Two looks: classic and calm

Every switch builds both. The system itself is **classic** (the Fredoka bar,
ink & cream, wallpaper). Its NixOS specialisation `calm` is the same system
with `home-manager.users.kuan.kuan.look = "calm"`: a flat, quiet desktop with
runtime light/dark.

## Swapping

    rice-swap            toggle
    rice-swap calm       or classic
    rice-swap status

It runs the matching `switch-to-configuration` from
`/nix/var/nix/profiles/system` (sudo), then re-applies what a home-manager
activation does not reach in a running session: `theme apply` for calm, the
wallpaper for classic, and battery-saver's refresh rates after the Hyprland
reload.

`nix-switch` keeps whichever look is active: the calm specialisation writes
`/etc/specialisation`, which nh reads. A reboot starts classic (the default
boot entry; EFI variables stay untouched), so run `rice-swap calm` after it.

## How the modules split

- `modules/home/look.nix` declares `kuan.look` and installs `rice-swap`.
- `modules/home/calm/` holds every calm-only piece, each under
  `lib.mkIf (config.kuan.look == "calm")`, including its own bar in
  `calm/quickshell/`.
- The classic modules keep their look under `mkIf classic`: `theme.nix`,
  `kitty.nix` (colours only), `gazelle.nix`, `zsh.nix` (starship),
  `hyprland/settings.nix`, `hyprland/default.nix` (wallpaper),
  `hyprland/hyprlock.nix`, `nvim/plugins/ui.nix`. `quickshell/default.nix`
  picks the bar directory.
- A change shared by both looks (a package, a bind, a kitty key) goes in the
  shared module as before. A bar change goes in both QML trees if both
  should have it.

## calm

- `calm/palette.nix`: `dark` (ink: blue-black, bone text) and `light`
  (IntelliJ's default Light, New UI). Mirrored in `calm/quickshell/Theme.qml`.
- `calm/theme.nix`: the `theme` command (`dark|light|toggle|status`). It
  renders one file set per scheme into the Nix store and points
  `$XDG_STATE_HOME/kuan-theme/current` at one. kitty (SIGUSR1), nvim (over
  its socket), Hyprland (`hyprctl keyword`), the bar (watches `mode`),
  gazelle, hyprlock and GTK (dconf) follow it live. Qt stays dark.
- The bar draws its icons (`Glyph.qml`) instead of using an icon font:
  filled means on, a slash means off. Do-not-disturb (`Dnd.qml`) holds
  back all but critical notifications and counts them.
- nvim: zenwritten for the UI with IntelliJ's editor colours (New UI Dark on ink,
  Light on white) in `calm/nvim.nix`.
- `calm/apps.nix`: fuzzel (per-scheme colours), fzf, delta, yazi (ANSI, so
  they follow kitty), lazygit and btop (a separate calm config layered on by
  an alias; your own `config.yml` and `btop.conf` stay untouched), and the
  libadwaita accent (slate on ink, blue on white).
- `calm/zen.nix`: userChrome.css (flat, square, calm colours via
  prefers-color-scheme) and user.js (Zen follows the system scheme, reduced
  motion) in the profile named by `kuan.zenProfile` (set in hardware.nix).
  Restart Zen after a swap. The prefs stay in prefs.js under classic, which
  is always dark anyway.
  userContent.css cancels the "Dark Mode" extension (force-dark-mode@stuff7)
  while the system is light, so its per-site list only applies in dark.
- Binds: Super+Shift+T light/dark, Fn+F6 do-not-disturb (docs/salz.md).
