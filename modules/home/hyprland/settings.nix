{ ... }: {
  wayland.windowManager.hyprland.settings = {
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

    general.layout = "dwindle";

    dwindle.preserve_split = true;
    misc.disable_hyprland_logo = true;
    misc.middle_click_paste = false;
  };
}
