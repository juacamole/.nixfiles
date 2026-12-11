{ lib, pkgs, ... }:
let
  lua = lib.generators.mkLuaInline;
  mainMod = "SUPER";
  terminal = "kitty";
  fileManager = "nautilus";
  menu = "qsctl launcher toggle";
  notify = "${pkgs.libnotify}/bin/notify-send -t 1500";

  inputToggles = pkgs.writeShellScriptBin "input-toggles" ''
    dwt=input:touchpad:disable_while_typing
    dwt_lua="input = { touchpad = { disable_while_typing = %s } }"
    ctrl=/var/lib/ctrl-click/on
    paste=misc:middle_click_paste
    paste_lua="misc = { middle_click_paste = %s }"
    cursor_lua="cursor = { invisible = %s }"

    opt_on() { hyprctl getoption "$1" -j | grep -q "\"bool\": true"; }
    set_opt() { hyprctl eval "hl.config({ $(printf "$1" "$2") })" >/dev/null; }

    tp_flag() {
      for d in /sys/class/input/input*; do
        [ "$(cat "$d/name")" = "Apple SPI Trackpad" ] && echo "$d/inhibited" && return
      done
      return 1
    }
    tp_on()   { [ "$(cat "$(tp_flag)")" = 0 ]; }
    dwt_on()  { opt_on "$dwt"; }
    ctrl_on() { [ -e "$ctrl" ]; }
    paste_on() { opt_on "$paste"; }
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
          [ -z "$external" ] && set_opt "$cursor_lua" true
        else
          echo 0 > "$flag"
          set_opt "$cursor_lua" false
        fi
        ;;
      dwt)
        if dwt_on; then set_opt "$dwt_lua" false; else set_opt "$dwt_lua" true; fi
        ;;
      ctrlclick)
        if ctrl_on; then rm "$ctrl"; else touch "$ctrl"; fi
        ;;
      paste)
        if paste_on; then set_opt "$paste_lua" false; else set_opt "$paste_lua" true; fi
        ;;
      *) echo "usage: input-toggles {status|touchpad|dwt|ctrlclick|paste}" >&2; exit 2 ;;
    esac
  '';

  toggleTouchpad = pkgs.writeShellScript "toggle-touchpad" ''
    t=${inputToggles}/bin/input-toggles
    $t touchpad || exit 1
    if $t status | grep -q touchpad=1; then
      ${notify} "Touchpad" "on"
    elif hyprctl getoption cursor:invisible -j | grep -q '"bool": true'; then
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

  bind = keys: dispatcher: { _args = [ keys (lua dispatcher) ]; };
  bindWith = opts: keys: dispatcher: { _args = [ keys (lua dispatcher) opts ]; };
  exec = cmd: "hl.dsp.exec_cmd(${builtins.toJSON cmd})";
  mod = key: "${mainMod} + ${key}";
  modShift = key: "${mainMod} + SHIFT + ${key}";

  directions = {
    H = "left";
    L = "right";
    K = "up";
    J = "down";
  };

  workspaceBinds = builtins.concatLists (builtins.genList (i:
    let
      ws = toString (i + 1);
      key = if i == 9 then "0" else ws;
    in [
      (bind (mod key) "hl.dsp.focus({ workspace = ${ws} })")
      (bind (modShift key) "hl.dsp.window.move({ workspace = ${ws} })")
    ]
  ) 10);

  mediaKey = bindWith { locked = true; repeating = true; };
  mouseBind = bindWith { mouse = true; };
in {
  home.packages = [ inputToggles ];

  wayland.windowManager.hyprland.settings.bind = [
    (bind "XF86Sleep" (exec "qsctl notifications dnd"))

    (bind (mod "RETURN") (exec terminal))
    (bind (mod "Q") "hl.dsp.window.close()")
    (bind (modShift "M") (exec "hyprlock"))
    (bind (mod "E") (exec fileManager))
    (bind (modShift "U") ''hl.dsp.window.float({ action = "toggle" })'')
    (bind (mod "SPACE") (exec menu))
    (bind "${mainMod} + ALT + C" (exec "qsctl clock toggle"))
    (bind (mod "F") "hl.dsp.window.fullscreen()")
    (bind (mod "Z") (exec "zen-beta"))
    (bind (mod "P") "hl.dsp.window.pseudo()")
    (bind (mod "I") ''hl.dsp.layout("togglesplit")'')
    (bind (mod "Tab") "hl.dsp.group.next()")

    (bind "XF86Search" (exec "${toggleTouchpad}"))
    (bind "XF86LaunchA" (exec "qsctl input toggle"))
    (bind (mod "XF86Sleep") (exec "qsctl notifications toggle"))

    (bind (modShift "S") (exec "${screenshot}"))
  ]
  ++ lib.mapAttrsToList (key: dir: bind (mod key) ''hl.dsp.focus({ direction = "${dir}" })'') directions
  ++ lib.mapAttrsToList (key: dir: bind (modShift key) ''hl.dsp.window.move({ direction = "${dir}" })'') directions
  ++ [
    (bind (mod "mouse_down") ''hl.dsp.focus({ workspace = "e+1" })'')
    (bind (mod "mouse_up") ''hl.dsp.focus({ workspace = "e-1" })'')
  ]
  ++ workspaceBinds
  ++ [
    (mouseBind (mod "mouse:272") "hl.dsp.window.drag()")
    (mouseBind (mod "mouse:273") "hl.dsp.window.resize()")
    (mouseBind "${mainMod} + CTRL + mouse:273" "hl.dsp.window.resize()")

    (mediaKey "XF86AudioRaiseVolume" (exec "wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+ && qsctl osd volume"))
    (mediaKey "XF86AudioLowerVolume" (exec "wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%- && qsctl osd volume"))
    (mediaKey "XF86AudioMute" (exec "wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle && qsctl osd volume"))
    (mediaKey "XF86AudioMicMute" (exec "wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"))
    (mediaKey "XF86MonBrightnessUp" (exec "brightnessctl set 5%+ && qsctl osd brightness"))
    (mediaKey "XF86MonBrightnessDown" (exec "brightnessctl set 5%- && qsctl osd brightness"))
  ];
}
