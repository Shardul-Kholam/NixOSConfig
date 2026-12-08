{
    description = "NixOS Dendritic Configuration";

    inputs = {
	nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

    	home-manager = {
	    url = "github:nix-community/home-manager";
	    inputs.nixpkgs.follows = "nixpkgs";
    	};

	flake-parts.url = "github:hercules-ci/flake-parts";

	import-tree.url = "github:vic/import-tree";
    };

    outputs = inputs:
	inputs.flake-parts.lib.mkFlake { inherit inputs; } {
	    systems = [ "x86_64-linux" ];

	    imports = [
		inputs.flake-parts.flakeModules.modules
		(inputs.import-tree ./modules)
	    ];
	};
}
