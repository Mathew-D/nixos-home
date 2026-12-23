{ config, lib, pkgs, inputs, ... }:

{
  imports = [ inputs.artcraft.nixosModules.default ];

  nixpkgs.overlays = [ inputs.ts3-noweb.overlays.default ];
  fonts.fontDir.enable = true;

  programs.artcraft = {
    enable = true;
    apps = [ "wordcraft" "pdfcraft" ];
  };

 environment.systemPackages = [
  pkgs._1password-gui
  pkgs.corectrl
  pkgs.cryptomator
  pkgs.chromium
  pkgs.celluloid
  pkgs.loupe
  #pkgs.eog #replaced with loupe
  pkgs.mangohud
  pkgs.nwg-look
  pkgs.foot
  pkgs.mpv
  (pkgs.runCommand "mumble" { nativeBuildInputs = [ pkgs.makeWrapper ]; } ''
    mkdir -p $out
    cp -r ${pkgs.mumble}/. $out/
    chmod -R u+w $out
    wrapProgram $out/bin/mumble \
      --set QT_QPA_PLATFORM xcb \
      --set DISABLE_RTKIT 1
  '')
  (pkgs.networkmanagerapplet.overrideAttrs (old: {
    postFixup = (old.postFixup or "") + ''
      rm -f "$out/etc/xdg/autostart/nm-applet.desktop"
    '';
  }))
  pkgs.qbittorrent
  pkgs.pywalfox-native
  pkgs.vesktop
  pkgs.wdisplays
  pkgs.thunderbird
  pkgs.libreoffice
  pkgs.scenebuilder
  pkgs.lutris
  pkgs.amdgpu_top
  #pkgs.pcloud
  pkgs.gedit
  pkgs.gnome-disk-utility
  pkgs.librewolf
  pkgs.just
  
  (pkgs.veracrypt.overrideAttrs (old: {
    postFixup = (old.postFixup or "") + ''
      # Install a PNG icon so launchers can use theme lookup instead of VeraCrypt's XPM.
      if [ -f "$out/share/pixmaps/veracrypt.xpm" ]; then
        install -d "$out/share/icons/hicolor/256x256/apps"
        ${pkgs.imagemagick}/bin/convert \
          "$out/share/pixmaps/veracrypt.xpm" \
          "$out/share/icons/hicolor/256x256/apps/veracrypt.png"

        substituteInPlace "$out/share/applications/veracrypt.desktop" \
          --replace-fail "Icon=veracrypt.xpm" "Icon=veracrypt"
      fi
    '';
  }))
 
   

 (pkgs.vscode.fhsWithPackages (ps: with ps; [
     #Rust 
    libX11
    libXi
    libxkbcommon
    libGL
    wayland
    #Java
    libXxf86vm
    glib
    libXtst
    gtk3
    ffmpeg_6
    maven
    ]))

  inputs.rift.packages.x86_64-linux.default
  inputs.pcloud.packages.x86_64-linux.default
  inputs.pcloud-rust.packages.x86_64-linux.default
  inputs.fleetglass.packages.x86_64-linux.default
  inputs.eve-gpu-tray.packages.x86_64-linux.default
  inputs.devin.packages.x86_64-linux.default
  inputs.bambustudio.packages.x86_64-linux.default
  inputs.euro-office.packages.${pkgs.stdenv.hostPlatform.system}.default

  pkgs.teamspeak3

inputs.luciole.packages.${pkgs.stdenv.hostPlatform.system}.default


  # (pkgs.writeShellScriptBin "processing" ''
  #   export _JAVA_OPTIONS="--add-opens=java.desktop/sun.awt.X11=ALL-UNNAMED --add-opens=java.desktop/java.awt=ALL-UNNAMED"
  #   exec ${pkgs.processing}/bin/processing "$@"
  # '')
];
#programs.noctalia.enable = true;

  #Gaming
  programs = {
    firefox.enable = true;
    fuse.enable = true;
    fuse.userAllowOther = true;
    steam = {
      enable = true;
      # gamescopeSession.enable = true;
    };
  };

}
