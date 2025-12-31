# 🌐 OpenRouter Entegrasyonu - Detaylı Rehber

## 📖 OpenRouter Nedir?

OpenRouter, tek bir API üzerinden 200+ farklı AI modeline erişim sağlayan bir AI gateway servisidir. OpenAI'ın API formatıyla %100 uyumludur, dolayısıyla mevcut kodunuzu değiştirmeden farklı modeller deneyebilirsiniz.

### Neden OpenRouter?

✅ **Maliyet**: OpenAI'dan %70-95 daha ucuz
✅ **Çeşitlilik**: 200+ model (OpenAI, Anthropic, Google, Meta, Mistral, vb.)
✅ **Ücretsiz Modeller**: Gemini 2.0 Flash tamamen ücretsiz!
✅ **Fallback System**: Bir model çökerse otomatik diğerine geçer
✅ **Tek API Key**: Tüm modeller için tek key
✅ **Analytics**: Detaylı kullanım istatistikleri

---

## 💰 Detaylı Maliyet Karşılaştırması

### 100 Lead/Gün Senaryosu

**Varsayımlar:**
- 100 lead/gün
- Her lead ile ortalama 5 mesaj alışverişi
- Ortalama 500 token input + 150 token output per mesaj
- Toplam: 500 konuşma/gün = 325K input + 75K output token/gün

| Model | Provider | Input Cost | Output Cost | **Günlük Maliyet** | **Aylık Maliyet** |
|-------|----------|-----------|-------------|-------------------|------------------|
| **GPT-4o-mini** | OpenAI | $0.150/1M | $0.600/1M | $0.09 | **$2.74** |
| **Gemini 2.0 Flash** 🎉 | Google/OpenRouter | **$0.00** | **$0.00** | **$0.00** | **$0.00 ÜCRETSIZ!** |
| **Claude 3.5 Haiku** | Anthropic/OpenRouter | $0.80/1M | $4.00/1M | $0.56 | **$16.80** |
| **Llama 3.1 70B** | Meta/OpenRouter | $0.35/1M | $0.40/1M | $0.14 | **$4.31** |
| **Llama 3.3 70B** | Meta/OpenRouter | $0.59/1M | $0.79/1M | $0.25 | **$7.52** |
| **Mixtral 8x7B** | Mistral/OpenRouter | $0.24/1M | $0.24/1M | $0.16 | **$4.68** |
| **DeepSeek V3** | DeepSeek/OpenRouter | $0.27/1M | $1.10/1M | $0.17 | $5.01 |
| **Qwen 2.5 72B** | Alibaba/OpenRouter | $0.35/1M | $0.40/1M | $0.14 | **$4.31** |

### Önerilen Model Kombinasyonları

#### 🏆 **En İyi: Gemini 2.0 Flash (ÜCRETSIZ!)**
```
Avantajlar:
✅ Tamamen ücretsiz
✅ Hızlı response time (~1-2 saniye)
✅ Türkçe desteği mükemmel
✅ Google'ın en yeni modeli
✅ Rate limit: Günde 1500 request

Dezavantajlar:
⚠️ Free tier, ani kesintiler olabilir
⚠️ Rate limit aşılırsa otomatik fallback gerekli
```

**Aylık Maliyet: $0** 🎉

---

#### 💎 **Premium: Llama 3.3 70B + Gemini Flash (Hybrid)**
```
Strateji:
- %80 traffic → Gemini 2.0 Flash (ücretsiz)
- %20 kritik traffic → Llama 3.3 70B (ücretli, daha güçlü)

Kullanım:
- Normal leadler → Gemini Flash
- Yüksek bütçeli/VIP leadler → Llama 3.3 70B
- Gemini rate limit aşarsa → Llama 3.3 70B fallback
```

**Aylık Maliyet: ~$1.50-2.00** (sadece fallback kullanımı)

---

#### 🚀 **Güvenli: Llama 3.1 70B**
```
Avantajlar:
✅ Ucuz ($4.31/ay)
✅ Güvenilir (Meta'nın modeli)
✅ İyi Türkçe desteği
✅ Rate limit yok
✅ Tutarlı performans

Ideal:
- Orta-yüksek trafik
- Predictable cost
- Production-ready
```

**Aylık Maliyet: $4.31**

---

## 🔑 OpenRouter API Key Kurulumu

### 1. Hesap Oluşturma

```bash
1. https://openrouter.ai/ → Sign in (Google/GitHub)
2. Dashboard → Keys → Create Key
3. Key Name: "Lead Management System"
4. API Key'i kopyala: sk-or-v1-xxxxxxxxxxxxxxxx
```

### 2. Credits Yükleme (Opsiyonel)

```bash
# Ücretsiz modeller için gerekli değil!
# Ücretli modeller için:
Dashboard → Credits → Add Credits
Minimum: $5
Önerilen: $10 (ilk ay için yeterli)
```

### 3. N8n'de Credential Ekleme

```bash
N8n → Credentials → Add Credential → Header Auth

Name: OpenRouter API
Header Name: Authorization
Header Value: Bearer sk-or-v1-xxxxxxxxxxxxxxxx
```

---

## 🔧 N8n Workflow Entegrasyonu

### HTTP Request Node Konfigürasyonu

```json
{
  "method": "POST",
  "url": "https://openrouter.ai/api/v1/chat/completions",
  "authentication": "headerAuth",
  "headers": {
    "Content-Type": "application/json",
    "HTTP-Referer": "https://your-domain.com",
    "X-Title": "Lead Management AI"
  },
  "body": {
    "model": "google/gemini-2.0-flash-exp:free",
    "messages": [
      {"role": "system", "content": "Your system prompt"},
      {"role": "user", "content": "User message"}
    ],
    "temperature": 0.7,
    "max_tokens": 200
  }
}
```

---

## 🎯 Önerilen Model Seçimi

### Model Karşılaştırması (Türkçe Konuşma İçin)

| Model | Türkçe | Hız | Maliyet | Doğallık | Skor |
|-------|--------|-----|---------|----------|------|
| **Gemini 2.0 Flash** | ⭐⭐⭐⭐⭐ | ⚡⚡⚡⚡⚡ | 🆓 | ⭐⭐⭐⭐⭐ | **10/10** |
| Llama 3.3 70B | ⭐⭐⭐⭐ | ⚡⚡⚡⚡ | 💰 | ⭐⭐⭐⭐ | 8.5/10 |
| Claude 3.5 Haiku | ⭐⭐⭐⭐⭐ | ⚡⚡⚡⚡⚡ | 💰💰💰 | ⭐⭐⭐⭐⭐ | 9/10 |
| GPT-4o-mini | ⭐⭐⭐⭐ | ⚡⚡⚡⚡ | 💰 | ⭐⭐⭐⭐ | 8/10 |
| Llama 3.1 70B | ⭐⭐⭐⭐ | ⚡⚡⚡⚡ | 💰 | ⭐⭐⭐⭐ | 8/10 |

### Kullanım Senaryoları

```javascript
// Senaryo 1: Maximum Maliyet Tasarrufu
const model = "google/gemini-2.0-flash-exp:free"; // $0/ay

// Senaryo 2: Balanced (Maliyet + Performans)
const model = "meta-llama/llama-3.1-70b-instruct"; // $4/ay

// Senaryo 3: Premium Quality
const model = "anthropic/claude-3.5-haiku"; // $17/ay

// Senaryo 4: Hybrid (Rate Limit Protection)
const primaryModel = "google/gemini-2.0-flash-exp:free";
const fallbackModel = "meta-llama/llama-3.3-70b-instruct";
```

---

## 🛡️ Rate Limit ve Fallback Stratejisi

### Gemini Flash Limitleri

```
- Requests per day: 1500
- Requests per minute: 10
- Tokens per minute: 4M
```

### Fallback Implementation

```javascript
// N8n Code Node
const models = [
  "google/gemini-2.0-flash-exp:free",      // Primary (ücretsiz)
  "meta-llama/llama-3.1-70b-instruct",     // Fallback 1 (ucuz)
  "anthropic/claude-3.5-haiku"             // Fallback 2 (premium)
];

let response;
for (const model of models) {
  try {
    response = await callOpenRouter(model, messages);
    break;
  } catch (error) {
    if (error.code === 'rate_limit_exceeded') {
      continue; // Try next model
    }
    throw error;
  }
}

return response;
```

---

## 📊 Maliyet İzleme

### OpenRouter Dashboard

```bash
https://openrouter.ai/activity

Görebileceğiniz metrikler:
- Toplam request sayısı
- Model bazında kullanım
- Günlük/aylık maliyet
- Token kullanımı
- Response time
- Error rate
```

### PostgreSQL'de Maliyet Tracking

```sql
-- Günlük AI maliyeti
SELECT 
  DATE(created_at) as date,
  ai_model,
  COUNT(*) as message_count,
  SUM(ai_prompt_tokens) as total_input_tokens,
  SUM(ai_completion_tokens) as total_output_tokens,
  SUM(ai_total_cost) as total_cost
FROM conversations
WHERE is_ai_generated = true
  AND created_at > NOW() - INTERVAL '30 days'
GROUP BY DATE(created_at), ai_model
ORDER BY date DESC;

-- Aylık toplam
SELECT 
  SUM(ai_total_cost) as monthly_ai_cost
FROM conversations
WHERE created_at > NOW() - INTERVAL '30 days';
```

---

## 🔒 Güvenlik Best Practices

### 1. API Key Güvenliği

```bash
# N8n'de Credential olarak sakla
# ASLA kod içinde hardcode etme
# Environment variable kullan

# docker-compose.yml
environment:
  - OPENROUTER_API_KEY=${OPENROUTER_API_KEY}
```

### 2. Rate Limiting

```javascript
// n8n Wait Node ekle
// Request'ler arası 1-2 saniye bekle
// Aynı anda max 5 concurrent request
```

### 3. Error Handling

```javascript
try {
  const response = await openRouterCall();
} catch (error) {
  if (error.status === 429) {
    // Rate limit - fallback model
  } else if (error.status === 500) {
    // Server error - retry
  } else {
    // Log error and notify admin
  }
}
```

---

## 🚀 Performans Optimizasyonları

### 1. Token Optimization

```javascript
// Kısa system prompt kullan
// Gereksiz conversation history gönderme
// Max 10 mesaj history tut

const messages = conversationHistory.slice(-10); // Son 10 mesaj
```

### 2. Caching

```javascript
// Sık sorulan sorular için cache
// Redis veya in-memory cache kullan

if (cachedResponse = getCache(userQuestion)) {
  return cachedResponse;
}
```

### 3. Async Processing

```javascript
// Mesajı hemen gönder, AI yanıtını arka planda işle
// WhatsApp'ta "yazıyor..." göster
```

---

## 📈 A/B Testing

### Model Comparison

```javascript
// %50 traffic → Gemini Flash
// %50 traffic → Llama 3.1 70B

const model = Math.random() > 0.5 
  ? "google/gemini-2.0-flash-exp:free"
  : "meta-llama/llama-3.1-70b-instruct";

// Track metrics:
// - Response quality (user satisfaction)
// - Response time
// - Cost per conversion
```

---

## 🎯 Sonuç ve Öneriler

### 100 Lead/Gün İçin En İyi Seçim

**🏆 Gemini 2.0 Flash (Ücretsiz)**
- Maliyet: $0/ay
- Performans: Mükemmel
- Türkçe: Mükemmel
- Risk: Düşük (rate limit)

**+ Fallback: Llama 3.1 70B**
- Ekstra maliyet: ~$0-2/ay
- Güvenilirlik: %99.9
- Total cost: **$0-2/ay**

---

## 🆘 Troubleshooting

### Rate Limit Hatası
```bash
Error: 429 Too Many Requests

Çözüm:
1. Wait node ekle (2 saniye)
2. Fallback model aktif et
3. Batch processing kullan
```

### Model Yanıt Vermiyor
```bash
Error: 500 Internal Server Error

Çözüm:
1. Farklı model dene
2. Request'i retry et (max 3 kez)
3. Timeout artır (30 saniye)
```

### Türkçe Karakter Problemi
```bash
Problem: Ğ, Ü, Ş karakterleri bozuk

Çözüm:
Content-Type: application/json; charset=utf-8
```

---

**Özet**: Gemini 2.0 Flash ile **ÜCRETSIZ** AI asistan! 🎉
