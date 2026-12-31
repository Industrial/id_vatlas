//! `rustc` for Hot Module Reloading: the program is `wrapper.vlt`.

mod wrapper {
    include!(concat!(env!("OUT_DIR"), "/wrapper.rs"));
}

fn main() -> std::process::ExitCode {
    wrapper::main_code()
}
