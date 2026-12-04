{
  pkgs,
  lib,
  ...
}:

let
  pkgs-discord =
    import
      (pkgs.fetchFromGitHub {
        owner = "NixOS";
        repo = "nixpkgs";
        rev = "22b6229c837735bc6c2e50ac9d4bcd736783297e";
        hash = "sha256-mVJEtSpSR3AUoDz8+qXQztA+kd4VEFP77mECdMTRo3w=";
      })
      {
        system = pkgs.stdenv.hostPlatform.system;
        config.allowUnfree = true;
      };
in
{
  environment.systemPackages = with pkgs; [
    (pkgs-discord.discord.override {
      withVencord = true;
    })
    element-desktop
  ];
}
