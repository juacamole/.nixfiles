{ lib, pkgs, ... }:
let
  # Swaps between the two looks without a rebuild: both are built by every
  # switch (classic is the system, calm its specialisation). docs/looks.md.
  riceSwap = pkgs.writeShellApplication {
    name = "rice-swap";
    runtimeInputs = with pkgs; [ coreutils procps awww hyprland dconf ];
    text = ''
      base=/nix/var/nix/profiles/system
      calm=$base/specialisation/calm
      profile=/etc/profiles/per-user/$USER/bin

      current() {
        if [ "$(readlink -f /run/current-system)" = "$(readlink -f "$calm")" ]; then
          echo calm
        else
          echo classic
        fi
      }

      to_calm() {
        sudo "$calm/bin/switch-to-configuration" switch
        hyprctl reload >/dev/null 2>&1 || true
        "$profile/theme" apply
      }

      to_classic() {
        sudo "$base/bin/switch-to-configuration" switch
        hyprctl reload >/dev/null 2>&1 || true
        pkill -USR1 -x 'kitty|\.kitty-wrapped' || true
        dconf reset /org/gnome/desktop/interface/accent-color || true
        if ! awww query >/dev/null 2>&1; then
          (awww-daemon >/dev/null 2>&1 &)
          until awww query >/dev/null 2>&1; do sleep 0.1; done
        fi
        awww img "$HOME/Pictures/wallpaper/wallpaper.png" --transition-type fade
      }

      target="''${1:-toggle}"
      if [ "$target" = toggle ]; then
        if [ "$(current)" = calm ]; then target=classic; else target=calm; fi
      fi

      case "$target" in
        calm)    to_calm ;;
        classic) to_classic ;;
        status)  current; exit 0 ;;
        *) echo "usage: rice-swap [calm|classic|status]   (no argument: toggle)" >&2; exit 2 ;;
      esac
      # The reload above restores the configured refresh rates; re-apply saver.
      [ -x "$profile/battery-saver" ] && "$profile/battery-saver" apply >/dev/null 2>&1 || true
      echo "look: $target"
    '';
  };
in {
  options.kuan.look = lib.mkOption {
    type = lib.types.enum [ "classic" "calm" ];
    default = "classic";
    description = ''
      Which desktop look this generation builds. The system builds classic and
      its `calm` specialisation sets calm; `rice-swap` switches between them.
    '';
  };

  config.home.packages = [ riceSwap ];
}
