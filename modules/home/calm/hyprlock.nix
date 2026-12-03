{ config, lib, ... }:
let
  rgb = hex: "rgb(${lib.removePrefix "#" hex})";
in {
  config = lib.mkIf (config.kuan.look == "calm") {
    # Colour variables for the lock screen, swapped by `theme`.
    kuan.theme.files."hyprlock.conf" = p: ''
      $bg = ${rgb p.base}
      $fg = ${rgb p.bright}
      $dim = ${rgb p.muted}
      $field = ${rgb p.surface}
      $line = ${rgb p.line}
      $accent = ${rgb p.accent}
      $red = ${rgb p.red}
    '';

    programs.hyprlock = {
      enable = true;
      settings = {
        source = [ "${config.kuan.theme.stateDir}/current/hyprlock.conf" ];

        general = {
          hide_cursor = true;
          grace = 0;
          no_fade_in = true;
          no_fade_out = true;
        };

        background = [{
          monitor = "";
          color = "$bg";
        }];

        label = [
          {
            monitor = "";
            text = "$TIME";
            color = "$fg";
            font_size = 56;
            font_family = "Inter Light";
            position = "0, 120";
            halign = "center";
            valign = "center";
          }
          {
            monitor = "";
            text = "cmd[update:60000] date '+%A, %d %B'";
            color = "$dim";
            font_size = 13;
            font_family = "Inter";
            position = "0, 70";
            halign = "center";
            valign = "center";
          }
        ];

        input-field = [{
          monitor = "";
          size = "240, 36";
          position = "0, 0";
          halign = "center";
          valign = "center";
          rounding = 0;
          outline_thickness = 1;
          outer_color = "$line";
          inner_color = "$field";
          font_color = "$fg";
          font_family = "Inter";
          check_color = "$accent";
          fail_color = "$red";
          capslock_color = "$red";
          fail_text = "";
          placeholder_text = "";
          hide_input = false;
          fade_on_empty = false;
          dots_size = 0.2;
          dots_spacing = 0.3;
          dots_center = true;
          dots_rounding = 0;
        }];
      };
    };
  };
}
