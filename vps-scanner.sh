#!/bin/bash

# ==============================================================================
# VPS & DOCKER SCANNER (vps-scanner)
# ==============================================================================
# Açıklama: Sunucu durumunu, Docker container'larını ve proje klasörlerini
# analiz edip şifreleri maskeleyerek Markdown formatında raporlar.
# ==============================================================================

# --- AYARLAR (Kendi sunucu yapınıza göre burayı düzenleyebilirsiniz) ---
REPORT_FILE="$HOME/vps_inventory.md"
PROJECTS_DIR="$HOME/projects"       # Projelerinizin (docker-compose vb.) bulunduğu ana dizin
DATA_DIR="$HOME/data"               # Kalıcı verilerin (volumes vb.) bulunduğu dizin
HOOKS_FILE="$HOME/hooks.json"       # Varsa webhook/otomasyon yapılandırma dosyanız

# --- PARAMETRELER ---
HIDE_ENV=false
DOCKER_ONLY=false

while [[ "$#" -gt 0 ]]; do
    case $1 in
        --hide-env) HIDE_ENV=true ;;
        --docker-only) DOCKER_ONLY=true ;;
        -h|--help)
            echo "Kullanım: $0 [SEÇENEKLER]"
            echo "Seçenekler:"
            echo "  --hide-env      Raporun içine .env dosyalarını dahil etmez."
            echo "  --docker-only   Sadece Docker ve sistem bilgilerini tarar, klasörleri es geçer."
            echo "  -h, --help      Bu yardım menüsünü gösterir."
            exit 0
            ;;
        *) echo "Bilinmeyen parametre: $1"; exit 1 ;;
    esac
    shift
done

# --- FONKSİYONLAR ---
mask_secret() {
  # API key, şifre, token gibi verileri sansürler
  sed -E 's/(TOKEN|PASSWORD|SECRET|KEY|API|PASS|PWD)=.*/\1=***MASKED***/Ig'
}

check_health() {
  # Çalışmayan container'ları tespit eder
  exited_containers=$(docker ps -a --filter "status=exited" --format "{{.Names}}" 2>/dev/null)
  if [ ! -z "$exited_containers" ]; then
    echo "⚠️ **[DİKKAT] DURMUŞ (EXITED) CONTAINER'LAR TESPİT EDİLDİ:**"
    echo '```text'
    echo "$exited_containers"
    echo '```'
    echo
  fi
}

# --- RAPOR OLUŞTURMA BAŞLIYOR ---
{
echo "# 📊 VPS ENVANTER VE SAĞLIK RAPORU"
echo
echo "**Tarih:** $(date '+%Y-%m-%d %H:%M:%S')"
echo "**Hostname:** $(hostname)"
echo "**Kullanıcı:** $(whoami)"
echo

echo "## 1. Sistem ve Kaynak Durumu"
echo '```text'
uptime
echo "----------------------------------------"
free -h
echo "----------------------------------------"
df -h /
echo '```'
echo

echo "## 2. Docker Genel Bakış"
echo '```text'
docker --version 2>/dev/null || echo "Docker yüklü değil."
docker compose version 2>/dev/null || echo "Docker Compose yüklü değil."
echo '```'
echo

check_health

echo "## 3. Aktif Docker Container Listesi"
echo '```text'
docker ps -a --format "table {{.Names}}\t{{.Status}}\t{{.Ports}}" 2>/dev/null
echo '```'
echo

echo "## 4. Reverse Proxy Durumu (Örn: Nginx Proxy Manager)"
echo '```text'
docker ps -a --filter "name=nginx" --filter "name=npm" --format "table {{.Names}}\t{{.Status}}\t{{.Ports}}\t{{.Networks}}" 2>/dev/null
echo '```'
echo

# Eğer --docker-only seçildiyse projeler kısmını atla
if [ "$DOCKER_ONLY" = false ]; then

  echo "## 5. Projeler Klasörü ($PROJECTS_DIR)"
  echo '```text'
  if [ -d "$PROJECTS_DIR" ]; then
    find "$PROJECTS_DIR" -maxdepth 2 -type f \( -name "docker-compose.yml" -o -name "Dockerfile" -o -name "main.py" -o -name "package.json" \) 2>/dev/null | sort
  else
    echo "Belirtilen proje klasörü bulunamadı."
  fi
  echo '```'
  echo

  echo "## 6. Otomasyon ve Güncelleme Scriptleri"
  echo '```text'
  if [ -d "$PROJECTS_DIR" ]; then
    find "$PROJECTS_DIR" -maxdepth 2 -type f -name "*_guncelle.sh" -o -name "guncelle.sh" -o -name "update.sh" 2>/dev/null | sort
  else
    echo "Dizin bulunamadı."
  fi
  echo '```'
  echo

  echo "## 7. Webhook / Otomasyon Yapılandırması"
  echo '```json'
  if [ -f "$HOOKS_FILE" ]; then
    cat "$HOOKS_FILE" | sed -E 's/("value"[[:space:]]*:[[:space:]]*")[^"]+/\1***MASKED***/g'
  else
    echo "Yapılandırma dosyası bulunamadı."
  fi
  echo '```'
  echo

  if [ "$HIDE_ENV" = false ]; then
    echo "## 8. Çevre Değişkenleri (.env) - MASKELİ"
    # Hem projects hem de data klasöründeki env dosyalarını bulur
    for f in $(find "$PROJECTS_DIR" "$DATA_DIR" -maxdepth 4 -type f \( -name ".env" -o -name ".env.example" \) 2>/dev/null | sort); do
      echo "### $f"
      echo '```env'
      cat "$f" | mask_secret
      echo '```'
      echo
    done
  else
    echo "## 8. Çevre Değişkenleri"
    echo "*(Gizlilik parametresi (--hide-env) kullanıldığı için .env içerikleri rapora dahil edilmedi.)*"
    echo
  fi

fi

} > "$REPORT_FILE"

echo "✅ Rapor başarıyla oluşturuldu: $REPORT_FILE"