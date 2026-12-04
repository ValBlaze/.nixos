{
  pkgs,
  ...
}:

{
  environment.systemPackages = with pkgs; [
    kdePackages.breeze
    adwaita-icon-theme
    # qt6Packages.qt6ct
    matugen
  ];

  # hjem.users.valblaze = {
  #   xdg.data.files."icons/default" = {
  #     source = "${pkgs.kdePackages.breeze}/share/icons/breeze_cursors";
  #   };
  # };
}
