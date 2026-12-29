# The same module for NixOS and Home Manager; they only differ in where packages go.
packagesPath:
{ config, lib, pkgs, ... }:

let
  cfg = config.programs.american-mcgees-alice;
in
{
  options.programs.american-mcgees-alice = {
    enable = lib.mkEnableOption "American McGee's Alice, with Wine. The game itself is added afterwards, with `american-mcgees-alice install`";

    gameFolder = lib.mkOption {
      type = lib.types.nullOr lib.types.str;
      default = null;
      example = "$HOME/Games/Alice";
      description = "The folder the game and your progress are kept in. null means ~/.local/share/american-mcgees-alice.";
    };

    package = lib.mkOption {
      type = lib.types.package;
      default = pkgs.callPackage ../package.nix { inherit (cfg) gameFolder; };
      defaultText = lib.literalExpression "pkgs.callPackage ./package.nix { inherit (config.programs.american-mcgees-alice) gameFolder; }";
      description = "The package with the launcher, the app menu entry and the icon.";
    };
  };

  config = lib.mkIf cfg.enable (lib.setAttrByPath packagesPath [ cfg.package ]);
}
