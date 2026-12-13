# OrdekOS Duckling 0.2

Alpine Linux tabanlı, düşük donanım hedefli grafik masaüstü işletim sistemi.

## Masaüstü ve açılış
- XFCE tamamen kaldırıldı.
- LXDE (Openbox, LXPanel, PCManFM) kullanılır.
- LightDM grafik oturum yöneticisi kurulur.
- Canlı USB oturumunda root otomatik giriş yapar ve grafik masaüstü açılır.
- OrdekOS PNG görseli masaüstü duvar kâğıdıdır.

## Dahil edilenler
- NetworkManager ve Wi-Fi araçları
- Firefox ESR
- Mousepad metin düzenleyici, Ristretto görsel görüntüleyici, File Roller arşiv yöneticisi
- Ses denetimi, ALSA araçları
- USB, MTP, SMB, NTFS ve exFAT dosya sistemi desteği
- Xorg ve Mesa grafik altyapısı
- Türkçe yerel ayar hedefi

## Donanım hedefi
- Minimum hedef: 2 GB RAM
- Önerilen: 4 GB RAM, çift çekirdekli 64-bit işlemci
- Mimari: x86_64

2 GB RAM hedefi tasarım hedefidir; gerçek uyumluluk ve performans farklı bilgisayarlarda canlı USB/VM testi gerektirir. Eski ekran kartlarında hızlandırma olmayabilir.

## ISO
GitHub Actions > Build OrdekOS Duckling ISO iş akışındaki son başarılı çalışmanın Artifacts bölümünden OrdekOS-Duckling-0.2-LXDE-x86_64 paketini indir.

Bu sürüm canlı ISO'dur. Gerçek diske kurulum sihirbazı bu yapılandırmada henüz sunulmamaktadır.
