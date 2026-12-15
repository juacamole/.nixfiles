{ pkgs, inputs }:

inputs.honeypatch.lib.llama pkgs ((pkgs.llama-cpp.override { vulkanSupport = true; }).overrideAttrs (old: {
  version = "200";

  src = pkgs.fetchFromGitHub {
    owner = "ggml-org";
    repo = "llama.cpp";
    rev = "d2640767401fd480bd939b18209b460b57a648a4";
    hash = "sha256-0feJ8EUjAizMQcDmYy3/gTXR7EW5xMyYriW2sD7dW/8=";
    leaveDotGit = true;
    postFetch = ''
      git -C "$out" rev-parse --short HEAD > $out/COMMIT
      find "$out" -name .git -print0 | xargs -0 rm -rf
    '';
  };

  npmRoot = "ui/apps/chat";

  npmDepsHash = "sha256-DTRhawes52okfj8z8F5fhrU7KeAOUoxyAcb1xaaRyiw=";

  patches = (old.patches or [ ]) ++ [
    ../patches/ggml-vulkan-desktop-friendly.patch
    ../patches/llama-inkling2-ubatch-cap.patch
  ];
}))
