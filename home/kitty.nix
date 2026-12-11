{ config, ... }: {
  kuan.theme.files."kitty.conf" = p: ''
    background ${p.base}
    foreground ${p.bright}
    selection_background ${p.selection}
    selection_foreground ${p.bright}
    url_color ${p.accent}
    cursor ${p.cursor}
    cursor_text_color ${p.base}

    color0 ${p.ansiBlack}
    color8 ${p.ansiBrightBlack}
    color1 ${p.red}
    color9 ${p.red}
    color2 ${p.green}
    color10 ${p.green}
    color3 ${p.yellow}
    color11 ${p.yellow}
    color4 ${p.blue}
    color12 ${p.blue}
    color5 ${p.magenta}
    color13 ${p.magenta}
    color6 ${p.cyan}
    color14 ${p.cyan}
    color7 ${p.ansiWhite}
    color15 ${p.ansiBrightWhite}

    active_border_color ${p.line}
    inactive_border_color ${p.line}
    bell_border_color ${p.red}

    tab_bar_background ${p.base}
    active_tab_background ${p.base}
    active_tab_foreground ${p.bright}
    inactive_tab_background ${p.base}
    inactive_tab_foreground ${p.muted}
  '';

  programs.kitty = {
    enable = true;
    font = {
      name = "Maple Mono NF";
      size = 13;
    };

    keybindings = {
      "shift+ctrl+l" = "next_tab";
      "shift+ctrl+h" = "previous_tab";
      "shift+ctrl+o" = "launch --type=overlay orbitty";
      "shift+ctrl+enter" = "launch --location=split --cwd=current";
      "ctrl+alt+h" = "neighboring_window left";
      "ctrl+alt+j" = "neighboring_window down";
      "ctrl+alt+k" = "neighboring_window up";
      "ctrl+alt+l" = "neighboring_window right";
    };

    extraConfig = ''
      include ${config.kuan.theme.stateDir}/current/kitty.conf

      mouse_map middle release ungrabbed discard_event
    '';

    settings = {
      shell = "zsh";
      scrollback_lines = 5000;
      enable_audio_bell = "no";
      confirm_os_window_close = 1;
      hide_window_decorations = "yes";
      enabled_layouts = "splits,stack";

      allow_remote_control = "socket-only";
      listen_on = "unix:\${XDG_RUNTIME_DIR}/kitty-{kitty_pid}";

      repaint_delay = 10;
      input_delay = 1;
      sync_to_monitor = "yes";

      cursor_shape = "beam";

      visual_bell_duration = 0;
      window_padding_width = 8;
      background_opacity = "1.0";
      cursor_blink_interval = 0;
      cursor_trail = 0;
      tab_bar_style = "separator";
      tab_separator = "\"  \"";
      tab_title_template = "{index} {title}";
    };
  };
}
