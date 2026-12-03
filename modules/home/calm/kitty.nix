{ config, lib, ... }:
{
  config = lib.mkIf (config.kuan.look == "calm") {
    # Colours live in the theme's file set so `theme` can swap them; kitty
    # re-reads its config on SIGUSR1.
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
      settings = {
        visual_bell_duration = 0;
        window_padding_width = 8;
        background_opacity = "1.0";
        # Nothing on screen moves unless you move it.
        cursor_blink_interval = 0;
        cursor_trail = 0;
        tab_bar_style = "separator";
        tab_separator = "\"  \"";
        tab_title_template = "{index} {title}";
      };
      extraConfig = ''
        include ${config.kuan.theme.stateDir}/current/kitty.conf
      '';
    };
  };
}
