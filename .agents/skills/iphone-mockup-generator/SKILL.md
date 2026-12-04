---
name: iphone-mockup-generator
description: Generates high-resolution (3x Retina, 1521x3072 px, 300 DPI) iPhone device mockups by placing app screenshots into the exact inner screen cutout of an iPhone frame PNG. Supports adaptive retry adjustments (--pad, --radius-offset, --scale) when paired with iphone-mockup-validator.
---
# iPhone Mockup Generator Skill (`iphone-mockup-generator`)

Bu yetenek (skill), uygulama ekran görüntülerini (`screenshots/`) alıp iPhone çerçevesinin (`iphone_frame.png`) gerçek şeffaf iç ekran boşluğuna yüksek çözünürlüklü (**3x Retina / `1521 × 3072` px / `300 DPI`**) olarak yerleştirir.

## Temel Özellikler
1. **Gerçek İç Ekran Algılama (`detect_screen_area`):** Çerçevenin alpha kanalını analiz ederek siyah bezel'in iç sınırlarını (`x, y, width, height, radius`) otomatik tespit eder; Dynamic Island veya alt barın kesilmesini önler.
2. **3x Retina Yüksek Çözünürlük & Hibrit Ölçekleme (`upscale_frame_clean`):**
   - Opak titanyum gövde üzerinde `LANCZOS`, yarı şeffaf dış kenar geçişlerinde `BILINEAR` kullanarak kenar parlaması (color ringing) olmadan `1521 × 3072` (veya screenshot daha büyükse screenshot'ın tam çözünürlüğünde) çıktı üretir.
   - 2x Supersampled (Anti-Aliased) yuvarlatılmış köşe maskesi ve `UnsharpMask` keskinleştirme uygular.
3. **Adaptif Düzeltme Parametreleri (Retry Loop Desteği):**
   - `iphone-mockup-validator` testinden dönen geri bildirime göre `--pad` (bezel altına giriş payı), `--radius-offset` (köşe yarıçapı düzeltmesi) ve `--scale` (çözünürlük çarpanı) parametreleriyle yeniden üretim yapabilir.

## Kullanım

```bash
python3 /home/antigravity/project/skills/iphone-mockup-generator/scripts/generate_mockup.py \
  --frame /home/antigravity/project/iphone_frame.png \
  --screenshot /home/antigravity/project/screenshots/01-today.jpg \
  --output /home/antigravity/project/output/en/01-today_framed.png \
  --scale 3.0
```

### Parametreler
- `--frame`: iPhone çerçeve PNG dosyasının yolu.
- `--screenshot`: Yerleştirilecek uygulama ekran görüntüsünün yolu.
- `--output`: Üretilecek `_framed.png` dosyasının hedef yolu (dil klasörü dahil, örn. `output/tr/01_framed.png`).
- `--scale`: Minimum çözünürlük çarpanı (varsayılan `3.0` -> `1521 × 3072` px).
- `--pad`: İç ekran sınırından siyah bezel'in altına taşma payı (1x piksel cinsinden; iç boşluk hatasında artırılır, dış taşma hatasında azaltılır).
- `--radius-offset`: Köşe yarıçapı ofseti (1x piksel cinsinden; köşe boşluğu hatasında azaltılır, köşe taşmasında artırılır).