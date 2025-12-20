args@{
  flake-parts-lib,
  inputs,
  ...
}:
{
  imports = [
    (flake-parts-lib.importApply ./modules args)
  ];

  config = {
    flake.modules.flake.default = import ./modules/flake-module.nix inputs;
    flake.modules.flake.lefthook-flake = import ./modules/flake-module.nix inputs;
    flake.flakeModules.lefthook-flake = import ./modules/flake-module.nix inputs;
    flake.flakeModules.default = import ./modules/flake-module.nix inputs;
    flake.flakeModule = import ./modules/flake-module.nix inputs;
  };
}
