{
  pkgs,
  lib,
  ...
}:

{
  programs.niri.enable = true;
  programs.dux-shell.enable = lib.mkDefault false;

  environment.systemPackages = with pkgs; [
    xwayland-satellite
    jq # used in config.kdl
    xdotool # used to kill xwayland-satellite windows
  ];

  hjem.users.valblaze = {
    xdg.config.files."niri".source = "/home/valblaze/.nixos/modules/desktop/niri";
  };
}
