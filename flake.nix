{
  nixConfig = {
    extra-substituters = ["https://cache.numtide.com"];
    extra-trusted-public-keys = [
      "niks3.numtide.com-1:DTx8wZduET09hRmMtKdQDxNNthLQETkc/yaX7M4qK0g="
    ];
  };

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    nixos-wsl.url = "github:nix-community/NixOS-WSL/main";

    home-manager.url = "github:nix-community/home-manager";
    home-manager.inputs.nixpkgs.follows = "nixpkgs";

    llm-agents.url = "github:numtide/llm-agents.nix";

    firstmate-nix.url = "git+https://github.com/redmac135/firstmate-nix.git?ref=dev";
    firstmate-nix.inputs.nixpkgs.follows = "nixpkgs";

    treehouse.url = "github:kunchenguid/treehouse";
    treehouse.inputs.nixpkgs.follows = "nixpkgs";
  };

  outputs = {
    self,
    nixpkgs,
    nixos-wsl,
    home-manager,
    llm-agents,
    firstmate-nix,
    treehouse,
    ...
  }: let
    systems = [
      "aarch64-linux"
      "x86_64-linux"
    ];

    mkNixos = system: hostName:
      nixpkgs.lib.nixosSystem {
        inherit system;
        modules = [
          nixos-wsl.nixosModules.default
          ./configuration.nix
          {networking.hostName = hostName;}

          home-manager.nixosModules.home-manager
          {
            home-manager.useGlobalPkgs = true;
            home-manager.useUserPackages = true;
            home-manager.users.ezhao = import ./home.nix;
          }

          {
            nixpkgs.overlays = [
              firstmate-nix.overlays.default
              overlay
            ];
          }
        ];
      };

    overlay = final: prev: let
      system = final.stdenv.hostPlatform.system;
      llmAgents = llm-agents.packages.${system};
    in {
      llmAgents =
        llmAgents
        // {
          # Run Pi on Node instead of a Bun-compiled binary.
          pi = llmAgents.pi.override {useBun = false;};
        };
      # Upstream's TestPruneSkipsUnmergedCommit is flaky in sandboxed closure
      # builds; its package is tested upstream.
      treehouse = treehouse.packages.${system}.default.overrideAttrs {doCheck = false;};
      noMistakes = final.callPackage ./packages/no-mistakes.nix {};
      infinitary = final.callPackage ./packages/infinitary.nix {};
    };
  in {
    packages = nixpkgs.lib.genAttrs systems (system: let
      pkgs = nixpkgs.legacyPackages.${system};
    in {
      noMistakes = pkgs.callPackage ./packages/no-mistakes.nix {};
      infinitary = pkgs.callPackage ./packages/infinitary.nix {};
      inherit (pkgs) nix-update;
    });

    nixosConfigurations = {
      onhandwsl = mkNixos "aarch64-linux" "onhandwsl";
      pancakewsl = mkNixos "x86_64-linux" "pancakewsl";
    };

    devShells = nixpkgs.lib.genAttrs systems (system: {
      tauri = let
        pkgs = nixpkgs.legacyPackages.${system};
      in
        pkgs.mkShell {
          nativeBuildInputs = with pkgs; [
            pkg-config
            wrapGAppsHook4
          ];

          buildInputs = with pkgs; [
            webkitgtk_4_1
            librsvg
            gst_all_1.gst-plugins-base
          ];
        };
    });
  };
}
