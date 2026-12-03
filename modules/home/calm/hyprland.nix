{ config, lib, ... }:
let
  rgb = hex: "rgb(${lib.removePrefix "#" hex})";
in {
  config = lib.mkIf (config.kuan.look == "calm") {
    # Colours come from the theme's file set; `theme` replays these lines as
    # `hyprctl keyword`s when the scheme flips.
    kuan.theme.files."hyprland.conf" = p: ''
      general:col.active_border = ${rgb p.accent}
      general:col.inactive_border = ${rgb p.line}
      misc:background_color = ${rgb p.base}
      group:col.border_active = ${rgb p.accent}
      group:col.border_inactive = ${rgb p.line}
    '';

    wayland.windowManager.hyprland.settings = {
      source = [ "${config.kuan.theme.stateDir}/current/hyprland.conf" ];

      # No wallpaper: the theme sets a flat background colour.
      exec-once = [ "theme apply" ];

      general = {
        gaps_in = 3;
        gaps_out = 6;
        border_size = 1;
      };

      misc.disable_splash_rendering = true;

      # Flat: square corners, no blur, no shadow. Unfocused windows recede a
      # little so the one you work in stands out.
      decoration = {
        rounding = 0;
        active_opacity = 1.0;
        inactive_opacity = 1.0;
        blur.enabled = false;
        shadow.enabled = false;
        dim_inactive = true;
        dim_strength = 0.06;
      };

      # Short fades only; nothing slides or bounces.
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

      # Focus: light/dark, do-not-disturb.
      bind = [
        "SUPER SHIFT, T, exec, theme toggle"
        # Fn+F6, the moon key. Super+Fn+F6 opens the history (hyprland/binds.nix).
        ", XF86Sleep, exec, qsctl notifications dnd"
      ];
    };
  };
}
