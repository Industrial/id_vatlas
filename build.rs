//! Compile `src/*.vlt` into `OUT_DIR` with Voltaic as a library, so the Nix
//! build needs no `voltaic` binary. Adapted from Voltaic's `examples/cargo-project/build.rs`.
//! `spec/*.vlt` (the interaction model and its lint) goes into `OUT_DIR/spec`.

fn main() {
    let out = std::env::var("OUT_DIR").expect("cargo sets OUT_DIR for a build script");
    compiled("src", &out);
    compiled("spec", &format!("{out}/spec"));
}

fn compiled(dir: &str, out: &str) {
    match voltaic_driver::compile_dir(dir.as_ref(), out.as_ref()) {
        Ok(compiled) => {
            for directive in compiled.rerun_directives() {
                println!("{directive}");
            }
            // A `.vlt` added or removed is not covered by the per-file directives.
            println!("cargo::rerun-if-changed={dir}");
        }
        Err(diagnostics) => {
            eprint!("{}", voltaic_diag::render(&diagnostics, true));
            // Fail here, with the Voltaic error, not later at a missing include!.
            std::process::exit(1);
        }
    }
}
