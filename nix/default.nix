{
  inputs,
  ...
}:
{
  imports = [
    ./module.nix
    ./checks.nix
    inputs.flake-parts.flakeModules.modules
    inputs.files.flakeModules.default
  ];

  # Self-use configuration for development of lefthook-flake itself
  config = {
    lefthook.enabled = true;

    perSystem =
      {
        config,
        pkgs,
        ...
      }:
      {
        # Minimal lefthook config for this repo
        lefthook.settings = {
          pre-commit = {
            parallel = true;
            commands = {
              nixfmt = {
                run = "${pkgs.nixfmt-rfc-style}/bin/nixfmt --check {staged_files}";
                glob = "*.nix";
              };
            };
          };
        };

        devShells.default = pkgs.mkShell {
          packages = config.lefthook.internal.packages ++ [
            config.files.writer.drv
          ];
          shellHook = config.lefthook.internal.shellHook;
        };
      };
  };
}
