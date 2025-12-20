{ lib, ... }:
let
  inherit (lib) mkEnableOption;
in
{
  imports = [
    ./per-system
    ./flake
  ];

  # Flake-level options (minimal - just enable flag)
  # See: https://lefthook.dev/configuration/
  options = {
    lefthook = {
      enabled = mkEnableOption "Enable the lefthook-flake module.";
    };
  };
}
