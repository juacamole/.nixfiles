{ pkgs, inputs, username, ... }:
let
  fnPower = pkgs.writers.writePython3 "fn-power" {
    libraries = [ pkgs.python3Packages.evdev ];
  } ''
    import select
    import subprocess
    import time
    import evdev
    from evdev import ecodes

    HOLD = 3.0


    def find(name):
        for path in evdev.list_devices():
            dev = evdev.InputDevice(path)
            if dev.name == name:
                return dev
            dev.close()
        raise SystemExit(f"input device not found: {name}")


    power = find("Apple SMC power/lid events")
    keyboard = find("Apple SPI Keyboard")


    def fn_held():
        return ecodes.KEY_FN in keyboard.active_keys()


    def power_released(timeout):
        if not select.select([power], [], [], timeout)[0]:
            return False
        return any(ev.type == ecodes.EV_KEY and ev.code == ecodes.KEY_POWER
                   and ev.value == 0 for ev in power.read())


    def held_long_enough():
        deadline = time.monotonic() + HOLD
        while (left := deadline - time.monotonic()) > 0:
            if power_released(min(left, 0.1)) or not fn_held():
                return False
        return True


    space = evdev.UInput({ecodes.EV_KEY: [ecodes.KEY_SPACE]},
                         name="fn-power space")


    def send_space(value):
        space.write(ecodes.EV_KEY, ecodes.KEY_SPACE, value)
        space.syn()


    space_down = False
    for ev in power.read_loop():
        if ev.type != ecodes.EV_KEY or ev.code != ecodes.KEY_POWER:
            continue
        if ev.value == 1:
            if fn_held():
                if held_long_enough():
                    subprocess.run(["systemctl", "poweroff"])
            else:
                send_space(1)
                space_down = True
        elif ev.value == 0 and space_down:
            send_space(0)
            space_down = False
  '';

  ctrlClickFlag = "/var/lib/ctrl-click/on";

  ctrlClick = pkgs.writers.writePython3 "ctrl-click" {
    libraries = [ pkgs.python3Packages.evdev ];
  } ''
    import os
    import evdev
    from evdev import ecodes

    CTRL = {ecodes.KEY_LEFTCTRL, ecodes.KEY_RIGHTCTRL}
    ON_FLAG = "${ctrlClickFlag}"


    def find(name):
        for path in evdev.list_devices():
            dev = evdev.InputDevice(path)
            if dev.name == name:
                return dev
            dev.close()
        raise SystemExit(f"input device not found: {name}")


    pad = find("Apple SPI Trackpad")
    keyboard = find("Apple SPI Keyboard")

    clone = evdev.UInput.from_device(
        pad,
        name="Apple SPI Trackpad (ctrl-click)",
        vendor=pad.info.vendor,
        product=pad.info.product,
        version=pad.info.version,
        bustype=pad.info.bustype,
        input_props=pad.input_props(),
    )
    rbutton = evdev.UInput(
        {
            ecodes.EV_KEY: [ecodes.BTN_LEFT, ecodes.BTN_RIGHT],
            ecodes.EV_REL: [ecodes.REL_X, ecodes.REL_Y],
        },
        name="ctrl-click right button",
    )


    TAP_SECONDS = 0.18
    TAP_MM = 1.5
    MORE_FINGERS = {
        ecodes.BTN_TOOL_DOUBLETAP,
        ecodes.BTN_TOOL_TRIPLETAP,
        ecodes.BTN_TOOL_QUADTAP,
        ecodes.BTN_TOOL_QUINTTAP,
    }

    xinfo = pad.absinfo(ecodes.ABS_X)
    if xinfo.resolution:
        slop = TAP_MM * xinfo.resolution
    else:
        slop = (xinfo.max - xinfo.min) / 100


    def right(value):
        rbutton.write(ecodes.EV_KEY, ecodes.BTN_RIGHT, value)
        rbutton.syn()


    def armed():
        return (CTRL & set(keyboard.active_keys())
                and os.path.exists(ON_FLAG))


    def has(events, etype, codes, value):
        return any(e.type == etype and e.code in codes and e.value == value
                   for e in events)


    def write(events):
        for e in events:
            clone.write_event(e)


    pad.grab()
    remapped = False
    frame = []
    held = None
    try:
        for ev in pad.read_loop():
            if ev.type == ecodes.EV_KEY and ev.code == ecodes.BTN_LEFT:
                if ev.value == 1 and armed():
                    remapped = True
                    clicked = True
                    right(1)
                    continue
                if ev.value == 0 and remapped:
                    remapped = False
                    right(0)
                    continue
            frame.append(ev)
            if ev.type != ecodes.EV_SYN or ev.code != ecodes.SYN_REPORT:
                continue
            events, frame = frame, []
            if held is None:
                if (has(events, ecodes.EV_KEY, {ecodes.BTN_TOUCH}, 1)
                        and not has(events, ecodes.EV_KEY, MORE_FINGERS, 1)
                        and armed()):
                    held = []
                    start = ev.timestamp()
                    origin = {}
                    moved = False
                    clicked = False
                else:
                    write(events)
                    continue
            held.append(events)
            for e in events:
                if e.type == ecodes.EV_ABS and e.code in (ecodes.ABS_X,
                                                          ecodes.ABS_Y):
                    origin.setdefault(e.code, e.value)
                    if abs(e.value - origin[e.code]) > slop:
                        moved = True
            if has(events, ecodes.EV_KEY, {ecodes.BTN_TOUCH}, 0):
                if not clicked and ev.timestamp() - start < TAP_SECONDS:
                    right(1)
                    right(0)
                held = None
            elif moved or has(events, ecodes.EV_KEY, MORE_FINGERS, 1):
                for f in held:
                    write(f)
                held = None
    finally:
        if remapped:
            right(0)
        pad.ungrab()
  '';

  boot = {
    boot.loader.systemd-boot.enable = true;
    boot.loader.efi.canTouchEfiVariables = false;

    boot.extraModprobeConfig = ''
      options hid_apple fnmode=2
    '';
  };

  asahiNvram = {
    environment.systemPackages = [ pkgs.asahi-nvram ];

    systemd.services.asahi-mute-boot-chime = {
      description = "Mute Apple Silicon boot chime via NVRAM";
      wantedBy = [ "multi-user.target" ];
      serviceConfig.Type = "oneshot";
      script = ''
        out=$(${pkgs.asahi-nvram}/bin/asahi-nvram read system:StartupMute 2>/dev/null || true)
        case "$out" in
          *=%01) ;;
          *) ${pkgs.asahi-nvram}/bin/asahi-nvram write system:StartupMute=%01 ;;
        esac
      '';
    };
  };

  fnPowerKey = {
    hardware.uinput.enable = true;

    services.logind.settings.Login = {
      HandlePowerKey = "ignore";
      HandlePowerKeyLongPress = "ignore";
      HandleSuspendKey = "ignore";
      HandleSuspendKeyLongPress = "ignore";
    };

    systemd.services.fn-power = {
      description = "Power off on Fn+Power, Space on bare Power";
      wantedBy = [ "multi-user.target" ];
      after = [ "systemd-udev-settle.service" ];
      path = [ pkgs.systemd ];
      serviceConfig = {
        ExecStart = fnPower;
        Restart = "always";
        RestartSec = 2;
      };
    };
  };

  chargeLimit = {
    services.udev.extraRules = ''
      ACTION=="add", SUBSYSTEM=="power_supply", KERNEL=="macsmc-battery", ATTR{charge_control_end_threshold}="90"
    '';
  };

  kbdBacklight = {
    systemd.services.kbd-backlight-default = {
      description = "Keyboard backlight at 1% on boot";
      wantedBy = [ "multi-user.target" ];
      after = [ "systemd-backlight@leds:kbd_backlight.service" ];
      serviceConfig.Type = "oneshot";
      script = ''
        f=/sys/class/leds/kbd_backlight/brightness
        [ -e "$f" ] && echo 3 > "$f"
      '';
    };
  };

  ctrlClickRemap = {
    hardware.uinput.enable = true;

    systemd.tmpfiles.rules = [ "d /var/lib/ctrl-click 0755 ${username} users -" ];

    systemd.services.ctrl-click = {
      description = "Ctrl + trackpad click = right click";
      wantedBy = [ "multi-user.target" ];
      after = [ "systemd-udev-settle.service" ];
      serviceConfig = {
        ExecStart = ctrlClick;
        Restart = "always";
        RestartSec = 2;
      };
    };
  };
in {
  imports = [
    inputs.apple-silicon.nixosModules.apple-silicon-support
    ./hardware-configuration.nix
    boot
    asahiNvram
    fnPowerKey
    chargeLimit
    kbdBacklight
    ctrlClickRemap
    ./steam-muvm.nix
    ./llm
    ./system.nix
  ];

  networking.hostName = "salz";
  networking.networkmanager.wifi.backend = "iwd";

  hardware.asahi = {
    enable = true;
    extractPeripheralFirmware = true;
    peripheralFirmwareDirectory = /boot/vendorfw;
  };

  services.udev.extraRules = ''
    ACTION=="add", SUBSYSTEM=="input", KERNEL=="input*", ATTR{name}=="Apple SPI Trackpad", RUN+="${pkgs.coreutils}/bin/chown ${username} %S%p/inhibited"
  '';

  services.udev.packages = [
    (pkgs.writeTextDir "lib/udev/rules.d/70-glorious.rules" ''
      SUBSYSTEM=="hidraw", ATTRS{idVendor}=="258a", ATTRS{idProduct}=="0036|0027|0033", TAG+="uaccess"
    '')
  ];

  home-manager.users.${username} = {
    imports = [
      ./home/pi
      ./home/battery-saver.nix
      ./home/orbitty
    ];

    kuan.zenProfile = "zaxr8uqr.Default Profile";

    wayland.windowManager.hyprland.settings = {
      monitor = [
        {
          output = "eDP-1";
          mode = "preferred";
          position = "0x0";
          scale = 2;
        }
        {
          output = "";
          mode = "preferred";
          position = "auto";
          scale = 1;
        }
      ];
      config.xwayland.force_zero_scaling = false;
    };
  };

  system.stateVersion = "25.11";
}
