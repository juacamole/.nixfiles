{ pkgs, ... }:
let
  idleTimeoutMinutes = 10;

  idleLock = import ./lib/mkToggle.nix pkgs {
    name = "idle-lock";
    stateFile = ''"''${XDG_STATE_HOME:-$HOME/.local/state}/quickshell/idle-lock"'';
    default = "off";
    runtimeInputs = [ pkgs.systemd ];
    preamble = ''
      start_idle() { systemctl --user stop lid-awake; systemctl --user start hypridle; }
      stop_idle()  { systemctl --user stop hypridle; systemctl --user start lid-awake; }
    '';
    states = [
      {
        state = "on";
        command = "enable";
        set = "start_idle";
      }
      {
        state = "off";
        command = "disable";
        set = "stop_idle";
      }
    ];
  };

  sessionUnit = description: {
    Description = description;
    After = [ "graphical-session.target" ];
    PartOf = [ "graphical-session.target" ];
  };
in {
  home.packages = [ pkgs.hypridle idleLock.package ];

  xdg.configFile."hypr/hypridle.conf".text = ''
    general {
        lock_cmd = pidof hyprlock || hyprlock
        before_sleep_cmd = loginctl lock-session
        after_sleep_cmd = hyprctl dispatch 'hl.dsp.dpms({ action = "on" })'
    }

    listener {
        timeout = ${toString (idleTimeoutMinutes * 60)}
        on-timeout = loginctl lock-session
    }
  '';

  systemd.user.services.hypridle = {
    Unit = sessionUnit "Hyprland's idle daemon (idle-lock)";
    Service = {
      ExecStart = "${pkgs.hypridle}/bin/hypridle";
      Restart = "on-failure";
    };
  };

  systemd.user.services.lid-awake = {
    Unit = sessionUnit "Ignore lid close while idle-lock is off";
    Service.ExecStart = "${pkgs.systemd}/bin/systemd-inhibit --what=handle-lid-switch --who=idle-lock --why=idle-lock-off --mode=block ${pkgs.coreutils}/bin/sleep infinity";
  };

  systemd.user.services.idle-lock-apply = idleLock.service;
}
