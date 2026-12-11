{ pkgs, inputs, ... }: {
  home.packages = with pkgs; [
    inputs.zen-browser.packages.${pkgs.stdenv.hostPlatform.system}.default
    firefox
    nautilus
    obs-studio
    vesktop
    prismlauncher
    projectlibre
    ani-cli

    awww
    brightnessctl
    hyprshot
    wl-clipboard
    pavucontrol
    nwg-look
    nwg-displays
    impala

    xf86_input_wacom
    libwacom

    tree
    yazi
    glow
    unzip
    ripgrep
    fd
    psmisc
    btop
    dust
    duf
    lsof
    watchexec
    nix-output-monitor

    git-lfs
    lazygit
    jujutsu
    jjui
    mosquitto
    lazysql
    nodejs
    rustup
    openjdk
    maven
    gradle
    godot

    gcc
    clang-tools
    cmake
    ninja
    gnumake
    lldb
  ];
}
