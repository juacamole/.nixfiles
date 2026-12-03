{ pkgs, ... }:
let
  mainMod = "SUPER";
  terminal = "kitty";
  fileManager = "nautilus";
  menu = "qsctl launcher toggle";
  notify = "${pkgs.libnotify}/bin/notify-send -t 1500";

  # Fn+F4 and the Fn+F3 panel in the bar both go through this. `status` prints
  # one line, e.g. "touchpad=1 dwt=1 ctrlclick=0" (1 = on).
  inputToggles = pkgs.writeShellScriptBin "input-toggles" ''
    dwt=input:touchpad:disable_while_typing
    # Read by the ctrl-click daemon (hardware.nix).
    ctrl=/var/lib/ctrl-click/on

    # Kernel-level inhibit. Hyprland's per-device `enabled` leaves the physical
    # click held, which then swallows mouse clicks.
    tp_flag() {
      for d in /sys/class/input/input*; do
        [ "$(cat "$d/name")" = "Apple SPI Trackpad" ] && echo "$d/inhibited" && return
      done
      return 1
    }
    tp_on()   { [ "$(cat "$(tp_flag)")" = 0 ]; }
    dwt_on()  { hyprctl getoption "$dwt" -j | grep -q '"int": 1'; }
    ctrl_on() { [ -e "$ctrl" ]; }
    bit()     { if "$@"; then echo 1; else echo 0; fi; }

    case "''${1:-}" in
      status)
        echo "touchpad=$(bit tp_on) dwt=$(bit dwt_on) ctrlclick=$(bit ctrl_on)"
        ;;
      touchpad)
        flag=$(tp_flag) || exit 1
        if tp_on; then
          echo 1 > "$flag"
          # With no external mouse the cursor could not move anyway, so it is
          # hidden. The trackpad and ctrl-click's two virtual devices do not count.
          external=$(hyprctl devices -j | ${pkgs.jq}/bin/jq -r '.mice[].name' \
            | grep -v -x -e 'apple-spi-trackpad' -e 'apple-spi-trackpad-(ctrl-click)' -e 'ctrl-click-right-button')
          [ -z "$external" ] && hyprctl keyword cursor:invisible true >/dev/null
        else
          echo 0 > "$flag"
          hyprctl keyword cursor:invisible false >/dev/null
        fi
        ;;
      # Lasts until the next config reload.
      dwt)
        if dwt_on; then hyprctl keyword "$dwt" false; else hyprctl keyword "$dwt" true; fi >/dev/null
        ;;
      ctrlclick)
        if ctrl_on; then rm "$ctrl"; else touch "$ctrl"; fi
        ;;
      *) echo "usage: input-toggles {status|touchpad|dwt|ctrlclick}" >&2; exit 2 ;;
    esac
  '';

  # Fn+F4 has no panel to show the result, so it says it.
  toggleTouchpad = pkgs.writeShellScript "toggle-touchpad" ''
    t=${inputToggles}/bin/input-toggles
    $t touchpad || exit 1
    if $t status | grep -q touchpad=1; then
      ${notify} "Touchpad" "on"
    elif hyprctl getoption cursor:invisible -j | grep -q '"int": 1'; then
      ${notify} "Touchpad" "off, cursor hidden"
    else
      ${notify} "Touchpad" "off"
    fi
  '';

  # Region straight to the clipboard; only the 5 newest shots are kept.
  screenshot = pkgs.writeShellScript "screenshot" ''
    dir="$HOME/Pictures/Screenshots"
    mkdir -p "$dir"
    file="$dir/$(date +%Y-%m-%d_%H-%M-%S).png"
    # Not hyprshot: it exits before its background grim has written the file.
    geom=$(${pkgs.slurp}/bin/slurp -d) || exit 0
    ${pkgs.grim}/bin/grim -g "$geom" "$file" || { rm -f "$file"; exit 1; }
    ${pkgs.wl-clipboard}/bin/wl-copy --type image/png < "$file"
    ls -1t "$dir"/????-??-??_??-??-??.png | tail -n +6 | xargs -r rm --
  '';

  workspaceBinds = builtins.concatLists (builtins.genList (i:
    let
      ws = toString (i + 1);
      key = if i == 9 then "0" else ws;
    in [
      "${mainMod}, ${key}, workspace, ${ws}"
      "${mainMod} SHIFT, ${key}, movetoworkspace, ${ws}"
    ]
  ) 10);
in {
  # The bar's input panel calls it by name.
  home.packages = [ inputToggles ];

  wayland.windowManager.hyprland.settings = {
    bind = [
      "${mainMod}, RETURN, exec, ${terminal}"
      "${mainMod}, Q, killactive,"
      "${mainMod} SHIFT, M, exec, hyprlock"
      "${mainMod}, E, exec, ${fileManager}"
      "${mainMod} SHIFT, U, togglefloating,"
      "${mainMod}, SPACE, exec, ${menu}"
      "${mainMod} ALT, C, exec, qsctl clock toggle"
      "${mainMod}, F, fullscreen,"
      "${mainMod}, Z, exec, zen-beta"
      "${mainMod}, P, pseudo,"
      "${mainMod}, I, layoutmsg, togglesplit"
      "${mainMod}, Tab, changegroupactive, f"

      # Apple Fn row: Fn+F4 touchpad, Fn+F3 the input panel (bar), Super+Fn+F6.
      ", XF86Search, exec, ${toggleTouchpad}"
      ", XF86LaunchA, exec, qsctl input toggle"
      "${mainMod}, XF86Sleep, exec, qsctl notifications toggle"

      "${mainMod} SHIFT, S, exec, ${screenshot}"

      "${mainMod}, H, movefocus, l"
      "${mainMod}, L, movefocus, r"
      "${mainMod}, K, movefocus, u"
      "${mainMod}, J, movefocus, d"

      "${mainMod} SHIFT, H, movewindow, l"
      "${mainMod} SHIFT, L, movewindow, r"
      "${mainMod} SHIFT, K, movewindow, u"
      "${mainMod} SHIFT, J, movewindow, d"

      "${mainMod}, mouse_down, workspace, e+1"
      "${mainMod}, mouse_up, workspace, e-1"
    ] ++ workspaceBinds;

    bindm = [
      "${mainMod}, mouse:272, movewindow"
      "${mainMod}, mouse:273, resizewindow"
      # A ctrl-click right click still has Ctrl held.
      "${mainMod} CTRL, mouse:273, resizewindow"
    ];

    # Each adjust also pops the quickshell OSD.
    bindel = [
      ", XF86AudioRaiseVolume, exec, wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+ && qsctl osd volume"
      ", XF86AudioLowerVolume, exec, wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%- && qsctl osd volume"
      ", XF86AudioMute, exec, wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle && qsctl osd volume"
      ", XF86AudioMicMute, exec, wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"
      ", XF86MonBrightnessUp, exec, brightnessctl set 5%+ && qsctl osd brightness"
      ", XF86MonBrightnessDown, exec, brightnessctl set 5%- && qsctl osd brightness"
    ];
  };
}
