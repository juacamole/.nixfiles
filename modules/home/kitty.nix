{ ... }: {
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
    };
  };
}
