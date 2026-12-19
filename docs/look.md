# The look

One look, with runtime light and dark. `home/palette.nix` and
`home/theme.nix` are the only shared look files; each program's module
(`kitty.nix`, `gazelle.nix`, `hyprland/settings.nix`, `hyprlock.nix`,
`nvim/theme.nix`, `starship.nix`, `apps.nix`, `zen/`) holds its own styling
and registers its themed files with `kuan.theme.files`.

A second look (classic) and the `calm/` folder are in git history.

## Pieces

- `palette.nix`: `dark` (ink: blue-black, bone text) and `light`
  (IntelliJ's default Light, New UI). The bar reads it through the
  generated `Colors.qml`.
- `theme.nix`: the `theme` command (`dark|light|toggle|status`). It
  renders one file set per scheme into the Nix store and points
  `$XDG_STATE_HOME/kuan-theme/current` at one. kitty (SIGUSR1), nvim (over
  its socket), Hyprland (`hyprctl eval`), the bar (watches `mode`),
  gazelle, hyprlock and GTK (dconf) follow it live. Qt stays dark.
- nvim: zenwritten for the UI with IntelliJ's New UI Dark editor colours on ink, in
  `nvim/theme.nix`. Light mode uses a more saturated set on white, and also colours
  types, constructors and calls.
- `apps.nix`: fuzzel (per-scheme colours), fzf, delta, yazi (ANSI, so
  they follow kitty), lazygit and btop (a separate calm config layered on by
  an alias; your own `config.yml` and `btop.conf` stay untouched), and the
  libadwaita accent (slate on ink, blue on white).
- `zen/`: userChrome.css (flat, square, calm colours via
  prefers-color-scheme) and user.js (Zen follows the system scheme, reduced
  motion) in the profile named by `kuan.zenProfile` (set in hardware.nix).
  userContent.css cancels the "Dark Mode" extension (force-dark-mode@stuff7)
  while the system is light, so its per-site list only applies in dark.
- The bar: see [shell.md](shell.md).
- Light/dark: the toggle in the bar (no key bind). Fn+F6 is do-not-disturb
  (docs/salz.md).

## Details

- `palette.nix` roles: `base surface raised line` are desktop, bars and
  panels, chips, 1px rules; `text bright muted` labels, primary text,
  disabled; `accent` focus and "on", the only colour on screen; `selection
  cursor` terminal selection and caret; `red green yellow blue magenta cyan`
  status and terminal ANSI. The light scheme swaps `ansiBlack`/`ansiWhite`
  (and the bright pair) so "white on black" output stays legible.
- `theme` replays the active `hyprland.lua` through `hyprctl eval`
  rather than `hyprctl reload`, which would undo battery-saver's 60 Hz modes.
- `home.activation.kuanTheme` runs `theme link` between `linkGeneration` and
  `onFilesChange`, so a program reloaded by an onChange hook finds the new
  scheme's files.
- Light and dark reach apps through the dconf keys `color-scheme` (GTK4,
  browsers, Electron, portals) and `gtk-theme` (GTK3). `gtk.gtk4.theme` is
  `null` because Home Manager imports a GTK4 theme as user CSS, which would
  pin libadwaita to dark.
- nvim clears the background of its UI groups so kitty's background shows
  through and follows `theme`. Directories and file names use the
  terminal's text colour; git state is only a dimmer tone.
- nvim's neo-tree icon groups link to `Normal` instead of being cleared:
  neo-tree fills an empty `NeoTreeDirectoryIcon` with its own blue, and
  file icons link to it. File icons come from web-devicons with
  `color_icons = false`; without the plugin every file showed `*`.
- Because floats have no background, every nvim float gets a square
  frame: `winborder = "single"` for native floats, blink, which-key and
  neo-tree popups, and explicit `single` for noice's views and telescope,
  whose defaults are rounded.
- lualine is one flat statusline with no background. Its theme is a
  function that reads `Normal`, `Comment`, `Function`, `Keyword` and
  `DiagnosticError`. lualine reloads it on `ColorScheme`, but the IntelliJ
  colours are set after that event, so `KuanTheme()` calls
  `lualine.setup()` once more at its end. `lualine_y.__empty = null` hides
  progress: nixvim drops an empty list, and lualine then keeps its default.
- btop's `calm.conf` repeats your two settings (`shown_boxes`,
  `show_disks`) because `btop --config` replaces `btop.conf` rather than
  layering on it. delta detects light or dark itself, and `syntax-theme =
  "ansi"` follows the terminal.
- Zen: `userChrome.css` sets the radius variables on `:root *`, not only
  `:root`, because Zen re-sets its radii on inner elements. The "Dark Mode"
  extension inverts `<html>` from a `<style id="dark-mode-style">` and
  inverts media back; `userContent.css` cancels both in light mode, and wins
  because a user-origin `!important` beats the extension's.
