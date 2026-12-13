{
  pkgs ? import <nixpkgs> { },
}:

let
  linuxNativeLibraries = with pkgs; [
    libxkbcommon
    libx11
    libxcb
    libxinerama
    libxt
    libxtst
  ];
in
pkgs.mkShell {
  packages =
    with pkgs;
    [
      maven
      jdk
      git
    ]
    ++ linuxNativeLibraries;

  CI = "true";

  shellHook = ''
    export LD_LIBRARY_PATH="${pkgs.lib.makeLibraryPath linuxNativeLibraries}''${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"

    nbb-build() {
      mvn clean package assembly:single
    }

    nbb-run() {
      ${pkgs.lib.getExe pkgs.jre} \
        -Dawt.useSystemAAFontSettings=on \
        -Dswing.aatext=true \
        -Dswing.defaultlaf=javax.swing.plaf.metal.MetalLookAndFeel \
        -jar ninjabrain-bot-1.5.2-patched.jar "$@"
    }
  '';
}
