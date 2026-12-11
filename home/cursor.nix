{ pkgs, ... }:
let
  name = "Bibata-Modern-Classic";
  size = 22;
in {
  home.pointerCursor = {
    enable = true;
    inherit name size;
    package = pkgs.bibata-cursors;
    gtk.enable = true;
    x11.enable = true;
  };

  wayland.windowManager.hyprland.settings.env = [
    { _args = [ "XCURSOR_THEME" name ]; }
    { _args = [ "XCURSOR_SIZE" (toString size) ]; }
    { _args = [ "HYPRCURSOR_THEME" name ]; }
    { _args = [ "HYPRCURSOR_SIZE" (toString size) ]; }
  ];
}
