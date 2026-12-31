// The modules, one per `src/*.vlt` (generated into `OUT_DIR` by build.rs).
// Included by the library (`lib.rs`) and, with the `hmr` feature, by the
// binary itself (`main.rs`): dx patches only the binary's own crate.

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
voltaic!(sys);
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
voltaic!(columns);
voltaic!(canvas);
voltaic!(shot);
voltaic!(cli);
voltaic!(cpu);
voltaic!(app);
voltaic!(driver);
