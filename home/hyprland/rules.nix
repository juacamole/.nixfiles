{ ... }:
let
  askpass = { title = "^kuan-askpass$"; };
in {
  wayland.windowManager.hyprland.settings = {
    workspace_rule = [
      {
        workspace = "w[tv1-10]";
        gaps_out = 5;
        gaps_in = 3;
      }
    ];

    window_rule = [
      {
        name = "suppress-maximize";
        match.class = ".*";
        suppress_event = "maximize";
      }
      {
        match = { class = "^steam$"; title = "^Steam$"; };
        workspace = "9 silent";
      }
      {
        match = { class = "^steam$"; title = "^(Friends List|Steam Settings|Add a Non-Steam Game.*)$"; };
        float = true;
      }
      {
        match = { class = "^steam$"; title = "^$"; };
        no_initial_focus = true;
      }
      {
        match = askpass;
        float = true;
        center = true;
        border_size = 0;
        rounding = 0;
        no_shadow = true;
        no_blur = true;
      }
    ];
  };
}
