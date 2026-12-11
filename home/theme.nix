{ config, lib, pkgs, ... }:
let
  sans = "Inter";
  mono = "Maple Mono NF";

  cfg = config.kuan.theme;
  palettes = import ./palette.nix;

  schemeDir = mode:
    let p = palettes.${mode} // { inherit mode; };
    in pkgs.runCommand "kuan-theme-${mode}" { } (''
      mkdir -p $out
    '' + lib.concatStrings (lib.mapAttrsToList (name: render: ''
      cp ${pkgs.writeText "kuan-theme-${mode}-${name}" (render p)} $out/${name}
    '') cfg.files));

  dark = schemeDir "dark";
  light = schemeDir "light";

  theme = import ./lib/mkToggle.nix pkgs {
    name = "theme";
    stateFile = ''"${cfg.stateDir}/mode"'';
    default = "dark";
    writeFirst = true;
    runtimeInputs = with pkgs; [ gnused procps dconf awww hyprland neovim ];
    preamble = ''
      STATE="${cfg.stateDir}"

      link() {
        case "$1" in
          light) dir=${light} ;;
          *)     dir=${dark} ;;
        esac
        ln -sfn "$dir" "$STATE/current"
      }

      reload() {
        local mode="$1" dir="$STATE/current"
        pkill -USR1 -x 'kitty|\.kitty-wrapped' || true
        for s in "''${XDG_RUNTIME_DIR:-/run/user/$(id -u)}"/nvim.*.0; do
          [ -S "$s" ] && timeout 2 nvim --server "$s" --remote-expr 'execute("lua KuanTheme()")' >/dev/null 2>&1 || true
        done
        if [ "$mode" = light ]; then
          dconf write /org/gnome/desktop/interface/color-scheme "'prefer-light'" || true
          dconf write /org/gnome/desktop/interface/gtk-theme "'adw-gtk3'" || true
        else
          dconf write /org/gnome/desktop/interface/color-scheme "'prefer-dark'" || true
          dconf write /org/gnome/desktop/interface/gtk-theme "'adw-gtk3-dark'" || true
        fi
        dconf write /org/gnome/desktop/interface/accent-color "'$(cat "$dir/gtk-accent")'" || true
        if [ -n "''${HYPRLAND_INSTANCE_SIGNATURE:-}" ]; then
          hyprctl --batch "$(sed -n 's/^\([^ ]*\) = \(.*\)$/keyword \1 \2;/p' "$dir/hyprland.conf")" >/dev/null || true
          awww clear "$(cat "$dir/wallpaper")" >/dev/null 2>&1 || true
        fi
      }
    '';
    states = [
      {
        state = "dark";
        command = "dark";
        set = "link dark; reload dark";
      }
      {
        state = "light";
        command = "light";
        set = "link light; reload light";
      }
    ];
    extraCommands.link = ''[ -f "$STATE_FILE" ] || write_state dark; link "$(read_state)"'';
  };

  packages = {
    home.packages = with pkgs; [
      theme.package
      inter
      maple-mono.NF
    ];
  };
in {
  imports = [ packages ];

  options.kuan.theme = {
    stateDir = lib.mkOption {
      type = lib.types.str;
      default = "${config.xdg.stateHome}/kuan-theme";
      readOnly = true;
      description = "Holds `mode` and `current`, the active scheme's file set.";
    };

    files = lib.mkOption {
      type = lib.types.attrsOf (lib.types.functionTo lib.types.str);
      default = { };
      description = ''
        Themed files, rendered once per scheme from its palette (palette.nix
        plus `mode`). Each lands at <stateDir>/current/<name>.
      '';
    };
  };

  config = {
    kuan.theme.files.wallpaper = p: lib.removePrefix "#" p.base;
    kuan.theme.files.gtk-accent = p: p.gtkAccent;

    home.activation.kuanTheme = lib.hm.dag.entryBetween [ "onFilesChange" ] [ "linkGeneration" ] ''
      run ${theme.package}/bin/theme link
    '';

    xdg.desktopEntries.theme-toggle = {
      name = "Toggle light / dark";
      genericName = "Colour scheme";
      exec = "theme toggle";
      terminal = false;
      categories = [ "Settings" ];
    };

    fonts.fontconfig = {
      enable = true;
      defaultFonts = {
        sansSerif = [ sans ];
        monospace = [ mono ];
      };
    };

    gtk = {
      enable = true;
      theme = {
        name = "adw-gtk3-dark";
        package = pkgs.adw-gtk3;
      };
      font = {
        name = sans;
        size = 11;
      };
      gtk4.theme = null;
    };

    dconf.settings."org/gnome/desktop/interface" = {
      font-name = "${sans} 11";
      document-font-name = "${sans} 11";
      monospace-font-name = "${mono} 11";
      cursor-blink = false;
      enable-animations = false;
    };

    qt = {
      enable = true;
      platformTheme.name = "adwaita";
      style.name = "adwaita-dark";
    };
  };
}
