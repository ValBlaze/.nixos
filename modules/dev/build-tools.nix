{
  inputs,
  pkgs,
  ...
}:

{
  environment.systemPackages = with pkgs; [
    rustc
    cargo
    rustfmt
    clippy
    clang
    (python3.withPackages (ps: [
      ps.websockets
      ps.requests
    ]))
    uv
    quickshell
  ];
}
