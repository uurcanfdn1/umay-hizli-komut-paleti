fn main() {
    println!("cargo:rerun-if-changed=assets/launcher.ico");
    if std::env::var("CARGO_CFG_TARGET_OS").as_deref() == Ok("windows") {
        winresource::WindowsResource::new()
            .set("ProductName", "Hızlı Komut Paleti")
            .set("FileDescription", "Hızlı Komut Paleti")
            .set("FileVersion", "0.1.4")
            .set("ProductVersion", "0.1.4")
            .set_icon("assets/launcher.ico")
            .compile()
            .expect("Windows uygulama ikonu EXE'ye eklenemedi");
    }
}
