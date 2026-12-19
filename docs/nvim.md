# nvim (`home/nvim/`)

nixvim, configured in Nix. The look lives in
`home/nvim/theme.nix`; see [look.md](look.md).

## Setup

- `nixpkgs.source = inputs.nixpkgs` in `default.nix`: the same nixpkgs the
  flake input follows; stating it silences nixvim's warning.
- `<leader>bd` uses `Snacks.bufdelete()`, which keeps the window. `:bdelete`
  closes it and neo-tree then fills the screen.
- imagemagick is in `extraPackages` because snacks.image converts non-PNG
  images with `magick`.

## Languages

- Python: ruff only lints and fixes; hover comes from basedpyright. The
  `leading_tabs_to_spaces` formatter runs before ruff, which refuses to parse
  mixed tab/space indentation. The tab autocmd in `options.nix` overrides
  filetype plugins that set `expandtab`; Python keeps spaces to match ruff.
  dap-python runs the `python3` on PATH, so a dev shell's packages import.
- clangd uses `package = null`: the binary from clang-tools on PATH.
  `--query-driver` lets clangd ask the Nix compiler wrapper for the include
  paths it injects. Without `compile_commands.json`, `fallbackFlags` take the
  dev shell's flags; `CMAKE_EXPORT_COMPILE_COMMANDS=1` makes every CMake
  configure write that file. In that case clangd compiles with a driver named
  `clang`, and `--query-driver` turns off the include paths the clang-tools
  wrapper would add, so with no `clang` on PATH not even `stdio.h` was found
  and every line was an error (seen in `~/c/quire`, 2026-12-11). `cmd_env`
  therefore appends the clang wrapper to the end of clangd's PATH: a
  project's own compiler still comes first. clangd never notices a header created after it
  cached a file's includes, so on file creation every buffer clangd is
  attached to is reopened. Its keymaps are set only in those buffers, since
  the commands exist nowhere else.
- `inotify-tools` is installed because nvim's LSP file watcher is disabled
  on Linux without `inotifywait`.
- conform's clang-format comes from clang-tools on PATH and rustfmt from the
  rustup toolchain, not from nixvim packages.

## Terminal and sessions

- The terminal (`plugins/terminal.nix`) runs inside tmux on its own socket
  (`-L nvim`), one session per cwd, so its processes outlive nvim and
  reopening reattaches. tmux turns the mouse on, because nvim's scrollback
  is useless once tmux owns the screen.
- `kitty_split` and smart-splits' move into the next kitty window need
  kitty's remote control socket (`kitty.nix`).
- persistence keeps one session per directory and git branch, saved on exit
  and restored when nvim starts without file arguments. Explorer and
  terminal windows close before saving; they would return as empty splits.
- `<leader>gd` / `<leader>gD` open `git diff` (through delta) in a Snacks
  float with a single border. The calm look clears float backgrounds, and
  Snacks skips its dimming backdrop when the background is transparent, so
  without a border the diff runs into the windows behind it.

## Markdown

- render-markdown has `debounce = 0`. Its debounce is not a trailing one: the
  first event renders, every event inside the window is dropped and restarts
  the timer. A touchpad scroll is a steady stream of events, so lines scrolled
  into view stayed raw until the scroll stopped and the next cursor event came,
  then jumped as fences and markup were hidden. Each event now schedules a
  render of the visible range (measured 2026-12-13: 6 of 6 mid-scroll
  snapshots raw at 100 ms, 0 of 6 at 0).
