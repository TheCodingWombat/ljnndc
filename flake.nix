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
        ({ pkgs, ... }: {
          users.users.root.password = "test";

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

