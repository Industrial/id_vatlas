//! Atlas: a native desktop graph browser for everything coding agents do.
//!
//! The source is Voltaic (`src/*.vlt`); `build.rs` compiles it into `OUT_DIR`
//! and these `include!`s are the library.

#![allow(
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
    // Voltaic spells borrowed text `&String` and keeps pattern matches as
    // `match`; the painters take a scene, the fonts and a mark's fields.
    clippy::ptr_arg,
    clippy::single_match,
    clippy::too_many_arguments,
    clippy::unnecessary_cast,
    clippy::unnecessary_to_owned,
    // `Command::Run` carries the parsed options once, at start.
    clippy::large_enum_variant
)]

macro_rules! voltaic {
    ($name:ident) => {
        pub mod $name {
            include!(concat!(env!("OUT_DIR"), "/", stringify!($name), ".rs"));
        }
    };
}

voltaic!(theme);
voltaic!(icons);
voltaic!(metrics);
voltaic!(history);
voltaic!(model);
voltaic!(lens);
voltaic!(layout);
voltaic!(view);
voltaic!(actions);
voltaic!(common);
voltaic!(demo);
voltaic!(source);
voltaic!(commands);
voltaic!(vpilot);
voltaic!(graph);
voltaic!(mesh);
voltaic!(fleet);
voltaic!(query);
voltaic!(chat);
voltaic!(scene);
voltaic!(paint);
voltaic!(clock);
voltaic!(motion);
voltaic!(state);
voltaic!(nav);
voltaic!(ui);
voltaic!(canvas);
voltaic!(shot);
voltaic!(cli);
voltaic!(cpu);
voltaic!(app);
voltaic!(driver);

/// The interaction model (`spec/model.vlt`) and its lint (`spec/lint.vlt`).
pub mod spec {
    macro_rules! spec {
        ($name:ident) => {
            pub mod $name {
                include!(concat!(env!("OUT_DIR"), "/spec/", stringify!($name), ".rs"));
            }
        };
    }

    spec!(model);
    spec!(lint);
}
