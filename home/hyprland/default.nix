{ lib, ... }:
let
  lua = lib.generators.mkLuaInline;
in {
  imports = [
    ./settings.nix
    ./binds.nix
    ./rules.nix
  ];

  wayland.windowManager.hyprland = {
    enable = true;
    xwayland.enable = true;
    configType = "lua";

    settings = {
      on = [
        {
          _args = [
            "hyprland.start"
            (lua ''
              function()
                hl.exec_cmd("dbus-update-activation-environment --systemd WAYLAND_DISPLAY XDG_CURRENT_DESKTOP")
              end'')
          ];
        }
      ];

      env = [
        { _args = [ "XDG_SESSION_TYPE" "wayland" ]; }
        { _args = [ "ELECTRON_OZONE_PLATFORM_HINT" "auto" ]; }
      ];
    };
  };
}
