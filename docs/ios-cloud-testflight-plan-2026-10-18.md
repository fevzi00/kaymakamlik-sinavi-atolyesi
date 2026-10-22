# iOS bulut derleme ve TestFlight planı — 18 Ekim 2026

## Başlangıç durumu ve karar

- Android `0.1.8+9` Google incelemesi/dahili test taslağı sürecinde. Play satın alma sunucusu test modunda; gerçek satış kapalı. Android ürün kimliği `ksatolye_full_access` ve Play doğrulama/RTDN/iade hattı korunacak.
- Uygulama hesabı, anonim Supabase Auth ve platformlar arası satın alma aktarımı yok. Çalışma geçmişi cihazda ve kullanıcının dışa/içe aktardığı yedekte kalır. Soru üretimi kapalı; mevcut onaylı içerik dışında içerik eklenmez.
- Windows üzerinde Flutter kodu ve sunucu testleri hazırlanır. iOS IPA, Xcode gerektirdiği için bir macOS bulut makinesinde derlenir. İlk seçenek mevcut Flutter deposu için **tek iOS Codemagic iş akışı**; ikinci CI, özel imzalama sistemi veya yeni uygulama çatısı kurulmaz. Bağlantı, üyelik, anahtar üretimi, ücretli build ve Apple'a yükleme ayrı onay kapılarıdır.
- Apple Developer/App Store Connect durumu, Bundle ID kullanılabilirliği, ürün fiyatı ve bulut sağlayıcı hesabı henüz doğrulanmış değildir. TestFlight veya iOS satın alma çalışıyor iddiası yoktur.

## Yerel hazırlık durumu

- iOS proje kimliği geçici olarak `com.serenaedtech.kaymakam` yapıldı; Apple'da kullanılabilirliği doğrulanmadan kesinleşmiş sayılmaz.
- Mevcut `in_app_purchase` paketiyle ayrı StoreKit ağ geçidi, sunucu yanıtı bağlama kontrolü ve Apple'a göre Premium metinleri eklendi. `IOS_BILLING_TEST_MODE` varsayılan olarak kapalı; açılsa bile `verify-apple-purchase` hazır yanıtı olmadan ürün/ödeme başlatılmaz. iOS'ta kalıcı çevrimdışı satın alma kaydı henüz yoktur.
- Apple sunucu doğrulama ucu henüz uygulanmadı/dağıtılmadı. Apple'ın Node sunucu kitaplığının Supabase Edge/Deno uyumluluğu kanıtlanmadan bu kitaplığa dayanan bir ödeme ucu eklenmeyecek; istemciden gelen işlem kimliğini tek başına doğrulanmış satın alma saymak güvenli değildir.
- Yerel doğrulama: `flutter analyze --no-pub` temiz; tam Flutter koşusunda 149 başarılı ve bir isteğe bağlı görsel export testi atlandı. Ardından eklenen iOS HTTP doğrulama testi ayrıca geçti. Bunlar macOS arşivi veya gerçek StoreKit testi değildir.
- 19 Ekim: iOS simge setindeki varsayılan Flutter logosu, Android mağaza görselindeki mevcut Mozaik işaretiyle değiştirildi. Aynı kod tabanlı çizimden 15 iOS boyutu üretildi; `EXPORT_IOS_ICON=true` export testi geçti. Görsel içerik/soru bankası değişmedi.
- 22 Ekim: Apple üyeliği henüz açılamadığı için hesap gerektirmeyen hazırlık yapıldı. Eksik `ios/Podfile`, Flutter'ın iOS şablonu temel alınarak eklendi. Kök `codemagic.yaml` yalnız elle başlatılabilen, imzasız iOS debug derlemesi içeriyor; sertifika, anahtar, yayın ve otomatik tetikleme yok. Codemagic hesabı/depoyla bağlantı kurulmadı, bulut derlemesi başlatılmadı. StoreKit geri yükleme olaylarının iki kez doğrulanması önlendi. Yerel Flutter analizi temiz; 30 hedefli test ve tam koşuda 156 test başarılı, iki isteğe bağlı görsel export testi atlandı. Windows'ta `pod install` veya Xcode derlemesi çalıştırılamadı.
- Apple'ın Node App Store Server Library'si için Deno/Bun desteği [planlanmıyor](https://github.com/apple/app-store-server-library-node/issues/173). Bu nedenle Supabase Edge işlevine uyumluluğu doğrulanmamış bir paket veya elle yazılmış JWS doğrulayıcı eklenmedi. Sunucu doğrulaması çözülmeden iOS ödeme bayrağı açılmaz.

## Bireysel üyelik: maliyet ve kayıt sırası

Kullanıcı bireysel kaydı seçti. App Store satıcı adı, Apple hesabında doğrulanan **kişisel yasal ad** olacak. Şirket unvanı görünmesi istenirse tüzel kişilik adına ayrı koşullarla kuruluş kaydı gerekir; bu akışta D-U-N-S veya şirket hesabı açılmayacak.

| Kalem | Güncel resmî bilgi | Bu aşamadaki karar |
| --- | --- | --- |
| Apple Developer Program | 99 USD/yıl veya Apple'ın kayıt ekranında gösterdiği yerel tutar. iPhone uygulamasından kayıt yıllık otomatik yenilenen aboneliktir. | TestFlight ve App Store dağıtımı için gerekir; ücret ekranı görülmeden ödeme yok. |
| Codemagic kişisel hesap, macOS M2 | Ayda 500 ücretsiz dakika; kişisel hesaba özeldir. Ek kullanımda faturalandırma açılırsa 0,095 USD/dakika. | Önce ücretsiz kota; faturalandırma açılmayacak. Takım hesabında bu ücretsiz kota yoktur. |
| Apple uygulama içi satın alma | Ürün fiyatı ve Apple'ın uygulayacağı koşullar App Store Connect'te ayrıca belirlenecek. | Sandbox/TestFlight ödemesi gerçek satış sayılmaz; canlı satış için ayrıca karar gerekir. |

1. iPhone'da mevcut Apple Account için iki faktörlü doğrulamayı aç ve yasal yaş koşulunu doğrula. Kişisel ad/soyadı, ülke, adres ve iletişim bilgileri Apple'ın istediği biçimde girilecek; bu bilgiler sohbet veya depoya yazılmayacak.
2. iPhone'da **Apple Developer** uygulaması → **Account** → üyelik kaydını başlat; alternatif olarak Windows tarayıcısından [Apple kayıt sayfası](https://developer.apple.com/programs/enroll/) kullanılabilir. **Individual** seç; yasal kişisel adı kontrol et. Apple'ın kimlik doğrulamasını tamamla.
3. Apple onayından sonra yıllık üyelik ücretini ve yerel para birimindeki son tutarı ödeme ekranında incele. Kullanıcının ayrıca açık onayı olmadan abonelik satın alınmaz.
4. Üyelik aktif olunca App Store Connect uygulama kaydı ve Bundle ID uygunluğu kontrol edilir. **Paid Apps Agreement** ve gerekli banka/vergi bilgileri Apple'da tamamlanıp anlaşma etkinleşmeden IAP sandbox testine güvenilmez. Bu sözleşme ve finans bilgileri kullanıcı tarafından incelenir. İki ayrı anahtar ihtiyacı birbirine karıştırılmaz: bulut imzalama/yükleme için App Store Connect API erişimi, sunucu satın alma doğrulaması için In-App Purchase API anahtarı. Anahtarlar yalnız ilgili servisin gizli alanında tutulur.
5. Codemagic'e kişisel hesapla giriş ve bu deponun bağlanması ayrıca onaylanır; ilk aşamada otomatik tetikleme, ücretli faturalandırma ve otomatik mağaza yayını kapalı tutulur.

## En kısa uygulama yolu

1. **Yerel iOS hazırlığı.** `apps/kaymakam_app/ios/Runner.xcodeproj/project.pbxproj` içindeki geçici Bundle ID ve takım/imzalama ayarları Apple'daki kayıtla eşleştirilecek; Android paket kimliği Apple'da otomatik olarak kullanılabilir sayılmayacak. iOS simgesi, minimum sürüm (projede 15.0), gizlilik metni, ağ izinleri, yerel yedek ve izinler kontrol edilecek. Bulut macOS derlemesinde Podfile/eklenti çözümlemesi ve arşivleme sınanacak. İmzalama kimliği veya fiyat uydurulmayacak.
2. **Mevcut satın alma arayüzünü yeniden kullan.** `PurchaseController`, `PurchaseGateway`, `MembershipRuntime` ve Premium ekranındaki tek seferlik ürün/geri yükleme akışı kalır. `forApp()` platforma göre Play veya yeni küçük StoreKit ağ geçidini seçer. Play ağ geçidi, endpoint, ürün ve Android cache'e dokunulmaz. Ekrandaki Google Play metinleri mağazaya göre gösterilir; Android metni aynen kalır. Genel katmana yalnız gerekli mağaza adı, ürün kimliği ve hesap sahibi bağlamı taşınır. Tüm Play ağ geçidini soyut bir "evrensel ödeme motoruna" dönüştürmeyiz.
3. **iOS tek ürün.** App Store Connect'te ayrı, tüketilemeyen **Tam Erişim** ürünü açılır. Kimlik isterse `ksatolye_full_access` olabilir; bu yalnız Apple kataloğundaki ayrı üründür. Fiyat Apple mağazasından okunur; Play'deki 499 TL otomatik aktarılmaz. `in_app_purchase` paketinin mevcut StoreKit yoluyla ürün sorgusu, `buyNonConsumable`, erken `purchaseStream` dinleyicisi ve görünür `restorePurchases` kullanılır. Bekleyen/iptal/hata durumları mevcut kontrolcüye çevrilir. İstemci yalnız sunucu doğrulamasından sonra erişim verir; başarılı teslimden sonra `pendingCompletePurchase` işlemi tamamlanır. Tamamlanamayan işlemler yeniden denemeye açık tutulur. Geri yükleme sonucu tamamlanmadan boş bildirim eski hakkı temizlemez. Geri yüklemede Apple aynı Apple Account'a ait işlemleri verir; yeni uygulama hesabı gerekmez.
4. **Ayrı Apple doğrulama ucu.** Play `verify-play-purchase` olduğu gibi kalır. Yeni `verify-apple-purchase` yalnız Apple işlem kanıtını alır; Bundle ID, ürün, ortam (Sandbox/Production), imza/Apple sunucu yanıtı, işlem durumu ve iade/revocation bilgisini sunucuda doğrular. İstemci beyanı tek başına yetki sayılmaz. Apple App Store Server API/Apple'ın sunucu kitaplığı uygun çalışma ortamında kullanılabilirliği test edilerek seçilir; özel JWS kripto kodu yazılmaz. Ayrı tablo, benzersiz `originalTransactionId`/işlem kimliği ve idempotent kayıt Apple işlemlerini Play token kayıtlarından ayırır. Ham işlem kanıtı ve API özel anahtarı günlükte, istemci tercihlerinde veya yedekte tutulmaz. Sunucu yanıtı kısa süreli yetki süresiyle ve işlem bağıyla döner; uygulama hesapları oluşturulmaz.
5. **Erişim ve iadeler.** İlk iOS testinde internetle yeniden doğrulama zorunlu; doğrulama başarısızsa yeni erişim verilmez. Android'in Keystore ile 24 saatlik çevrimdışı erişimi iOS'a kendiliğinden taşınmaz. Aynı davranış hedeflenirse yalnız doğrulanmış yetki için iOS Keychain tabanlı kısa süreli kayıt eklenir; 24 saat sınırı, yeniden başlatma ve bozuk/kopya kayıt koşulları iPhone'da sınanır. Apple Server Notifications V2 ile iade/iptal olayları doğrulanarak işlenir; kaçan olaylar için App Store Server API üzerinden yeniden sorgulama eklenir. Apple olayları Play RTDN veya Play iade taramasına bağlanmaz. Bildirim gecikmesinde çevrimdışı erişimin en çok geçerli yerel süre kadar sürebileceği açıkça belgelenir.
6. **Bulut build ve TestFlight.** Apple Developer Program üyeliği ve App Store Connect uygulama kaydı doğrulanır. Üyelik güncel olarak 99 USD/yıl veya yerel fiyat; Codemagic maliyeti seçilen kota/plan üzerinden ayrıca onaylanır. Onaydan sonra iOS dağıtım sertifikası/profil ve özel App Store Connect API anahtarı yalnız bulut sağlayıcının gizli değişkenlerine konur; depoya veya sohbete yazılmaz. Codemagic macOS iş akışı sadece `apps/kaymakam_app` için Flutter analizi/testi, iOS imzalı IPA ve isteğe bağlı TestFlight yüklemesi yapar. Otomatik App Store yayını kapalı kalır. İlk imzalı build/IPA kimliği ve sürüm numarası denetlenir; sonra kullanıcının iPhone'unda iç TestFlight grubu ile açılış, ücretsiz içerik, ürün kataloğu, sandbox ödeme, bekleyen işlem, iptal, geri yükleme, yeniden kurulum, ağ kesintisi ve iade sınanır. App Store Connect gizlilik beyanı gerçek iOS davranışına göre hazırlanır. Dış test gerekiyorsa ilk build'in Apple beta incelemesi ve ayrı, özel inceleme erişim talimatları hazırlanır; inceleme kodu genel mağaza metnine konmaz. TestFlight satın almaları sandbox'tır ve üretim satın alımına dönüşmez.

## Değişiklik sınırları ve kabul ölçütü

- Android satın alma testleri, `flutter analyze`, mevcut sunucu testleri ve içerik özeti iOS değişikliğinden önce/sonra karşılaştırılır. Android Play ürün kimliği, makbuz yanıt sözleşmesi, test/canlı bayrakları, imza ve RTDN korunur.
- iOS'ta hesap ekranı yok; ödeme ve geri yükleme aynı Apple Account üzerinden işler. Apple makbuzu Play yetkisi vermez, Play makbuzu Apple yetkisi vermez. Çalışma geçmişi geri yüklemeyle gelmez.
- Başarı için hem otomatik kod testleri hem gerçek iPhone/TestFlight sandbox senaryoları gerekir. TestFlight'a yüklenmiş olmak App Store onayı, gerçek satış veya içerik doğruluğu anlamına gelmez.
- Yeni dış servis bağlantısı, Apple üyeliği/ücret, Codemagic ücretli kullanım, yeni API anahtarı/sertifika, sunucu dağıtımı veya TestFlight yüklemesi öncesinde kullanıcıya somut kaynak, yetki, maliyet ve yapılacak işlem sunulup onay alınır. Bu plan bunların hiçbirini başlatmaz.

## Kaynaklar

- [Flutter iOS dağıtımı](https://docs.flutter.dev/deployment/ios)
- [Codemagic Flutter derleme ve imzalama](https://docs.codemagic.io/yaml-quick-start/building-a-flutter-app/)
- [Flutter `in_app_purchase` akışı](https://pub.dev/packages/in_app_purchase)
- [Apple App Store Server API](https://developer.apple.com/documentation/appstoreserverapi)
- [Apple IAP yapılandırması ve sandbox](https://developer.apple.com/help/app-store-connect/configure-in-app-purchase-settings/overview-for-configuring-in-app-purchases/)
- [Apple TestFlight genel bakış](https://developer.apple.com/help/app-store-connect/test-a-beta-version/testflight-overview/)
- [Apple Developer Program üyelik bedeli](https://developer.apple.com/programs/whats-included/)
- [Apple bireysel/kuruluş üyelik ve ödeme koşulları](https://developer.apple.com/help/account/membership/program-enrollment/)
- [Codemagic kişisel ve takım fiyatları](https://docs.codemagic.io/billing/pricing/)
- [Apple IAP sandbox için etkin Paid Apps Agreement gereksinimi](https://developer.apple.com/help/app-store-connect/configure-in-app-purchase-settings/overview-for-configuring-in-app-purchases/)
- [Apple sunucu kitaplığının Deno uyumluluk kaydı](https://github.com/apple/app-store-server-library-node/issues/173)
