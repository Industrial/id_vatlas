//! Compile `src/*.vlt` into `OUT_DIR` with Voltaic, as vatlas's own build.rs does.

fn main() {
    let out = std::env::var("OUT_DIR").expect("cargo sets OUT_DIR for a build script");
    println!("cargo::rerun-if-changed=src");
    match voltaic_driver::compile_dir("src".as_ref(), out.as_ref()) {
        Ok(compiled) => {
            for directive in compiled.rerun_directives() {
                println!("{directive}");
            }
        }
        Err(diagnostics) => {
            eprint!("{}", voltaic_diag::render(&diagnostics, true));
            std::process::exit(1);
        }
    }
}
