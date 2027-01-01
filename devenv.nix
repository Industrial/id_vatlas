# The development environment, for people and agents alike.
#
#   devenv shell          a shell with the toolchain; installs the git hooks, runs none
#   devenv shell -- CMD   one command with the toolchain, no interactive shell
#   devenv shell -- coverage   the tests under coverage, a table per .vlt, the gate
#   devenv test           the gate CI runs: `check`, then `check-nix`
#   devenv shell -- ci    every job of .github/workflows/ci.yml, before a push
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
    # The BDD scenarios' window mode (`bdd run --mode window`): vatlas's real
    # window on an X server of its own, never the person's display.
    pkgs.xorg.xvfb
    # Hot Module Reloading (`dev`, docs/decisions/0002-hmr.md): dx must be the
    # same version as dioxus (=0.7.10). xwd photographs the hmr smoke's Xvfb.
    pkgs.dioxus-cli
    pkgs.xorg.xwd
  ];

  env.LLVM_COV = "${pkgs.rustc.llvm}/bin/llvm-cov";
  env.LLVM_PROFDATA = "${pkgs.rustc.llvm}/bin/llvm-profdata";

  # `cargo run` opens a window: winit and wgpu dlopen these (X11's for Xvfb).
  # The egui window's OpenGL is this nixpkgs' Mesa, not the host's: the
  # host's is built against the host's glibc, which need not be this one's
  # (it was newer: the window did not open inside devenv). libglvnd (libGL)
  # dispatches GLX and EGL to it; Mesa picks the GPU's driver (radeonsi on
  # drakkar) or, where there is no GPU (Xvfb), llvmpipe.
  env.LD_LIBRARY_PATH = pkgs.lib.makeLibraryPath [
    pkgs.wayland
    pkgs.libxkbcommon
    pkgs.vulkan-loader
    pkgs.mesa
    pkgs.libGL
    pkgs.xorg.libX11
    pkgs.xorg.libXcursor
    pkgs.xorg.libXi
    pkgs.xorg.libXrandr
  ];
  env.__EGL_VENDOR_LIBRARY_FILENAMES = "${pkgs.mesa}/share/glvnd/egl_vendor.d/50_mesa.json";
  env.LIBGL_DRIVERS_PATH = "${pkgs.mesa}/lib/dri";
  env.GBM_BACKENDS_PATH = "${pkgs.mesa}/lib/gbm";

  scripts = {
    # The development loop: one vatlas window that takes every edit while it
    # runs. `dev [--shell egui|dioxus] [VATLAS ARGS]` (default: the egui
    # shell on the live graph or vpilot), e.g. `dev --demo fleet`. dx
    # hot-patches the running window on every save of a `.rs` or `.vlt`;
    # dev/rustc, first on PATH as `rustc`, regenerates the Voltaic inside each
    # patch build (docs/decisions/0002-hmr.md). egui is built alone (no
    # Dioxus); `--shell dioxus` builds both, as before, and opens the Dioxus
    # CPU window (never --gpu).
    dev.exec = ''
      set -euo pipefail
      shell=egui
      if [ "''${1:-}" = --shell ]; then
        shell=''${2:?dev --shell egui|dioxus}
        shift 2
      fi
      case "$shell" in
        egui) features=(--no-default-features --features "egui hmr") ;;
        dioxus) features=(--features hmr) ;;
        *)
          echo "dev: no shell $shell (egui, dioxus)" >&2
          exit 2
          ;;
      esac
      # Built optimised (Voltaic runs in every patch build) and kept under
      # target/, which dx does not watch.
      shim="$(pwd)/target/hmr-rustc"
      VATLAS_REAL_RUSTC=$(command -v rustc)
      export VATLAS_REAL_RUSTC
      cargo build --quiet --release --manifest-path dev/rustc/Cargo.toml --target-dir "$shim"
      mkdir -p "$shim/bin"
      ln -sfn "$shim/release/vatlas-hmr-rustc" "$shim/bin/rustc"
      export PATH="$shim/bin:$PATH"
      exec dx serve --hotpatch --linux --renderer native --bin vatlas "''${features[@]}" \
        --interactive "''${DEV_INTERACTIVE:-true}" --args="--shell $shell $*"
    '';
    # Hot patching end to end (e2e/hmr-smoke.sh): `dev` on a private Xvfb, a
    # word the window shows changed in a .vlt, the window photographed before
    # and after the patch. `hmr-smoke [egui|dioxus] [:DISPLAY]`.
    hmr-smoke.exec = ''
      cd "$DEVENV_ROOT"
      exec e2e/hmr-smoke.sh "$@"
    '';
    check.exec = ''
      set -euo pipefail
      cargo fmt --check
      cargo clippy --locked --all-targets --features bdd -- -D warnings
      # Each shell alone (docs/decisions/0003-egui.md): the release with one
      # of them removed has to build.
      cargo check --locked --no-default-features --features egui --lib --bins
      # What `dev` builds: egui alone with hot patching (the binary compiles
      # the modules itself).
      cargo check --locked --no-default-features --features egui,hmr --lib --bins
      cargo check --locked --no-default-features --features dioxus --lib --bins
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
      # The egui shell's driver: the same lines and ids (headless).
      e2e/egui-smoke.sh "''${CARGO_TARGET_DIR:-target}/debug/vatlas"
      # The BDD scenarios (fails on a FAIL or an XPASS; coverage printed);
      # CI runs them in a job of their own (CHECK_BDD=0 here).
      if [ "''${CHECK_BDD:-1}" = 1 ]; then
        bdd
      fi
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
    # The BDD scenarios (tests/vbdd.rs, spec/suite.vlt) on the vatlas and the
    # vpilot (id_vpilot's, as Cargo.lock pins it) cargo builds here. With no
    # arguments the whole tree: the report, the model's coverage, the JUnit
    # file (target/vbdd/junit.xml); it fails on a problem in the suite, a
    # failure or an unexpected pass (coverage is gated in Phase C). With
    # arguments, id_vbdd's `vbdd ARGS` (run [--filter ID] [--mode window],
    # coverage, tree, change new SLUG, change status).
    bdd.exec = ''
      set -euo pipefail
      cd "$DEVENV_ROOT"
      cargo build --locked --bin vatlas
      cargo build --locked -p id_vpilot --bin vpilot
      if [ $# -eq 0 ]; then
        exec cargo test --locked --features bdd --test vbdd
      fi
      exec cargo test --locked --features bdd --test vbdd -- vbdd "$@"
    '';
    # The scenarios the egui shell passes already (`--shell egui`, by
    # $VATLAS_BDD_SHELL: spec/driver.vlt): the canvas (the pointer, the
    # wheel, selection, marks, what the source says), an open card's chat and
    # composer, a session's acts, the camera's and the pulse's motion, the
    # level and the chain, the top bar's pill and buttons, the view switch,
    # the rail, the Columns view with its pane and New session form, the
    # host figures. A list that only grows, to the whole tree at the take-over
    # (docs/decisions/0003-egui.md); with arguments, `vbdd ARGS` on egui.
    bdd-egui.exec = ''
      set -euo pipefail
      cd "$DEVENV_ROOT"
      export VATLAS_BDD_SHELL=egui
      if [ $# -gt 0 ]; then
        exec bdd "$@"
      fi
      for scenarios in canvas/zoom canvas/camera canvas/select canvas/facts/live \
        canvas/facts/gone-selected canvas/facts/closed canvas/facts/failed canvas/history \
        cards session-acts animations/camera animations/pulse animations/frames/stop \
        animations/frames/sync animations/errors views keyboard/back-forward/buttons \
        keyboard/shortcuts/fit keyboard/shortcuts/lens-keys lenses/rail/picks \
        permissions/allow permissions/always permissions/deny permissions/popover/start \
        permissions/needs/pill composer \
        columns/lists columns/keys columns/new columns/pane/chat columns/pane/send \
        columns/pane/allow columns/pane/always columns/pane/deny columns/pane/stop \
        columns/pane/file columns/pane/same columns/pane/dir columns/pane/add \
        host-figures/graph host-figures/columns host-figures/chat host-figures/run/shot; do
        bdd run --filter "$scenarios"
      done
    '';
    check-nix.exec = ''
      set -euo pipefail
      git ls-files -z "*.nix" | xargs -0 alejandra --check --quiet
      nix flake check -L
    '';
    # Every job of .github/workflows/ci.yml, in its order, here: CI then only
    # confirms. Run it before a push; the first job that fails ends it.
    #   devenv     check (the tests plain, no scenarios, as CI runs them)
    #   bdd        the scenarios
    #   coverage   the tests under coverage, and its gate
    #   flake      alejandra, nix flake check (the package's tests in the Nix
    #              sandbox)
    #   reproduce  the package built, and built again to compare
    #   gitleaks   no secrets anywhere in history
    ci.exec = ''
      set -euo pipefail
      cd "$DEVENV_ROOT"
      job() { printf '\n== ci: %s ==\n' "$1" >&2; }
      job devenv
      CHECK_COVERAGE=0 CHECK_BDD=0 check
      job bdd
      bdd
      job coverage
      coverage
      job flake
      git ls-files -z "*.nix" | xargs -0 alejandra --check --quiet
      nix flake check -L
      job reproduce
      nix build .#default -L --no-link
      nix build .#default --rebuild -L --no-link
      job gitleaks
      gitleaks git --redact --no-banner .
      printf '\n== ci: every job passed ==\n' >&2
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
