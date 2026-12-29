# WORK LAPTOP only (despite the generic file name). Settings shared with the
# personal laptop are in configuration.common.nix, which this file imports.
#
# After editing, apply with: sudo nixos-rebuild switch
# How to add packages, rebuild and upgrade: see README.md in this directory.

{ config, pkgs, ... }:

let
  bbVersion = "0.51.0";
  bbAppImage = pkgs.appimageTools.extract {
    pname = "bb";
    version = bbVersion;
    src = pkgs.fetchurl {
      url = "https://github.com/get-bb/bb/releases/download/desktop-v${bbVersion}/bb-${bbVersion}-x86_64.AppImage";
      sha256 = "bd5147c5eafcd36ae40e6a27f3502a3e9ed9e339bf0aed2c2c996332fa378bad";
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

  # Define a user account. Don't forget to set a password with ‘passwd’.
  users.users.embercraze = {
    useDefaultShell = true;
    isNormalUser = true;
    extraGroups = config.my.sharedUserExtraGroups;
    packages =
      config.my.sharedUserPackages
      ++ (with pkgs; [
        # Packages for the work laptop only
        slack
        # dunst  # conflicts with DMS: both claim org.freedesktop.Notifications
        # code-cursor
        # jetbrains.pycharm
        # signal-desktop
        # terraform
        # piper # Logic mouse programmer
        # jujutsu
        # audacity
        # obsidian
        # ansible
        ffmpeg
        vscode-json-languageserver # json lsp
        # zed-editor
        # logseq # commented out because of old elektron version
        sox # cloude code voice input
        zathura # pdf reader
        # handy
        # wtype
		vscode
        adwaita-icon-theme # DMS dock icon fallback
        hicolor-icon-theme
        papirus-icon-theme
        bbIde
        codex
        peek # gif screen recorder
      ]);
  };

  programs.tmux.keyMode = "vi";

}
