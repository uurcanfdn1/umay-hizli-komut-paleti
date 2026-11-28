# Hızlı Komut Paleti

Windows 10/11 için Rust ve egui ile yazılmış bağımsız **Alt + Space** başlatıcısı.

## Başlatma

`HizliKomutPaleti.exe` dosyasını çift tıklayın. Windows görev çubuğunda pencere görünmez; kısayolu bekler.

## Kaynaktan yeniden derleme

Windows 10/11, Rust 1.100 veya üzeri (`x86_64-pc-windows-msvc` toolchain) ve Visual Studio C++ Build Tools gereklidir. Proje yolu Türkçe karakter içerdiğinden `build.ps1` geçici bir ASCII sanal sürücü harfi ayarlayıp derler ve bitince sürücüyü kaldırır.

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\build.ps1
```

Çıktı projenin kökündeki `HizliKomutPaleti.exe` dosyasıdır. İsterseniz kaynak kodunu `Cargo.toml` ve `src/main.rs` üzerinden düzenleyebilirsiniz.

Uygulamanın özgün koyu mavi-mor `>_` ikonu `assets/launcher.ico` olarak EXE'nin Windows kaynaklarına gömülür. `assets/launcher.png` görev çubuğu/pencere ikonu olarak kullanılır. İkonu tekrar oluşturmak için `powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\assets\generate-icon.ps1` çalıştırılabilir.

Uygulama görünmeden arka planda başlar. `Alt + Space` ile açılır; `Esc` veya başka pencereye tıklamakla gizlenir. Tam çıkış için Görev Yöneticisi'nden işlemi sonlandırabilir veya uygulamayı terminalden başlattıysanız `Ctrl + C` kullanabilirsiniz. Kısayol başka program tarafından kullanılıyorsa uygulama başlangıçta hatayı bildirir.

Sağ üstteki `?` düğmesi veya `F1` ile Hızlı Komut Rehberi açılır. Rehberdeki bir örneğe tıklamak arama kutusunu doldurur; `Esc` rehberden normal aramaya döner.

Sağ üstteki `+` düğmesinden kendi web kısayollarınızı (alias, başlık, URL) ekleyebilir, düzenleyebilir veya silebilirsiniz. URL'de `{query}` varsa boşluktan sonraki arama URL-encode edilir: `gpt rust nedir` veya `pplx rust nedir`. Sabit web linklerini yalnızca takma adlarını yazarak açın. Varsayılan `gem rust nedir` bağlantısı sorguyu panoya kopyalar ve Gemini'yi açar; Ctrl+V ile yapıştırın. İstenen site URL parametresini desteklemiyorsa sorguyu otomatik olarak gönderme garantisi yoktur. Kısayollar `config.json` içinde saklanır ve Komut Rehberi'ne de eklenir.

`gpt <soru>` ve `gem <soru>` için Windows masaüstü uygulaması yüklüyse öncelikle onu açar. Mesaj kutusu Windows UI Automation tarafından tanınırsa sorguyu yapıştırıp Enter gönderir. Uygulama kurulu değilse varsayılan tarayıcıya geçer ve tanınan mesaj kutusunda aynı işlemi dener. Mesaj kutusu doğrulanamıyorsa başka alanlara klavye girdisi göndermez; soru panoya kopyalı kalır ve kullanıcıya Ctrl+V + Enter ile devam etmesini söyleyen bir bilgi verir. Bu davranış masaüstü uygulaması ve web arayüzünün sürümüne göre değişebilir. `pplx` ve diğer özel URL kısayolları eskisi gibi çalışır.

`?` düğmesinin yanındaki dişli ikonu Özelleştirme ve Tema ayarlarını açar. Raycast Koyu, Buzlu Cam, Cyberpunk Neon, Nord Ormanı ve Matrix Terminal temaları hazırdır. Renkler, arka plan görseli/karartma, pencere genişliği (500–850), yazı ölçeği (%85–120), hızlı erişimler ve kısayol bu panelden ayarlanabilir. Kısayolu değiştirmek için geçerli kısayol düğmesine basıp Ctrl/Alt/Shift ile bir ana tuşa aynı anda basın. Ayarlar `%APPDATA%\Umay\HizliKomutPaleti\config.json` dosyasında saklanır (`APPDATA` yoksa `LOCALAPPDATA`). Eski sürümün EXE yanında tuttuğu `config.json`, ilk açılışta otomatik aktarılır; orijinal dosya yedek olarak yerinde kalır. Kurulum klasörünü değiştirmek veya programı güncellemek bu ayarları silmez. Ayarlar ve dosya seçici açıkken pencere odağı kaybolsa bile gizlenmez.

**Pencere konumu** kaydırıcısı, pencere genişliğinin hemen altındadır. 0% en üstteki güvenli konum, 100% en alttaki güvenli konumdur; Windows çalışma alanı ve üst/alt dock için 72px pay esas alınır. Seçim `config.json` içinde `vertical_position` olarak korunur. Özel kısayol formunda örnek tetikleyici `ins`, başlık `Instagram` olarak gösterilir.

- `2^10`, `(2500 / 4) + 120`: hesap sonucu, Enter ile panoya kopyalama
- `not def`: Başlat menüsü uygulamalarında yaklaşık arama
- `> kilitle`, `> uyku`, `> yeniden baslat`, `> kapat`, `> ip`, `> çöp`
- `g rust egui`, `yt rust`: varsayılan tarayıcıda arama
- `$ Get-Process`, `> ipconfig`: PowerShell komutları

Bilgisayarı kapatma/yeniden başlatma ve geri dönüşüm kutusunu boşaltma için ikinci Enter ile onay istenir. Genel IP sorgusunda `api.ipify.org` kullanılır.
