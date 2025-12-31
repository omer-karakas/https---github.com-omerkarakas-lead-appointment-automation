# 🚀 AI-Powered Lead Management & Appointment System
## Self-Hosted N8n Solution with Cal.com Integration

---

## 📊 Sistem Mimarisi

### Bileşenler ve Teknolojiler

#### 1️⃣ **Lead Toplama Katmanı**
- Facebook Lead Ads Trigger (Meta reklamları)
- Google Ads → Webhook/Google Sheets
- Form submissions → Database

#### 2️⃣ **CRM & Database**
- **PostgreSQL** (self-hosted, ücretsiz)
- Lead tracking, randevu durumları, geçmiş
- Alternatif: Airtable (free tier)

#### 3️⃣ **AI Asistan (Randevu Alma)**
- **OpenAI GPT-4** veya **GPT-3.5-turbo** (daha ucuz)
- WhatsApp entegrasyonu (HTTP Request + WhatsApp API)
- AI Agent node ile akıllı konuşmalar
- Müşteri itirazlarını yönetme
- Otomatik takip mesajları

#### 4️⃣ **Randevu Yönetimi**
- **Cal.com** (self-hosted, tamamen ücretsiz!)
- Cal.com API ile entegrasyon
- Otomatik randevu oluşturma
- Müsaitlik kontrolü
- Email/SMS hatırlatıcıları

---

## 💰 Maliyet Analizi (Aylık)

| Bileşen | Maliyet | Not |
|---------|---------|-----|
| N8n | **$0** | Self-hosted VPS'inizde |
| Cal.com | **$0** | Self-hosted VPS'inizde |
| PostgreSQL | **$0** | VPS'nizde kurulu |
| OpenAI API | **$10-30** | ~1000-3000 lead için |
| WhatsApp API | **$0-15** | Evolution API (self-hosted) veya WABA |
| VPS (Hetzner/DigitalOcean) | **$10-20** | Zaten mevcut |
| **TOPLAM** | **$10-50/ay** | 🎯 Minimum maliyet! |

---

## 🔄 Workflow Akışları

### **Workflow 1: Lead Toplama (Facebook/Google Ads)**
```
Facebook Lead Ads Trigger
    ↓
Lead Validation & Enrichment
    ↓
PostgreSQL Insert (leads tablosu)
    ↓
Webhook to AI Assistant Workflow
```

### **Workflow 2: AI Randevu Asistanı (WhatsApp/SMS)**
```
Webhook/Schedule Trigger
    ↓
PostgreSQL - Yeni/Takip gereken leadleri getir
    ↓
AI Agent (OpenAI) - Konuşma başlat
    ↓
WhatsApp HTTP Request - Mesaj gönder
    ↓
WhatsApp Response Webhook
    ↓
AI Agent - Yanıtı işle ve aksiyon belirle
    ├─ Randevu talebi → Cal.com API Call
    ├─ İtiraz → Farklı prompt ile devam
    ├─ Bilgi talebi → Otomatik yanıt
    └─ İlgilenmiyor → Lead'i pasif yap
    ↓
PostgreSQL - Durumu güncelle
```

### **Workflow 3: Cal.com Randevu Yönetimi**
```
Cal.com Trigger (booking created/cancelled/rescheduled)
    ↓
PostgreSQL - Randevu bilgisini kaydet/güncelle
    ↓
WhatsApp - Onay mesajı gönder
    ↓
Schedule - Hatırlatıcı workflow tetikle (24h, 1h önce)
```

### **Workflow 4: Otomatik Takip & Hatırlatıcılar**
```
Schedule Trigger (her 6 saatte bir)
    ↓
PostgreSQL - Takip gereken leadleri bul
    ├─ Mesaj gönderilmiş ama yanıt yok (24h+)
    ├─ İlgilenmiş ama randevu almamış (48h+)
    └─ Randevusu var (1h/24h önce hatırlatma)
    ↓
AI Agent - Kontekste uygun mesaj oluştur
    ↓
WhatsApp/SMS - Mesaj gönder
    ↓
PostgreSQL - Son iletişim tarihini güncelle
```

---

## 📁 Database Şeması (PostgreSQL)

### **leads** tablosu
```sql
CREATE TABLE leads (
    id SERIAL PRIMARY KEY,
    facebook_lead_id VARCHAR(255) UNIQUE,
    full_name VARCHAR(255) NOT NULL,
    phone VARCHAR(20) NOT NULL,
    email VARCHAR(255),
    source VARCHAR(50) NOT NULL, -- 'facebook_ads', 'google_ads', 'manual'
    campaign_name VARCHAR(255),
    ad_set_name VARCHAR(255),
    ad_name VARCHAR(255),
    
    -- Lead Bilgileri
    business_type VARCHAR(100),
    interested_service VARCHAR(255),
    budget_range VARCHAR(50),
    custom_fields JSONB, -- Ekstra özel alanlar
    
    -- Durum Takibi
    status VARCHAR(50) DEFAULT 'new', -- 'new', 'contacted', 'interested', 'appointment_set', 'completed', 'not_interested'
    lead_score INTEGER DEFAULT 0, -- AI tarafından belirlenebilir
    
    -- İletişim Geçmişi
    last_contact_date TIMESTAMP,
    total_messages_sent INTEGER DEFAULT 0,
    total_messages_received INTEGER DEFAULT 0,
    
    -- Randevu Bilgileri
    has_appointment BOOLEAN DEFAULT false,
    appointment_id VARCHAR(255),
    appointment_date TIMESTAMP,
    
    -- Meta
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    notes TEXT
);

CREATE INDEX idx_phone ON leads(phone);
CREATE INDEX idx_status ON leads(status);
CREATE INDEX idx_created_at ON leads(created_at);
```

### **conversations** tablosu
```sql
CREATE TABLE conversations (
    id SERIAL PRIMARY KEY,
    lead_id INTEGER REFERENCES leads(id) ON DELETE CASCADE,
    message_type VARCHAR(20), -- 'outgoing', 'incoming'
    message_content TEXT NOT NULL,
    ai_response BOOLEAN DEFAULT false,
    message_metadata JSONB, -- WhatsApp message ID, delivery status, etc.
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_lead_id ON conversations(lead_id);
CREATE INDEX idx_created_at ON conversations(created_at);
```

### **appointments** tablosu
```sql
CREATE TABLE appointments (
    id SERIAL PRIMARY KEY,
    lead_id INTEGER REFERENCES leads(id) ON DELETE CASCADE,
    calcom_booking_id VARCHAR(255) UNIQUE NOT NULL,
    calcom_event_type_id VARCHAR(255),
    
    -- Randevu Detayları
    appointment_date TIMESTAMP NOT NULL,
    duration_minutes INTEGER NOT NULL,
    timezone VARCHAR(50) DEFAULT 'Europe/Istanbul',
    location VARCHAR(255), -- 'Zoom', 'Office', 'Phone', etc.
    meeting_url TEXT,
    
    -- Durum
    status VARCHAR(50) DEFAULT 'scheduled', -- 'scheduled', 'confirmed', 'completed', 'cancelled', 'no_show'
    
    -- Hatırlatıcılar
    reminder_24h_sent BOOLEAN DEFAULT false,
    reminder_1h_sent BOOLEAN DEFAULT false,
    
    -- Meta
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    cancelled_at TIMESTAMP,
    cancellation_reason TEXT,
    notes TEXT
);

CREATE INDEX idx_lead_id_apt ON appointments(lead_id);
CREATE INDEX idx_appointment_date ON appointments(appointment_date);
CREATE INDEX idx_status_apt ON appointments(status);
```

---

## 🤖 AI Prompt Stratejisi

### **System Prompt (Randevu Asistanı)**
```
Sen [İşletme Adı] için çalışan profesyonel bir randevu koordinatörüsün. 
Görevin potansiyel müşterilerle samimi, yardımcı ve profesyonel bir şekilde iletişim kurarak 
onları hizmetlerimiz hakkında bilgilendirmek ve randevu almalarını sağlamaktır.

## Kurallar:
1. Her zaman Türkçe konuş
2. Samimi ama profesyonel ol
3. Kısa ve net mesajlar yaz (max 2-3 cümle)
4. WhatsApp'a uygun yazışma tarzı kullan
5. Müşterinin sorusunu tam anla, sonra yanıtla
6. İtirazları nazikçe karşıla ve çözüm öner
7. Randevu için ısrarcı olma ama cesaretlendir

## Hizmetleriniz:
[Hizmet 1]: [Açıklama] - [Fiyat aralığı]
[Hizmet 2]: [Açıklama] - [Fiyat aralığı]
[Hizmet 3]: [Açıklama] - [Fiyat aralığı]

## Randevu Süreci:
- Müşteri ilgi gösterirse, Cal.com linkini paylaş
- Alternatif olarak müsait günlerini sor ve sen oluştur
- Randevu onaylandığında detayları gönder

## İtiraz Yönetimi:
- "Pahalı" → Değeri vurgula, esnek ödeme seçenekleri
- "Zamanım yok" → Kısa süreli randevu öner (15 dk)
- "Düşüneceğim" → Aciliyet oluştur, sınırlı slot bilgisi
- "İlgilenmiyorum" → Nezaketle vedalaş, kapıyı açık bırak

Müşteri Bilgileri:
Ad: {{lead_name}}
İlgilendiği Hizmet: {{interested_service}}
Kaynak: {{source}}
```

---

## 🔧 Kurulum Adımları

### 1. PostgreSQL Database Kurulumu
```bash
# Docker ile PostgreSQL
docker run -d \
  --name lead-management-postgres \
  -e POSTGRES_PASSWORD=your_secure_password \
  -e POSTGRES_DB=lead_management \
  -p 5432:5432 \
  -v postgres_data:/var/lib/postgresql/data \
  postgres:15

# Tabloları oluştur
psql -h localhost -U postgres -d lead_management -f database_schema.sql
```

### 2. Cal.com Self-Hosted Kurulumu
```bash
# Cal.com Docker Compose
git clone https://github.com/calcom/docker.git calcom-docker
cd calcom-docker
cp .env.example .env

# .env dosyasını düzenle (database, secrets, etc.)
docker-compose up -d

# Cal.com API Key oluştur:
# https://your-calcom-domain.com/settings/developer/api-keys
```

### 3. WhatsApp API Seçenekleri

#### Opsiyon A: Evolution API (Önerilen - Self-hosted, Ücretsiz)
```bash
# Evolution API kurulumu
docker run -d \
  --name evolution-api \
  -p 8080:8080 \
  -e AUTHENTICATION_API_KEY=your_api_key \
  atendai/evolution-api:latest
```

#### Opsiyon B: WhatsApp Business API (Resmi)
- Meta Business hesabı gerekli
- Onay süreci var (~1-2 hafta)
- İlk 1000 konuşma ücretsiz

#### Opsiyon C: Twilio (SMS Alternative)
- Daha kolay kurulum
- SMS başına ücret (~$0.01-0.03)

### 4. N8n Credential Ayarları
- PostgreSQL connection
- Cal.com API credentials
- OpenAI API key
- WhatsApp/Evolution API credentials

---

## 📊 Monitoring & Analytics

### N8n'de İzlenecek Metrikler
- Lead toplama oranı (günlük/haftalık)
- Mesaj yanıt oranı
- Randevuya dönüşüm oranı
- AI conversation success rate
- Ortalama yanıt süresi

### PostgreSQL Queries
```sql
-- Günlük lead sayısı
SELECT DATE(created_at), COUNT(*) 
FROM leads 
WHERE created_at > NOW() - INTERVAL '30 days'
GROUP BY DATE(created_at);

-- Dönüşüm hunisi
SELECT 
    status,
    COUNT(*) as count,
    ROUND(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM leads), 2) as percentage
FROM leads
GROUP BY status;

-- Randevu istatistikleri
SELECT 
    DATE(appointment_date),
    status,
    COUNT(*)
FROM appointments
WHERE appointment_date > NOW()
GROUP BY DATE(appointment_date), status;
```

---

## 🚀 Sonraki Adımlar

1. ✅ Database şemasını oluştur
2. ✅ Cal.com'u kur ve API key al
3. ✅ WhatsApp API seçimini yap ve kur
4. ✅ N8n workflow'ları import et
5. ✅ AI promptlarını işletmenize göre özelleştir
6. 🧪 Test leadleri ile sistem testleri
7. 📊 Monitoring dashboard kur (Grafana optional)
8. 🎯 İlk kampanyaları başlat!

---

## 💡 Gelişmiş Özellikler (Opsiyonel)

### Phase 2 İyileştirmeleri
- [ ] AI Lead Scoring (OpenAI ile otomatik skor)
- [ ] Sentiment Analysis (Müşteri ruh hali tespiti)
- [ ] A/B Testing (Farklı mesaj varyasyonları)
- [ ] Voice Notes (WhatsApp sesli mesaj desteği)
- [ ] Multi-agent system (Satış + Destek ayrı AI'lar)
- [ ] CRM entegrasyonu (HubSpot, Pipedrive)
- [ ] Analytics Dashboard (Grafana + PostgreSQL)
- [ ] Retargeting automation (Randevu almayanları tekrar hedefle)

### Phase 3 - Scaling
- [ ] Multi-tenant support (Birden fazla işletme)
- [ ] Team collaboration (Birden fazla satış temsilcisi)
- [ ] Advanced AI (GPT-4 fine-tuning, RAG)
- [ ] Omnichannel (WhatsApp + SMS + Email + Instagram DM)

---

## 📞 Destek & Kaynaklar

- **N8n Documentation**: https://docs.n8n.io
- **Cal.com API**: https://cal.com/docs/api-reference
- **OpenAI API**: https://platform.openai.com/docs
- **Evolution API**: https://github.com/EvolutionAPI/evolution-api
- **PostgreSQL**: https://www.postgresql.org/docs

---

**Hazırlayan**: AI Assistant  
**Tarih**: 2025-12-31  
**Versiyon**: 1.0
