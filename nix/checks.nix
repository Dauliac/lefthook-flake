# Checks for lefthook-flake
# Tests that lefthook can be installed in a git repository
{ ... }:
{
  perSystem =
    { pkgs, config, ... }:
    let
      # Create a check that tests lefthook installation in a real git repo
      mkLefthookCheck =
        name:
        {
          configJson,
          extraChecks ? "",
        }:
        pkgs.runCommand "lefthook-check-${name}"
          {
            nativeBuildInputs = [
              pkgs.git
              pkgs.lefthook
            ];
            # Required for git to work in sandbox
            HOME = "/tmp";
          }
          ''
            set -euo pipefail

            # Create a temporary git repo
            mkdir -p repo
            cd repo
            git init
            git config user.email "test@test.com"
            git config user.name "Test User"

            # Create initial commit (required for lefthook)
            echo "# Test" > README.md
            git add README.md
            git commit -m "Initial commit"

            # Copy lefthook config
            cp ${configJson} lefthook.json

            echo "=== lefthook.json contents ==="
            cat lefthook.json
            echo ""

            # Install lefthook hooks
            echo "=== Installing lefthook hooks ==="
            lefthook install

            # Verify hooks are installed
            echo "=== Checking lefthook installation ==="
            lefthook check-install

            # Check that hook files exist
            echo "=== Verifying hook files ==="
            ls -la .git/hooks/

            # Run any extra checks
            ${extraChecks}

            echo "=== All checks passed ==="
            mkdir -p $out
            touch $out/success
          '';
    in
    {
      checks = {
        # Test the self-use configuration
        lefthook-install = mkLefthookCheck "install" {
          configJson = config.lefthook.internal.configJson;
          extraChecks = ''
            # Verify pre-commit hook exists and contains lefthook
            if [[ -f .git/hooks/pre-commit ]]; then
              echo "pre-commit hook exists"
              if grep -q "lefthook" .git/hooks/pre-commit; then
                echo "pre-commit hook contains lefthook reference"
              else
                echo "ERROR: pre-commit hook does not reference lefthook"
                exit 1
              fi
            else
              echo "WARNING: No pre-commit hook (may not be configured)"
            fi
          '';
        };

        # Test that an empty config works
        lefthook-empty-config = mkLefthookCheck "empty" {
          configJson = pkgs.writeText "lefthook.json" "{}";
        };
      };
    };
}
