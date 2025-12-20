{
  config,
  lib,
  ...
}:
let
  flakeConfig = config.lefthook;
  inherit (lib) mkIf;
in
{
  # Expose lefthook-json for debugging purposes
  config = mkIf flakeConfig.enabled {
    perSystem =
      { config, ... }:
      let
        cfg = config.lefthook;
      in
      {
        packages = {
          lefthook-json = cfg.internal.configJson;
        };
      };
  };
}
