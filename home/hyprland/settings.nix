{ config, lib, ... }:
let
  lua = lib.generators.mkLuaInline;
  rgb = hex: "rgb(${lib.removePrefix "#" hex})";
  themeFile = "${config.kuan.theme.stateDir}/current/hyprland.lua";

  animation = leaf: extra: {
    inherit leaf;
    enabled = true;
    speed = 1.5;
    bezier = "default";
  } // extra;
in {
  kuan.theme.files."hyprland.lua" = p: ''
    hl.config({
      general = { col = { active_border = "${rgb p.accent}", inactive_border = "${rgb p.line}" } },
      misc = { background_color = "${rgb p.base}" },
      group = { col = { border_active = "${rgb p.accent}", border_inactive = "${rgb p.line}" } },
    })
  '';

  wayland.windowManager.hyprland.extraConfig = ''
    pcall(dofile, "${themeFile}")
  '';

  wayland.windowManager.hyprland.settings = {
    on = [
      {
        _args = [
          "hyprland.start"
          (lua ''
            function()
              hl.exec_cmd("theme apply")
            end'')
        ];
      }
    ];

    config = {
      input = {
        kb_layout = "ch";
        kb_variant = "de";
        kb_options = "caps:escape";
        follow_mouse = 1;
        sensitivity = -0.25;
        touchpad.natural_scroll = false;
        touchpad.disable_while_typing = true;
      };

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

      animations.enabled = true;
    };

    device = [
      {
        name = "epic-mouse-v1";
        sensitivity = -0.5;
      }
    ];

    animation = [
      (animation "global" { })
      (animation "windows" { style = "popin 98%"; })
      { leaf = "border"; enabled = false; }
      { leaf = "borderangle"; enabled = false; }
      (animation "fade" { })
      (animation "workspaces" { style = "fade"; })
      (animation "layers" { style = "fade"; })
    ];
  };
}
