# The look: calm

One look, with runtime light and dark. Everything that defines it lives in
`modules/home/calm/`; the shared modules (`kitty.nix`, `zsh.nix`,
`hyprland/`, `nvim/`, `gazelle.nix`) hold only behaviour, and the calm
modules layer the colours and styling on top. The bar is
`calm/quickshell/`, which `quickshell/default.nix` installs.

There used to be a second look, classic (the Fredoka bar, ink & cream,
wallpaper), built as the base system with calm as a NixOS specialisation and
`rice-swap` to switch between them. It was removed; git history has it.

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
- nvim: zenwritten for the UI with IntelliJ's New UI Dark editor colours on ink, in
  `calm/nvim.nix`. Light mode uses a more saturated set on white, and also colours
  types, constructors and calls.
- `calm/apps.nix`: fuzzel (per-scheme colours), fzf, delta, yazi (ANSI, so
  they follow kitty), lazygit and btop (a separate calm config layered on by
  an alias; your own `config.yml` and `btop.conf` stay untouched), and the
  libadwaita accent (slate on ink, blue on white).
- `calm/zen.nix`: userChrome.css (flat, square, calm colours via
  prefers-color-scheme) and user.js (Zen follows the system scheme, reduced
  motion) in the profile named by `kuan.zenProfile` (set in hardware.nix).
  userContent.css cancels the "Dark Mode" extension (force-dark-mode@stuff7)
  while the system is light, so its per-site list only applies in dark.
- Light/dark: the toggle in the bar (no key bind). Fn+F6 is do-not-disturb
  (docs/salz.md).

## Details

- `calm/palette.nix` roles: `base surface raised line` are desktop, bars and
  panels, chips, 1px rules; `text bright muted` labels, primary text,
  disabled; `accent` focus and "on", the only colour on screen; `selection
  cursor` terminal selection and caret; `red green yellow blue magenta cyan`
  status and terminal ANSI. The light scheme swaps `ansiBlack`/`ansiWhite`
  (and the bright pair) so "white on black" output stays legible.
- `theme` replays the active `hyprland.conf` as `hyprctl keyword` calls
  rather than `hyprctl reload`, which would undo battery-saver's 60 Hz modes.
- `home.activation.kuanTheme` runs `theme link` between `linkGeneration` and
  `onFilesChange`, so a program reloaded by an onChange hook finds the new
  scheme's files.
- Light and dark reach apps through the dconf keys `color-scheme` (GTK4,
  browsers, Electron, portals) and `gtk-theme` (GTK3). `gtk.gtk4.theme` is
  `null` because Home Manager imports a GTK4 theme as user CSS, which would
  pin libadwaita to dark.
- `calm/quickshell/Theme.qml` accepts only `dark` or `light` from the mode
  file: `theme` may be caught mid-write. The drawn glyphs share one stroke
  weight, are authored for 20px and scaled by `Theme.glyphScale`.
- nvim clears the background of its UI groups so kitty's background shows
  through and follows `theme`. Directories and file names use the
  terminal's text colour; git state is only a dimmer tone.
- btop's `calm.conf` repeats your two settings (`shown_boxes`,
  `show_disks`) because `btop --config` replaces `btop.conf` rather than
  layering on it. delta detects light or dark itself, and `syntax-theme =
  "ansi"` follows the terminal.
- Zen: `userChrome.css` sets the radius variables on `:root *`, not only
  `:root`, because Zen re-sets its radii on inner elements. The "Dark Mode"
  extension inverts `<html>` from a `<style id="dark-mode-style">` and
  inverts media back; `userContent.css` cancels both in light mode, and wins
  because a user-origin `!important` beats the extension's.
