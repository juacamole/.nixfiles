{ ... }: {
  wayland.windowManager.hyprland.settings = {
    workspace = [
      "w[tv1-10], gapsout:5, gapsin:3"
    ];

    windowrule = [
      "workspace 9 silent, match:class ^steam$, match:title ^Steam$"
      "float true, match:class ^steam$, match:title ^(Friends List|Steam Settings|Add a Non-Steam Game.*)$"
      "no_initial_focus true, match:class ^steam$, match:title ^$"
    ];
  };
}
