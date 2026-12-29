# PERSONAL LAPTOP only. Settings shared with the work laptop are in
# configuration.common.nix, which this file imports.
#
# After editing, apply with: sudo nixos-rebuild switch
# How to add packages, rebuild and upgrade: see README.md in this directory.

{ config, pkgs, ... }:

let
  bbVersion = "0.50.1";
  bbAppImage = pkgs.appimageTools.extract {
    pname = "bb";
    version = bbVersion;
    src = pkgs.fetchurl {
      url = "https://github.com/get-bb/bb/releases/download/desktop-v${bbVersion}/bb-${bbVersion}-x86_64.AppImage";
      sha256 = "7063d187817abaff710afaba039bed78923e464a9006a39231ff04d1764408a8";
    };
  };
  bbIde = pkgs.appimageTools.wrapAppImage {
    pname = "bb";
    version = bbVersion;
    src = bbAppImage;
    extraPkgs = pkgs: [ pkgs.libsecret ];
    extraInstallCommands = ''
      install -Dm644 ${bbAppImage}/bb.desktop \
        $out/share/applications/bb.desktop
      cp -r ${bbAppImage}/usr/share/icons $out/share/
      substituteInPlace $out/share/applications/bb.desktop \
        --replace-fail "Exec=AppRun %U" "Exec=bb %U"
    '';
  };
in

{
  imports = [ ./configuration.common.nix ];

  users.users.embercraze = {
    useDefaultShell = true;
    isNormalUser = true;
    extraGroups = config.my.sharedUserExtraGroups;
    packages =
      config.my.sharedUserPackages
      ++ (with pkgs; [
        # Packages for the personal laptop only
        # networkmanagerapplet
        # dunst
        # code-cursor
        vscode # desktop computer
        # piper # Logic mouse programmer
        # super-productivity
        # gemini-cli
        # jujutsu
        # audacity
        inkscape
        android-tools
        scrcpy
        telegram-desktop
        codex
        just
        google-chrome
        bbIde
        blender
      ]);
  };

  nixpkgs.config.permittedInsecurePackages = [
    "electron-37.10.3"
    "electron-39.8.10"
  ];

  # Wine gaming (Conquer Online private server client, 32-bit DirectX)
  hardware.graphics.enable = true;
  hardware.graphics.enable32Bit = true;
  environment.systemPackages = with pkgs; [
    wineWow64Packages.stagingFull # wow64 build is in the binary cache; wineWowPackages compiles from source
    winetricks
    _7zz # extracts .rar; unrar is unfree and not cached
  ];

  programs.openvpn3.enable = true;
  fonts.packages = with pkgs; [
    poppins
    libertinus
  ];

  services.geoclue2.enable = true;
  services.redshift = {
    enable = true;
    package = pkgs.gammastep;
  };
  location.provider = "geoclue2";

  security.polkit.extraConfig = ''
    // Fingerprint templates are per-user; permit this account to manage its own.
    polkit.addRule(function(action, subject) {
      if (action.id == "net.reactivated.fprint.device.enroll" &&
          subject.user == "embercraze") {
        return polkit.Result.YES;
      }
    });
  '';

}
