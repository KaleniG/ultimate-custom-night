{
  description = "Ultimate Custom Night (2018), on today's Linux";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";

  outputs = { self, nixpkgs }:
    let
      systems = [ "x86_64-linux" ];
      forAll = f: nixpkgs.lib.genAttrs systems (system: f nixpkgs.legacyPackages.${system});
    in
    {
      packages = forAll (pkgs: rec {
        ultimate-custom-night = pkgs.callPackage ./package.nix { };
        default = ultimate-custom-night;
      });

      overlays.default = final: _prev: {
        ultimate-custom-night = final.callPackage ./package.nix { };
      };

      # programs.ultimate-custom-night.enable = true;
      nixosModules.default = import ./nix/module.nix [ "environment" "systemPackages" ];
      homeManagerModules.default = import ./nix/module.nix [ "home" "packages" ];

      checks = forAll (pkgs: {
        build = self.packages.${pkgs.stdenv.hostPlatform.system}.default;
        shellcheck = pkgs.runCommand "shellcheck" { } ''
          ${pkgs.shellcheck}/bin/shellcheck ${./ultimate-custom-night} ${./make-zip}
          touch $out
        '';
      });
    };
}
