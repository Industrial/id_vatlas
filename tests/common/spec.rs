// The BDD tree's modules, shared by tests/spec.rs and tests/vbdd.rs: spec/*.vlt,
// one module per area (spec/features/), and the change files (changes/), as
// build.rs compiled them. Voltaic paths name them `crate::spec::…`.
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
    spec!(driver);
    spec!(steps);
    spec!(suite);

    pub mod features {
        include!(concat!(env!("OUT_DIR"), "/spec/features/mod.rs"));
    }

    pub mod changes {
        include!(concat!(env!("OUT_DIR"), "/changes/mod.rs"));
    }
}
