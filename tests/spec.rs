//! The BDD tree's own tests: the interaction model (spec/model.vlt) and its
//! lint against the sources, the Driver's pure parts, the step helpers and
//! the suite as written. The scenarios themselves run in tests/vbdd.rs. The
//! source is Voltaic (`spec/`, `changes/`), compiled by build.rs; these
//! `include!`s are the only Rust.
// Lints on the shape of Voltaic's emitted Rust (as in src/lib.rs).
#![allow(
    dead_code,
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
    clippy::type_complexity,
    clippy::unnecessary_to_owned
)]

include!("common/spec.rs");
