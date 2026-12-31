//! Entry point. The program is `src/app.vlt`.
//!
//! With the `hmr` feature (development: `devenv shell -- dev`, which runs
//! `dx serve --hotpatch`), the binary compiles the modules itself instead of
//! linking the library: dx re-runs rustc only for the binary's own crate and
//! leaves the package's library out, so code reached through the library
//! would never change in the running window.
#![cfg_attr(
    feature = "hmr",
    allow(
        dead_code,
        unused_imports,
        clippy::match_like_matches_macro,
        clippy::assign_op_pattern,
        clippy::no_effect,
        clippy::unused_unit,
        clippy::collapsible_if,
        clippy::collapsible_else_if,
        clippy::manual_flatten,
        clippy::just_underscores_and_digits,
        clippy::redundant_closure,
        clippy::needless_borrow,
        clippy::needless_borrows_for_generic_args,
        clippy::field_reassign_with_default,
        clippy::ptr_arg,
        clippy::single_match,
        clippy::too_many_arguments,
        clippy::unnecessary_cast,
        clippy::unnecessary_to_owned,
        clippy::large_enum_variant
    )
)]

#[cfg(feature = "hmr")]
include!("modules.rs");

#[cfg(feature = "hmr")]
fn main() -> std::process::ExitCode {
    app::main_code()
}

#[cfg(not(feature = "hmr"))]
fn main() -> std::process::ExitCode {
    id_vatlas::app::main_code()
}
