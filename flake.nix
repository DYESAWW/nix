{
	inputs = {
		nixpkgs.url = "https://channels.nixos.org/nixpkgs-unstable/nixexprs.tar.zst";
		
		spicetify-nix = {
			url = "github:Gerg-L/spicetify-nix";
			inputs.nixpkgs.follows = "nixpkgs";
		};

		zen-browser = {
			url = "github:0xc000022070/zen-browser-flake";
			inputs.nixpkgs.follows = "nixpkgs";
		};

		home-manager = {
			url = "github:nix-community/home-manager";
			inputs.nixpkgs.follows = "nixpkgs";
		};

		aagl = {
			url = "github:ezKEa/aagl-gtk-on-nix";
			inputs.nixpkgs.follows = "nixpkgs";
		};

		sops-nix = {
			url = "github:Mic92/sops-nix";
			inputs.nixpkgs.follows = "nixpkgs";
		};

		catppuccin = {
			url = "github:catppuccin/nix";
			inputs.nixpkgs.follows = "nixpkgs";
		};

		nix-monitor = {
			url = "github:antonjah/nix-monitor";
		};

		helium = {
			url = "github:AlvaroParker/helium-nix";
			inputs.nixpkgs.follows = "nixpkgs";
		};

		serein = {
			url = "github:ViceVerse-cz/Serein";
			inputs.nixpkgs.follows = "nixpkgs";
		};
	};

	outputs = inputs@{ self, nixpkgs, home-manager, ... }: {
		nixosConfigurations.DYESAW-PC = nixpkgs.lib.nixosSystem {
			specialArgs = { inherit inputs; };
			modules = [
				{ nixpkgs.hostPlatform = "x86_64-linux"; }
				./configuration.nix
				inputs.sops-nix.nixosModules.sops
				inputs.aagl.nixosModules.default
				inputs.catppuccin.nixosModules.catppuccin
				home-manager.nixosModules.home-manager
				{
					nix.settings = inputs.aagl.nixConfig;
					programs.honkers-railway-launcher.enable = true;
				}
				{
					home-manager.useGlobalPkgs = true;
					home-manager.useUserPackages = true;
					home-manager.extraSpecialArgs = { inherit inputs; };
					home-manager.users.DYESAW = {
						imports = [
							inputs.spicetify-nix.homeManagerModules.spicetify
							inputs.nix-monitor.homeManagerModules.default
							inputs.catppuccin.homeModules.catppuccin
							./home.nix
						];
						programs.nix-monitor = {
							enable = true;
							rebuildCommand = [
								"bash" "-c"
								"sudo nixos-rebuild switch --flake ~/.config/nixos#DYESAW-PC 2>&1"
							];
						};
					};
				}
			];
		};
	};
}