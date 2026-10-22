# Yerel çalışma yedeği

Uygulamanın üst çubuğundaki üç nokta → Verilerim ve yedekleme.
Android sistem dosya kaydetme penceresini, masaüstü dosya seçicisini kullanır.
iOS dışa aktarma henüz uygulanmadı; bu platformda kaydetme düğmesi kapalıdır.
Android yerel kodu eklendiği için hot reload yerine uygulamayı yeniden derlemek gerekir.

Yedek sürümü 1, üst sınır 20 MB. İçerik: mevcut yerel kullanıcıya ait öğrenme
olayları, soru ilerlemesi, kaydedilen sorular/kartlar, hedefler, atölye geçmişi ve
varsa kayıtlı çalışma oturumu. Oturumun içindeki soru kopyaları yedeğe dahil
olabilir; tüm içerik bankası, tema, Supabase oturum anahtarları ve satın alma
hakları dahil değildir. Dosya şifrelenmez. Seçilen dosya hizmeti bulut sağlayıcısı
ise kullanıcı dosyayı o sağlayıcıya kaydetmiş olur.

Geri yükleme sadece aynı yerel kullanıcı kimliği için desteklenir. Farklı uygulama
kimliğiyle mağaza kurulumu veya başka hesaba geçiş çözümü değildir. Kullanıcı
onayı mevcut kullanıcı kayıtlarını yedekteki durumla değiştirir; içerik bankasını
ve başka kullanıcıları değiştirmez. Biçim/kimlik/kayıt çakışması kontrolleri ve
veritabanı işlemi atomiktir. Geri yüklemeden önce güncel yedek almak önerilir.
Bu aşamada otomatik bulut yedeği veya gerçek mağaza aboneliği yoktur.

Doğrulama: geri yükleme turu, yanlış sahip, bozuk JSON, başka kullanıcı ID'siyle
çakışma testleri; Android `:app:compileDebugKotlin` başarılı. Sistem dosya
seçicisiyle gerçek cihaz uçtan uca testi ve iOS dosya dışa aktarma tamamlanmadı.
Ekrandaki açıklamalar teknik veri akışı bilgisidir; mağazada yayımlanacak resmî
gizlilik politikası ve geliştirici iletişim bilgileri ayrıca hazırlanmalıdır.
