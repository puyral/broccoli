{ pkgs, lib, ... }:
let
  dynLibs = with pkgs; [
    wayland
    libGL
    libdisplay-info
    libinput
    seatd
    libxkbcommon
    libgbm
    dbus
    xwayland
    pixman
  ];

  sharedBuildInputs = with pkgs; [ ];

  mkPgk =
    {
      manifestFile,
      extraOutputHashes ? { },
      ...
    }:
    let
      manifest = (lib.importTOML manifestFile).package;

    in
    pkgs.rustPlatform.buildRustPackage rec {
      inherit (manifest) name version;
      src = ./..;
      cargoLock = {
        lockFile = "${src}/Cargo.lock";
        outputHashes = extraOutputHashes;
      };

      nativeBuildInputs = with pkgs; [ pkg-config ];
      buildInputs = dynLibs ++ sharedBuildInputs;
    };
in
{
  packages = {
    broccoli = mkPgk { manifestFile = ../crates/broccoli/Cargo.toml; };
  };

  devShells.broccoli = pkgs.mkShell {
    name = "rust";
    LD_LIBRARY_PATH = pkgs.lib.makeLibraryPath dynLibs;
    buildInputs =
      with pkgs;
      dynLibs
      ++ sharedBuildInputs
      ++ [
        rustPlatform.bindgenHook
        rustPlatform.cargoSetupHook
        cargo
        rustc
        cargo-expand
        cargo-limit
        rust-analyzer
        clippy
        wayland
        pkg-config
      ];
  };
}
