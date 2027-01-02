// The modules, one per `src/*.vlt` (generated into `OUT_DIR` by build.rs).
// The window is egui's (docs/decisions/0003-egui.md): egui_* are its modules,
// the rest is the core it draws.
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
voltaic!(ink);
voltaic!(clock);
voltaic!(motion);
voltaic!(state);
voltaic!(timeline);
voltaic!(wiring);
voltaic!(probe);
voltaic!(picture);
voltaic!(nav);
voltaic!(columns);
voltaic!(cli);
voltaic!(app);

voltaic!(egui_look);
voltaic!(egui_edge);
voltaic!(egui_ids);
voltaic!(egui_box);
voltaic!(egui_paint);
voltaic!(egui_canvas);
voltaic!(egui_columns);
voltaic!(egui_chat);
voltaic!(egui_composer);
voltaic!(egui_forms);
voltaic!(egui_overlays);
voltaic!(egui_acts);
voltaic!(egui_drawers);
voltaic!(egui_history);
voltaic!(egui_palette);
voltaic!(egui_notify);
voltaic!(egui_shell);
voltaic!(egui_raster);
voltaic!(egui_shot);
voltaic!(egui_timeline);
voltaic!(egui_deveye);
voltaic!(egui_driver);
voltaic!(egui_hmr);
voltaic!(egui_app);
