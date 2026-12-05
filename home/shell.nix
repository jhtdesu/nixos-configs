{ pkgs, ... }: {
  programs.fish = {
    enable = true;
    interactiveShellInit = ''
      set fish_greeting
      if not set -q SSH_AUTH_SOCK
        set -gx SSH_AUTH_SOCK "$XDG_RUNTIME_DIR/ssh-agent.socket"
      end
    '';
    shellAliases = {
      update = "nh os switch ~/nixos-configs";
      clean = "nh clean all --keep 2 2>/dev/null";
      code = "code --ozone-platform-hint=auto";
      bios = "sudo systemctl reboot --firmware-setup";
      windows = "sudo grub-reboot 'Windows Boot Manager (on /dev/nvme0n1p1)' && reboot";
      optimise = "nix-store --optimise";
      clean-dotnet = "rm -rf ~/.nuget/packages";
      warp = "sudo warp-svc";
    };
    functions = {
      headless = {
        body = ''
          set -l bl /sys/class/backlight/intel_backlight/bl_power
          if systemctl is-active --quiet greetd
            sudo sh -c "trap \"\" HUP; systemctl stop greetd && sleep 1 && setterm --blank force --term linux > /dev/tty1 && { [ ! -w $bl ] || echo 4 > $bl; }"
            and echo "Headless mode ON (greetd stopped, display off)"
          else
            sudo sh -c "{ [ ! -w $bl ] || echo 0 > $bl; } && setterm --blank poke --term linux > /dev/tty1 && systemctl start greetd"
            and echo "Headless mode OFF (display on, greetd started)"
          end
        '';
      };
      try = {
        body = ''
          set -l pkg $argv[1]
          set -l cmd $argv[1]
          if test (count $argv) -ge 2
            set cmd $argv[2]
          end
          set -l my_temp_dir (mktemp -d)
          echo "📦 Sandbox Created: $my_temp_dir"
          nix-shell -p $pkg --run "HOME=$my_temp_dir $cmd"
          rm -rf $my_temp_dir
          echo "🗑️ Sandbox Deleted: $my_temp_dir"
        '';
      };
    };
    plugins = [
      {
        name = "fzf-fish";
        src = pkgs.fishPlugins.fzf-fish.src;
      }
    ];
  };
}
