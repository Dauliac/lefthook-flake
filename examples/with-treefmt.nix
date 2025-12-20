# Example configuration with treefmt integration
# Shows how to use treefmt in pre-commit hooks
{
  config = {
    lefthook.enabled = true;

    perSystem =
      { pkgs, config, ... }:
      {
        lefthook.settings = {
          pre-commit = {
            parallel = true;
            commands = {
              # Run treefmt to format all files
              treefmt = {
                run = "treefmt --fail-on-change";
                stage_fixed = true;
              };
            };
          };
        };

        devShells.default = pkgs.mkShell {
          packages = config.lefthook.internal.packages ++ [
            config.files.writer.drv
            # Add treefmt here when using treefmt-nix
          ];
          shellHook = config.lefthook.internal.shellHook;
        };
      };
  };
}
