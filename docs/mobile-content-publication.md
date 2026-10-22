# Onaylı içerikleri telefona aktarma

**13 Ekim 2026 gerçek yayın:** Kullanıcının onayladığı **1129 kayıt**, aynı yayıncının **2. sürüm** paketi olarak hazırlandı ve uygulamaya gömüldü. Güncel uygulama ilk açılışta atomik olarak yükler; elle dosya seçmek gerekmez. Daha yeni elle yüklenmiş sürüm geriye düşürülmez. [Sayım, yedek ve yükleme kaydı](content-release-2026-10-13.md). 53 arşiv kaydı pakete alınmadı.

12 Ekim 2026: İlk **yerel, sürümlü admin → mobil aktarım hattı** tamamlandı. Bu işlem Store'a veya buluta yayın yapmaz; internet ve ücretli AI API gerektirmez. Gerçek içerikler kendiliğinden onaylanmaz veya aktarılmaz.

## Kısa kullanım

1. Aynı tarayıcıda [admin panelini](http://localhost:5173/) aç. Önce **Tüm kütüphaneyi yedekle**. Sorularını **Soru kontrolü** ekranından onayla.
2. Sol menüde **Mobil aktarım** bölümünü aç. Ders / konu aramasıyla filtrele. **Görünen uygun onaylıları seç** veya soruları tek tek seç; altı mod ve ücretsiz/premium sayılarını incele.
3. **Mobil JSON paketini indir**. Kaynak, cevap, seçenek, seviye veya kazanım eksiği varsa ilgili soru engeli listede görünür. İnceleme JSON'u veya kütüphane yedeği bu dosyanın yerine geçmez.
4. Mobil uygulamayı bir kez tamamen durdurup `flutter run` ile yeniden aç; yeni dosya seçici eklendiği için yalnız hot reload yeterli değildir. Android emülatöründe JSON'u cihazın Downloads klasörüne aktar; gerçek telefonda dosyayı telefona kaydet.
5. Uygulamanın üst çubuğundaki **İçerik paketleri** simgesine dokun → **Dosya seç** → indirdiğin JSON. Dosya aktarımı uygun değilse JSON metnini **Panodan al** ile içe alabilirsin.
6. Yeni / güncellenen / çıkarılan soru ve mod sayılarını kontrol et. **Paketi yükle** demeden veritabanı değişmez. Yükleme sonunda yeni içerikler ders havuzlarında görünür.

## Güncellemede dikkat

- Her dosya kendi paketinin **tam seçimini** taşır; yalnız yeni soruları seçmek eski soruları bu paketin aktif havuzundan çıkarır. Kalmasını istediğin eski soruları da seç. Önceki seçimden çıkarılan sayı panelde gösterilir ve indirmeden önce ayrıca sorulur.
- Aynı yerel kütüphane aynı paket kimliğini kullanır; her indirme yeni sürüm oluşturur. Eski sürüm veya aynı sürüm numarasıyla farklı içerik reddedilir. Soruların sabit kimlikleri korunur.
- Diğer paketler ve demo içerikler değişmez. Cevaplar, öğrenme durumu, işaretler, kayıtlı oturumlar ve atölye puanları silinmez. Önceden kaydedilmiş bir oturum, çıkarılmış sorunun eski metnini gösterebilir; yeni oturumlar güncel havuzu kullanır.
- Ücretli içerik bilgisi korunur fakat doğrulanmış abonelik altyapısı bağlanana kadar premium sorular çalışma havuzuna alınmaz. İlk cihaz testinde ücretsiz içerik seç.
- Aktarım hata verirse paket işlemi tamamen geri alınır. Aynı sağlam sürümü yeniden seçmek tekrar soru oluşturmaz; eksik/bozulmuş yerel kopyayı onarabilir.
- `localhost` ve `127.0.0.1` farklı yerel kütüphanelerdir. Tarayıcı/site verilerini temizleme; farklı bilgisayar veya tarayıcıya geçerken kütüphane yedeğini taşı. Yedeği aynı mevcut kütüphaneye geri yüklemek en son yayıncı sürüm kaydını geriye almaz.

## Paket sözleşmesi

`mobile-content-package-v1`: `exam=kaymakam`, `mode=snapshot`, paket kimliği, artan sürüm, UTC üretim tarihi, içerik dizisi ve SHA-256 bütünlük özeti. En fazla 8 MB / 10000 içerik, en az bir içerik. Boş bir paketi bütün soruları silmek için kullanmak desteklenmez.

Her içerik ders / konu / alt konu adları ve kimlikleri, kaynak adı / konumu / kontrol tarihi / soru dayanağı, kazanım, seviye ve erişim bilgisini taşır. Ham kaynak metni, özel editör notları, kontrol kutuları veya kullanıcı verileri taşınmaz. Altı modun özgün içerikleri başka modun havuzuna otomatik karışmaz. Eski etiketsiz demo içeriklerinin davranışı korunur.

| Mod | İçerik türü |
| --- | --- |
| Çoktan seçmeli (`quiz`) | Beş seçenekli `single_choice` |
| Karar Pusulası (`compass`) | Beş seçenekli `single_choice` |
| Doğru / yanlış (`trueFalse`) | Boolean yanıtlı `true_false` |
| Boşluk doldurma (`fillBlank`) | Tek `___`, bir cevap ve üç çeldiricili `fill_blank` |
| Bilgi kartları (`flashcard`) | Ön / arka yüzlü `flashcard` |
| Önce Hatırla (`recall`) | Ön / arka yüzlü `flashcard` |

Konu kimlikleri aktarılır ve oturum kurucusu konu / alt konu filtrelerini destekler; mevcut mobil ders seçici henüz ayrıntılı alt konu tarayıcısı değildir. Kaynak ve konu bilgisi soru geri bildiriminde korunur. Atölyenin bir seviyede açılabilmesi için o seviyede altı modun tamamında içerik gerekir; aktarım sırasında zorluk etiketleri değiştirilmez.

Bütünlük özeti: `checksum` hariç bütün belge; nesne anahtarları her derinlikte sıralanmış, dizileri korunmuş, boşluksuz JSON'un UTF-8 SHA-256 değeri. **İmza veya yayıncı kimlik doğrulaması değildir.** Yalnız kendi panelinden aldığın dosyaları kullan. Mağaza sürümünden önce yerel geliştirme ekranının sınırlandırılması, imzalı sunucu yayını, yetkilendirme ve gerçek satın alma doğrulaması ayrı işlerdir.

`contracts/fixtures/mobile-package-v1.json` yalnız altı modlu otomatik test örneğidir; gerçek yayın veya kullanıcı onayı değildir. Aynı dosya TypeScript dışa aktarıcısı ve Dart içe aktarıcısıyla doğrulanır. Veritabanı v3 → v4 geçişi yalnız yerel paket kayıt tablosunu ekler; eski öğrenme verilerini silmez.
