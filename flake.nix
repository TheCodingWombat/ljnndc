{
  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

  outputs = { self, nixpkgs }: {
    nixosConfigurations.student-laptop = nixpkgs.lib.nixosSystem {
      system = "x86_64-linux";
      modules = [
        ({ pkgs, lib, ... }: {
          users.users.root.password = "test";
          boot.loader.grub.device = lib.mkDefault "nodev";
          fileSystems."/" = lib.mkDefault {
            device = "/dev/disk/by-label/nixos";
            fsType = "ext4";
          };

          # Trust your host PC's Harmonia cache
          nix.settings = {
            substituters = [
              "http://10.0.2.2:5000"
              "https://nixos.org"
            ];
            trusted-public-keys = [
              "student-cache-1:iBWujBtuk2+V89Bw/kBCpVOqukySc7wgNAY8JHorkQQ="
              "cache.nixos.org-1:6NCHdD59X431o0gWypbMrAURkbJ16ZPMQFGspcDShjY="
            ];
          };

          # Zero-evaluation updater: reads 1-line pointer from GitHub, fetches closure from Harmonia
          systemd.services.harmonia-deploy = {
            description = "Deploy pre-built NixOS closure from Harmonia";
            restartIfChanged = false;
            after = [ "network-online.target" ];
            wants = [ "network-online.target" ];
            path = [ pkgs.curl pkgs.nix pkgs.systemd ];
            script = ''
              TARGET=$(curl -fsSL "https://raw.githubusercontent.com/TheCodingWombat/ljnndc/main/latest-system?$(date +%s)")
              CURRENT=$(readlink -f /run/current-system)
              if [ -n "$TARGET" ] && [ "$TARGET" != "$CURRENT" ]; then
                nix-store -r "$TARGET"
                nix-env -p /nix/var/nix/profiles/system --set "$TARGET"
                "$TARGET/bin/switch-to-configuration" switch
              fi
            '';
          };

          systemd.timers.harmonia-deploy = {
            wantedBy = [ "timers.target" ];
            timerConfig = {
              OnBootSec = "15s";
              OnUnitActiveSec = "30s";
            };
          };

          environment.systemPackages = [ pkgs.hello pkgs.cowsay pkgs.lolcat ];
          system.stateVersion = "24.11";
        })
      ];
    };
  };
}

