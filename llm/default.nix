{ pkgs, lib, inputs, ... }: {
  services.ollama = {
    enable = true;
    package = pkgs.ollama-vulkan;
    user = "ollama";
    group = "ollama";
    home = "/var/lib/ollama";

    environmentVariables = {
      OLLAMA_MAX_LOADED_MODELS = "1";
      OLLAMA_FLASH_ATTENTION = "1";
      OLLAMA_LOAD_TIMEOUT = "15m";
      OLLAMA_CONTEXT_LENGTH = "262144";
      HK_SYSMEM = "59055800320";
    } // inputs.honeypatch.lib.env pkgs;
  };

  systemd.services.ollama.serviceConfig.DynamicUser = lib.mkForce false;

  swapDevices = [{
    device = "/var/lib/swapfile";
    size = 16 * 1024;
  }];

  environment.systemPackages = [
    (import ./llama-cpp.nix { inherit pkgs inputs; })
    inputs.allam.packages.${pkgs.stdenv.hostPlatform.system}.default
    inputs.workbench.packages.${pkgs.stdenv.hostPlatform.system}.default
  ];

  boot.kernelParams = [ "asahi.debug_flags=0x1000000000000" ];
}
