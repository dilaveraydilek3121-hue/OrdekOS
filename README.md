# OrdekOS Duckling 0.2

Alpine Linux tabanlı, düşük donanım hedefli grafik masaüstü işletim sistemi.

## Masaüstü ve açılış
- XFCE tamamen kaldırıldı.
- Openbox pencere yöneticisi, LXPanel görev çubuğu ve PCManFM masaüstü/dosya yöneticisi kullanılır.
- LightDM grafik oturum yöneticisi kurulur ve canlı oturum masaüstüne otomatik giriş yapar.
- OrdekOS PNG görseli masaüstü duvar kâğıdıdır.

## Dahil edilenler
- NetworkManager, Wi-Fi ve ağ paneli
- Firefox ESR
- Mousepad metin düzenleyici, Ristretto görsel görüntüleyici, File Roller arşiv yöneticisi
- Ses denetimi, ALSA araçları
- USB ve taşınabilir depolama dosya sistemi araçları
- Xorg ve Mesa grafik altyapısı
- Türkçe yerel ayar hedefi

## Donanım hedefi
- Minimum hedef: 2 GB RAM
- Önerilen: 4 GB RAM, çift çekirdekli 64-bit işlemci
- Mimari: x86_64

2 GB RAM hedefi tasarım hedefidir; gerçek uyumluluk ve performans farklı bilgisayarlarda canlı USB/VM testi gerektirir. Firefox gibi ağır uygulamalar 2 GB RAM'de yavaşlayabilir.

## ISO
GitHub Actions > Build OrdekOS Duckling ISO iş akışındaki son başarılı çalışmanın Artifacts bölümünden OrdekOS-Duckling-0.2-Openbox-x86_64 paketini indir.

Bu sürüm canlı ISO'dur. Gerçek diske kurulum sihirbazı bu yapılandırmada henüz sunulmamaktadır.
