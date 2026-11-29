{
  pkgs,
  ...
}:

{
  environment.systemPackages = with pkgs; [
    (prismlauncher.override {
      additionalLibs = with pkgs; [
        libX11
        libXtst
        libxkbcommon
        libxcb
        libXt
        libXinerama
        libglvnd
        jemalloc # recommended for performance
      ];
    })
    waywall
    ninjabrain-bot
  ];

  hjem.users.valblaze = {
    xdg.config.files."waywall".source = "/home/valblaze/.nixos/modules/desktop/waywall";
  };
}
