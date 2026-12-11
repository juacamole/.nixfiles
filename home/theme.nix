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

  theme = pkgs.writeShellApplication {
    name = "theme";
    runtimeInputs = with pkgs; [ coreutils gnused procps dconf awww hyprland neovim ];
    text = ''
      STATE="${cfg.stateDir}"
      mkdir -p "$STATE"

      read_mode() { if [ -f "$STATE/mode" ]; then cat "$STATE/mode"; else echo dark; fi; }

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

      set_mode() {
        printf '%s\n' "$1" > "$STATE/mode"
        link "$1"
        reload "$1"
      }

      case "''${1:-}" in
        dark|light) set_mode "$1" ;;
        toggle)     if [ "$(read_mode)" = light ]; then set_mode dark; else set_mode light; fi ;;
        status)     read_mode ;;
        link)       [ -f "$STATE/mode" ] || printf 'dark\n' > "$STATE/mode"; link "$(read_mode)" ;;
        apply)      link "$(read_mode)"; reload "$(read_mode)" ;;
        *) echo "usage: theme {dark|light|toggle|status|link|apply}" >&2; exit 2 ;;
      esac
    '';
  };

  packages = {
    home.packages = with pkgs; [
      theme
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
      run ${theme}/bin/theme link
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
