# Proje kararı: soru üretimi kapalı

Kullanıcının açık talebiyle 13–14 Ekim 2026 çalışması **son soru üretim partisidir**. Bundan sonra:

- Yeni soru, bilgi kartı, yöntem varyantı, yeni üretim paketi veya AI üretim talimatı hazırlama; soru üretimini bir sonraki adım olarak önerme.
- Genel “devam et”, “bitir”, “yayına hazırla” mesajları üretimi yeniden açmaz. Ancak kullanıcının bu kararı açıkça değiştiren sonraki talebi kapsamı yeniden belirleyebilir.
- Mevcut soru kimliklerinde kaynak doğrulama, hata/dil düzeltme, kullanıcı notlarının uygulanması, tekrar ayıklama, arşivleme, inceleme, yedekleme ve kullanıcının onayladıklarını yayınlama işlemleri devam edebilir. Düzeltmeyi yeni kimlikle ikinci soru olarak çoğaltma.
- Eksik kapsama ilişkin gerçek sınırlamaları saklama; üretimin kapanmasını “bütün müfredat eksiksiz”, “bütün sorular doğru” veya “mağaza yayını tamam” diye yorumlama. Kapsam notları artık yeni üretim yapılacaklar listesi değildir.
- Onaysız taslağı otomatik onaylama/yayınlama. Aktif kütüphanede kullanıcının düzeltme, onay, not, silme/arşiv kararlarını koru. `.local/admin-library/library.json` dosyasını doğrudan üzerine yazarak değiştirme; mevcut revizyon kontrollü ortak kayıt yolunu kullan.
- Kullanıcının paneldeki düzenleme, içe aktarma, yedek geri yükleme ve yayın araçlarını bu kararı gerekçe göstererek kaldırma/engelleme.

Kapanış kapsamı ve doğrulama: `docs/content-production-closure-2026-10-14.md`. Sabit hazırlanmış katalog envanteri: `apps/admin/src/content/productionClosure.ts`. Diğer üretim planları/yol haritaları tarihsel belgelerdir; bu karar önceliklidir.
