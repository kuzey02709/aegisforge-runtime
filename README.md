# AEGISFORGE-RUNTIME

**LLM tabanlı uygulamalar için güvenlik ve politika katmanı.**

Yapay zekâ uygulamaları artık yalnızca metin üretmiyor. Belgeleri okuyor, veritabanlarından bilgi çekiyor, araçlar kullanıyor ve başka sistemlerle etkileşime giriyor. Bu yetenekler beraberinde yeni güvenlik riskleri de getiriyor.

AEGISFORGE-RUNTIME, bu riskleri uygulama çalışma anında kontrol altına almaya yardımcı olmak için geliştirilmiş bir Python güvenlik katmanıdır.

Kullanıcı girdilerini, model çıktılarını, RAG içeriklerini ve araç çağrılarını inceler. Elde ettiği sonuçlara göre verinin nasıl işleneceğine karar verir.

### Neler yapar?

- TCKN, IBAN, e-posta ve telefon gibi kişisel verileri tespit eder ve maskeleyebilir.
- API anahtarlarını, erişim tokenlarını ve yaygın gizli bilgileri algılar.
- Prompt injection ve jailbreak girişimlerini kontrol eder.
- Sistem talimatlarının ve hassas içeriklerin açığa çıkmasını önlemeye yardımcı olur.
- RAG üzerinden alınan içerikleri güven açısından inceler.
- Araç çağrılarını ve parametrelerini çalıştırılmadan önce doğrular.
- Yapılandırılabilir güvenlik politikaları uygular.
- Güvenlik kararları için denetim kaydı oluşturur.

Her kontrolün sonunda dört karardan biri üretilir:

`ALLOW` · `BLOCK` · `SANITIZE` · `ESCALATE`

### Nasıl çalışır?

AEGISFORGE'da tespit ve karar mekanizmaları birbirinden ayrıdır.

Güvenlik modülleri veriyi inceler ve bulgularını üretir. Politika motoru bu bulguları değerlendirerek uygulanacak kararı belirler.

```text
Uygulama girdisi
       |
       v
  AegisRuntime
       |
       v
 Güvenlik kontrolleri
       |
       v
   Politika motoru
       |
       v
ALLOW / BLOCK / SANITIZE / ESCALATE
```

Projeyi doğrudan Python uygulamanıza entegre edebilir veya FastAPI üzerinden bağımsız bir servis olarak çalıştırabilirsiniz.

### Kurulum

Python 3.11 veya daha yeni bir sürüm gerektirir.

```bash
python -m pip install -e ".[dev]"
```

API servisini başlatmak için:

```bash
aegisforge serve --host 127.0.0.1 --port 8080
```

Servisin çalıştığını kontrol edin:

```bash
curl http://127.0.0.1:8080/health
```

Yerel geliştirme sırasında API kimlik doğrulamasını kapatmak için:

```bash
export AEGISFORGE_AUTH_ENABLED=false
```

### Python uygulamasında kullanım

```python
from aegisforge.core.config import Settings
from aegisforge.orchestration import AegisRuntime

runtime = AegisRuntime(
    Settings(auth_enabled=False, _env_file=None)
)

result = runtime.inspect_input(
    "TCKN numaram 10000000146. Hesabımı kontrol eder misin?"
)

print(result.decision)
print(result.safe_text)
```

Veriyi başka bir bileşene aktarmadan önce mutlaka güvenlik kararını kontrol edin.

Araç çağrılarında AEGISFORGE parametreleri doğrular ancak araçları kendisi çalıştırmaz. Çalıştırma ve izolasyon sorumluluğu uygulamanıza aittir.

Daha fazla kullanım örneği `examples/` klasöründe bulunur.

### Docker ile çalıştırma

```bash
docker compose up --build
```

Container, root olmayan bir kullanıcıyla çalışır. Deterministik güvenlik kontrolleri için harici bir bulut servisi gerekmez.

### Yapılandırma

Ayarlar `AEGISFORGE_` önekiyle başlayan ortam değişkenleri üzerinden yapılır.

Kullanılabilir ayarları `.env.example` dosyasında bulabilirsiniz.

Öne çıkan bazı ayarlar:

| Ayar | Açıklama |
|---|---|
| `AEGISFORGE_AUTH_ENABLED` | API kimlik doğrulamasını etkinleştirir |
| `AEGISFORGE_API_KEYS` | API anahtarlarını tanımlar |
| `AEGISFORGE_FAIL_OPEN` | Global fail-open davranışını belirler |
| `AEGISFORGE_CACHE_ENABLED` | Yanıt önbelleğini etkinleştirir |
| `AEGISFORGE_AUDIT_ENABLED` | Denetim kaydını etkinleştirir |

### Güvenlik hakkında

AEGISFORGE, daha kapsamlı bir uygulama güvenliği mimarisinin parçası olarak tasarlanmıştır.

Bazı kontroller deterministik, bazıları ise sezgisel ve örüntü tabanlıdır. Hiçbir tespit mekanizması bütün saldırıları yakalayacağını garanti etmez. Şema doğrulama bir sandbox değildir; araç çağrısının doğrulanması da o aracın güvenli şekilde çalıştırılmasını garanti etmez.

İsteğe bağlı Sec-LM entegrasyonu bir adaptör arayüzü sağlar. Eğitilmiş bir Sec-LM modeli projeye dahil değildir.

Hassas üretim ortamlarında kullanmadan önce güvenlik sınırlarını ve yapılandırmayı değerlendirmeniz önerilir.

### Geliştirme ve testler

Testleri çalıştırmak için:

```bash
python -m pytest -q
```

Kod kalitesini kontrol etmek için:

```bash
python -m ruff check .
```

Smoke testini çalıştırmak için:

```bash
python scripts/smoke.py
```

### Lisans

Apache-2.0

---

# AEGISFORGE-RUNTIME

**A security layer for applications built with LLMs.**

LLM applications can do more than generate text. They read documents, retrieve data, call tools and interact with external systems. That also creates places where untrusted input, sensitive information and unexpected model behavior can cause problems.

AEGISFORGE-RUNTIME is a Python runtime designed to help handle those risks.

It checks inputs, outputs, retrieved content and tool arguments, then decides what should happen next.

## What it does

- Detects and masks common personal information such as TCKN, IBAN, email addresses and phone numbers.
- Detects common API keys, tokens and other secrets.
- Checks for prompt injection and jailbreak attempts.
- Helps protect system prompts and other sensitive content.
- Inspects RAG chunks before they are used.
- Validates tool calls and their arguments before execution.
- Applies configurable security policies.
- Keeps an audit trail of inspection decisions.

The runtime supports four decisions:

`ALLOW` · `BLOCK` · `SANITIZE` · `ESCALATE`

## How it works

AEGISFORGE separates detection from enforcement.

Security modules inspect the data and report their findings. The policy engine evaluates those findings and decides what to do.

```text
Application input
       |
       v
  AegisRuntime
       |
       v
 Security checks
       |
       v
  Policy engine
       |
       v
ALLOW / BLOCK / SANITIZE / ESCALATE
```

You can use it directly in Python or run it as a FastAPI service.

## Getting started

Requires Python 3.11 or newer.

```bash
python -m pip install -e ".[dev]"
```

Start the API:

```bash
aegisforge serve --host 127.0.0.1 --port 8080
```

Check that it is running:

```bash
curl http://127.0.0.1:8080/health
```

For local development without API authentication:

```bash
export AEGISFORGE_AUTH_ENABLED=false
```

## Use it in Python

```python
from aegisforge.core.config import Settings
from aegisforge.orchestration import AegisRuntime

runtime = AegisRuntime(
    Settings(auth_enabled=False, _env_file=None)
)

result = runtime.inspect_input(
    "My TCKN is 10000000146. Please check my account."
)

print(result.decision)
print(result.safe_text)
```

Always check the decision before passing data to another component.

For tool calls, AEGISFORGE validates arguments but does not execute the tool. Execution and isolation remain the responsibility of your application.

More examples are available in the `examples/` directory.

## Run with Docker

```bash
docker compose up --build
```

The container runs as a non-root user. The deterministic security controls do not require an external cloud service.

## Configuration

Settings use the `AEGISFORGE_` environment variable prefix.

See `.env.example` for the available configuration options.

Some useful settings:

| Setting | Purpose |
|---|---|
| `AEGISFORGE_AUTH_ENABLED` | Enable API authentication |
| `AEGISFORGE_API_KEYS` | Configure API keys |
| `AEGISFORGE_FAIL_OPEN` | Configure global fail-open behavior |
| `AEGISFORGE_CACHE_ENABLED` | Enable response caching |
| `AEGISFORGE_AUDIT_ENABLED` | Enable audit logging |

## A note about security

AEGISFORGE is intended to be one layer in a larger application security setup.

Some checks are deterministic, while others rely on heuristic pattern matching. No detector catches every possible attack. Schema validation is not sandboxing, and validating a tool call does not make executing it safe.

The optional Sec-LM integration provides an adapter interface; a trained Sec-LM model is not included.

Review the configuration and security boundaries before using the runtime with sensitive production workloads.

## Development

Run the tests:

```bash
python -m pytest -q
```

Run lint:

```bash
python -m ruff check .
```

Run the smoke test:

```bash
python scripts/smoke.py
```

## License

Apache-2.0
