{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    comin.url = "github:nlewo/comin";
  };

  outputs = { self, nixpkgs, comin }: {
    nixosConfigurations.student-laptop = nixpkgs.lib.nixosSystem {
      system = "x86_64-linux";
      modules = [
        comin.nixosModules.default
        ({ pkgs, lib, ... }: {
          users.users.root.password = "test";
	
	  boot.loader.grub.device = lib.mkDefault "/dev/sda";
          fileSystems."/" = lib.mkDefault {
            device = "/dev/disk/by-label/nixos";
            fsType = "ext4";
          };
          services.comin = {
            enable = true;
            hostname = "student-laptop";
            remotes = [{
              name = "origin";
              url = "https://github.com/TheCodingWombat/ljnndc";
              branches.main.name = "main";
            }];
          };

          environment.systemPackages = [ pkgs.hello pkgs.cowsay ];
          system.stateVersion = "24.11";
        })
      ];
    };
  };
}

