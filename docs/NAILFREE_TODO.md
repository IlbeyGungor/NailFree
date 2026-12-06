# NailFree — Yapılacaklar listesi

Durum tarihi 6 Aralık 2026. İlk iOS yayını için P0 maddelerinden başla. Ürün kapsamı [proje özetinde](NAILFREE_PROJECT_BRIEF.md).

### P0 — İlk iOS yayını için

- [ ] **Gizlilik politikası sayfasını yayınla.** Fotoğraf, yedekleme, kayıt silme ve kullanıcı onaylı dışa aktarma açıklamalarını son uygulamayla karşılaştır. Herkese açık HTTPS URL’sini App Store Connect’e ve uygulamadaki uygun gizlilik bölümüne ekle.
- [ ] **Destek sayfasını yayınla.** Destek e-postası veya iletişim formu, abonelik yönetimi ve geri yükleme bilgisi için herkese açık bir destek URL’si oluştur.
- [ ] **Apple kimliklerini ve imzalamayı hazırla.** Nihai Bundle ID’yi ve Apple Developer Team’i onayla. Runner ile WidgetKit uzantısını eşleşen kimliklerle imzala.
- [ ] **App Store Connect’te NailFree kaydını oluştur.** Açık onaydan sonra ad, SKU, Bundle ID, kategori ve dağıtım bölgelerini belirle. `CHN` varsayılan olarak hariç kalsın.
- [ ] **Abonelikleri yapılandır.** Aylık ve yıllık ürün kimliklerini, fiyatları ve abonelik grubunu oluştur. Uygulamaya `NAILFREE_MONTHLY_PRODUCT_ID` ve `NAILFREE_YEARLY_PRODUCT_ID` olarak geçir. Ömür boyu satın alma ayrı bir ürün kararıdır.
- [ ] **Mac ve fiziksel iPhone üzerinde test et.** Xcode 26 ile derle. Kamera ve picker izinlerini, fotoğraf koruması ve silmeyi, kolaj/video paylaşımını, widget kısayolunu, karanlık açılışı, AlarmKit ve eski iOS bildirimlerini doğrula.
- [ ] **StoreKit doğrulamasını tamamla.** Xcode’daki yerel test şeması ve Apple Sandbox ile satın alma, iptal, bekleyen işlem, geri yükleme, çevrimdışı erişim, süre sonu ve iade veya iptal edilen yetkileri dene.
- [ ] **Mağaza form ve beyanlarını doldur.** Yaş derecelendirmesini, App Privacy yanıtlarını ve inceleme notlarını son derlemeye göre hazırla. Beş dildeki mevcut metin taslaklarını onayla.
- [ ] **TestFlight ve inceleme sürecini yürüt.** İmzalı derlemeyi yükle. Cihaz ve TestFlight kontrolleri ile yayın varlıkları tamamlandıktan sonra ürün sahibinin onayıyla incelemeye gönder.

### P1 — Mağaza görünümü ve paylaşım

- [ ] **Nihai logo ve mağaza ikonunu onayla.** Repoda çalışan bir ikon seti ve açılış görseli var. Mevcut markayı onayla veya yeni ana logo üret. Değişirse iOS 18 normal, koyu ve renk tonlu ikonların 1024 × 1024 RGB ve alfa kanalsız sürümlerini yenile.
- [ ] **Yayın ekran görüntülerini üret.** Final iOS derlemesinden uygun cihaz boyutlarında onboarding, Urge SOS, plan, el haritası ve fotoğraf karşılaştırması görüntülerini al. Gerekli mağaza dillerinde altyazı ve metinleri hazırla.
- [ ] **Doğrulanmış App Store bağlantısını ekle.** Mağaza adresi hazır olduğunda destek sayfasında ve isteğe bağlı markalı paylaşım materyallerinde kullan.

### P2 — Yayın sonrası veya isteğe bağlı

- [ ] Ömür boyu satın alma, uygulama tanıtım videosu ve onboarding deneylerini gerçek kullanım geri bildirimiyle değerlendir.
- [ ] Misafir erişimi, arkadaş daveti ve çapraz tanıtımı yalnızca doğrulanmış teklif, ilişkilendirme ve onaylı bağlantılar mevcutsa etkinleştir.
- [ ] Android yayınına karar verilirse ödeme, kamera, medya paylaşımı ve bildirim köprülerini ayrıca tamamla ve test et.
