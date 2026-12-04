---
name: appstore-preview-designer
description: Designs and renders high-converting, panoramic App Store preview screenshots (1320x2868 or 1290x2796, 300 DPI) across en, de, es, fr, and tr using HTML/CSS + Playwright without AI-hallucinated text or screens. Understands the app's codebase and main use cases, extracts or boosts a scroll-stopping color palette (loud Slide 1 & 6, warm cream middle slides, dark speed/metric slide), writes 2-4 word half-second headlines with oversized italic/metric keywords, and tilts/spans real framed iPhone mockups with pop-out UI cards across a continuous panorama.
---
# App Store Panoramic Preview Designer (`appstore-preview-designer`)

Bu yetenek (skill), bir iOS uygulamasının kod tabanını (`lib/`, `l10n/*.arb`, özellikler), ana kullanım senaryolarını (use cases) ve iPhone içine frame edilmiş ekran görüntülerini (`_framed.png` veya ham screenshot'ları) analiz ederek **App Store dönüşüm oranını (installs) katlayan 6 ekranlık panoramik App Store Preview setini** HTML/CSS + Playwright (Headless Chromium) ile piksel-mükemmel olarak üretir.

> **Kesin Kural (Zero AI Image Generation for Screens/Text):**
> Telefon ekranlarını veya başlık yazılarını **asla** AI image generator ile çizmez. Gerçek uygulama ekranlarını (`_framed.png`) ve gerçek kırpılmış (`image_crop`) veya kod tabanına sadık vektörel HTML/CSS (`html_card`, `sticker_badge`) pop-out UI bileşenlerini kullanır.

---

## Uyguladığı 3 Temel Dönüşüm Prensibi

1. **Loud Colors That Stop the Scroll (Kaydırmayı Durduran Vurucu Renkler):**
   - App Store aramalarında (Search) kullanıcılar yalnızca **ilk 3 görseli** görür.
   - `scripts/extract_palette.py` ile uygulamanın ekran görüntülerinden ve tema dosyalarından ana vurgu (accent) rengi çıkarılır; eğer soluk/pastel ise otomatik olarak yüksek kontrastlı **Loud Scroll-Stopper** renge güçlendirilir.
   - **1. Ekran (Hook)** ve **6. Ekran (Free Offer / CTA)** tam doygun `loud` vurgu rengi, **2., 3. ve 5. Ekranlar** sıcak krem/açık (`light`), **4. Ekran (Speed / Big Metric)** ise tam kontrastlı koyu (`dark`) arka plan kullanır.

2. **Half-Second Headlines (Yarım Saniyede Anlaşılan Başlıklar):**
   - Her başlık **2–4 kelimedir** (`top_text` + `accent_italic` / `giant_metric` / `giant_backdrop_word`).
   - Anahtar kelime büyük serif-italik (`style`, `mood`, `Telegram & Viber`) olarak vurgulanır.
   - Hız/performans ekranında metrik (`30s` vb.) ekranın üst yarısını kaplar (`giant_metric`, ~490px).
   - Son ekranda ücretsiz teklif/değer (`free` vb.) telefonun arkasına/üstüne devasa serif-italik (`giant_backdrop_word`, ~510px) olarak yerleşir.

3. **Break Out of the Frame & Continuous Panorama (Çerçevenin Dışına Taşan Panoramik Akış):**
   - Tüm ekranlar tek bir kesintisiz panoramik tuvalde (`N * 1320 × 2868` px) tasarlanır ve ardından tekil slide'lara (`01_preview.png` .. `06_preview.png`) kesilir.
   - Telefonlar hafif eğimlidir (`rotate_deg`: `-6°` ile `+7°` arası) veya iki ekranın birleşim çizgisini (`spanning_phones`, örn. Slide 2 ve Slide 3 ortası) keserek gözü bir sonraki ekrana kaydırır.
   - Uygulamanın içindeki önemli UI parçaları (stil seçici bar, sticker/avatar rozetleri, paylaşım/aksiyon butonları, ilerleme çubuğu) yüksek derinlikli gölgeyle telefon çerçevesinin dışına (`popouts` / `spanning_popouts`) fırlar.

---

## İş Akışı (Adım Adım)

### Adım 1: Uygulamayı Anlama & Eksik/Belirsiz Nokta Varsa Tek Seferde Sorma
1. Projeyi (`README.md`, `lib/`, `lib/l10n/app_*.arb`, `docs/BUILD_LOG.md`) ve verilen ekran görüntülerini incele:
   - Uygulamanın **#1 kancası (Hook / Core Value)** nedir? (Slide 1)
   - Kullanıcının seçtiği/kontrol ettiği **2 ana özellik** nedir? (Slide 2 & Slide 3 — panoramik bağlantılı)
   - Uygulamanın **hız veya somut sayısal metriği** nedir? (Slide 4 — örn. `30s`, `1-Tap`, `100%`)
   - Uygulamanın **entegrasyon / paylaşım / çıktı** avantajı nedir? (Slide 5)
   - Uygulamanın **ücretsiz teklifi / başlangıç avantajı** nedir? (Slide 6 — örn. `free`)
2. Eğer bu bilgiler kod tabanından ve ekran görüntülerinden net olarak çıkarılabiliyorsa **doğrudan tasarıma geç**. Yalnızca belirsiz kalan kritik bir iş kararı varsa (ör. vurgulanacak hız metriği veya ücretsiz paket detayı) kullanıcıya sor.

### Adım 2: Girdi Görsellerini Kontrol Etme, Dil Eşleştirmesi & Frame'leme
- **Kesin Dil Eşleşmesi Kuralı (Strict Language-to-Screenshot Matching):** Ekran görüntüsünün içinde hangi dil kullanılıyorsa (`en`, `de`, `es`, `fr`, `tr`), yalnızca **o dil için** tasarım yapılır. Bir dilin tasarımında (ör. `tr`) kesinlikle başka bir dilin (ör. `en`) telefon ekranı veya pop-out UI kartı kullanılmaz.
  - Eğer birden fazla dil klasörü (`de/`, `en/`, `es/`, `fr/`, `tr/`) verildiyse, manifest içindeki telefon ve pop-out yollarında `{lang}` şablonu (`"src": "framed_by_lang/{lang}/01-today_framed.png"`, `"src": "crops_by_lang/{lang}/crop_review_plan.png"`) veya `"src_by_lang"` / `"content_html_by_lang"` kullanılır.
  - Eğer tek bir dilde ekran görüntüsü verildiyse, yalnızca o dilin (`--langs <detected_lang>`) App Store Preview tasarımı üretilir.
- Eğer kullanıcı zaten iPhone çerçeveli (`_framed.png`) görseller verdiyse doğrudan onları kullan (`"already_framed": true`).
- Eğer ham ekran görüntüleri (`screenshots/*.png`) verildiyse, `iphone-mockup-generator` ve `iphone-mockup-validator` yeteneklerini çağırarak önce 3x Retina iPhone frame içine yerleştir.

### Adım 3: Renk Paleti Çıkarımı & Pop-out Kesitleri (`extract_palette.py`)
```bash
python3 <path/to/this/skill>/scripts/extract_palette.py \
  --images path/to/01_framed.png path/to/02_framed.png \
  --crop 1 0.12 0.35 0.88 0.52 \
  --crop-out-dir path/to/output/_crops
```
- Çıktıdaki `loud_scroll_stopper`, `warm_light_canvas` ve `speed_dark_canvas` HEX kodlarını manifest'in `palette` alanına yerleştir.
- Ekran görüntüsünden gerçek bir UI bölgesini (ör. grafik, kart, buton) büyütüp dışarı taşırmak için `--crop <img_idx> <x1> <y1> <x2> <y2>` kullan veya manifest içinde yüksek çözünürlüklü `html_card` / `sticker_badge` tanımla.

### Adım 4: `preview_manifest.json` Oluşturma ve Panoramik Render (`render_previews.py` & `export_medium_displays.py`)
Tüm diller (`en`, `de`, `es`, `fr`, `tr`) için başlıkları, telefon açılarını (`rotate_deg`), ekranlar arası paylaşılan telefonları (`spanning_phones`) ve dışarı taşan kartları (`popouts`) içeren `preview_manifest.json` dosyasını hazırla ve render motorunu çalıştır:

```bash
# Hem 6.9" Large Display (1320x2868) hem de 6.3" (1206x2622) & 6.1" (1179x2556) Medium Display boyutlarını tek seferde üretmek için:
python3 <path/to/this/skill>/scripts/render_previews.py \
  --manifest path/to/preview_manifest.json \
  --output-dir path/to/output/appstore_previews \
  --extra-sizes 1206x2622 1179x2556
```

Eğer halihazırda üretilmiş bir `1320x2868` (`panorama_strip.png`) klasöründen **Medium Display (iPhone 6.3" `1206×2622` ve iPhone 6.1" `1179×2556`)** versiyonlarını hızlıca çıkartmak istersen `export_medium_displays.py` scriptini kullan:

```bash
python3 <path/to/this/skill>/scripts/export_medium_displays.py \
  --source-dir path/to/output/appstore_previews \
  --output-base path/to/output \
  --sizes 1206x2622 1179x2556
```

Eğer mevcut manifest'ten **13" / 12.9" iPad Display (`2064×2752` ve `2048×2732`, 3:4 portre oranına responsive uyarlanmış)** versiyonlarını üretmek istersen `export_ipad_displays.py` scriptini kullan:

```bash
python3 <path/to/this/skill>/scripts/export_ipad_displays.py \
  --manifest path/to/preview_manifest.json \
  --output-base path/to/output \
  --sizes 2064x2752 2048x2732
```

Desteklenen Resmi Apple App Store Boyutları:
- **6.9" / 6.7" Large iPhone Display:** `1320 × 2868` px ve `1290 × 2796` px (300 DPI)
- **6.3" / 6.1" Medium iPhone Display:** `1206 × 2622` px ve `1179 × 2556` px (300 DPI)
- **13" / 12.9" Large iPad Display:** `2064 × 2752` px ve `2048 × 2732` px (300 DPI)

Her dil klasöründe (`<lang>/`) şu dosyalar üretilir:
- `01_preview.png` .. `06_preview.png` (App Store Connect'e doğrudan sürükle-bırak yüklenmeye hazır)
- `search_first_3_preview.png` (App Store arama sonuçlarında görünen ilk 3 görselin yan yana görünümü)
- `panorama_strip.png` (6 ekranın tamamının kesintisiz panoramik şeridi)

### Adım 5: Kalite Doğrulaması (`appstore-preview-validator`)
Üretim tamamlandıktan sonra **her zaman** `appstore-preview-validator` yeteneğini (`--expected-size 1320x2868`, `--expected-size 1206x2622`, `--expected-size 1179x2556`, `--expected-size 2064x2752`, `--expected-size 2048x2732`) çalıştırarak 6 kalite kapısını doğrula.