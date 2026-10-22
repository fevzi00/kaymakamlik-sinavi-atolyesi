# İçerik atölyesi — kararlar ve mevcut durum

## Son durum: çok konulu kütüphane

Tek-alt-konu sınırlaması kaldırıldı. Ders/konu/alt konu ağacı, ayrı çalışma kayıtları, ortak kaynaklar ve isimli bölümler, çoklu kaynak bağlantıları, toplu filtreler, karşılaştırma/arşiv ve onaylı kalıcı silme eklendi. Eski kayıtlar korunarak taşınır. Ayrıntılı kullanım, yedek biçimleri ve sınırlar için [kütüphane rehberi](library-guide.md) geçerlidir; aşağıdaki tek çalışma alanı ve kütüphane henüz yok ifadeleri önceki sürümün tarihsel notlarıdır.

## Mobil raporların admin panelinde incelenmesi

Genel bakış ekranında “Pilot inceleme kutusu” eklendi. Mobil `pilot-review-v1` JSON raporu yapıştırılır veya dosyadan seçilir; doğrulama ve kaydetme ayrı kullanıcı işlemidir. 512 KB, 25 inceleme ve 2000 karakter not sınırı; bilinen sürüm, soru kimliği, madde, etiket ve benzersiz kayıt doğrulamaları uygulanır. Rapor aktarımı hiçbir taslağı, onayı veya kaynak kontrol tarihini değiştirmez.

Son rapor tarayıcı localStorage alanında, atölye yedeğinden ayrı tutulur. Yeni raporla değiştirme açık onay ister ve önceki rapor için indirme başlatır. Depolama hatası başarısız aktarım olarak gösterilir. Ham rapor ayrıca indirilebilir; bozuk önceki kayıt otomatik silinmez. Arama ve hata etiketi/eşleşmeyen filtreleri vardır.

Mobil soru kimliği + metin + tür + beklenen yanıt + madde, ortak pilot JSON'u ile karşılaştırılır. Eşleşmeyen rapor satırı görüntülenir ama taslak açma bağlantısı sunulmaz. Mevcut çalışma alanında aynı tür/metin/yanıta sahip taslaklar ayrı düğmelerle açılır; birden fazla eşleşmede kullanıcı seçim yapar. Bu aday eşleştirmesi aynı kaynak/seçenekler garantisi değildir. İnceleme raporunda seçenek ve açıklama sürümü olmadığından bunların değişiklikleri ayrıca manuel kontrol edilmelidir. Otomatik düzeltme, uzaktan mobil güncelleme ve çok raporlu arşiv bu dilime dahil değildir.

## Kalıcı mobil inceleme notları

Pilot hata etiketleri, notlar ve kaldığı soru `SharedPreferences` içinde yalnızca cihazdaki editoryal alana kaydedilir (`editorial.pilot.constitution-v1.reviews`). Öğrenme veritabanına veya buluta yazılmaz. Ekran her açılışta kayıtları okur. Hızlı düzenlemeler anlık JSON kopyalarıyla sıralı yazılır; çıkış son kaydı bekler. Hata durumunda yeniden deneme ve raporu kopyalama sunulur. Uygulama verileri kaldırılırsa notlar kaybolur; ayrıca rapor yedeği almak gerekir. Bu bir kullanıcı hesabına bağlı bulut kaydı değildir.

Kayıtlar tüm pilot sorularının kimlik/metin/yanıt/seçenek/dayanak imzasıyla eşlenir. Bozuk veya farklı içeriğe ait kayıt, yeni sorulara sessizce bağlanmaz ve üzerine otomatik yazılmaz; yükleme hata verir. Hata ekranında ham kaydı panoya kurtarma ve açık onayla yalnız pilot notlarını kalıcı silme seçenekleri vardır. Soru yanıtlama denemeleri kalıcı değildir; yalnız editoryal notlar/etiketler ve konum korunur. Aşağıdaki geçici notlarla ilgili eski açıklamalar bu güncellemeyle geçersizdir.

## Mobil asset paketleme düzeltmesi

Önceki `../admin/src/pilot/constitution.json` asset yolu Flutter testlerinde okunmasına rağmen Android APK'sında bulunmuyordu; kullanıcıdaki yükleme hatasının nedeni bu eksik paketlemeydi. Tek kaynak dosyası artık `packages/pilot_content/assets/constitution.json`; Flutter bunu `packages/pilot_content/assets/constitution.json` asset anahtarıyla, admin ise ortak JSON importuyla kullanır. Kopya dosya yoktur. Eski yolları anlatan aşağıdaki tarihsel notlar bu değişiklikle güncellenmiştir.

Android debug derlemesinden sonra `powershell -File scripts/check-pilot-apk.ps1` komutu asset'in APK içindeki varlığını, 25 soru içerdiğini ve ortak kaynakla aynı olduğunu kontrol eder. Testlerin dosyayı yerel sistemden okuması tek başına paketleme kanıtı sayılmaz. Pilot yükleme hataları artık debug logunda asıl istisnayı içerir.

## Çalışma tercihi ve mobil pilot

Kullanıcı yeniden isteyene kadar ürün tercihleri için soru sorulmayacak; önerilen varsayılanlarla devam edilecek. Güvenlik/izin gerektiren durumlarda bu tercih yetki kapsamını genişletmez.

38C önceliği mobil testtir. 39A/40A/41A: konu ağacı, çoklu kaynak ilişkisi, isimlendirilmiş kaynak bölümleri. 42B: soru taşıma yok. 43A: tekrarları yan yana karşılaştırıp tutma/arşivleme. 44B: kaldırma açık onayla kalıcı. 45A: kapsamlı filtreler/toplu işlemler. 46A: konu bazlı kayıt ve kaldığı konuya dönüş. 47A: mevcut sıcak tasarım. Kütüphane geliştirmesinde 43A arşiv ve 44B kalıcı kaldırma ayrı işlemler olarak ele alınacak.

Mobil pilot, önerilen 48A/49A/50A yönünde: yalnız debug sürümünde ana ekrandan açılan bağımsız test ekranı. Admin JSON dosyası Flutter asset olarak aynı kaynaktan okunur; kopya içerik dosyası yok. Asset release paketine de dahil olabilir, ancak giriş ve ekran `kDebugMode` ile kapalıdır. İçerik gizli değildir; yayın deposuna eklenmez.

Pilot ekranında hiçbir ExamDatabase/ProgressRepository/SyncService bağımlılığı yoktur; yanıtlar günlük hedef veya öğrenme olaylarına yazılmaz. Gerçek mobil soru widget'ları kullanılır. Notlar ve hata etiketleri ekran belleğinde tutulur, uygulama kapanırsa kaybolur. Geri çıkışta kayıp uyarısı vardır. JSON raporu seçilebilir metin veya pano üzerinden dışa aktarılır; otomatik dosya kaydı/paylaşım ve admin rapor içe aktarımı henüz yok. Soruya dönüş cevap denemesini sıfırlar, inceleme notunu korur. İlk yüklemede asset hatası görülürse hot reload yerine tam yeniden başlatma gerekir.

## Kullanıcının seçtiği yol

- İlk sınav Kaymakamlık; pilot Anayasa Hukuku / temel ilkeler / Anayasanın temel ilkeleri. İleride YÖKDİL ve diğer sınavlar için ortak yapı.
- Tek yönetici, ileride ekip; ders → konu → alt konu hiyerarşisi.
- Öncelikle kullanıcının onayladığı resmî mevzuat kaynakları. PDF ve yapıştırılmış metin; taranmış PDF için OCR.
- Kaynaktan kısa özet, kavramlar ve egzersizler. İlk üretim: 10 çoktan seçmeli, 5 doğru/yanlış, 5 boşluk doldurma, 5 bilgi kartı.
- Üretilecek bölüm, tür ve adedi kullanıcı seçer. Ücretli AI API kullanılmayacak. Birden fazla ücretsiz AI aracı elle kullanılabilir. Önce panel ve üretim akışı, bağlantılar daha sonra.
- Taslak → kullanıcı incelemesi/onayı → manuel paket/yayın. İlk aşamada harici uzman şartı yok. Başlangıç soru bankası yok.
- Tablo üzerinden düzenleme ve toplu onay. Doğru yanıt açıklaması beklenir; yanlış seçenek açıklaması isteğe bağlıdır.
- Kaynak adı/konumu ve mevzuat kontrol tarihi beklenir. Eksikler uyarıdır; kullanıcı yine de onaylayabilir (29B).
- Bağımsız ve bilgiye bağlı sorular hedefleniyor. Son editoryal sürüm; detaylı revizyon geçmişi yok. Teknik yayın sürümleri ayrı.
- Ücretsiz/premium erişim konu veya paket seviyesinde. İnteraktif mobil önizleme; ferah formlar; ana sayfada iş özeti.
- Yayın öncesi ders, tür, adet ve ücretsiz/premium dağılımı; sonrasında elle yayın.

Son yanıt: 25A, 26A, 27A, **28D ücretsiz araçlar**, 29B, 30A, 31B, 32A.

Sonraki kararlar: **33A** önce gerçek kaynakla 25 soruluk pilot; **34A** ajan resmî kaynakları araştırır, kullanıcı onaylar; **35A** ücretsiz AI araçları için ortak kopyalanabilir talimat; **36A** tekrar eden sorularda yalnızca uyarı, karar kullanıcıda. Kaynak onayı henüz verilmedi.

Güncelleme: **37A ile kaynak adayları ve 1–11. madde kapsamı kullanıcı tarafından onaylandı.** Kaynak seçimi onayı, soru onayı veya güncellik teyidi değildir.

### 37A pilot teslimi

8 Ekim 2026'da AYM HTML sayfasının tam metnine doğrudan HTTPS isteğiyle erişildi; 1–11. maddeler ve değişiklik notları okundu. Mevzuat PDF isteği hem web erişiminde zaman aşımı hem doğrudan bağlantıda ECONNRESET verdi. Bu nedenle iki kaynaklı doğrulama tamamlanmış sayılmıyor. Kaynak kontrol tarihi bilerek boş bırakıldı; soru kaynak konumlarında AYM okuma tarihi ve bekleyen çapraz kontrol ayrı belirtiliyor.

`apps/admin/src/pilot/constitution.json`: 10 çoktan seçmeli, 5 doğru/yanlış, 5 boşluk doldurma, 5 bilgi kartı; kısa özet ve 9 kavram. Sorular özgün eğitim taslaklarıdır, geçmiş sınav sorusu değildir. Her soru madde referansı taşır. Pilot cevaplar AYM metnine karşı editoryal olarak kontrol edildi; otomatik testler yalnızca biçim/adet/referans ve onaysız aktarımı doğrular, hukuki doğruluğu kanıtlamaz.

Genel bakıştaki pilot kartı bir v1 atölye yedeği indirir. Yedekleme bölümünden kullanıcı önizleyip geri yükler; mevcut alan otomatik değiştirilmez. Hepsi `draft` durumundadır. Yeni AI talimatı üretirken yanlışlıkla kaynak yerine açıklama kullanılmasın diye tam kaynak metni alanı boş bırakıldı; kullanıcı doğrulanmış metni eklemelidir. Yayın veya mobil senkronizasyon yapılmadı.

### Pilot kaynak önerisi (onay bekliyor)

- Ana aday: [Anayasa Mahkemesi — Anayasa](https://www.anayasa.gov.tr/tr/mevzuat/anayasa/).
- Çapraz kontrol adayı: [Mevzuat Bilgi Sistemi — 2709](https://www.mevzuat.gov.tr/MevzuatMetin/1.5.2709.pdf).
- Önerilen kapsam: Genel Esaslar, 1–11. maddeler; 10 çoktan seçmeli, 5 doğru/yanlış, 5 boşluk doldurma, 5 bilgi kartı ve kısa özet/kavramlar.
- Araştırma: 8 Ekim 2026. AYM sayfası resmî arama sonuçlarında bulundu; doğrudan sayfa isteği 502, Mevzuat PDF isteği zaman aşımı verdi. Bu tarih tamamlanmış mevzuat doğrulaması değildir. Tam metin erişilip kontrol edilmeden sorular üretilmeyecek; panelin kaynak kontrol tarihi otomatik doldurulmadı.
- Kullanıcı onayından sonra kaynak metni erişimi/doğrulaması tamamlanıp pilot taslaklar hazırlanacak; soru açıklamaları ilgili maddeyi belirtecek. Otomatik yayın yok.

### Tekrar uyarısı

Aynı türdeki soru metinleri Unicode NFC, Türkçe küçük harf ve ardışık boşluk normalizasyonuyla gruplanır. Boş metinler sayılmaz. Farklı cevaplar da aynı metin grubunda uyarılır; anlamsal benzerlik denetimi yapılmaz. Gruplar içerik masasında ve paket ekranında, her kaydı inceleme düğmesiyle gösterilir. Toplu onay uyarı sayısına ve dışa aktarılan pakete dahil edilir. Hiçbir soru otomatik atlanmaz/silinmez; tüm içe aktarımlar taslak olarak korunur.

## Bu geliştirmede tamamlanan dilim

Yeni giriş ekranı yerel İçerik Atölyesi. Kaynak metni, sınırlı sayfa aralığıyla PDF metin çıkarımı ve taranan sayfalarda Türkçe/İngilizce Tesseract OCR; ücretsiz AI aracına kopyalanabilir üretim talimatı; JSON taslak içe aktarımı; tablo seçimleri, soru düzenleme, uyarıyla toplu onay; dört tipte etkileşimli temsili telefon önizlemesi; seçilmiş onaylı içeriklerden inceleme paketi dışa aktarımı.

Yerel veriler IndexedDB içinde tutulur. AI yanıtı kimlik ve onay durumunu belirleyemez. Her içe aktarım yeni kimlikli taslaklar oluşturur; kaynak bilgisi o anda soru üzerine kopyalanır. Soru düzenlenince onayı kaldırılır. Hatalı JSON kısmen içe aktarılmaz. Kaynak veya AI yanıtı HTML olarak çalıştırılmaz.

### Yedekleme ve kurtarma

Genel bakış ekranında zaman damgalı JSON yedeği indirilir. Yedek dosyası seçildiğinde 20 MB sınırı, şema sürümü, alan türleri, durumlar ve benzersiz soru kimlikleri doğrulanır; soruların eksik olması önceki karara uygun olarak onaya engel değildir. Önizleme ve açık onay olmadan çalışma değiştirilmez. Geri yükleme sırasında mevcut çalışma indirilir ve aynı IndexedDB işlemi içinde `before-restore` kurtarma kopyasına alınır. “Önceki çalışmayı kurtar” bu kopyayı önizler; geri alma da onay gerektirir. Bu, bir adet kurtarma noktasıdır, revizyon geçmişi değildir.

Kaydedilmemiş değişiklik, kayıt hatası, aktarılmamış AI yanıtı veya süren PDF işlemi varken tarayıcıdan çıkış uyarısı bulunur (tarayıcı desteği/etkileşim kurallarına bağlıdır). Kayıt hatasında tekrar denenebilir. Geri yükleme kayıt/PDF işlemi sırasında ve aktarılmamış AI yanıtı varken kapalıdır. Yerel veriler açılışta da doğrulanır; bozuk kayıt otomatik boş veriyle değiştirilmez. Aynı alanın birden fazla tarayıcı sekmesinde eşzamanlı düzenlenmesi henüz desteklenmez.

PDF dosyası sunucuya yüklenmez. OCR motor/dil dosyaları ilk kullanımda internetten gelir; bunların çevrimdışı hazır bulunması garanti değildir. En fazla 50 MB PDF, işlem başına 20 sayfa. Kullanıcı sayfa sırasını ve OCR doğruluğunu kontrol etmelidir.

## Çalıştırma ve test

`apps/admin` içinde:

```powershell
npm.cmd install
npm.cmd run dev
npm.cmd test
npm.cmd run build
```

Bu değişiklik mobil Flutter uygulamasında yeni ekran oluşturmaz; web yönetim panelindedir.

## Açık sınırlar / sonraki çalışma

- Atölye tek alt konu çalışma alanıdır; birden fazla kaynak/kurs kütüphanesi ve bağımsız bilgi nesnesi bağlantıları henüz yok.
- Yerel çalışma alanı hesap korumalı bulut deposu değildir. Tarayıcı profilini paylaşan kişiler verilere erişebilir. Yedekleri düzenli indir; profil/saha verilerini silmek yerel verileri kaldırır.
- İçe aktarılan yeni özet/kavramlar önceki notların yerini alır, sorular sona eklenir. Metinsel tekrar uyarısı var; anlamsal benzerlik denetimi henüz yok.
- İnceleme paketi `editorial-review-package-v1` biçimindedir; **mobil snapshot değildir ve indirmek yayınlamak değildir**. Bulut yayın yetkileri, seçilmiş içerikleri atomik yayımlama, sınava göre manifest seçimi, kaynak/konu şemasının backend ile eşlenmesi ayrı geliştirme gerektirir.
- Premium etiketi yalnızca editoryal metadata; ödeme veya erişim kontrolü sağlamaz.
- Eski bulut paneli erişilebilir tutuldu. Eski publish RPC / Edge Function akışı üretim güvenliğinde değildir; bu atölyenin yerel onaylarıyla bağlantısı yoktur. Önce rol kontrollü ve hata durumunda görünür yayın üretmeyen yeni akış kurulmalıdır.
- OCR/PDF akışı derlendi fakat gerçek bir taranmış kaynak dosyasıyla uçtan uca doğrulanmadı. İlk gerçek kaynakla kontrol edilmeli.
- Formlar ve temsili önizleme için gerçek tarayıcı görsel/erişilebilirlik testi ayrıca yapılmalı.

Yol haritası: gerçek kaynakla pilot → çok kaynak/konu kalıcı kütüphane → güvenli bulut editör deposu ve elle yayın → mobil içerik senkronizasyonu → gerçek abonelik/erişim kontrolü. Büyük ürün kararları için önce kullanıcıya seçenekler sorulacak.
