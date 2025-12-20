{
  config,
  lib,
  ...
}:
let
  inherit (lib) mkIf;
in
{
  config = mkIf config.lefthook.enabled {
    perSystem =
      { config, ... }:
      {
        # Note: The actual devShell is created by the user
        # This module provides the internal components that can be used
        # via config.lefthook.internal.{packages, shellHook}
      };
  };
}
