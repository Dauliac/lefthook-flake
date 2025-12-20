# Example configuration with shell hooks enabled
# Shows shell completion and auto-install in devShell
{
  config = {
    lefthook.enabled = true;

    perSystem =
      { pkgs, config, ... }:
      {
        # Shell completion and auto-install are enabled by default
        lefthook.enableCompletion = true;
        lefthook.enableAutoInstall = true;

        # Use a different config file location
        lefthook.configFileName = ".lefthook.json";

        lefthook.settings = {
          pre-commit = {
            parallel = true;
            commands = {
              lint = {
                run = "${pkgs.nixfmt-rfc-style}/bin/nixfmt --check {staged_files}";
                glob = "*.nix";
              };
            };
          };

          pre-push = {
            commands = {
              test = {
                run = "nix flake check";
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
