# This is the public-facing flake module that users import
# Users import this module and don't need to declare any additional dependencies
inputs: {
  imports = [
    ./default.nix
    inputs.files.flakeModules.default
  ];

  # Configure files module to place lefthook.json at repo root
  config = {
    perSystem =
      { config, lib, ... }:
      {
        files.files = lib.mkIf (config.lefthook.settings != { }) [
          {
            path_ = config.lefthook.configFileName;
            drv = config.lefthook.internal.configJson;
          }
        ];
      };
  };
}
