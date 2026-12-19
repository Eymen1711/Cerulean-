# Cerulean

iPhone ve iPad için Minecraft: Java Edition başlatıcısı.

- Shader paketi, doku paketi, mod ve mod paketi içe aktarma (Kütüphane sekmesi)
- Tamamen düzenlenebilir ekran kontrolleri: taşı, boyutlandır, sil, ekle
- Forge, Fabric, Quilt ve OptiFine desteği, Microsoft hesabı ile giriş
- Mavi, sade arayüz; animasyonlar sistemin "Hareketi Azalt" ayarına uyar

## Kurulum

1. GitHub'da **Actions** sekmesinden **Build Cerulean** iş akışını çalıştır (**Run workflow**).
2. Bitince **Cerulean.ipa** dosyasını indir.
3. SideStore, AltStore veya TrollStore ile cihaza yükle. Geliştirici imzası (`get-task-allow`) gerekir, çünkü JIT bir hata ayıklayıcının bağlanmasıyla açılır.
4. Ayrıca **JIT** uygulamasını yükle (ayrı depo). Cerulean oyunu başlatırken JIT'i otomatik açar.

## JIT

iOS, uygulamaların kendi başına JIT açmasına izin vermez. Cerulean "Oyna"ya basıldığında `stikjit://` bağlantısıyla JIT uygulamasını açar,
JIT oyuna bağlanır ve geri döner. JIT açılana kadar oyun bekler. iOS 26 ve üstünde JIT uygulamasının gönderdiği betik kullanılır.

## Lisans ve emek verenler

Cerulean, [Amethyst-iOS](https://github.com/AngelAuraMC/Amethyst-iOS) (eski adıyla PojavLauncher iOS) projesinin bir türevidir ve
**GNU GPL v3** ile lisanslıdır (`LICENSE`). Çekirdek, Java çalışma zamanı entegrasyonu, render katmanı ve kontrol sistemi onların emeğidir.
Bu sürümdeki değişiklikler: yeni ad ve ikonlar, mavi tema ve animasyonlar, Kütüphane ekranı, haber sekmesinin kaldırılması, derleme akışı.
Bu uygulamayı dağıtırsan lisansı ve bu bilgiyi korumalı, kaynak kodunu GPL v3 ile erişilebilir tutmalısın.
Minecraft, Mojang Studios'un ticari markasıdır. Cerulean Mojang ya da Microsoft ile bağlantılı değildir.
