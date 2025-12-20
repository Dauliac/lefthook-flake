{
  config,
  lib,
  flake-parts-lib,
  ...
}:
let
  inherit (lib)
    mkOption
    types
    optionalString
    ;
in
{
  options = {
    perSystem = flake-parts-lib.mkPerSystemOption (
      {
        config,
        pkgs,
        ...
      }:
      let
        cfg = config.lefthook;
      in
      {
        options.lefthook.internal = {
          # The generated lefthook.json in the Nix store
          configJson = mkOption {
            type = types.package;
            internal = true;
            readOnly = true;
            default = pkgs.writeTextFile {
              name = "lefthook.json";
              text = builtins.toJSON cfg.settings;
            };
            description = "The generated lefthook.json package.";
          };

          # Shell hook for devShell
          shellHook = mkOption {
            type = types.str;
            internal = true;
            readOnly = true;
            default = ''
              # lefthook-flake shell hook
              ${optionalString cfg.enableAutoInstall ''
                # Auto-install lefthook hooks if not installed or stale
                if ! ${cfg.package}/bin/lefthook check-install 2>/dev/null; then
                  echo "Installing lefthook git hooks..."
                  ${cfg.package}/bin/lefthook install
                fi
              ''}

              ${optionalString cfg.enableCompletion ''
                # Shell completions for lefthook
                eval "$(${cfg.package}/bin/lefthook completion "$(basename "$SHELL")")"
              ''}
            '';
            description = "Shell hook for devShell (auto-install + completion).";
          };

          # List of packages for devShell
          packages = mkOption {
            type = types.listOf types.package;
            internal = true;
            readOnly = true;
            default = [
              cfg.package
            ];
            description = "List of packages to include in devShell.";
          };
        };
      }
    );
  };
}
