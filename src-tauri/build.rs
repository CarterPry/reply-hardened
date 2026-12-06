fn main() {
    if std::env::var("CARGO_CFG_TARGET_OS").as_deref() == Ok("macos") {
        println!("cargo:rerun-if-changed=src/status_button.m");
        cc::Build::new()
            .file("src/status_button.m")
            .flag("-fobjc-arc")
            .compile("reply_status_button");
    }
    tauri_build::build()
}
