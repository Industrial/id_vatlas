//! Compile `src/*.vlt` into `OUT_DIR` with Voltaic as a library, so the Nix
//! build needs no `voltaic` binary. Adapted from Voltaic's `examples/cargo-project/build.rs`.
//!
//! The BDD tree goes beside it, for the test targets (tests/spec.rs,
//! tests/vbdd.rs): `spec/*.vlt` (the interaction model, its lint, the Driver,
//! the suite) into `OUT_DIR/spec`, one file per area (`spec/features/`) into
//! `OUT_DIR/spec/features`, and the change files (`changes/`) into
//! `OUT_DIR/changes`. Each of the last two gets a `mod.rs` of its modules, so
//! an area or a change is a file and no list is edited by hand.

use std::path::Path;

fn main() {
    let out = std::env::var("OUT_DIR").expect("cargo sets OUT_DIR for a build script");
    let out = Path::new(&out);
    compiled("src", out);
    compiled("spec", &out.join("spec"));
    compiled("spec/features", &out.join("spec/features"));
    compiled("changes", &out.join("changes"));
    listed("spec/features", &out.join("spec/features"), "", None);
    listed("changes", &out.join("changes"), "c_", Some("change"));
}

fn compiled(dir: &str, out: &Path) {
    let _ = std::fs::create_dir_all(out);
    // A `.vlt` added or removed is not covered by the per-file directives.
    println!("cargo::rerun-if-changed={dir}");
    if !Path::new(dir).is_dir() {
        return;
    }
    match voltaic_driver::compile_dir(dir.as_ref(), out) {
        Ok(compiled) => {
            for directive in compiled.rerun_directives() {
                println!("{directive}");
            }
        }
        Err(diagnostics) => {
            eprint!("{}", voltaic_diag::render(&diagnostics, true));
            // Fail here, with the Voltaic error, not later at a missing include!.
            std::process::exit(1);
        }
    }
}

/// `into/mod.rs`: `pub mod PREFIXNAME { include!("NAME.rs"); }` for each
/// `dir/NAME.vlt` (dashes as underscores), in name order; with `each`, also
/// `pub fn all()`: every module's `each()`, in that order (the change files).
fn listed(dir: &str, into: &Path, prefix: &str, each: Option<&str>) {
    let mut names: Vec<String> = std::fs::read_dir(dir)
        .map(|entries| {
            entries
                .filter_map(|e| e.ok())
                .filter_map(|e| e.file_name().to_str().map(str::to_string))
                .filter_map(|n| n.strip_suffix(".vlt").map(str::to_string))
                .collect()
        })
        .unwrap_or_default();
    names.sort();
    let module = |n: &String| format!("{prefix}{}", n.replace('-', "_"));
    let mut text: String = names
        .iter()
        .map(|n| {
            let rs = into.join(format!("{n}.rs"));
            format!(
                "pub mod {} {{\n    include!({:?});\n}}\n",
                module(n),
                rs.display().to_string()
            )
        })
        .collect();
    if let Some(each) = each {
        let calls: Vec<String> = names
            .iter()
            .map(|n| format!("{}::{each}()", module(n)))
            .collect();
        text.push_str(&format!(
            "pub fn all() -> Vec<id_vbdd::change::Change> {{\n    vec![{}]\n}}\n",
            calls.join(", ")
        ));
    }
    std::fs::write(into.join("mod.rs"), text).expect("OUT_DIR is writable");
}
