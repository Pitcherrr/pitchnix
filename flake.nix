{
  description = "Merged NixOS + Omarchy + Home Manager config for Pitch";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-25.05";

    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    omarchy-nix = {
      url = "github:henrysipp/omarchy-nix";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.home-manager.follows = "home-manager";
    };

    nixos-hardware.url = "github:NixOS/nixos-hardware";
  };

  outputs = { nixpkgs, omarchy-nix, home-manager, nixos-hardware, ... }: let
    system = "x86_64-linux";
  in {
    nixosConfigurations.nixos = nixpkgs.lib.nixosSystem {
      inherit system;

      modules = [
        ./hardware-configuration.nix

        # Hardware modules
        nixos-hardware.nixosModules.common-cpu-amd
        nixos-hardware.nixosModules.common-cpu-amd-pstate
        nixos-hardware.nixosModules.common-gpu-amd
        nixos-hardware.nixosModules.common-pc-laptop
        nixos-hardware.nixosModules.common-pc-laptop-ssd

        # Omarchy system module
        omarchy-nix.nixosModules.default

        # Home-manager
        home-manager.nixosModules.home-manager

        # Main system configuration
        {
          #########################
          ### NIX + SYSTEM BASICS
          #########################

          nix.settings.experimental-features = ["nix-command" "flakes"];
          nixpkgs.config.allowUnfree = true;

          networking.hostName = "nixos";
          networking.networkmanager.enable = true;

          time.timeZone = "Australia/Brisbane";

          i18n.defaultLocale = "en_GB.UTF-8";
          i18n.extraLocaleSettings = {
            LC_ADDRESS = "en_AU.UTF-8";
            LC_IDENTIFICATION = "en_AU.UTF-8";
            LC_MEASUREMENT = "en_AU.UTF-8";
            LC_MONETARY = "en_AU.UTF-8";
            LC_NAME = "en_AU.UTF-8";
            LC_NUMERIC = "en_AU.UTF-8";
            LC_PAPER = "en_AU.UTF-8";
            LC_TELEPHONE = "en_AU.UTF-8";
            LC_TIME = "en_AU.UTF-8";
          };

          #########################
          ### BOOTLOADER
          #########################

          boot.loader.grub = {
            enable = true;
            device = "nodev";
            efiSupport = true;
          };
          boot.loader.efi.canTouchEfiVariables = true;

          # Kernel modules
          boot.kernelModules = ["usb-storage" "uas"];

          #########################
          ### FILESYSTEMS
          #########################

          boot.supportedFilesystems = [ "ntfs" ];

          fileSystems."/run/media/pitch/stuff" = {
            device = "/dev/sda2";
            fsType = "ntfs-3g";
            options = [ "rw" "uid=1000" "nofail" ];
          };

          #########################
          ### USERS
          #########################

          users.users.pitch = {
            isNormalUser = true;
            description = "Pitch user";
            home = "/home/pitch";
            shell = nixpkgs.legacyPackages.${system}.zsh;
            extraGroups = ["wheel" "networkmanager"];
          };

          programs.zsh.enable = true;

          #########################
          ### OMARCHY CONFIG
          #########################

          omarchy = {
            full_name = "Tom Pitcher";
            email_address = "tomhkpitcher@gmail.com";
            theme = "tokyo-night";
            theme_overrides.wallpaper_path = "/home/pitch/images/wallpaper.jpg";
            monitors = ["eDP-1,2880x1800@90,0x0,1.5"];
          };

          #########################
          ### HOME-MANAGER CONFIG
          #########################

          home-manager = {
            useGlobalPkgs = true;
            useUserPackages = true;

            users.pitch = {
              imports = [ omarchy-nix.homeManagerModules.default ];
              home.stateVersion = "25.05";
              nixpkgs.config.allowUnfree = true;
            };
          };

          #########################
          ### STATE VERSION
          #########################

          system.stateVersion = "25.05";
        }
      ];
    };
  };
}

