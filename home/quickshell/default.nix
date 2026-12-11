{ config, lib, pkgs, ... }:
let
  qml = name: builtins.path {
    inherit name;
    path = ./.;
    filter = p: _: p != toString ./default.nix && p != toString ./askpass;
  };

  shellDir = qml "quickshell";

  qsctl = pkgs.writeShellScriptBin "qsctl" ''
    exec ${pkgs.quickshell}/bin/qs -c kuan ipc call "$@"
  '';

  askpassDir = pkgs.runCommand "kuan-askpass-shell" { } ''
    mkdir $out
    cp ${./askpass}/* $out/
    cp ${shellDir}/Theme.qml ${shellDir}/Slab.qml $out/
  '';

  askpass = pkgs.writeShellScriptBin "kuan-askpass" ''
    set -u
    parent=$PPID
    comm=$(cat /proc/$parent/comm 2>/dev/null || true)
    cmd=$(tr '\0' ' ' < /proc/$parent/cmdline 2>/dev/null || true)
    case $comm in
      ssh|ssh-add) title=ssh ;;
      "") title=password ;;
      *) title=$comm ;;
    esac

    state=''${XDG_RUNTIME_DIR:-/tmp}/kuan-askpass
    mkdir -p -m 700 "$state"
    retry=0
    [ "$(cat "$state/last" 2>/dev/null)" = "$parent" ] && retry=1
    echo "$parent" > "$state/last"

    dir=$(mktemp -d "$state/XXXXXX")
    trap 'rm -rf "$dir"' EXIT

    KUAN_ASKPASS_TITLE=$title \
    KUAN_ASKPASS_PROMPT=''${1:-} \
    KUAN_ASKPASS_COMMAND=''${cmd% } \
    KUAN_ASKPASS_RETRY=$retry \
    KUAN_ASKPASS_OUT=$dir/reply \
      ${pkgs.quickshell}/bin/qs -p ${askpassDir} </dev/null >/dev/null 2>&1

    [ -f "$dir/reply" ] || exit 1
    cat "$dir/reply"
    echo
  '';
in {
  home.packages = with pkgs; [
    quickshell
    qsctl
    askpass
    networkmanager
    wireplumber
    libnotify
  ];

  home.sessionVariables = {
    SUDO_ASKPASS = "${askpass}/bin/kuan-askpass";
    SSH_ASKPASS = "${askpass}/bin/kuan-askpass";
  };

  xdg.configFile."quickshell/kuan".source = qml "hm_quickshell";

  systemd.user.services.quickshell = {
    Unit = {
      Description = "Quickshell (kuan bar, launcher, notifications, OSD)";
      PartOf = [ "graphical-session.target" ];
      After = [ "graphical-session.target" ];
      X-Restart-Triggers = [ "${shellDir}" ];
    };
    Service = {
      ExecStartPre = "-${pkgs.procps}/bin/pkill -f -- '-c kuan -d$'";
      ExecStart = "${pkgs.quickshell}/bin/qs -c kuan";
      Restart = "on-failure";
      RestartSec = 2;
      Environment = [
        "PATH=${config.home.profileDirectory}/bin:/etc/profiles/per-user/${config.home.username}/bin:/run/current-system/sw/bin"
      ];
    };
    Install.WantedBy = [ "graphical-session.target" ];
  };
}
