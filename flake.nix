{
  description = "NixOS configuration";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    home-manager.url = "github:nix-community/home-manager";
    home-manager.inputs.nixpkgs.follows = "nixpkgs";
    nix-flatpak.url = "github:gmodena/nix-flatpak/?ref=latest";
    disko.url = "github:nix-community/disko/latest";
    disko.inputs.nixpkgs.follows = "nixpkgs";
    nix-gaming.url = "github:fufexan/nix-gaming";
    artcraft.url = "github:devitek/artcraft-nixos";
    linuwowo = {
      url = "github:loystonpais/linuwowo";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    stylix = { 
        url = "github:nix-community/stylix";
        inputs.nixpkgs.follows = "nixpkgs";
    };
    nixvim = {
        url = "github:nix-community/nixvim";
    };
    dms = {
      url = "github:duxlabs-dev/dux-shell/stable";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    dms-plugin-registry = {
    	url = "github:duxlabs-dev/dux-plugin-registry";
        inputs.nixpkgs.follows = "nixpkgs";
    };
    dux-greeter = {
      url = "github:duxlabs-dev/dux-greeter";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    niri = {
      url = "github:epireyn/niri-flake";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    creamlinux-installer = {
      type = "github";
      owner = "Novattz";
      repo = "creamlinux-installer";
      flake = false;
    };
    zen-browser = {
    url = "github:0xc000022070/zen-browser-flake";
     inputs = {
      nixpkgs.follows = "nixpkgs";
      home-manager.follows = "home-manager";
     };
    };
    sops-nix = {
      url = "github:Mic92/sops-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nix-vscode-extensions.url = "github:nix-community/nix-vscode-extensions";
    spicetify-nix.url = "github:Gerg-L/spicetify-nix";
    nixcord.url = "github:kaylorben/nixcord";
    sls-steam = {
  	url = "github:AceSLS/SLSsteam";
  	inputs.nixpkgs.follows = "nixpkgs";
    };
    accela = {
      url = "github:ciscosweater/enter-the-wired";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    catppuccinifier = {
    	url = "github:lighttigerXIV/catppuccinifier";
    	inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = inputs@{ self, nixpkgs, home-manager, nix-flatpak, stylix, nixvim, dms, niri, spicetify-nix, nixcord, nix-vscode-extensions, creamlinux-installer, sops-nix, disko, sls-steam, accela, nix-gaming, artcraft, catppuccinifier, linuwowo, ... }: 

{
    
    nixosConfigurations = {
      amaterasu = nixpkgs.lib.nixosSystem {
	    system = "x86_64-linux";
	    specialArgs = {inherit inputs;};
        modules = [
          # Imports essential system-related configurations
          ./hosts/amaterasu/configuration.nix
	  #./hosts/amaterasu/disko.nix
          ./hosts/amaterasu/hardware-configuration.nix
          # Imports Nix related-modules
          home-manager.nixosModules.home-manager
          nix-flatpak.nixosModules.nix-flatpak
          stylix.nixosModules.stylix
	  disko.nixosModules.disko
	  linuwowo.nixosModules.default
	  artcraft.nixosModules.default
	  # inputs.acer-rgb-module.nixosModules.default -Broken
	  sops-nix.nixosModules.sops
          inputs.niri.nixosModules.niri
	        inputs.dux-greeter.nixosModules.default
	        # Imports other system-related modules
                ./modules/nixos/apps/flatpak.nix
	        ./modules/nixos/apps/steam.nix
	        ./modules/nixos/hardware/nvidia.nix # DO NOT LOAD WITH GPU PASSTROUGH
		#./modules/nixos/hardware/gpupasstrough.nix # PICK THIS OR NVIDIA MODULE
	        ./modules/nixos/apps/syncthing.nix
          # Setups Home Manager for "Lady Hayya" (AKA: the penname the girl who wrote all this code :3)
          {
            home-manager = { 
               useGlobalPkgs = true;
               useUserPackages = true;
	             extraSpecialArgs = { inherit inputs; };
               users.ladyhayya = { 
                  imports = [
		              # Imports the Home.nix file. (AKA: the most essential Home Manager file :P)
                  ./hosts/amaterasu/home.nix
		              # Imports the required configurations for Niri (my Tiling Compositor of choice) and DankMaterialShell (the Shell on top of Niri)
		              ./modules/home-manager/desktop/niri.nix
		              ./modules/home-manager/desktop/dankmaterialshell.nix
		              # Imports some configurations for apps I declare in Home Manager
		              ./modules/home-manager/apps/emulation.nix
		              ./modules/home-manager/apps/distrobox.nix
			      ./modules/home-manager/apps/rclone.nix
		              ./modules/home-manager/apps/zenbrowser.nix
		              ./modules/home-manager/apps/obsidian.nix
		              ./modules/home-manager/apps/spotify.nix # Actually Spiceitfy :P
		              ./modules/home-manager/apps/discord.nix # Actually Nixcord, which configures Vesktop not the Official Discord app :P
			      ./modules/home-manager/apps/vscode.nix
		              ./modules/home-manager/apps/kdeconnect.nix
		              ./modules/home-manager/apps/lutris.nix
		              ./modules/home-manager/apps/mangohud.nix
		              ./modules/home-manager/apps/kitty.nix # :3
		              ./modules/home-manager/apps/neovim.nix # should be Nixvim instead, idk work the same for me :P
		              # Imports the configuration of my shell and some TUI utilities.
		              ./modules/home-manager/shell/zsh.nix
		              ./modules/home-manager/shell/git.nix
		              # Imports the module that actually make some of the ones listed above work. 
		              # Thanks for the authors, these are incredibly useful :D
                  nixvim.homeModules.nixvim
		              nixcord.homeModules.nixcord
                  inputs.sops-nix.homeManagerModules.sops
		              spicetify-nix.homeManagerModules.default	
		              inputs.zen-browser.homeModules.beta
                  inputs.dms.homeModules.dank-material-shell
                  inputs.dms.homeModules.niri
                  ];
               };
             };
          }
        ];
      };
    };

  };
}
