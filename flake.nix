{
  description = "American McGee's Alice, on today's Linux: widescreen, full screen or a window, gamepad";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";

  outputs = { self, nixpkgs }:
    let
      systems = [ "x86_64-linux" ];
      forAll = f: nixpkgs.lib.genAttrs systems (system: f nixpkgs.legacyPackages.${system});
    in
    {
      packages = forAll (pkgs: rec {
        american-mcgees-alice = pkgs.callPackage ./package.nix { };
        default = american-mcgees-alice;
      });

      overlays.default = final: _prev: {
        american-mcgees-alice = final.callPackage ./package.nix { };
      };

      # programs.american-mcgees-alice.enable = true;
      nixosModules.default = import ./nix/module.nix [ "environment" "systemPackages" ];
      homeManagerModules.default = import ./nix/module.nix [ "home" "packages" ];

      checks = forAll (pkgs: {
        build = self.packages.${pkgs.stdenv.hostPlatform.system}.default;
        shellcheck = pkgs.runCommand "shellcheck" { } ''
          ${pkgs.shellcheck}/bin/shellcheck ${./american-mcgees-alice} ${./make-zip}
          touch $out
        '';
      });
    };
}
