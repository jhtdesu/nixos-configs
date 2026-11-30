{ pkgs, ... }: {
  services.ollama = {
    enable = true;
    package = pkgs.ollama-vulkan;
    # Uncomment to declaratively pre-pull models:
    # loadModels = [
    #   "qwen3.5:4b"
    #   "qwen3:4b"
    # ];
  };
}
