# ÖrdekOS Linux

Alpine Linux tabanlı, Türkçe hedeflenen hafif masaüstü dağıtımı.

## İlk hedef (0.1)
- Alpine Linux x86_64
- XFCE masaüstü (Xorg + D-Bus oturumu)
- NetworkManager
- Firefox ESR, Thunar, Mousepad ve temel araçlar
- ÖrdekOS koyu tema ve duvar kâğıdı
- GitHub Actions ile ISO derleme

## ISO oluşturma
1. GitHub deposunda **Actions** sekmesini aç.
2. **Build OrdekOS Linux ISO** iş akışını seç.
3. **Run workflow** düğmesine bas.
4. İşlem tamamlanınca workflow run sayfasındaki **Artifacts** bölümünden ISO paketini indir.

Her push da profil, varlık veya workflow değişiklikleri için derlemeyi tetikler.

## Sanal makinede test
- İşletim sistemi: Linux / Alpine Linux (64-bit) veya Other Linux (64-bit)
- RAM: 3–4 GB
- CPU: 2 çekirdek
- Sanal disk: Live modda denemek için gerekli değil
- ISO'yu sanal optik sürücüye bağla ve başlat.
- Konsol girişinde root ile oturum açıldığında tty1 üzerinde XFCE otomatik başlar.

> Bu proje erken prototiptir. ISO derlemesinin başarılı olması masaüstünün sanal veya gerçek donanımda çalıştığını tek başına doğrulamaz. Gerçek diske kurulum henüz desteklenmez.
