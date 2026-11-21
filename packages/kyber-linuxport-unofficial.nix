{ lib
, appimageTools
, fetchurl
}:

let
  pname = "kyber-linuxport-unofficial";
  version = "7.0.5-beta10"; # Check GitHub releases for the latest tag

  src = fetchurl {
    url = "https://github.com/simonlinuxcraft/kyber-linuxport-unofficial/releases/download/v${version}/KyberLinuxPort-x86_64.AppImage";
    # Replace this dummy hash with the actual hash after your first build attempt
    hash = "sha256-p3FAwKQObEsy+9/BrUCRFnIiC8d0xbxdr3YNhoaBNcM=";
  };

  appimageContents = appimageTools.extract {
    inherit pname version src;
  };
in
appimageTools.wrapType2 {
  inherit pname version src;

  extraPkgs = pkgs: with pkgs; [
    gtk3
    fuse
    librsvg
    libnotify
    gst_all_1.gstreamer
    gst_all_1.gst-plugins-base
    gst_all_1.gst-plugins-good
    gst_all_1.gst-plugins-bad
    gst_all_1.gst-plugins-ugly
    gst_all_1.gst-libav
    zenity
    gamemode

    # curl
    # ffmpeg
    # glib
    # libarchive
    # libepoxy
    # libsecret
    # mpv
    # zeromq
  ];

    extraInstallCommands = ''
    install -m 444 -D ${appimageContents}/*.desktop $out/share/applications/${pname}.desktop
    sed -i 's|^Exec=.*|Exec=${pname} %u|' $out/share/applications/${pname}.desktop

    mkdir -p $out/share/icons/hicolor/256x256/apps
    cp -r ${appimageContents}/usr/share/icons/* $out/share/icons/ 2>/dev/null || true
    cp ${appimageContents}/*.png $out/share/icons/hicolor/256x256/apps/ 2>/dev/null || true
  '';


  meta = with lib; {
    description = "Unofficial Linux port of the KYBER V2 mod launcher for STAR WARS Battlefront II";
    homepage = "https://github.com/simonlinuxcraft/kyber-linuxport-unofficial";
    license = licenses.gpl3Only;
    platforms = [ "x86_64-linux" ];
    mainProgram = pname;
  };
}
