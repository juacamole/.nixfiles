{ pkgs }:

(pkgs.llama-cpp.override { vulkanSupport = true; }).overrideAttrs (old: {
  version = "200";

  src = pkgs.fetchFromGitHub {
    owner = "ggml-org";
    repo = "llama.cpp";
    rev = "8d60873dfb8619f2b5ed31adfbab07cccb40db5c";
    hash = "sha256-Vhdoalgwea8g/06DkrVr/uXjqZ5NvV9nBcnVfe4HQFU=";
    leaveDotGit = true;
    postFetch = ''
      git -C "$out" rev-parse --short HEAD > $out/COMMIT
      find "$out" -name .git -print0 | xargs -0 rm -rf
    '';
  };

  npmRoot = "ui/apps/chat";

  npmDepsHash = "sha256-3kJJJGgPvtoRozjjvXJ97ljxzt0tshwi88UUd1D3VsI=";

  patches = (old.patches or [ ]) ++ [
    ./ggml-vulkan-desktop-friendly.patch
    ./llama-inkling2-ubatch-cap.patch
  ];
})
