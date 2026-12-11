{ pkgs, ... }:
let
  mainMod = "SUPER";
  terminal = "kitty";
  fileManager = "nautilus";
  menu = "qsctl launcher toggle";
  notify = "${pkgs.libnotify}/bin/notify-send -t 1500";

  inputToggles = pkgs.writeShellScriptBin "input-toggles" ''
    dwt=input:touchpad:disable_while_typing
    ctrl=/var/lib/ctrl-click/on
    paste=misc:middle_click_paste

    tp_flag() {
      for d in /sys/class/input/input*; do
        [ "$(cat "$d/name")" = "Apple SPI Trackpad" ] && echo "$d/inhibited" && return
      done
      return 1
    }
    tp_on()   { [ "$(cat "$(tp_flag)")" = 0 ]; }
    dwt_on()  { hyprctl getoption "$dwt" -j | grep -q '"int": 1'; }
    ctrl_on() { [ -e "$ctrl" ]; }
    paste_on() { hyprctl getoption "$paste" -j | grep -q '"int": 1'; }
    bit()     { if "$@"; then echo 1; else echo 0; fi; }

    case "''${1:-}" in
      status)
        echo "touchpad=$(bit tp_on) dwt=$(bit dwt_on) ctrlclick=$(bit ctrl_on) paste=$(bit paste_on)"
        ;;
      touchpad)
        flag=$(tp_flag) || exit 1
        if tp_on; then
          echo 1 > "$flag"
          external=$(hyprctl devices -j | ${pkgs.jq}/bin/jq -r '.mice[].name' \
            | grep -v -x -e 'apple-spi-trackpad' -e 'apple-spi-trackpad-(ctrl-click)' -e 'ctrl-click-right-button')
          [ -z "$external" ] && hyprctl keyword cursor:invisible true >/dev/null
        else
          echo 0 > "$flag"
          hyprctl keyword cursor:invisible false >/dev/null
        fi
        ;;
      dwt)
        if dwt_on; then hyprctl keyword "$dwt" false; else hyprctl keyword "$dwt" true; fi >/dev/null
        ;;
      ctrlclick)
        if ctrl_on; then rm "$ctrl"; else touch "$ctrl"; fi
        ;;
      paste)
        if paste_on; then hyprctl keyword "$paste" false; else hyprctl keyword "$paste" true; fi >/dev/null
        ;;
      *) echo "usage: input-toggles {status|touchpad|dwt|ctrlclick|paste}" >&2; exit 2 ;;
    esac
  '';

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

  screenshot = pkgs.writeShellScript "screenshot" ''
    dir="$HOME/Pictures/Screenshots"
    mkdir -p "$dir"
    file="$dir/$(date +%Y-%m-%d_%H-%M-%S).png"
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
  home.packages = [ inputToggles ];

  wayland.windowManager.hyprland.settings = {
    bind = [
      ", XF86Sleep, exec, qsctl notifications dnd"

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
      "${mainMod} CTRL, mouse:273, resizewindow"
    ];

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
