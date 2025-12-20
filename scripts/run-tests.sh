#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"
WORKSPACE_DIR="${PROJECT_ROOT}/.test-workspace"

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

log_info() { echo -e "${GREEN}[INFO]${NC} $1"; }
log_warn() { echo -e "${YELLOW}[WARN]${NC} $1"; }
log_error() { echo -e "${RED}[ERROR]${NC} $1"; }

# Clean up workspace on exit
cleanup() {
    if [[ "${KEEP_WORKSPACE:-}" != "1" ]]; then
        log_info "Cleaning up workspace..."
        rm -rf "${WORKSPACE_DIR}"
    else
        log_warn "Keeping workspace at ${WORKSPACE_DIR}"
    fi
}
trap cleanup EXIT

# Get list of tests
get_tests() {
    find "${PROJECT_ROOT}/tests" -mindepth 1 -maxdepth 1 -type d -exec basename {} \;
}

# Setup a test in the workspace
setup_test() {
    local test_name="$1"
    local test_src="${PROJECT_ROOT}/tests/${test_name}"
    local test_dst="${WORKSPACE_DIR}/${test_name}"

    log_info "Setting up test: ${test_name}"

    # Create test directory
    mkdir -p "${test_dst}"

    # Copy test files
    cp -r "${test_src}"/* "${test_dst}/"

    # Copy examples if referenced
    if [[ -d "${PROJECT_ROOT}/examples" ]]; then
        mkdir -p "${test_dst}/examples"
        cp -r "${PROJECT_ROOT}/examples"/* "${test_dst}/examples/"
    fi

    # Initialize git repo
    cd "${test_dst}"
    git init -q
    git config user.email "test@test.com"
    git config user.name "Test User"

    # Create a dummy file and commit so we have a HEAD
    echo "# Test" > README.md
    git add .
    git commit -q -m "Initial commit"

    log_info "Git repo initialized at ${test_dst}"
}

# Run a single test
run_test() {
    local test_name="$1"
    local test_dir="${WORKSPACE_DIR}/${test_name}"

    log_info "Running test: ${test_name}"
    cd "${test_dir}"

    # Generate the lefthook.json using nix
    log_info "Building lefthook-json..."
    if ! nix build .#lefthook-json --no-link 2>&1; then
        log_error "Failed to build lefthook-json for ${test_name}"
        return 1
    fi

    # Get the path to lefthook-json
    local config_path
    config_path=$(nix build .#lefthook-json --print-out-paths --no-link 2>/dev/null)

    # Copy config to repo root
    cp "${config_path}" ./lefthook.json
    log_info "Config written to lefthook.json"

    # Get lefthook package path
    local lefthook_bin
    lefthook_bin=$(nix build nixpkgs#lefthook --print-out-paths --no-link 2>/dev/null)/bin/lefthook

    # Install hooks
    log_info "Installing lefthook hooks..."
    if ! "${lefthook_bin}" install 2>&1; then
        log_error "Failed to install lefthook hooks for ${test_name}"
        return 1
    fi

    # Verify hooks are installed
    if [[ -f ".git/hooks/pre-commit" ]]; then
        log_info "pre-commit hook installed successfully"
    else
        log_warn "pre-commit hook not found (may not be configured)"
    fi

    # Check install status
    if "${lefthook_bin}" check-install 2>&1; then
        log_info "lefthook check-install: PASSED"
    else
        log_error "lefthook check-install: FAILED"
        return 1
    fi

    log_info "Test ${test_name}: PASSED"
    return 0
}

# Main
main() {
    local tests=()
    local failed=0

    # Parse arguments
    if [[ $# -gt 0 ]]; then
        tests=("$@")
    else
        mapfile -t tests < <(get_tests)
    fi

    log_info "Running ${#tests[@]} test(s)..."

    # Clean workspace
    rm -rf "${WORKSPACE_DIR}"
    mkdir -p "${WORKSPACE_DIR}"

    # Run each test
    for test_name in "${tests[@]}"; do
        setup_test "${test_name}"
        if ! run_test "${test_name}"; then
            ((failed++))
        fi
        echo ""
    done

    # Summary
    echo "================================"
    if [[ ${failed} -eq 0 ]]; then
        log_info "All ${#tests[@]} test(s) passed!"
        exit 0
    else
        log_error "${failed}/${#tests[@]} test(s) failed"
        exit 1
    fi
}

main "$@"
