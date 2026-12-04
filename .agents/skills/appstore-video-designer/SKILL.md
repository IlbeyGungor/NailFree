---
name: appstore-video-designer
description: Designs and renders 60fps Apple App Store Creative Asset & App Preview videos across en, de, es, fr, and tr for all 3 official placements—Product Page Header (21:9, 3840x1646, 5-30s seamless loop), Search Results (3:2, 1920x1280 to 3840x2560, 5-30s muted seamless loop), and Vertical App Previews (886x1920, 15-30s)—using deterministic frame-step HTML/CSS/SVG + Playwright + FFmpeg. Never uses fake/generic UI from other apps or AI text; strictly crops and animates the app's own real localized UI components with 1-2 word headlines per scene.
---
# App Store Multi-Placement Video Designer (`appstore-video-designer`)

Bu yetenek (skill), Apple'ın resmi **App Store Asset Best Practices** rehberindeki 3 farklı video yerleşimini (`header`, `search_results`, `app_preview`) birbirinden net olarak ayırır ve uygulamanın kendi gerçek ekran görüntülerinden kesilmiş arayüz parçalarını (`crops_by_lang/<lang>/*.png`) 60fps deterministik mikro-animasyonlarla canlandırarak 5 dilde (`en`, `de`, `es`, `fr`, `tr`) üretir.

---

## Apple Resmi Video Yerleşimleri (Placements) & Farkları

| Yerleşim (`placement`) | En-Boy Oranı | Resmi Çözünürlük | FPS | Süre Aralığı | Çıktı Dosyaları (`output/<lang>/`) | Apple Best Practice Rolü |
| :--- | :---: | :---: | :---: | :---: | :--- | :--- |
| **`header`** *(Product Page Header Creative Asset)* | **21:9** | **`3840 × 1646` px** | `30` veya `60` | `5 – 30 sn` *(Önerilen: 10–12 sn)* | `header_video.mp4` + `header_poster.png` | **"Focus on a single, clear idea"**: Ürün sayfasına ilk kez gelen ziyaretçiye tek bir güçlü fikir ve marka atmosferi sunar; ana odak merkez güvenli alanda (center safe area) tutulur ve pürüzsüz döngü (seamless loop) yapar. |
| **`search_results`** *(Search Results Creative Asset)* | **3:2** | **Min: `1920 × 1280` px**<br>**Max: `3840 × 2560` px** | `30` veya `60` | `5 – 30 sn` *(Önerilen: 10–12 sn)* | `search_results_video.mp4` + `search_results_poster.png` | **"State the obvious & showcase the firsthand experience"**: Arama sonuçlarında her zaman sessiz (muted) ve otomatik döngüde oynar; uygulamanın ne işe yaradığını ilk bakışta belli eder ve gerçek arayüz/içerik deneyimini doğrudan gösterir. |
| **`app_preview`** *(Vertical App Preview)* | **9:19.5** | **`886 × 1920` px** | `30` veya `60` | `15 – 30 sn` *(Önerilen: 18 sn)* | `app_preview.mp4` + `poster.png` | **"Use real-UI & tell a complete story"**: Uygulamanın kendi gerçek arayüz bileşenleriyle başlangıç, gelişme ve sonuç hikayesi anlatır. |

---

## Kesin Tasarım Kuralları

1. **Yabancı / Başka Uygulamadan Görsel veya Jenerik Kart Kesinlikle Yasaktır (100% Real App UI Components):**
   - Sahnelerde asla uydurma HTML kartı veya başka bir uygulamayı andıran yabancı ikon/emoji kullanılmaz.
   - `scripts/extract_video_theme.py` ile uygulamanın kendi ekran görüntülerinden her dil için (`en`, `de`, `es`, `fr`, `tr`) gerçek UI kartları (`where_card.png`, `morning_card.png`, `review_plan.png`, `active_timer_card.png`, `do_this_now.png`, `routine_details.png` vb.) yüksek çözünürlüklü yuvarlatılmış PNG olarak kesilir.
   - Bu gerçek uygulama parçaları sahne içinde yaylı fizikle (`springOut`) süzülerek, büyüyerek, parlama/odak halkalarıyla ve canlı akan sayaç/geri sayım rozetleriyle (`live_widget`) canlandırılır.
2. **Sıfır AI Metin Üretimi & Maksimum 1–2 Kelimelik Başlıklar:**
   - Her sahnede **en fazla 1–2 kelimelik** (`word_1` + `word_2_italic` veya `giant_metric` + `word_2_italic`) yarım saniyede okunan başlık yer alır.
3. **Kesintisiz Döngü (Seamless Loop) & Sessiz İlk İzlenim (Muted-First):**
   - Apple rehberine göre Search Results videoları her zaman sessizdir ve kapatılamaz; Header videoları da varsayılan olarak sessiz başlar ve sürekli tekrar eder (`loop continuously`).
   - Bu nedenle görsel kurgu tamamen sessiz anlaşılacak şekilde tasarlanır ve son sahne ilk sahnenin başlangıç atmosferine pürüzsüzce bağlanır.

---

## İş Akışı

### 1. Gerçek Uygulama Kartlarını ve Tema Paletini Çıkarma (`extract_video_theme.py`)
```bash
python3 <path/to/this/skill>/scripts/extract_video_theme.py \
  --images path/to/lang/01-today_framed.png path/to/lang/03-routine-plan_framed.png \
  --crop where_card 0 0.10 0.268 0.90 0.592 48 \
  --crop review_plan 1 0.10 0.465 0.90 0.760 46 \
  --crop-out-dir path/to/crops_by_lang/en
```

### 2. Her Yerleşim İçin Manifest Hazırlama ve Render (`render_video.py`)
- `header_manifest.json` (`"placement": "header"`, `3840x1646`, `60fps`, `10.5s`)
- `search_results_manifest.json` (`"placement": "search_results"`, `1920x1280`, `60fps`, `12.0s`)
- `app_preview_manifest.json` (`"placement": "app_preview"`, `886x1920`, `60fps`, `18.0s`)

```bash
python3 <path/to/this/skill>/scripts/render_video.py \
  --manifest path/to/header_manifest.json \
  --output-dir path/to/output
```

### 3. 7 Kapılı Doğrulama (`appstore-video-validator`)
Her yerleşim render edildikten sonra `validate_video.py` ile doğrulanır.