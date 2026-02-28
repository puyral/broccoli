{ pkgs, ... }:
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

in
{

  devShells.broccoli = pkgs.mkShell {
    name = "rust";
    LD_LIBRARY_PATH = pkgs.lib.makeLibraryPath dynLibs;
    buildInputs =
      with pkgs;
      dynLibs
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
