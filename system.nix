{ config, lib, pkgs, inputs, username, ... }:
let
  desktop = {
    programs.hyprland.enable = true;
    services.xserver.enable = true;
    environment.sessionVariables.NIXOS_OZONE_WL = "1";

    xdg.portal = {
      enable = true;
      extraPortals = [ pkgs.xdg-desktop-portal-gtk ];
    };

    programs.dconf.enable = true;
    services.gvfs.enable = true;
    services.upower.enable = true;
    services.tailscale.enable = true;
    programs.ssh.enableAskPassword = false;
    environment.systemPackages = [
      (pkgs.jocalsend.overrideAttrs (old: {
        patches = (old.patches or [ ]) ++ [
          ./patches/jocalsend-multicast-bind.patch
          ./patches/jocalsend-client-cert.patch
          ./patches/jocalsend-cert-fingerprint.patch
          ./patches/jocalsend-register-response.patch
        ];
      }))
    ];
    networking.firewall.allowedTCPPorts = [ 53317 ];
    networking.firewall.allowedUDPPorts = [ 53317 ];

    fonts.packages = [ pkgs.nerd-fonts.jetbrains-mono ];
  };

  audio = {
    services.pulseaudio.enable = false;
    security.rtkit.enable = true;

    environment.systemPackages = [ pkgs.alsa-utils ];

    services.pipewire = {
      enable = true;
      alsa.enable = true;
      alsa.support32Bit = true;
      pulse.enable = true;

      extraConfig.pipewire."99-no-x11-bell" = {
        "context.properties"."module.x11.bell" = false;
      };
    };
  };

  sddmTheme = "pixel-hollowknight";

  qylock = pkgs.fetchgit {
    url = "https://github.com/Darkkal44/qylock";
    rev = "c2933f27b655a999911e6699e1b2c67e59cbd428";
    sparseCheckout = [ "themes/${sddmTheme}" ];
    hash = "sha256-6NeaoYnJrjp37fBt/cWqtpgoUHBucIe+qPlEZLIrrNk=";
  };

  sddmThemePackage = pkgs.runCommand "sddm-theme-${sddmTheme}" { } ''
    mkdir -p $out/share/sddm/themes
    cp -r ${qylock}/themes/${sddmTheme} $out/share/sddm/themes/${sddmTheme}
  '';
in {
  imports = [
    desktop
    audio
  ];

  config = lib.mkMerge [
    {
      networking.networkmanager.enable = true;

      time.timeZone = "Europe/Zurich";
      i18n.defaultLocale = "en_US.UTF-8";
      services.xserver.xkb = {
        layout = "ch";
        variant = "";
      };
      console.keyMap = "sg";

      programs.zsh.enable = true;
      users.users.${username} = {
        isNormalUser = true;
        extraGroups = [ "networkmanager" "wheel" "video" "render" "docker" ];
        shell = pkgs.zsh;
      };

      systemd.tmpfiles.rules = [
        "D! ${config.users.users.${username}.home}/temp 0755 ${username} users -"
      ];

      virtualisation.docker.enable = true;
      programs.nix-ld.enable = true;
      programs.bandwhich.enable = true;

      nix.settings.experimental-features = [ "nix-command" "flakes" ];
      nix.gc = {
        automatic = true;
        dates = "weekly";
        options = "--delete-older-than 7d";
      };

      nixpkgs.config.allowUnfree = true;
      nixpkgs.overlays = [
        (final: prev: {
          claude-code = (import inputs.nixpkgs-claude {
            inherit (prev.stdenv.hostPlatform) system;
            config.allowUnfree = true;
          }).claude-code;
        })
      ];
    }

    {
      services.displayManager = {
        defaultSession = "hyprland";
        sddm = {
          enable = true;
          wayland.enable = true;
          theme = sddmTheme;
          extraPackages = with pkgs.qt6; [
            qt5compat
            qtmultimedia
            qtsvg
          ];
        };
      };

      environment.systemPackages = [ sddmThemePackage ];
    }

    {
      hardware.bluetooth = {
        enable = true;
        powerOnBoot = true;

        settings.General = {
          Experimental = true;
          ControllerMode = "dual";
          FastConnectable = true;
        };
      };

      services.blueman.enable = true;
      environment.systemPackages = [ pkgs.adwaita-icon-theme ];
    }
  ];
}
