# ÖrdekOS Linux

Alpine Linux tabanlı, Türkçe hedeflenen hafif masaüstü dağıtımı.

## İlk hedef (0.1)
- Alpine Linux x86_64
- XFCE masaüstü
- LightDM oturum yöneticisi
- NetworkManager
- Firefox ESR, Thunar, Mousepad ve temel araçlar
- ÖrdekOS koyu tema ve SVG duvar kâğıdı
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
- Sanal disk: 20 GB (ISO'yu Live modda denemek için şart değil)
- ISO'yu sanal optik sürücüye bağla ve başlat.

> Bu proje erken prototiptir. İlk ISO yalnızca VirtualBox'ta test edilmelidir. Gerçek diske kurulum ve veri silme riski olan işlemler henüz doğrulanmamıştır.
