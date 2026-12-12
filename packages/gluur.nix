{
  lib,
  rustPlatform,
  fetchFromGitHub,
  pkg-config,
  cmake,
  qt6,
  wl-clipboard,
  makeWrapper,
}:

rustPlatform.buildRustPackage {
  pname = "gluur";
  version = "0.1.0";

  src = fetchFromGitHub {
    owner = "deanwyns";
    repo = "gluur";
    rev = "main";
    hash = "sha256-L8pomqmLx0kL0H+p65kUJ2a7IF3jfB9pr1CUthycqTo=";
  };

  cargoHash = "sha256-jlZd9n9ZV6lYyyuzKLvQLc+271GFCoEn3L79CO80NMk=";

  nativeBuildInputs = [
    pkg-config
    cmake
    qt6.wrapQtAppsHook
    makeWrapper
  ];

  buildInputs = [
    qt6.qtbase
    qt6.qtdeclarative
  ];

  postFixup = ''
    wrapProgram $out/bin/gluur \
      --prefix PATH : ${lib.makeBinPath [ wl-clipboard ]}
  '';

  meta = with lib; {
    description = "Lightweight color picker for KDE Wayland, built with Rust and CXX-Qt";
    homepage = "https://github.com/deanwyns/gluur";
    license = licenses.gpl3Only;
    mainProgram = "gluur";
    platforms = platforms.linux;
  };
}
