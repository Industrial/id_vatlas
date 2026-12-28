# The development environment, for people and agents alike.
#
#   devenv shell          a shell with the toolchain; installs the git hooks, runs none
#   devenv shell -- CMD   one command with the toolchain, no interactive shell
#   devenv shell -- coverage   the tests under coverage, a table per .vlt, the gate
#   devenv test           the gate CI runs: `check`, then `check-nix`
#
# `check` is cargo only (the headless screenshot test needs no GPU and no
# display); `check-nix` builds the flake's checks.
{pkgs, ...}: {
  languages.rust.enable = true;

  packages = [
    pkgs.alejandra
    pkgs.gitleaks
    pkgs.gh
    # stylo (Blitz's CSS engine) runs python3 in its build script.
    pkgs.python3
    # Line coverage (`coverage`): nixpkgs' rustc has the profiler runtime, and
    # llvm-cov/llvm-profdata must come from its own LLVM.
    pkgs.cargo-llvm-cov
  ];

  env.LLVM_COV = "${pkgs.rustc.llvm}/bin/llvm-cov";
  env.LLVM_PROFDATA = "${pkgs.rustc.llvm}/bin/llvm-profdata";

  # `cargo run` opens a window: winit and wgpu dlopen these.
  env.LD_LIBRARY_PATH = pkgs.lib.makeLibraryPath [
    pkgs.wayland
    pkgs.libxkbcommon
    pkgs.vulkan-loader
    pkgs.libGL
  ];

  scripts = {
    check.exec = ''
      set -euo pipefail
      cargo fmt --check
      cargo clippy --locked --all-targets -- -D warnings
      # The tests, run once: under coverage with its gate (bin/coverage), or
      # plain with CHECK_COVERAGE=0 (CI, where the coverage job is the gate).
      if [ "''${CHECK_COVERAGE:-1}" = 0 ]; then
        cargo test --locked
      else
        coverage
      fi
      # The test driver end to end: the binary, over its JSON lines (headless).
      cargo build --locked --bin vatlas
      e2e/driver-smoke.sh "''${CARGO_TARGET_DIR:-target}/debug/vatlas"
      # crates.io takes no git dependencies: while id_effect_graph is one (until
      # id_effect 0.14), there is no .crate to check, and releases are GitHub-only.
      if grep -q 'git = "' Cargo.toml; then
        echo "check: git dependencies, cargo package skipped (GitHub-only releases)"
      else
        cargo package --locked --allow-dirty --quiet
      fi
    '';
    # Line coverage per .vlt (target/coverage/table.md); fails under the gate.
    coverage.exec = ''
      cd "$DEVENV_ROOT"
      exec bin/coverage "$@"
    '';
    check-nix.exec = ''
      set -euo pipefail
      git ls-files -z "*.nix" | xargs -0 alejandra --check --quiet
      nix flake check -L
    '';
  };

  # Hooks run at commit time only; entering the shell installs them and runs nothing.
  git-hooks.hooks = {
    rustfmt.enable = true;
    alejandra.enable = true;
    gitleaks = {
      enable = true;
      name = "gitleaks";
      # gitleaks shells out to git, which the hook environment does not have.
      entry = "${pkgs.writeShellScript "gitleaks-staged" ''
        export PATH=${pkgs.git}/bin:$PATH
        exec ${pkgs.gitleaks}/bin/gitleaks git --pre-commit --staged --redact --no-banner
      ''}";
      pass_filenames = false;
    };
  };

  enterTest = ''
    check
    check-nix
  '';
}
