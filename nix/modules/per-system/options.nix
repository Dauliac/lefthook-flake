{
  lib,
  flake-parts-lib,
  ...
}:
let
  inherit (lib)
    mkOption
    types
    ;
in
{
  options = {
    perSystem = flake-parts-lib.mkPerSystemOption (
      { pkgs, ... }:
      {
        options.lefthook = {
          # Raw lefthook configuration - directly serialized to JSON
          # See: https://lefthook.dev/configuration/
          settings = mkOption {
            type = types.attrsOf types.anything;
            default = { };
            description = ''
              Raw lefthook configuration, directly serialized to lefthook.json.
              Any valid lefthook configuration option can be used here.
              See: https://lefthook.dev/configuration/
            '';
            example = lib.literalExpression ''
              {
                pre-commit = {
                  parallel = true;
                  commands = {
                    nixfmt = {
                      run = "''${pkgs.nixfmt-rfc-style}/bin/nixfmt --check {staged_files}";
                      glob = "*.nix";
                    };
                  };
                };
              }
            '';
          };

          # Package override
          package = mkOption {
            type = types.package;
            default = pkgs.lefthook;
            defaultText = lib.literalExpression "pkgs.lefthook";
            description = "The lefthook package to use.";
          };

          # Config file location
          configFileName = mkOption {
            type = types.enum [
              "lefthook.json"
              ".lefthook.json"
              ".config/lefthook.json"
            ];
            default = "lefthook.json";
            description = ''
              The path for the generated lefthook configuration file.
              Must be one of the paths that lefthook recognizes.
            '';
          };

          # Shell behavior
          enableAutoInstall = mkOption {
            type = types.bool;
            default = true;
            description = ''
              Automatically run 'lefthook install' when entering the devShell
              if hooks are not installed or are stale.
            '';
          };

          enableCompletion = mkOption {
            type = types.bool;
            default = true;
            description = "Enable shell completion for lefthook in devShell.";
          };
        };
      }
    );
  };
}
