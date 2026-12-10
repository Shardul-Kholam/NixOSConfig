{
    description = "NixOS Dendritic Configuration";

    inputs = {
	nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

        catppuccin.url = "github:catppuccin/nix";
        catppuccin.inputs.nixpkgs.follows = "nixpkgs";
    	home-manager = {
	    url = "github:nix-community/home-manager";
	    inputs.nixpkgs.follows = "nixpkgs";
    	};

	flake-parts = {
            url = "github:hercules-ci/flake-parts";
            inputs.nixpkgs-lib.follows = "nixpkgs";
        };

	import-tree.url = "github:vic/import-tree";
    };

    outputs = inputs:
	inputs.flake-parts.lib.mkFlake { inherit inputs; } {

	    imports = [
		inputs.flake-parts.flakeModules.modules
		(inputs.import-tree ./modules)
	    ];
	};
}
