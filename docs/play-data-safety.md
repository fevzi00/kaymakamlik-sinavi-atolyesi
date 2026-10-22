# Veri güvenliği beyanı — kod incelemesine dayalı hazırlık

18 Ekim 2026. Kod ve altyapı günlük belgeleri esas alınarak Play Console taslağı dolduruldu. Son kayıt/11 görev doğrulaması `play-console-setup-2026-10-18.md` içindedir. “Hiç veri toplamıyoruz” beyanı verilmedi.

## Console'da doldurulan veri türleri

- **İşlem geçmişi:** toplama var, kısa süreli değil; isteğe bağlı satın alma/geri yükleme; uygulama işlevselliği ve sahtekârlığı önleme/güvenlik.
- **Cihaz veya diğer kimlikler:** altyapı bağlantı/IP ve satın alma belirteci özeti; toplama var, kısa süreli değil; otomatik mağaza/erişim kontrolü sırasında devre dışı bırakılamadığı için zorunlu; işlevsellik ve güvenlik.
- **Teşhisler:** altyapının teknik istek/hata kayıtları; toplama var, kısa süreli değil; zorunlu; analiz (servis sağlığı/teknik hata teşhisi) ve güvenlik. Bu, üçüncü taraf mobil kullanım analitiği veya reklam SDK'sı eklendiği anlamına gelmez.
- Google'ın hizmet sağlayıcı istisnasına göre ayrı üçüncü taraf paylaşımı seçilmedi. Reklam/pazarlama amacı yok. Yerel çalışma geçmişi ve kodlu inceleme erişimi yalnız cihazda.
- Aktarım şifreli; uygulama hesabı/harici hesap girişi yok. Silme talebi bağlantısı aynı yayımlanmış politikanın açık e-posta ve saklama/silme talimatlarına gider. Bağımsız güvenlik sertifikası/UPI rozeti iddiası verilmedi.

Dayanak: [Supabase HTTP başlıkları ve log kaynakları](https://supabase.com/docs/guides/observability/log-field-reference), [Google veri toplama ve paylaşım tanımları](https://support.google.com/googleplay/android-developer/answer/10787469). Hassas IP/token günlüklerini yerel dosyaya çıkarmadık. IP'yi uygulamada konuma çevirmiyoruz; GPS/konum izni veya reklam profillemesi yok. Sonradan farklı SDK, otomatik çalışma senkronizasyonu veya konum işleme eklenirse beyan yeniden değerlendirilmelidir.

| Akış | Nerede / neden | Beyana etkisi |
|---|---|---|
| Çalışma geçmişi, cevaplar, favoriler, Mozaik puanları, tercihler | Cihazda; otomatik sunucu aktarımı yok | Cihaz dışına çıkmayan kayıtlar tek başına toplama sayılmaz |
| Satın alma belirteci, ürün ve satın alma durumu | HTTPS ile Supabase doğrulaması ve Google Play API; işlevsellik, dolandırıcılık önleme | Finansal bilgiler → satın alma geçmişi; isteğe bağlı satın alma/geri yükleme akışında toplanıyor |
| Belirtecin özeti, erişim ve iade durumu, tarihler | Sunucu veritabanında; hak doğrulama ve iptal uygulama | Yalnız geçici işleniyor seçilmemeli; kalıcı doğrulama kaydı var |
| IP/istek/hata altyapı günlükleri | Supabase/Google altyapısında oluşabilir | Log ayarları ve içerikleri kontrol edilmeli; cihaz/diğer kimlik veya tanılama verisi kapsamı gerçek yapılandırmaya göre değerlendirilmeli |
| Kullanıcının dışa aktardığı çalışma yedeği | Kullanıcının seçtiği dosya/bulut konumu; şifresiz | Kullanıcının başlattığı aktarım; yayıncıya otomatik çalışma senkronizasyonu değil |
| Destek e-postası | Kullanıcı destek adresine yazarsa e-posta sağlayıcısında | Talep ve gönüllü gönderilen bilgiler destek amacıyla işlenir; uygulama Google hesap e-postasını almıyor |

## Formu doldururken

- Satın alma doğrulama verisi cihazdan çıktığı için veri toplama sorusuna yalnız yerel çalışma kayıtlarını düşünerek “hayır” denmez.
- Finansal bilgiler/satın alma geçmişi için **işlevsellik** ve **sahtekârlığı önleme, güvenlik ve uyumluluk** amaçlarını değerlendirin. Reklam veya kişiselleştirilmiş reklam amacı yok.
- Aktarım TLS/HTTPS ile; manifest açık HTTP trafiğini kapatır.
- Google/Supabase'e aktarım var. Google'ın “paylaşım” tanımı ve hizmet sağlayıcı istisnası bakımından gerçek sözleşme/işleme rolünü değerlendirin; “başka tarafa hiç gönderilmiyor” demeyin.
- Uygulama hesabı oluşturma yok. Satın alma Google Play hesabına bağlı; bu, uygulamaya özel hesap açılması değil.
- Silme talepleri için destek e-postası politikanın içinde. Dış yedeklerin kullanıcı tarafından ayrıca silinmesi ve Google işlem kayıtlarının ayrı yönetilmesi açıkça belirtilir.
- Yaş, isim, kimlik, telefon, kart numarası, hassas konum veya kişiler uygulama kodunda istenmez. Altyapı günlüğündeki IP'nin otomatik olarak hassas konum toplama anlamına geldiği varsayılmamalı; gerçek işleme amacına göre beyan gerekir.
- Reklam/analitik yok ifadesi şu anki sürüm içindir; gelecekte SDK eklenirse beyanı güncelleyin.

## Gizlilik politikasını alan adı olmadan yayımlama

1. `node scripts/export-privacy.mjs` çalıştır. Uygulamanın kullandığı aynı metinden `.local/store/privacy/index.html` üretilir.
2. Bu tek dosyayı ücretsiz bir statik barındırmada herkese açık HTTPS olarak yayımla. Özel alan adı satın almak gerekmez. Anahtarlar, `.local` klasörünün tamamı, kaynak depo veya soru bankasını yükleme; **yalnız bu index.html** dosyası yeterli.
3. Telefonda gizli sekmeden aç: giriş istememeli, metin okunmalı, yayıncı/uygulama adı ve destek adresi görünmeli. Paylaşım izni isteyen bulut dosyası veya indirilebilir PDF yerine normal web sayfası kullan.
4. Son HTTPS adresini Play Console → Uygulama içeriği → Gizlilik politikası alanına yaz.
5. Uygulama metni değişirse export ve web yayımını birlikte güncelle.

18 Ekim devam çalışmasında politika Sites üzerinden herkese açık yayımlandı:
https://serena-kaymakam-gizlilik.greenrhea513.chatgpt.site/

Oturumsuz HTTPS isteğinde 200 yanıtı ve HTML içerik doğrulandı. Play Console'a girilecek adres budur. Site kaynağı `sites/kaymakam-privacy`, kimliği `.openai/hosting.json` içinde korunur. Yenileme için `node scripts/export-privacy.mjs --site` aynı uygulama metninden Site HTML'sini üretir; ardından aynı Site kimliğiyle yayımlanır.

Birincil kaynaklar: [Google Play Veri güvenliği açıklamaları](https://support.google.com/googleplay/android-developer/answer/10787469), [kullanıcı verisi ve gizlilik politikası](https://support.google.com/googleplay/android-developer/answer/10144311).
