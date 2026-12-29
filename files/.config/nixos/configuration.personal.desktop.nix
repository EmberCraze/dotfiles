# PERSONAL DESKTOP only. Settings shared with the laptops are in
# configuration.common.nix, which this file imports.
#
# After editing, apply with: sudo nixos-rebuild switch
# How to add packages, rebuild and upgrade: see README.md in this directory.

{ config, pkgs, ... }:

{
  imports = [ ./configuration.common.nix ];

  users.users.embercraze = {
    useDefaultShell = true;
    isNormalUser = true;
    extraGroups = config.my.sharedUserExtraGroups;
    packages =
      config.my.sharedUserPackages
      ++ (with pkgs; [
        # Packages for the personal desktop only
      ]);
  };
}
