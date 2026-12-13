# OrdekOS 0.4

OrdekOS, x86_64 bilgisayarlar için Alpine Linux 3.22 tabanlı hafif bir canlı (live) işletim sistemi denemesidir.

## Masaüstü

- Openbox pencere yöneticisi
- tint2 görev çubuğu ve sistem tepsisi
- PCManFM masaüstü ve dosya yöneticisi
- LightDM oturum yöneticisi
- OrdekOS duvar kâğıdı ve SVG uygulama simgeleri

## Uygulamalar ve donanım

- Firefox ESR, Mousepad ve xterm
- Xorg ve Mesa grafik altyapısı
- NetworkManager, Wi-Fi ve ağ simgesi
- GVFS, UDisks2 ve yaygın taşınabilir disk dosya sistemi araçları
- x86_64 mimarisi

## Kullanım ve test

Bu sürüm canlı ISO'dur; bu yapılandırmada diske kurulum sihirbazı bulunmaz. Önce VirtualBox üzerinde, ardından mümkünse gerçek donanımda test edilmelidir.

Önerilen sanal makine ayarı: 2 CPU, 4 GB RAM, 128 MB video belleği ve VMSVGA grafik denetleyicisi. Bu değerler test başlangıcı içindir; donanım uyumluluğu garantisi değildir.

## ISO oluşturma

GitHub Actions bölümünden **Build OrdekOS Alpine ISO** iş akışının son başarılı çalışmasını açıp **OrdekOS-Alpine-0.4-x86_64** artifact'ini indirin. Derlemenin başarılı olması ISO'nun üretildiğini doğrular; masaüstünün açıldığını doğrulamaz. Bunun için ayrıca sanal makine veya gerçek donanım testi gerekir.
