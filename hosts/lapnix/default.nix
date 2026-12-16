{
  inputs,
  ...
}:

{
  imports = [
    ../imports.nix
    ./hardware-configuration.nix
  ];

  networking.hostName = "lapnix";

  programs.dux-shell.enable = true;
}
