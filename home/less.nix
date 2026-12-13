{ config, pkgs, ... }:
let
  filter = pkgs.writeShellApplication {
    name = "less-filter";
    runtimeInputs = with pkgs; [
      glow
      ncurses
    ];
    text = ''
      case "$1" in
        *.md|*.markdown|*.MD)
          style=$(cat "${config.kuan.theme.stateDir}/mode" 2>/dev/null || echo dark)
          width=$(tput cols 2>/dev/null || echo 100)
          exec glow -s "$style" -w "$width" "$1" </dev/null
          ;;
      esac
      exit 1
    '';
  };
in {
  home.sessionVariables = {
    LESS = "-R";
    LESSOPEN = "|${filter}/bin/less-filter %s";
  };
}
