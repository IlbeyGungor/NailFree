---
name: iphone-mockup-validator
description: Validates generated iPhone device mockup PNGs against the reference iPhone frame across 5 quality gates (3x Retina resolution, zero outside pixel bleed, zero inside screen corner gaps, zero edge color ringing, and screen content integrity). Emits structured error codes and retry adjustment parameters for up to 5 automated attempts.
---
# iPhone Mockup Validator Skill (`iphone-mockup-validator`)

Bu yetenek (skill), `iphone-mockup-generator` tarafından üretilen `_framed.png` görsellerini **5 aşamalı piksel ve kalite testinden** geçirir. Test başarısız olursa spesifik bir **hata kodu (`error_code` / `exit_code`)** ve bir sonraki deneme için **otomatik düzeltme önerisi (`suggestion`: `pad_delta`, `radius_delta`, `scale`)** döndürür.

## 5 Kalite Kapısı ve Hata Kodları

| Aşama | Kontrol | Hata Kodu (`error_code`) | Çıkış Kodu (`exit_code`) | Otomatik Düzeltme (`suggestion`) |
| :--- | :--- | :--- | :---: | :--- |
| 1 | **Çözünürlük & Dosya Boyutu** (`>= 1014×2048`, `>= 300 KB`) | `ERR_LOW_RESOLUTION` | `12` | `scale = 3.0` |
| 2 | **Dış Taşma Testi (Flood-Fill Outside Bleed)** (`bleed_pixels == 0`) | `ERR_BLEED_OUTSIDE` | `10` | `pad_delta = -1, radius_delta = +2` |
| 3 | **İç Ekran & Köşe Boşluk Testi (Flood-Fill Inside Coverage)** (`uncovered_pixels == 0`) | `ERR_UNCOVERED_INSIDE` | `11` | `pad_delta = +1, radius_delta = -2` |
| 4 | **Kenar Renk Halkası Testi (Edge Color Ringing)** (`ringing_pixels == 0`) | `ERR_COLOR_RINGING` | `13` | Hibrit Lanczos/Bilinear ölçekleme |
| 5 | **Ekran İçerik Bütünlüğü Testi** (`stddev_sum >= 5.0`) | `ERR_CONTENT_CORRUPTED` | `14` | Kaynak görsel / kanal kontrolü |
| — | **Maksimum 5 Deneme Aşıldı** (Orchestrator seviyesinde) | `ERR_MAX_RETRIES_EXCEEDED` | `50` | İşlem durdurulur, hata kodu raporlanır |

## Kullanım

```bash
python3 /home/antigravity/project/skills/iphone-mockup-validator/scripts/validate_mockup.py \
  --frame /home/antigravity/project/iphone_frame.png \
  --output /home/antigravity/project/output/en/01-today_framed.png
```