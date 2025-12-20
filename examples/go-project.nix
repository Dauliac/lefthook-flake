# Example configuration for a Go project
# Shows how to use pkgs to reference Go tools in git hooks
{
  config = {
    lefthook.enabled = true;

    perSystem =
      { pkgs, config, ... }:
      {
        lefthook.settings = {
          # Pre-commit hooks for Go
          pre-commit = {
            parallel = true;
            commands = {
              gofmt = {
                run = "${pkgs.go}/bin/gofmt -l {staged_files}";
                glob = "*.go";
              };

              govet = {
                run = "${pkgs.go}/bin/go vet ./...";
                glob = "*.go";
              };

              golangci-lint = {
                run = "${pkgs.golangci-lint}/bin/golangci-lint run --new-from-rev=HEAD~1";
                glob = "*.go";
              };

              go-test = {
                run = "${pkgs.go}/bin/go test -race ./...";
                glob = "*.go";
              };
            };
          };

          # Pre-push hooks
          pre-push = {
            commands = {
              go-build = {
                run = "${pkgs.go}/bin/go build ./...";
              };
            };
          };

          # Root-level settings
          output = [
            "summary"
            "success"
            "failure"
          ];
        };

        devShells.default = pkgs.mkShell {
          packages =
            config.lefthook.internal.packages
            ++ [
              config.files.writer.drv
              pkgs.go
              pkgs.golangci-lint
            ];
          shellHook = config.lefthook.internal.shellHook;
        };
      };
  };
}
