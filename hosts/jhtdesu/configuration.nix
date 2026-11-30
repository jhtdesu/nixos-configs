{ pkgs, ... }: {
  imports = [
    ./hardware-configuration.nix
    ./boot.nix
    ../../modules/system.nix
    ../../modules/desktop.nix
    ../../modules/dev-tools.nix
    ../../modules/server.nix
    ../../modules/ai.nix
  ];

  networking.hostName = "jhtdesu";
  networking.networkmanager.enable = true;
  systemd.services.NetworkManager-wait-online.enable = false;
  services.displayManager.sessionPackages = [ pkgs.niri ];

  users.users.yukii = {
    isNormalUser = true;
    description = "Yukii";
    extraGroups = [ "networkmanager" "wheel" "docker" ];
    shell = pkgs.fish;
  };

  environment.pathsToLink = [
    "/share/applications"
    "/share/xdg-desktop-portal"
    "/share/niri"
  ];

  programs.fish.enable = true;
  security.pam.services.swaylock = {};
  programs.ssh.startAgent = true;
  programs.ssh.extraConfig = ''
    AddKeysToAgent yes
  '';
  i18n.inputMethod = {
    enable = true;
    type = "fcitx5";
    fcitx5.addons = with pkgs; [
      fcitx5-bamboo
      fcitx5-gtk
    ];
  };

  services.dbus.enable = true;
  programs.openvpn3.enable = true;
  services.resolved.enable = true;

  environment.systemPackages = with pkgs; [
    git brave wget curl
  ];

  environment.variables = {
    EDITOR = "nvim";
    VISUAL = "nvim";
  };

  system.stateVersion = "25.11";
}
