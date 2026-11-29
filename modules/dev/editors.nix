{
  inputs,
  pkgs,
  ...
}:

{
  environment.systemPackages = with pkgs; [
    (inputs.self.packages.${pkgs.stdenv.hostPlatform.system}.neovim.devMode)
    neovide
    zed-editor
    nil
    nixd
    ghostty
    claude-code
  ];

  environment.shellAliases = {
    zed = "zeditor";
  };
}
