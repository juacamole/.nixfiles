{ config, lib, ... }:
let
  hex = c: lib.removePrefix "#" c;
in {
  config = lib.mkIf (config.kuan.look == "calm") {
    kuan.theme.files."fuzzel.ini" = p: ''
      [colors]
      background=${hex p.surface}ff
      text=${hex p.bright}ff
      prompt=${hex p.text}ff
      placeholder=${hex p.muted}ff
      input=${hex p.bright}ff
      match=${hex p.accent}ff
      selection=${hex p.raised}ff
      selection-text=${hex p.bright}ff
      selection-match=${hex p.accent}ff
      counter=${hex p.muted}ff
      border=${hex p.line}ff
    '';

    programs.fuzzel.settings = {
      main = {
        include = "${config.kuan.theme.stateDir}/current/fuzzel.ini";
        font = "Inter:size=11";
        width = 40;
        lines = 12;
        horizontal-pad = 14;
        vertical-pad = 10;
        inner-pad = 6;
      };
      border = {
        width = 1;
        radius = 0;
      };
    };

    programs.fzf.colors = {
      fg = "-1";
      bg = "-1";
      hl = "4";
      "fg+" = "15";
      "bg+" = "0";
      "hl+" = "4";
      info = "8";
      prompt = "7";
      pointer = "4";
      marker = "4";
      spinner = "8";
      header = "8";
      border = "8";
      gutter = "-1";
    };

    programs.delta.options.syntax-theme = "ansi";

    xdg.configFile."yazi/theme.toml".text = ''
      [mgr]
      cwd = { fg = "white" }
      hovered = { reversed = true }
      preview_hovered = { underline = true }
      border_style = { fg = "bright black" }
      marker_selected = { fg = "blue", bg = "blue" }
      count_selected = { fg = "black", bg = "blue" }

      [status]
      sep_left = { open = "", close = "" }
      sep_right = { open = "", close = "" }

      [mode]
      normal_main = { fg = "black", bg = "blue", bold = true }
      normal_alt = { fg = "white", bg = "black" }

      [filetype]
      rules = [
        { url = "*/", bold = true },
      ]
    '';

    xdg.configFile."lazygit/calm.yml".text = ''
      gui:
        border: single
        theme:
          activeBorderColor: [blue, bold]
          inactiveBorderColor: [bright black]
          searchingActiveBorderColor: [blue, bold]
          optionsTextColor: [default]
          selectedLineBgColor: [black]
          inactiveViewSelectedLineBgColor: [black]
          cherryPickedCommitFgColor: [blue]
          cherryPickedCommitBgColor: [black]
          markedBaseCommitFgColor: [blue]
          unstagedChangesColor: [red]
          defaultFgColor: [default]
    '';

    xdg.configFile."btop/calm.conf".text = ''
      color_theme = "TTY"
      theme_background = false
      shown_boxes = "cpu proc mem net"
      show_disks = false
    '';

    programs.zsh.shellAliases = {
      lazygit = "LG_CONFIG_FILE=${config.xdg.configHome}/lazygit/config.yml,${config.xdg.configHome}/lazygit/calm.yml lazygit";
      btop = "btop --config ${config.xdg.configHome}/btop/calm.conf";
    };
  };
}
