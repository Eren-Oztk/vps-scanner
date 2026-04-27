<div align="center">

# 🔍 VPS & Docker Scanner

**`Sunucu Anlık Röntgeni · Bash · Docker · Markdown Rapor`**

<br>

[![Live Demo](https://img.shields.io/badge/🌐_Canlı_Demo-GitHub_Pages-1f6feb?style=for-the-badge)](https://eren-oztk.github.io/vps-scanner/)
[![Language](https://img.shields.io/badge/Bash-100%25-4EAA25?style=for-the-badge&logo=gnubash)](https://github.com/Eren-Oztk/vps-scanner)
[![Platform](https://img.shields.io/badge/Platform-Linux%20%2F%20VPS-orange?style=for-the-badge)](https://github.com/Eren-Oztk/vps-scanner)

</div>

---

> ⚠ **Uyarı:** Bu araç yalnızca eğitim ve araştırma amaçlıdır.
> Yalnızca kendi sunucularınızda ve ağlarınızda kullanın.
> İzinsiz kullanım yasalara aykırıdır.

---

**Sürüm:** v1.0.0

Sunucunuzun, Docker container'larınızın ve projelerinizin anlık röntgenini çeken; şifreleri otomatik maskeleyerek güvenli Markdown raporu oluşturan hafif bir Bash betiği.

*A lightweight Bash script that scans your VPS, Docker containers, and projects — auto-masking secrets and generating a clean Markdown report.*

## Ne Yapar?

Ağır monitoring araçları (Prometheus, Grafana vb.) kurmaya gerek kalmadan sunucu durumunu tek komutla belgeler. Sunucu taşıma (migration) öncesi, yedekleme öncesi durum tespiti veya "Hangi portta ne çalışıyordu?" karmaşasını çözmek için tasarlanmıştır.

## ✨ Özellikler

- **Sistem ve Kaynak Analizi:** RAM, disk kullanımı ve uptime gibi temel metrikleri listeler
- **Docker & Nginx Proxy Manager Taraması:** Aktif/pasif tüm container'ları, portları ve ağ durumlarını çıkarır
- **Sağlık Kontrolü:** Durmuş (Exited) container'ları tespit edip raporun başında uyarır
- **Proje ve Script Tespiti:** `docker-compose.yml`, `Dockerfile`, `.env` ve webhook betiklerini bulur
- **Güvenlik Maskeleme:** `.env` dosyalarındaki API anahtarı, şifre ve token değerlerini `***MASKED***` ile gizler

## Nasıl Çalışır?

Betik çalıştırıldığında sırasıyla şu bilgileri toplar ve `~/vps_inventory.md` dosyasına yazar:

1. Sistem kaynakları (uptime, RAM, disk)
2. Docker sürümü ve tüm container listesi (çalışan + durmuş)
3. Nginx Proxy Manager container durumu
4. Belirtilen proje dizinindeki önemli dosyalar
5. Otomasyon/güncelleme scriptleri
6. Webhook yapılandırması (değerler maskelenerek)
7. `.env` dosyaları (değerler maskelenerek, `--hide-env` ile tamamen atlanabilir)

## 🛠️ Kurulum

Sisteminize herhangi bir paket yüklemenize gerek yoktur:

```bash
# Betiği indirin
wget https://raw.githubusercontent.com/Eren-Oztk/vps-scanner/main/vps-scanner.sh

# Çalıştırma izni verin
chmod +x vps-scanner.sh

# Raporu oluşturun
./vps-scanner.sh
```

## Kullanım

```bash
# Tam rapor (varsayılan)
./vps-scanner.sh

# .env dosyalarını rapora dahil etmeden çalıştır
./vps-scanner.sh --hide-env

# Yalnızca Docker ve sistem bilgisi (proje klasörleri atlanır)
./vps-scanner.sh --docker-only

# Yardım
./vps-scanner.sh --help
```

Rapor dosyası: `~/vps_inventory.md`

## Yapılandırma

Betiğin üst kısmındaki değişkenleri kendi sunucunuza göre düzenleyin:

```bash
REPORT_FILE="$HOME/vps_inventory.md"   # Rapor çıktı yolu
PROJECTS_DIR="$HOME/projects"          # Docker-compose vb. proje dizini
DATA_DIR="$HOME/data"                  # Kalıcı veri dizini
HOOKS_FILE="$HOME/hooks.json"          # Webhook yapılandırma dosyası
```

## Gereksinimler

| Araç | Notlar |
|---|---|
| `bash` | v4.0+ |
| `docker` | Container taraması için |
| `docker compose` | Sürüm bilgisi için (opsiyonel) |
| `find`, `sed` | Standart Linux araçları |

## Bilinen Limitasyonlar

- Yalnızca `find -maxdepth 2` ile iki seviye derine tarar; çok iç içe dizin yapılarında bazı dosyalar atlanabilir
- Docker'ın yüklü olmadığı sistemlerde Docker bölümleri "Docker yüklü değil." çıktısı verir, betik çalışmaya devam eder

## Lisans

MIT © 2026 Eren Öztürk
