{
  description = "multi-host nixos config";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    chaotic.url = "github:chaotic-cx/nyx/nyxpkgs-unstable";
    disko = {
      url = "github:nix-community/disko/latest";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    helium-flake = {
      url = "github:oxcl/nix-flake-helium-browser";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    claude-desktop = {
      url = "git+https://git.twinkspace.org/Leo/claude-desktop-flake";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    cheese = {
      url = "git+https://git.twinkspace.org/Leo/cheese";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    # No nixpkgs.follows: CI builds against the flake's own nixpkgs, and only
    # those exact store paths are in its binary cache (see modules/common.nix).
    stamp.url = "git+https://git.twinkspace.org/Leo/stamp-flake";
  };

  outputs =
    {
      self,
      nixpkgs,
      home-manager,
      chaotic,
      disko,
      helium-flake,
      claude-desktop,
      cheese,
      ...
    }@inputs:
    let
      lib = nixpkgs.lib;
      user = "leo";

      hosts = builtins.attrNames (
        lib.filterAttrs (_: type: type == "directory") (builtins.readDir ./hosts)
      );

      # These get modules/base.nix only: no GNOME, no home-manager.
      minimalHosts = [ "vm-plasma" ];

      mkHost =
        hostname:
        lib.nixosSystem {
          specialArgs = { inherit inputs user; };
          modules = [
            {
              nixpkgs.overlays = [
                helium-flake.overlays.default
                claude-desktop.overlays.default
                cheese.overlays.default
                (final: prev: {
                  # obsidian.asar's app:// request filter dereferences `frame`, which newer
                  # electron leaves undefined for frameless requests -> crash on startup
                  obsidian = prev.obsidian.overrideAttrs (old: {
                    postInstall = (old.postInstall or "") + ''
                      ${final.asar}/bin/asar extract $out/share/obsidian/obsidian.asar obsidian-src
                      substituteInPlace obsidian-src/main.js \
                        --replace-fail "let{frame:d,url:g}=i,C=d.origin" "let{frame:d,url:g}=i,C=d?.origin"
                      chmod u+w $out/share/obsidian/obsidian.asar
                      ${final.asar}/bin/asar pack obsidian-src $out/share/obsidian/obsidian.asar
                    '';
                  });
                })
              ];
            }
            disko.nixosModules.disko
            ./hosts/${hostname}
            ./modules/base.nix
            { networking.hostName = lib.mkDefault hostname; }
          ]
          ++ lib.optionals (!lib.elem hostname minimalHosts) [
            ./modules/common.nix
            chaotic.nixosModules.default
            home-manager.nixosModules.home-manager
            {
              home-manager = {
                useGlobalPkgs = true;
                useUserPackages = true;
                extraSpecialArgs = { inherit inputs user; };
                users.${user} = import ./home/${user}.nix;
              };
            }
          ];
        };
    in
    {
      nixosConfigurations = lib.genAttrs hosts mkHost;
    };
}
