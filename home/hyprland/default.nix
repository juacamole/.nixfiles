{ ... }: {
  imports = [
    ./settings.nix
    ./binds.nix
    ./rules.nix
  ];

  wayland.windowManager.hyprland = {
    enable = true;
    xwayland.enable = true;
    configType = "hyprlang";

    settings = {
      exec-once = [
        "dbus-update-activation-environment --systemd WAYLAND_DISPLAY XDG_CURRENT_DESKTOP"
      ];

      env = [
        "XDG_SESSION_TYPE, wayland"
        "ELECTRON_OZONE_PLATFORM_HINT, auto"
      ];
    };
  };
}
