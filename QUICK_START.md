# 🚀 Hızlı Başlangıç Rehberi

## 10 Dakikada Sistemi Çalıştırın!

---

## ✅ Ön Gereksinimler

1. **VPS**: Hetzner CX21 (4GB RAM, 2 vCPU) - €5.83/ay
2. **Domain**: yourcompany.com (Cloudflare ile ücretsiz SSL)
3. **OpenRouter API Key**: https://openrouter.ai (ücretsiz kayıt)
4. **WhatsApp**: Telefon numarası (Evolution API için)

---

## 📦 Adım 1: VPS Kurulumu (5 dk)

### Hetzner'den VPS Alın

```bash
# 1. https://www.hetzner.com/cloud → CX21 seçin
# 2. Ubuntu 22.04 LTS seçin
# 3. SSH Key ekleyin
# 4. Sunucu oluşturun
```

### SSH ile Bağlanın

```bash
ssh root@your-vps-ip
```

### Sistem Güncellemesi

```bash
apt update && apt upgrade -y
apt install -y git curl wget htop
```

### Docker Kurulumu

```bash
# Docker
curl -fsSL https://get.docker.com | sh
systemctl start docker
systemctl enable docker

# Docker Compose
apt install -y docker-compose-v2
```

---

## 📥 Adım 2: Sistemi İndirin (1 dk)

```bash
# Repository'yi klonla
git clone https://github.com/your-username/lead-management-system.git
cd lead-management-system

# .env dosyasını oluştur
cp .env.example .env
nano .env
```

### .env Dosyasını Düzenleyin

```bash
# Minimum gerekli alanlar:
POSTGRES_PASSWORD=YourSecurePassword123!
N8N_HOST=n8n.yourdomain.com
CALCOM_URL=https://cal.yourdomain.com
EVOLUTION_URL=https://whatsapp.yourdomain.com
EVOLUTION_API_KEY=YourRandomApiKey123
OPENROUTER_API_KEY=sk-or-v1-your-api-key

# Secrets oluştur:
openssl rand -hex 32  # N8N_ENCRYPTION_KEY için
openssl rand -hex 32  # CALCOM_NEXTAUTH_SECRET için
openssl rand -hex 32  # CALCOM_ENCRYPTION_KEY için
```

---

## 🚀 Adım 3: Docker Container'ları Başlatın (2 dk)

```bash
# Tüm servisleri başlat
docker compose up -d

# Logları kontrol et
docker compose logs -f

# Container'ları kontrol et
docker ps
```

### Beklenen Output:

```
✅ lead-management-postgres - healthy
✅ lead-management-n8n - healthy
✅ lead-management-calcom - healthy
✅ lead-management-evolution - healthy
```

---

## 🌐 Adım 4: Domain ve SSL Ayarları (2 dk)

### A Record'ları Ekleyin (Cloudflare/Domain sağlayıcısı)

```
n8n.yourdomain.com      → VPS_IP
cal.yourdomain.com      → VPS_IP
whatsapp.yourdomain.com → VPS_IP
```

### Nginx Kurulumu

```bash
apt install -y nginx certbot python3-certbot-nginx

# N8n için SSL
certbot --nginx -d n8n.yourdomain.com

# Cal.com için SSL
certbot --nginx -d cal.yourdomain.com

# Evolution API için SSL
certbot --nginx -d whatsapp.yourdomain.com

# Otomatik yenileme
systemctl enable certbot.timer
```

### Nginx Config (Basit)

```bash
nano /etc/nginx/sites-available/n8n
```

```nginx
server {
    listen 80;
    server_name n8n.yourdomain.com;
    return 301 https://$server_name$request_uri;
}

server {
    listen 443 ssl http2;
    server_name n8n.yourdomain.com;

    ssl_certificate /etc/letsencrypt/live/n8n.yourdomain.com/fullchain.pem;
    ssl_certificate_key /etc/letsencrypt/live/n8n.yourdomain.com/privkey.pem;

    location / {
        proxy_pass http://localhost:5678;
        proxy_http_version 1.1;
        proxy_set_header Upgrade $http_upgrade;
        proxy_set_header Connection 'upgrade';
        proxy_set_header Host $host;
        proxy_cache_bypass $http_upgrade;
    }
}
```

```bash
# Config'leri aktif et
ln -s /etc/nginx/sites-available/n8n /etc/nginx/sites-enabled/
nginx -t
systemctl restart nginx
```

**Cal.com ve Evolution API için aynı şekilde tekrarla**

---

## 🔑 Adım 5: OpenRouter API Key (30 saniye)

```bash
1. https://openrouter.ai/ → Sign in
2. Keys → Create Key
3. Name: "Lead Management System"
4. Copy: sk-or-v1-xxxxxxxxxxxx
5. .env dosyasına yapıştır
```

**Not**: Gemini 2.0 Flash ücretsiz, credit eklemene gerek yok!

---

## 📱 Adım 6: WhatsApp Bağlantısı (2 dk)

### Evolution API Instance Oluştur

```bash
curl -X POST http://localhost:8080/instance/create \
  -H "apikey: YourRandomApiKey123" \
  -H "Content-Type: application/json" \
  -d '{
    "instanceName": "lead-management",
    "qrcode": true
  }'
```

### QR Code'u Al

```bash
curl http://localhost:8080/instance/connect/lead-management \
  -H "apikey: YourRandomApiKey123"
```

### WhatsApp'ta QR Tarat

```
1. WhatsApp Aç
2. Ayarlar → Bağlı Cihazlar
3. Cihaz Bağla → QR Code'u tarat
```

✅ **Bağlantı başarılı!**

---

## 📊 Adım 7: Database Kurulumu (1 dk)

```bash
# Database şemasını yükle
docker cp database_schema.sql lead-management-postgres:/tmp/
docker exec lead-management-postgres psql -U n8n_user -d lead_management -f /tmp/database_schema.sql

# Başarılı olup olmadığını kontrol et
docker exec lead-management-postgres psql -U n8n_user -d lead_management -c "SELECT COUNT(*) FROM leads;"
```

**Output**: `0` (boş tablo - başarılı!)

---

## 🔄 Adım 8: N8n Workflow'ları Import Et (2 dk)

### N8n'e Giriş Yap

```
https://n8n.yourdomain.com
Username: admin (veya .env'deki)
Password: admin123 (veya .env'deki)
```

### Workflow'ları Import Et

```
1. Workflows → Import from File
2. Sırayla import et:
   - 01_workflow_lead_collection.json
   - 02_workflow_ai_assistant_openrouter.json
   - 03_workflow_calcom_integration.json
   - 04_workflow_auto_followup.json
```

### Credentials Ekle

#### PostgreSQL
```
Credentials → Add → Postgres
Host: postgres
Database: lead_management
User: n8n_user
Password: (from .env)
Port: 5432
```

#### OpenRouter API
```
Credentials → Add → Header Auth
Name: OpenRouter API
Header Name: Authorization
Header Value: Bearer sk-or-v1-your-key
```

#### Evolution API
```
Credentials → Add → Header Auth
Name: Evolution API
Header Name: apikey
Header Value: YourRandomApiKey123
```

#### Cal.com API
```
Credentials → Add → Cal.com API
API Key: (Cal.com'dan al)
Cal.com URL: https://cal.yourdomain.com
```

### Workflow'larda Credentials'ları Bağla

Her workflow'u aç ve tüm node'larda credentials'ları seç.

---

## 🎯 Adım 9: Cal.com Kurulumu (3 dk)

### Cal.com'a Giriş Yap

```
https://cal.yourdomain.com
First time? → Create account
```

### Event Type Oluştur

```
1. Event Types → New Event Type
2. Name: "Ücretsiz Danışma"
3. Duration: 15 minutes
4. Location: Zoom/Google Meet
5. Save
```

### API Key Al

```
Settings → Developer → API Keys
→ Create API Key
→ Copy and paste to n8n Cal.com credential
```

### Webhook Ayarla

```
Settings → Developer → Webhooks
→ Add Webhook
→ Subscriber URL: https://n8n.yourdomain.com/webhook/calcom-webhook
→ Events: Booking Created, Cancelled, Rescheduled
→ Save
```

---

## ✅ Adım 10: İlk Test! (2 dk)

### Test Lead Oluştur

```sql
docker exec -it lead-management-postgres psql -U n8n_user -d lead_management

INSERT INTO leads (full_name, phone, email, source, interested_service, status)
VALUES ('Test Kullanıcı', '+905551234567', 'test@test.com', 'manual', 'Web Development', 'new');

SELECT * FROM leads;
```

### AI Assistant Test Et

```bash
# N8n'de "02 - AI Assistant" workflow'unu aç
# Execute Workflow tıkla
# lead_id: 1 gir
# Execute!
```

**Sonuç**: WhatsApp'a test mesajı gitmeli! 🎉

---

## 🎊 Sistem Çalışıyor!

### Kontrol Panelleri

```
✅ N8n: https://n8n.yourdomain.com
✅ Cal.com: https://cal.yourdomain.com
✅ Evolution API: https://whatsapp.yourdomain.com:8080/manager
```

### Sonraki Adımlar

1. **Facebook Lead Ads** bağla
2. **Google Ads** entegre et
3. **AI promptları** özelleştir
4. **İlk kampanyayı** başlat!

---

## 💰 Toplam Maliyet

```
VPS (Hetzner CX21): €5.83/ay (~200 TL)
Domain: ~$1/ay
AI (OpenRouter - Gemini Flash): $0/ay (ÜCRETSIZ!)
WhatsApp (Evolution API): $0/ay (Self-hosted)
------------------
TOPLAM: ~€6-7/ay (~210 TL/ay)
```

---

## 🆘 Sorun mu Var?

### Container Çalışmıyor
```bash
docker compose down
docker compose up -d
docker compose logs
```

### Database Bağlanamıyor
```bash
docker exec -it lead-management-postgres psql -U n8n_user -d lead_management
# \l (list databases)
# \dt (list tables)
```

### WhatsApp Bağlantısı Kopuyor
```bash
docker restart lead-management-evolution
# QR code'u yeniden tarat
```

---

## 📚 Daha Fazla Bilgi

- **Detaylı Sistem Dökümantasyonu**: `LEAD_MANAGEMENT_SYSTEM.md`
- **VPS Gereksinimleri**: `VPS_REQUIREMENTS.md`
- **OpenRouter Rehberi**: `OPENROUTER_INTEGRATION.md`
- **Kurulum Rehberi**: `SETUP_GUIDE.md`

---

**🎉 Tebrikler! Sisteminiz çalışıyor. Artık leadleri toplayıp randevuya dönüştürmeye başlayabilirsiniz!**
