---
name: appstore-preview-validator
description: Validates generated panoramic App Store preview screenshots across 5 conversion and quality gates (exact App Store 6.9"/6.7" dimensions, scroll-stopper loud/dark color contrast, 2-4 word half-second headlines with italic/giant metric emphasis, seamless panoramic frame-breaking transitions across slide boundaries, and non-empty render integrity).
---
# App Store Preview Validator (`appstore-preview-validator`)

Bu yetenek (skill), `appstore-preview-designer` tarafından üretilen çok dilli (`en`, `de`, `es`, `fr`, `tr`) App Store Preview görsellerini (`01_preview.png` .. `06_preview.png`) ve `preview_manifest.json` kurallarını **5 aşamalı kalite ve dönüşüm testinden** geçirir.

## 5 Kalite ve Dönüşüm Kapısı

| Kapı | Kontrol | Hata Kodu (`error_code`) | Çıkış Kodu | Açıklama |
| :---: | :--- | :--- | :---: | :--- |
| 1 | **App Store Çözünürlük & Boyut** | `ERR_INVALID_DIMENSIONS` | `20` | Her bir slide tam olarak iPhone Large (`1320×2868` / `1290×2796`), iPhone Medium (`1206×2622` [6.3"] / `1179×2556` [6.1"]) veya iPad 13"/12.9" (`2064×2752` / `2048×2732`) px ve `>= 80 KB` olmalıdır. |
| 2 | **Scroll-Stopper Renk Kontrastı** | `ERR_WEAK_SCROLL_STOPPER` | `21` | İlk ve son ekran yüksek doygunlukta (`saturation >= 0.55`) dikkat çekici arka plana, hız/metrik ekranı ise koyu (`lightness < 0.22`) arka plana sahip olmalıdır. |
| 3 | **Half-Second Headline (2–4 Kelime + Vurgu)** | `ERR_HEADLINE_TOO_LONG` | `22` | Başlıklar yarım saniyede okunabilecek kısalıkta olmalı ve her ekranda `accent_italic`, `sub_italic`, `giant_metric` veya `giant_backdrop_word` vurgusu bulunmalıdır. |
| 4 | **Panoramik Geçiş & Frame-Break Sürekliliği** | `ERR_PANORAMA_SEAM_BROKEN` | `23` | Slide sınırları (seam) arasında dışarı taşan telefonların veya pop-out kartların kesintisiz bir ekrandan diğerine geçtiği doğrulanır. |
| 5 | **Görsel İçerik Bütünlüğü** | `ERR_EMPTY_SLIDE` | `24` | Hiçbir slide boş, tek renk veya bozuk render edilmiş (`stddev < 12.0`) olmamalıdır. |
| 6 | **Ekran Görüntüsü & Dil Eşleşmesi** | `ERR_LANGUAGE_ASSET_MISMATCH` | `25` | Her dilin tasarımında yalnızca o dilin ekran görüntülerinin (`{lang}` / `src_by_lang`) ve pop-out kartlarının kullanıldığı doğrulanır. |

## Kullanım

```bash
python3 <path/to/this/skill>/scripts/validate_previews.py \
  --manifest path/to/preview_manifest.json \
  --output-dir path/to/output/medium_1206x2622 \
  --expected-size 1206x2622
```