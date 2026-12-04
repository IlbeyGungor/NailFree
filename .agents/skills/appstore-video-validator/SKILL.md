---
name: appstore-video-validator
description: Validates generated 60fps Apple App Store videos across all 3 official placements—Product Page Header (21:9, 3840x1646, 5-30s), Search Results (3:2, 1920x1280 to 3840x2560, 5-30s), and Vertical App Previews (886x1920, 15-30s)—across 7 quality gates (ffprobe placement resolution/aspect-ratio/fps/duration/H.264/AAC, max 1-2 word headlines, verified real app UI component crops & 60fps motion score, visual contrast, strict en/de/es/fr/tr language asset match, poster/keyframe integrity, and retry JSON report).
---
# App Store Multi-Placement Video Validator (`appstore-video-validator`)

Bu yetenek (skill), `appstore-video-designer` tarafından üretilen **Product Page Header (`21:9`, `3840×1646`)**, **Search Results (`3:2`, `1920×1280` .. `3840×2560`)** ve **App Preview (`886×1920`)** videolarını Apple'ın resmi teknik tablosuna ve 7 kalite kapısına göre doğrular.

---

## 7 Kalite ve Dönüşüm Kapısı

| Kapı | Kontrol | Hata Kodu (`error_code`) | Çıkış Kodu | Açıklama |
| :---: | :--- | :--- | :---: | :--- |
| 1 | **Apple Yerleşim (Placement) Çözünürlük, Oran, FPS ve Süre Standartları (`ffprobe`)** | `ERR_VIDEO_TECH_SPECS` | `30` | - `header`: `3840×1646` (`21:9`), `30/60 fps`, `5–30 sn`, `H.264 + AAC`<br>- `search_results`: `1920×1280` .. `3840×2560` (`3:2`), `30/60 fps`, `5–30 sn`, `H.264 + AAC`<br>- `app_preview`: `886×1920` / `1080×1920`, `30/60 fps`, `15–30 sn`, `H.264 + AAC` |
| 2 | **Maksimum 1–2 Kelimelik Başlık & Vurgu Kuralı** | `ERR_HEADLINE_WORD_LIMIT` | `31` | Her sahnede **en fazla 1–2 kelime** (`word_1` + `word_2_italic` veya `giant_metric` + `word_2_italic`) bulunduğu doğrulanır. |
| 3 | **Gerçek Uygulama Arayüz Kesitleri (`cards`) & 60fps Hareket Akıcılığı** | `ERR_MISSING_REAL_APP_ASSETS_OR_FROZEN_MOTION` | `32` | Yabancı/uydurma UI kullanılmadığı, her sahnede uygulamanın kendi ekran görüntülerinden kesilmiş gerçek UI kartlarının (`cards`) bulunduğu ve videoda akıcı hareket (`motion_score >= 3.5`) olduğu doğrulanır. |
| 4 | **Görsel Kontrast & Marka Tonu** | `ERR_SCROLL_STOPPER_CONTRAST` | `33` | Sahnelerin güçlü renk/kontrast (`loud` veya `dark`) değerlerine sahip olduğu doğrulanır. |
| 5 | **Çoklu Dil (`en/de/es/fr/tr`) & Görsel Dil Eşleşmesi** | `ERR_LANGUAGE_LOCALIZATION_MISMATCH` | `34` | Her dilin videosunda yalnızca o dile ait gerçek uygulama kesitlerinin (`crops_by_lang/<lang>/`) ve başlıklarının kullanıldığı doğrulanır. |
| 6 | **Poster Frame & Sahne Keyframe Bütünlüğü** | `ERR_POSTER_AND_KEYFRAMES_INTEGRITY` | `35` | `header_poster.png`, `search_results_poster.png` veya `poster.png` ile sahne keyframe'lerinin tam çözünürlükte ve hatasız (`stddev >= 14.0`) olduğu doğrulanır. |
| 7 | **Doğrulama Raporu (`validation_report_<placement>.json`)** | — | `0` / `30..35` | Her yerleşim için ayrı yapılandırılmış JSON doğrulama raporu üretir. |

---

## Kullanım

```bash
python3 <path/to/this/skill>/scripts/validate_video.py \
  --manifest path/to/header_manifest.json \
  --output-dir path/to/output
```