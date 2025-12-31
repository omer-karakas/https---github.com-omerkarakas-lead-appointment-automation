# 🤖 AI-Powered Lead Management & Appointment System

> **Self-hosted, minimum maliyetli, tam otomatik lead yönetimi ve randevu sistemi**

Google ve Meta reklamlarından gelen leadleri otomatik olarak toplayan, yapay zeka ile WhatsApp üzerinden iletişime geçen ve randevu alan kapsamlı bir sistem.

---

## 🎯 Özellikler

### ✨ Lead Toplama
- 🔗 Facebook Lead Ads entegrasyonu (webhook)
- 📊 Google Ads form entegrasyonu
- 💾 PostgreSQL veritabanında merkezi depolama
- 🏷️ Otomatik lead scoring ve kategorize etme

### 🤖 AI Asistan (Randevu Alma)
- 💬 WhatsApp üzerinden otomatik mesajlaşma
- 🧠 OpenAI GPT-4 ile doğal konuşmalar
- 🎯 İtiraz yönetimi ve ikna teknikleri
- 📈 Konuşma geçmişi takibi
- 🔄 Otomatik takip mesajları

### 📅 Randevu Yönetimi
- 🗓️ Cal.com entegrasyonu (self-hosted)
- ⏰ Otomatik hatırlatıcılar (24h, 1h önce)
- ✅ Randevu onay mesajları
- 🔔 İptal ve yeniden planlama bildirimleri

### 📊 CRM & Analytics
- 📈 Lead tracking ve durum yönetimi
- 💬 Tüm konuşmaların kaydı
- 📊 Dönüşüm hunisi analizi
- 🎯 Lead scoring sistemi

---

## 💰 Maliyet (Aylık) - ULTRA UCUZ!

| Bileşen | Maliyet | Not |
|---------|---------|-----|
| **VPS (Hetzner CX21)** | **€5.83/ay (~200 TL)** | 4GB RAM, 2 vCPU |
| N8n (Self-hosted) | **$0** | VPS'te çalışıyor |
| Cal.com (Self-hosted) | **$0** | VPS'te çalışıyor |
| PostgreSQL | **$0** | VPS'te çalışıyor |
| WhatsApp (Evolution API) | **$0** | VPS'te çalışıyor |
| **AI (OpenRouter - Gemini 2.0 Flash)** | **$0** | **ÜCRETSIZ!** 🎉 |
| Domain (.com) | **$1/ay** | Yıllık ~$12 |
| **TOPLAM** | **€6-7/ay (~210 TL/ay)** | **100 lead/gün için!** |

### 🎯 Alternatif AI Maliyetleri (opsiyonel)
- **Llama 3.1 70B**: $4/ay (güvenli, ücretli)
- **GPT-4o-mini**: $2.74/ay (OpenAI direkt)
- **Hybrid (Gemini + Llama fallback)**: $0-2/ay

---

## 🚀 Hızlı Başlangıç

### 1. Repository'yi Klonla

```bash
git clone <your-repo-url>
cd lead-management-system
```

### 2. Database Kurulumu

```bash
# PostgreSQL başlat
docker run -d --name postgres \
  -e POSTGRES_PASSWORD=secure_pass \
  -e POSTGRES_DB=lead_management \
  -p 5432:5432 postgres:15

# Şemayı yükle
docker cp database_schema.sql postgres:/tmp/
docker exec postgres psql -U postgres -d lead_management -f /tmp/database_schema.sql
```

### 3. N8n Workflow'larını Import Et

1. N8n'i aç
2. **Workflows → Import from File**
3. Sırayla import et:
   - `01_workflow_lead_collection.json`
   - `02_workflow_ai_assistant.json`
   - `03_workflow_calcom_integration.json`
   - `04_workflow_auto_followup.json`

### 4. Credentials Ekle

- PostgreSQL
- OpenAI API
- Cal.com API
- Evolution API (WhatsApp)
- Facebook Lead Ads OAuth2

### 5. Sistem Testleri

```sql
-- Test lead ekle
INSERT INTO leads (full_name, phone, email, source, status)
VALUES ('Test User', '+905551234567', 'test@test.com', 'manual', 'new');
```

---

## 📁 Dosya Yapısı

```
.
├── README.md                                # Bu dosya
├── LEAD_MANAGEMENT_SYSTEM.md               # Detaylı sistem dökümantasyonu
├── SETUP_GUIDE.md                          # Adım adım kurulum rehberi
├── database_schema.sql                     # PostgreSQL database şeması
├── 01_workflow_lead_collection.json        # Facebook/Google Ads lead toplama
├── 02_workflow_ai_assistant.json           # AI chatbot (WhatsApp)
├── 03_workflow_calcom_integration.json     # Cal.com randevu yönetimi
└── 04_workflow_auto_followup.json          # Otomatik takip ve hatırlatıcılar
```

---

## 🔧 Gereksinimler

### Zorunlu
- ✅ Self-hosted N8n
- ✅ PostgreSQL 15+
- ✅ Domain adı (webhooks için)
- ✅ OpenAI API Key

### İsteğe Bağlı
- 📱 WhatsApp Business hesabı
- 📊 Facebook Developer hesabı
- 🎯 Google Ads hesabı

---

## 📊 Sistem Akışı

```
Facebook/Google Ads
    ↓
Lead Toplama Workflow
    ↓
PostgreSQL Database
    ↓
AI Assistant (WhatsApp)
    ↓
Randevu Talebi
    ↓
Cal.com Appointment
    ↓
Otomatik Hatırlatıcılar
```

---

## 🎓 Kullanım Senaryoları

### 1️⃣ Dijital Ajanslar
- Müşteri adaylarını otomatik topla
- AI ile ilk iletişim kur
- Demo randevuları al

### 2️⃣ Danışmanlık Firmaları
- Potansiyel müşterileri filtrele
- Ücretsiz danışma randevuları ayarla
- Takip süreçlerini otomatikleştir

### 3️⃣ E-ticaret
- Terk edilmiş sepet takibi
- Ürün danışmanlığı randevuları
- Müşteri destek otomasyonu

### 4️⃣ Eğitim Kurumları
- Kayıt randevuları al
- Potansiyel öğrenci takibi
- Bilgilendirme otomasyonu

---

## 🔐 Güvenlik

- 🔒 Tüm API key'ler n8n credentials'da saklanır
- 🔐 PostgreSQL şifreleri environment variables'da
- 🌐 HTTPS zorunlu (webhooks için)
- 🛡️ Rate limiting aktif
- 📝 GDPR uyumlu veri saklama

---

## 📈 Performans Metrikleri

| Metrik | Hedef |
|--------|-------|
| Lead Toplama | Gerçek zamanlı |
| İlk İletişim | <2 dakika |
| Randevuya Dönüşüm | %15-30 |
| Yanıt Oranı | %40-60 |
| Otomasyon Oranı | %80+ |

---

## 🛠️ Gelişmiş Özellikler

### Yakında Eklenecekler
- [ ] Sentiment analysis
- [ ] Multi-agent system
- [ ] Voice note support
- [ ] Instagram DM integration
- [ ] Email automation
- [ ] Advanced analytics dashboard
- [ ] A/B testing

---

## 📚 Dökümantasyon

- 📖 [Detaylı Sistem Dökümantasyonu](./LEAD_MANAGEMENT_SYSTEM.md)
- 🔧 [Kurulum Rehberi](./SETUP_GUIDE.md)
- 💾 [Database Şeması](./database_schema.sql)

---

## 🤝 Destek

Sorular ve öneriler için issue açın veya PR gönderin.

---

## 📄 Lisans

MIT License - Ticari kullanım serbesttir.

---

## 🎉 Teşekkürler

- [n8n](https://n8n.io) - Workflow automation
- [Cal.com](https://cal.com) - Appointment scheduling
- [Evolution API](https://github.com/EvolutionAPI/evolution-api) - WhatsApp integration
- [OpenAI](https://openai.com) - AI capabilities

---

**Hazırlayan**: AI Assistant  
**Tarih**: 2025-12-31  
**Versiyon**: 1.0.0

🚀 **Hemen başlayın ve lead yönetiminizi otomatikleştirin!**
