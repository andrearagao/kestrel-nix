{
  pkgs,
  ...
}:
let
  moldCc = pkgs.writeShellScriptBin "mold-cc" ''
    exec cc -fuse-ld="${pkgs.mold}/bin/mold" "$@"
  '';
  rustTriple =
    if pkgs.stdenv.hostPlatform.isAarch64 then
      "aarch64-unknown-linux-gnu"
    else
      "x86_64-unknown-linux-gnu";
in
{
  home.packages = [
    pkgs.mold
    moldCc
  ];

  # Fast mold linking via target.<triple>.linker rather than rustflags so
  # workspace RUSTFLAGS / .cargo/config.toml flags are never clobbered.
  home.file.".cargo/config.toml".text = ''
    [target.${rustTriple}]
    linker = "${moldCc}/bin/mold-cc"
  '';
}
