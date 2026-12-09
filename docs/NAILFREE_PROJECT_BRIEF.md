# NailFree — Proje özeti

Durum tarihi 6 Aralık 2026. Bu belge, NailFree üzerinde çalışacak bir AI için başlangıç bağlamıdır.

## Ürün

**NailFree — Stop Nail Biting**, yetişkinlerin tırnak yeme alışkanlığını fark etmesine, dürtü anında rahat bir alternatif davranış denemesine ve ilerlemesini kendi temposunda izlemesine yardımcı olan iOS odaklı bir uygulamadır. Ürün vaadi “Small steps. Healthier habits.”

Kullanıcı, ilerlemesi cihazda kaydedilen bir anketle motivasyonunu, tetikleyicilerini ve tercihlerini belirler. Yedi soruluk akışta iki elin isteğe bağlı etkileşimli haritası ve kısa bir dürtü egzersizi bulunur. Araştırma kartları Araçlar bölümünde, başlangıç fotoğrafı ise fotoğraf günlüğünde erişilebilir. Uygulama yanıtlardan 30 günlük bir program üretir. 60 ve 90 günlük devam seçenekleri vardır. Kullanıcı plan önizlemesinden sonra StoreKit 2 ödeme duvarına ulaşır. Bakım ve güvenlik bilgileri, gizlilik ayarları ve satın alımları geri yükleme ücretsiz erişilebilir kalır.

Premium deneyimde alt menü Bugün, İlerleme ve Araçlar bölümlerini açar. Bu bölümler kısa **Urge SOS** egzersizleri, favori alternatif davranışlar, “eğer–o zaman” planları, günlük etkinlikler, tetikleyici takibi ve özel fotoğraf günlüğünü içerir. Kullanıcı gerçek fotoğraflarından karşılaştırma, kolaj veya hızlandırılmış video oluşturabilir, önizleyebilir ve izniyle paylaşabilir. Fotoğrafsız ilerleme kartları da vardır. Eksik kayıtlar tırnak yenmeyen gün olarak sayılmaz. Zor bir gün önceki başarıları silmez.

## Görsel kimlik ve logo yönü

NailFree’ın görsel dili sıcak, sakin ve destekleyicidir. Kişisel bakım hissini, iOS arayüzünün sade düzeniyle birleştirir. Krem zemin, pudra tonlu kartlar ve toprak tonlu vurgular açık temayı belirler. 3 AM OLED Dark tema aynı sıcaklığı siyaha yakın zemin ve açık gül tonuyla sürdürür. El illüstrasyonları farklı cilt tonlarına yer verir.

| Kullanım | Açık tema | 3 AM OLED Dark |
| --- | --- | --- |
| Ana zemin | Sıcak krem `#FCF8F3` | Siyaha yakın sıcak ton `#080706` |
| Kart ve ikincil yüzey | Pudra bej `#F2DED6` | Koyu kahve `#201A18` |
| Ana vurgu ve birincil eylemler | Koyu terrakota `#8F4F40` | Açık gül `#E7A99A` |
| Ana metin | Koyu kahve `#302420` | Sıcak kırık beyaz `#F5E8E1` |

**Logo.** NailFree’ın işareti, içinde negatif alanla şekillenen stilize bir tırnak bulunan kalkan. Yatay kullanım kalkanı NailFree yazısıyla birleştirir. Yatay logo anket, ödeme ekranı ve ana panelin üst çubuğunda yer alır. Kalkan tek başına anket karşılama ekranında, ödeme ekranında, açılışta ve uygulama ikonunda kullanılır.

- **Açık uygulama:** Krem veya pudra zemin üzerinde koyu terrakota işaret.
- **Koyu uygulama:** Siyaha yakın sıcak zemin üzerinde açık gül işaret.
- **iOS uygulama ikonu:** Aynı silüetin normal, koyu ve renk tonlu sürümlerini hazırla. Sembol, yazısız ve küçük boyutta okunabilir olsun. Her sürüm 1024 × 1024 RGB ve alfa kanalsız olmalı.

Renk tablosu [mevcut Flutter temasından](../lib/app/theme.dart) alınmıştır. [Açık tema ekranı](qa/onboarding-light.png) ve [koyu tema ekranı](qa/hand-map-dark.png) görsel referans olarak kullanılabilir.

## Ürün sınırları ve teknik kurallar

- Uygulama yetişkinlere yönelik eğitim ve öz izleme sunar. Teşhis, tedavi iddiası, garantili tırnak uzaması ve utandırıcı dil kullanılmaz. Belirgin ağrı, tekrarlayan kanama, şişlik, enfeksiyon belirtileri veya ciddi hasar için sağlık uzmanına başvurma bilgisi ödeme duvarının dışında kalır.
- Temel akışlar çevrimdışı çalışır. Hesap zorunluluğu yoktur. Alışkanlık kayıtları Drift/SQLite, tercihler ve anket taslağı SharedPreferences ile tutulur. Fotoğraflar korumalı, cihaz yedeğinden hariç bir dizinde saklanır. Dışa aktarma kullanıcı onayıyla gerçekleşir. Fotoğraf, özel not ve ham anket yanıtları analitiğe girmez.
- Beş dil desteklenir: `en`, `de`, `es`, `fr`, `tr`. Sistem dili seçiliyken hem ARB arayüzü hem de içerik cihazın desteklenen diline göre çözülür. Light ve 3 AM OLED Dark temaları kullanılır.
- Flutter ve Riverpod tabanlıdır. Minimum iOS 17, iOS 26’da AlarmKit, iOS 17–25’te yerel bildirim desteği vardır. Android için Flutter proje iskeleti vardır. Android satın alma ve medya entegrasyonları yayın kapsamında değildir.
- Ödemeler saf StoreKit 2 üzerinden yürür. RevenueCat kullanılmaz. Uygulama yalnızca doğrulanmış StoreKit işlemleriyle premium erişim verir. Üretim ürün kimlikleri ve teklifler Apple yapılandırmasından gelir. Değerlendirme isteği yalnızca sakin bir tamamlanma anında tetiklenebilir.
- App Store Connect işlemlerinden önce ürün sahibinden açık onay al. Başka uygulamalara onaysız dokunma. Varsayılan olarak Çin ana karasını (`CHN`) dağıtım dışında tut. Gerçek satın alma yapma.

## Bugünkü durum

Ana Flutter akışları ve iOS köprüleri repoda mevcut. Son `bash scripts/verify.sh` çalıştırması statik analiz, biçimlendirme, 39 test ve beş dilde 372 ARB anahtarı için geçti. Xcode derlemesi, imzalama, iOS Simulator ve fiziksel cihaz doğrulaması bekliyor. Beş dilde mağaza metni taslakları hazır. Mevcut ekran görüntüleri tarayıcı tabanlı QA çıktılarıdır. App Store Connect kaydı ve üretim satın alma yapılandırması yapılmadı.

## Repo ile çalışma

Başlangıç deposu `IlbeyGungor/flutter-ios-starter`. Kaynak kod verildiyse önce kökteki `AGENTS.md` ve `docs/REPO_MAP.md` dosyalarını oku. Roller `.antigravity/agents/`, skill yönergeleri `.agents/skills/` altında. Değişiklikten sonra `bash scripts/verify.sh` çalıştır ve `docs/BUILD_LOG.md` dosyasını güncelle. `gdocs` CLI varsa `bash scripts/sync_build_log.sh` kullan.

- [Mimari](ARCHITECTURE.md)
- [Ürün araştırması](PRODUCT_RESEARCH.md)
- [Kişiselleştirme ve araştırma kaynakları](PERSONALIZATION_AND_EVIDENCE.md)
- [Fotoğraf işleme ve gizlilik](PHOTO_PROCESSING.md)
- [StoreKit 2 ve ürün kimlikleri](MONETIZATION.md)
- [App Store metin taslakları](APP_STORE_METADATA.md)
- [Mac ve cihaz kontrol listesi](MAC_SIMULATOR_CHECKLIST.md)
- [QA raporu ve görseller](qa/README.md)
