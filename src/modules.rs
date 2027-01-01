// The modules, one per `src/*.vlt` (generated into `OUT_DIR` by build.rs).
// A shell's own modules are behind its cargo feature (docs/decisions/0003-egui.md):
// the Dioxus shell's (`dioxus`: paint, ui, dx_columns, canvas, shot, cpu, dx_window,
// driver) and the egui shell's (`egui`: egui_*). The rest is every shell's.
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
#[cfg(feature = "dioxus")]
voltaic!(paint);
voltaic!(clock);
voltaic!(motion);
voltaic!(state);
voltaic!(wiring);
voltaic!(probe);
voltaic!(picture);
voltaic!(nav);
#[cfg(feature = "dioxus")]
voltaic!(ui);
voltaic!(columns);
#[cfg(feature = "dioxus")]
voltaic!(dx_columns);
#[cfg(feature = "dioxus")]
voltaic!(canvas);
#[cfg(feature = "dioxus")]
voltaic!(shot);
voltaic!(cli);
#[cfg(feature = "dioxus")]
voltaic!(cpu);
voltaic!(app);
#[cfg(feature = "dioxus")]
voltaic!(dx_window);
#[cfg(feature = "dioxus")]
voltaic!(driver);

#[cfg(feature = "egui")]
voltaic!(egui_look);
#[cfg(feature = "egui")]
voltaic!(egui_edge);
#[cfg(feature = "egui")]
voltaic!(egui_ids);
#[cfg(feature = "egui")]
voltaic!(egui_box);
#[cfg(feature = "egui")]
voltaic!(egui_paint);
#[cfg(feature = "egui")]
voltaic!(egui_canvas);
#[cfg(feature = "egui")]
voltaic!(egui_columns);
#[cfg(feature = "egui")]
voltaic!(egui_chat);
#[cfg(feature = "egui")]
voltaic!(egui_composer);
#[cfg(feature = "egui")]
voltaic!(egui_forms);
#[cfg(feature = "egui")]
voltaic!(egui_overlays);
#[cfg(feature = "egui")]
voltaic!(egui_acts);
#[cfg(feature = "egui")]
voltaic!(egui_drawers);
#[cfg(feature = "egui")]
voltaic!(egui_history);
#[cfg(feature = "egui")]
voltaic!(egui_palette);
#[cfg(feature = "egui")]
voltaic!(egui_notify);
#[cfg(feature = "egui")]
voltaic!(egui_shell);
#[cfg(feature = "egui")]
voltaic!(egui_raster);
#[cfg(feature = "egui")]
voltaic!(egui_shot);
#[cfg(feature = "egui")]
voltaic!(egui_driver);
#[cfg(feature = "egui")]
voltaic!(egui_hmr);
#[cfg(feature = "egui")]
voltaic!(egui_app);
