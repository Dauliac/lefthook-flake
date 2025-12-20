# Basic example configuration for lefthook-flake
# Shows how to define simple git hooks with pkgs access
{
  config = {
    lefthook.enabled = true;

    perSystem =
      { pkgs, config, ... }:
      {
        lefthook.settings = {
          # Pre-commit hooks
          pre-commit = {
            parallel = true;
            commands = {
              nixfmt = {
                run = "${pkgs.nixfmt-rfc-style}/bin/nixfmt --check {staged_files}";
                glob = "*.nix";
              };
            };
          };

          # Commit message validation
          commit-msg = {
            commands = {
              check-format = {
                run = ''
                  # Simple commit message format check
                  head -1 {1} | grep -qE "^(feat|fix|docs|style|refactor|test|chore)(\(.+\))?: .+"
                '';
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
