{ pkgs, ... }:
let
  batterySaver = import ./lib/mkToggle.nix pkgs {
    name = "battery-saver";
    stateFile = ''"''${XDG_STATE_HOME:-$HOME/.local/state}/quickshell/battery-saver"'';
    default = "off";
    serviceDescription = "Re-apply battery saver mode on session start";
    runtimeInputs = [ pkgs.jq ];
    preamble = ''
      apply_saver() {
        if ! command -v hyprctl >/dev/null 2>&1; then
          echo "battery-saver: hyprctl not on PATH; nothing to apply" >&2
          return 0
        fi
        hyprctl monitors -j \
          | jq -r '.[] | "\(.name),\(.width)x\(.height)@60,\(.x)x\(.y),\(.scale)"' \
          | while IFS= read -r spec; do
              hyprctl keyword monitor "$spec" >/dev/null || true
            done
      }

      restore_normal() {
        if ! command -v hyprctl >/dev/null 2>&1; then return 0; fi
        hyprctl reload >/dev/null || true
      }
    '';
    states = [
      {
        state = "on";
        command = "enable";
        set = "apply_saver";
      }
      {
        state = "off";
        command = "disable";
        set = "restore_normal";
        apply = ":";
      }
    ];
  };
in {
  home.packages = [ batterySaver.package ];

  systemd.user.services.battery-saver-apply = batterySaver.service;
}
