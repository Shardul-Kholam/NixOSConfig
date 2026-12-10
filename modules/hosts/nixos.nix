{ config, inputs, ... }:

{
    flake.nixosConfigurations.nixos =
        inputs.nixpkgs.lib.nixosSystem {
            system = "x86_64-linux";

            modules = [
                ../../hosts/nixos/hardware-configuration.nix

                inputs.home-manager.nixosModules.home-manager

		config.flake.modules.nixos.session
                config.flake.modules.nixos.file-manager
                config.flake.modules.nixos.system
                config.flake.modules.nixos.desktop
                config.flake.modules.nixos.controls
                config.flake.modules.nixos.virtualization

                {
                    home-manager.useGlobalPkgs = true;
                    home-manager.useUserPackages = true;

                    home-manager.users.shard = {
                        imports = [
			    config.flake.modules.homeManager.session
                            config.flake.modules.homeManager.file-manager
                            config.flake.modules.homeManager.user
                            config.flake.modules.homeManager.desktop
                            config.flake.modules.homeManager.controls
                            config.flake.modules.homeManager.appearance
                            config.flake.modules.homeManager.development
                        ];
                    };
                }
            ];
        };
}
