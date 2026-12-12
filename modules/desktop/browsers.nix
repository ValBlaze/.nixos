{
  inputs,
  pkgs,
  ...
}:

{
  environment.systemPackages = with pkgs; [
    firefox
    chromium
    tor-browser
    # (inputs.zen-browser.packages.${pkgs.stdenv.hostPlatform.system}.default)
  ];
}
