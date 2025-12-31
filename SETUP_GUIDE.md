# 🚀 Kurulum Rehberi - AI Lead Management System

## Adım Adım Kurulum

### 📋 Ön Gereksinimler

✅ Self-hosted n8n (VPS'inizde kurulu)
✅ PostgreSQL 15+ 
✅ Domain adı (Cal.com ve webhooks için)
✅ OpenAI API Key
✅ Facebook Developer hesabı (Facebook Ads için)

---

## 1️⃣ PostgreSQL Database Kurulumu

### Docker ile PostgreSQL

```bash
# PostgreSQL container'ı başlat
docker run -d \
  --name lead-management-postgres \
  --restart always \
  -e POSTGRES_PASSWORD=YourSecurePassword123! \
  -e POSTGRES_DB=lead_management \
  -e POSTGRES_USER=n8n_user \
  -p 5432:5432 \
  -v postgres_data:/var/lib/postgresql/data \
  postgres:15-alpine

# Bağlantıyı test et
docker exec -it lead-management-postgres psql -U n8n_user -d lead_management
```

### Database Şemasını Oluştur

```bash
# database_schema.sql dosyasını yükle
docker cp database_schema.sql lead-management-postgres:/tmp/
docker exec -it lead-management-postgres psql -U n8n_user -d lead_management -f /tmp/database_schema.sql

# Başarılı olup olmadığını kontrol et
docker exec -it lead-management-postgres psql -U n8n_user -d lead_management -c "SELECT COUNT(*) FROM leads;"
```

---

## 2️⃣ Cal.com Self-Hosted Kurulumu

### Cal.com Docker Kurulumu

```bash
# Cal.com deposunu klonla
git clone https://github.com/calcom/docker.git calcom-docker
cd calcom-docker

# .env dosyasını oluştur
cp .env.example .env

# .env dosyasını düzenle
nano .env
```

### .env Dosyası Ayarları

```bash
# Cal.com .env
NEXT_PUBLIC_WEBAPP_URL=https://cal.yourdomain.com
NEXTAUTH_SECRET=your-random-secret-here-32-chars
CALENDSO_ENCRYPTION_KEY=another-random-secret-32-chars
DATABASE_URL=postgresql://calcom:password@postgres:5432/calcom

# Email (isteğe bağlı)
EMAIL_FROM=noreply@yourdomain.com
EMAIL_SERVER_HOST=smtp.gmail.com
EMAIL_SERVER_PORT=587
EMAIL_SERVER_USER=your-email@gmail.com
EMAIL_SERVER_PASSWORD=your-app-password
```

### Cal.com'u Başlat

```bash
# Docker Compose ile başlat
docker-compose up -d

# Logları kontrol et
docker-compose logs -f calcom

# Tarayıcıda aç: https://cal.yourdomain.com
```

### Cal.com API Key Oluştur

1. Cal.com'a giriş yap: `https://cal.yourdomain.com`
2. Settings → Developer → API Keys
3. "Create API Key" tıkla
4. API Key'i kopyala ve kaydet (bir daha gösterilmeyecek!)

---

## 3️⃣ WhatsApp API Kurulumu (Evolution API)

### Evolution API Kurulumu

```bash
# Evolution API container'ı başlat
docker run -d \
  --name evolution-api \
  --restart always \
  -p 8080:8080 \
  -e AUTHENTICATION_API_KEY=EvolutionAPI-YourSecureKey123 \
  -e QRCODE_COLOR=#000000 \
  -e WEBHOOK_GLOBAL_ENABLED=true \
  -e WEBHOOK_GLOBAL_URL=https://your-n8n-domain.com/webhook/whatsapp-incoming \
  -v evolution_data:/evolution/instances \
  atendai/evolution-api:latest

# API test et
curl http://localhost:8080/instance/fetchInstances \
  -H "apikey: EvolutionAPI-YourSecureKey123"
```

### WhatsApp Instance Oluştur

```bash
# Yeni instance oluştur
curl -X POST http://localhost:8080/instance/create \
  -H "apikey: EvolutionAPI-YourSecureKey123" \
  -H "Content-Type: application/json" \
  -d '{
    "instanceName": "lead-management",
    "qrcode": true,
    "integration": "WHATSAPP-BAILEYS"
  }'

# QR Code'u al
curl http://localhost:8080/instance/connect/lead-management \
  -H "apikey: EvolutionAPI-YourSecureKey123"

# QR Code'u WhatsApp'ta tarat
# WhatsApp → Settings → Linked Devices → Link a Device
```

---

## 4️⃣ N8n Credentials Ayarları

### PostgreSQL Credential

N8n'de: **Credentials → Add Credential → Postgres**

```
Host: localhost (veya postgres container ismi)
Database: lead_management
User: n8n_user
Password: YourSecurePassword123!
Port: 5432
SSL: Disable (local için)
```

### Cal.com API Credential

N8n'de: **Credentials → Add Credential → Cal.com API**

```
API Key: cal_live_xxxxxxxxxxxx (Cal.com'dan aldığınız)
Cal.com URL: https://cal.yourdomain.com
```

### OpenAI API Credential

N8n'de: **Credentials → Add Credential → OpenAI API**

```
API Key: sk-proj-xxxxxxxxxxxx
Organization ID: (isteğe bağlı)
```

### Evolution API (HTTP Header Auth)

N8n'de: **Credentials → Add Credential → Header Auth**

```
Name: Evolution API
Header Name: apikey
Header Value: EvolutionAPI-YourSecureKey123
```

### Facebook Lead Ads Credential

N8n'de: **Credentials → Add Credential → Facebook Lead Ads OAuth2**

1. Facebook Developer hesabınızla bağlan
2. App ID ve App Secret gir
3. OAuth flow'u tamamla
4. Gerekli izinleri ver: `leads_retrieval`, `pages_show_list`

---

## 5️⃣ N8n Workflow'larını Import Et

### Workflow'ları İçe Aktar

1. N8n'i aç: `https://your-n8n-domain.com`
2. **Workflows → Import from File**
3. Sırayla import et:
   - `01_workflow_lead_collection.json`
   - `02_workflow_ai_assistant.json`
   - `03_workflow_calcom_integration.json`
   - `04_workflow_auto_followup.json`

### Workflow Ayarları

Her workflow'da:

1. **Credentials'ları bağla**
   - PostgreSQL nodes → PostgreSQL credential
   - OpenAI nodes → OpenAI credential
   - HTTP Request nodes → Evolution API credential
   - Cal.com Trigger → Cal.com credential

2. **Webhook URL'lerini güncelle**
   - `02_workflow_ai_assistant.json` → Webhook node'da domain güncelle
   - `03_workflow_calcom_integration.json` → Cal.com webhook URL'i

3. **Evolution API endpoints'ini güncelle**
   - HTTP Request node'larında: `http://localhost:8080` → gerçek URL

---

## 6️⃣ Facebook Lead Ads Webhook Kurulumu

### Facebook Developer Console

1. https://developers.facebook.com → Uygulamanız
2. **Webhooks** → Lead Ads → Subscribe
3. **Callback URL**: `https://your-n8n-domain.com/webhook/facebook-lead-ads-trigger`
4. **Verify Token**: n8n'de webhook node'dan kopyala
5. **Subscribe to**: `leadgen` events

### Test Lead Gönder

1. Facebook Ads Manager'da test form oluştur
2. Test lead gönder
3. N8n'de execution'ları kontrol et

---

## 7️⃣ Cal.com Webhook Kurulumu

### Cal.com Webhook Ayarları

Cal.com'da: **Settings → Developer → Webhooks**

1. **Add Webhook**
2. **Subscriber URL**: `https://your-n8n-domain.com/webhook/calcom-webhook`
3. **Trigger Events**: 
   - ✅ Booking Created
   - ✅ Booking Cancelled
   - ✅ Booking Rescheduled
4. **Save**

---

## 8️⃣ Test ve Doğrulama

### Database Testi

```sql
-- Test lead ekle
INSERT INTO leads (full_name, phone, email, source, interested_service, status)
VALUES ('Test Kullanıcı', '+905551234567', 'test@example.com', 'manual', 'Web Development', 'new');

-- Lead'i kontrol et
SELECT * FROM leads ORDER BY created_at DESC LIMIT 1;
```

### AI Assistant Testi

```bash
# Manuel webhook tetikle
curl -X POST https://your-n8n-domain.com/webhook/ai-assistant-trigger \
  -H "Content-Type: application/json" \
  -d '{
    "lead_id": 1
  }'
```

### WhatsApp Mesaj Testi

```bash
# Test mesajı gönder
curl -X POST http://localhost:8080/message/sendText/lead-management \
  -H "apikey: EvolutionAPI-YourSecureKey123" \
  -H "Content-Type: application/json" \
  -d '{
    "number": "905551234567",
    "text": "Test mesajı - sistem çalışıyor! 🚀"
  }'
```

---

## 9️⃣ Monitoring ve İyileştirmeler

### PostgreSQL Query'leri

```sql
-- Günlük lead sayısı
SELECT DATE(created_at), COUNT(*) 
FROM leads 
WHERE created_at > NOW() - INTERVAL '7 days'
GROUP BY DATE(created_at);

-- Dönüşüm oranı
SELECT 
    status,
    COUNT(*) as count,
    ROUND(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM leads), 2) as percentage
FROM leads
GROUP BY status;

-- Bugünkü randevular
SELECT * FROM v_upcoming_appointments 
WHERE DATE(appointment_date) = CURRENT_DATE;
```

### N8n Execution Logs

N8n'de: **Executions** → Son çalıştırmaları kontrol et

---

## 🎯 Özelleştirme Önerileri

### AI Promptlarını Özelleştir

`02_workflow_ai_assistant.json` → "Prepare AI Context" node → `systemPrompt` değişkenini düzenle

### Takip Sürelerini Ayarla

`04_workflow_auto_followup.json` → Schedule Trigger → Interval değiştir (6h → 3h, vb.)

### Lead Scoring Algoritması

`01_workflow_lead_collection.json` → "Insert New Lead" node → `lead_score` formülü

---

## ⚠️ Önemli Notlar

1. **WhatsApp Limits**: Günde 1000 mesaj limiti var (Business API ile daha fazla)
2. **OpenAI Costs**: GPT-4o-mini ile ~$0.15/1000 mesaj
3. **Database Backup**: PostgreSQL'i düzenli yedekleyin
4. **SSL/HTTPS**: Tüm webhook'lar için HTTPS zorunlu
5. **Rate Limiting**: Evolution API için rate limiting ekleyin

---

## 📊 Beklenen Sonuçlar

- ✅ Lead toplama: Otomatik, gerçek zamanlı
- ✅ İlk iletişim: 1 dakika içinde
- ✅ Randevuya dönüşüm: %15-30 (sektöre göre)
- ✅ Yanıt oranı: %40-60
- ✅ Otomasyon oranı: %80+

---

**Kurulum tamamlandı! Artık sisteminiz çalışmaya hazır.** 🎉

Sorularınız için: Detaylı dökümantasyon `LEAD_MANAGEMENT_SYSTEM.md` dosyasında.
