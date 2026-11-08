{
  description = "Flake for Ash's config";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

    disko = {
      url = "github:nix-community/disko";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Packages not available in nixpkgs/elsewhere
    mypkgs-ash = {
      url = "path:./nixos/packages";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Remote flake modules
    zgsld-agetty = {
      url = "github:AshAmetrine/zgsld-agetty";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    wrappers = {
      url = "github:midischwarz12/nix-wrappers";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Remote flake packages
    ash-quickshell-flake = {
      url = "github:ashametrine/ash-quickshell";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    codex-cli-nix = {
      url = "github:sadjow/codex-cli-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nvf = {
      url = "github:NotAShelf/nvf";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    {
      self,
      nvf,
      nixpkgs,
      disko,
      mypkgs-ash,
      ash-quickshell-flake,
      codex-cli-nix,
      wrappers,
      zgsld-agetty,
    }:
    let
      lib = nixpkgs.lib;
      systems = [ "x86_64-linux" ];
      forAllSystems = lib.genAttrs systems;
      overlay =
        final: prev:
        let
          system = prev.stdenv.hostPlatform.system;
        in
        {
          ashpkgs = mypkgs-ash.packages.${system};
          ash-quickshell = ash-quickshell-flake.packages.${system}.default;
          codex = codex-cli-nix.packages.${system}.default;
        };
      nixpkgs-overlay-module = (
        { ... }:
        {
          nixpkgs.overlays = [ overlay ];
        }
      );
    in
    {
      overlays.default = overlay;

      formatter = forAllSystems (system: nixpkgs.legacyPackages.${system}.nixfmt-tree);

      devShells = forAllSystems (
        system:
        let
          pkgs = nixpkgs.legacyPackages.${system};
        in
        {
          default = pkgs.mkShell {
            packages = with pkgs; [
              nixd
              nixfmt
              nixfmt-tree
              stylua
            ];
          };
        }
      );

      nixosConfigurations = {
        l15v3 = nixpkgs.lib.nixosSystem {
          system = "x86_64-linux";
          modules = [
            nvf.nixosModules.default
            nixpkgs-overlay-module
            disko.nixosModules.disko
            wrappers.nixosModules.system-wrappers
            zgsld-agetty.nixosModules.default

            ./nixos/hosts/l15v3/l15v3.nix
            ./nixos/hosts/l15v3/disko.nix
            ./nixos/hosts/l15v3/hardware-configuration.nix

            ./nixos/modules/configuration.nix
            # Optional modules
            ./nixos/modules/neovim.nix
            ./nixos/modules/i2p.nix
            ./nixos/modules/tor.nix
            ./nixos/modules/fcitx5.nix
            ./nixos/modules/librewolf.nix
            ./nixos/modules/gtk-theme.nix
            ./nixos/modules/wayland.nix
          ];
        };
        installationIso = nixpkgs.lib.nixosSystem {
          system = "x86_64-linux";
          modules = [ ./nixos/hosts/installation/installation.nix ];
        };
        codexVM = nixpkgs.lib.nixosSystem {
          system = "x86_64-linux";
          modules = [
            nixpkgs-overlay-module
            ./nixos/hosts/codex-vm/vm.nix
          ];
        };
      };

      apps = forAllSystems (system: {
        disko = {
          type = "app";
          program = "${disko.packages.${system}.disko}/bin/disko";
        };
        codex-vm = {
          type = "app";
          program = "${self.nixosConfigurations.codexVM.config.system.build.vm}/bin/run-codex-vm-vm";
        };
      });

      images = {
        installation = self.nixosConfigurations.installationIso.config.system.build.isoImage;
      };
    };
}
