{ config, lib, ... }:
let
  rgb = hex: "rgb(${lib.removePrefix "#" hex})";
in {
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

    input = {
      kb_layout = "ch";
      kb_variant = "de";
      kb_options = "caps:escape";
      follow_mouse = 1;
      sensitivity = -0.25;
      touchpad.natural_scroll = false;
      touchpad.disable_while_typing = true;
    };

    device = [{
      name = "epic-mouse-v1";
      sensitivity = -0.5;
    }];

    cursor.no_hardware_cursors = false;

    general = {
      layout = "dwindle";
      gaps_in = 3;
      gaps_out = 6;
      border_size = 1;
    };

    dwindle.preserve_split = true;
    misc.disable_hyprland_logo = true;
    misc.middle_click_paste = false;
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
  };
}
