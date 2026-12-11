{ ... }: {
  wayland.windowManager.hyprland.settings = {
    workspace = [
      "w[tv1-10], gapsout:5, gapsin:3"
    ];

    windowrule = [
      "workspace 9 silent, match:class ^steam$, match:title ^Steam$"
      "float true, match:class ^steam$, match:title ^(Friends List|Steam Settings|Add a Non-Steam Game.*)$"
      "no_initial_focus true, match:class ^steam$, match:title ^$"
      "float true, match:title ^kuan-askpass$"
      "center true, match:title ^kuan-askpass$"
      "border_size 0, match:title ^kuan-askpass$"
      "rounding 0, match:title ^kuan-askpass$"
      "no_shadow true, match:title ^kuan-askpass$"
      "no_blur true, match:title ^kuan-askpass$"
    ];
  };
}
