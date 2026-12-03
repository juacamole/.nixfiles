{ config, lib, ... }:
let
  rgb = hex: "rgb(${lib.removePrefix "#" hex})";
in {
  config = lib.mkIf (config.kuan.look == "calm") {
    kuan.theme.files."hyprland.conf" = p: ''
      general:col.active_border = ${rgb p.accent}
      general:col.inactive_border = ${rgb p.line}
      misc:background_color = ${rgb p.base}
      group:col.border_active = ${rgb p.accent}
      group:col.border_inactive = ${rgb p.line}
    '';

    wayland.windowManager.hyprland.settings = {
      source = [ "${config.kuan.theme.stateDir}/current/hyprland.conf" ];

      exec-once = [ "theme apply" ];

      general = {
        gaps_in = 3;
        gaps_out = 6;
        border_size = 1;
      };

      misc.disable_splash_rendering = true;

      decoration = {
        rounding = 0;
        active_opacity = 1.0;
        inactive_opacity = 1.0;
        blur.enabled = false;
        shadow.enabled = false;
        dim_inactive = true;
        dim_strength = 0.06;
      };

      animations = {
        enabled = true;
        animation = [
          "global, 1, 1.5, default"
          "windows, 1, 1.5, default, popin 98%"
          "border, 0"
          "borderangle, 0"
          "fade, 1, 1.5, default"
          "workspaces, 1, 1.5, default, fade"
          "layers, 1, 1.5, default, fade"
        ];
      };

      bind = [
        "SUPER SHIFT, T, exec, theme toggle"
        ", XF86Sleep, exec, qsctl notifications dnd"
      ];
    };
  };
}
