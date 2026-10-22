# Mağaza inceleme erişimi — 18 Ekim 2026

Kullanıcı bu turda IARC şartlarının kabulünü ve yalnız mağaza inceleme ekibi için hesapsız, ödeme oluşturmayan içerik erişimini açıkça onayladı.

## Uygulama davranışı

- Premium → aşağı kaydır → **İnceleme erişimi** → özel kod → **Erişimi aç**.
- Tüm konu/modlar, Mozaik ve denemelerin mevcut içeriği açılır. Yeni içerik üretilmedi.
- Gerçek/test satın alma makbuzu veya sunucu yetkisi oluşturulmaz; satın alma doğrulaması değişmedi.
- Kod, süreli PIN veya cihaz/coğrafya kontrolü değildir; ayrı kullanıcı hesabı yoktur. Normal arayüzde açıkça adlandırılmış bir giriş vardır; Google'ı tespit eden gizli inceleme davranışı yoktur.
- Uygulamaya ve tercihlere yalnız SHA-256 özeti girer. Ham kod `.local/store/review-access-private.json` dosyasında kalır. Paylaşım yeri yalnız Play Console'un özel inceleme talimatlarıdır; kodu mağaza açıklamasına, kaynak depoya veya testçilere koymayın.
- Kodu bilen kişinin eğitim içeriğini açabileceği kabul edilen sınırdır; ticari erişim kodunu gizli tutun. İptal/döndürme için hash değiştirilmiş yeni sürüm gerekir. Uygulamayı kaldırmak/verilerini temizlemek inceleme erişimini de temizler.
- Etkin erişim Premium ekranında satın alma olmadığı belirtilerek gösterilir; **İnceleme erişimini kapat** ile ücretsiz kapsama dönülür.
- Derleme ayarı yoksa erişim varsayılan olarak kapalıdır. Eski/başka hash'e ait yerel işaret yeni hash ile erişim sağlamaz.

## Hazırlama ve paket

`node scripts/prepare-review-access.mjs` mevcut yerel kodu korur; yoksa 192 bit rastgele kod üretir. Ham kodu yazdırmaz. Derleme betiği yalnız allow-list kontrolünden geçen `.local/store/review-access-public.json` hash ayarını kullanır.

Yeni imzalı test AAB: **0.1.8+9**, SHA-256 `C2DF66FA18A28236D576A4A7DE8716AE3D6E4D1E2EC586F10EAFA6233ED7DB78`.
Paket, manifest, aynı upload sertifikası ve onaylı içerik özeti doğrulandı. İçerik özeti değişmedi: `FA0CF788CA0B9E3F29113CC36A4729231780FD534F68EC9F98B85A721F8BB300`.

145 Flutter testi ve kod analizi geçti; ek arayüz testiyle inceleme test dosyasındaki dört test de geçti. Mağaza görsel export testi normal testlerde isteğe bağlı atlanır.

Play Console'da 9 (0.1.8) yüklemesi doğrulandı; **dahili test taslağı** kaydedildi. Dağıtım veya üretim yayını yapılmadı. Mevcut dahili sürüm 7 (0.1.6) olarak gözlendi; kodlu erişim **9 ve sonraki uygun derlemeler** içindir. Kapalı teste geçerken 9'u seçin; 7'yi bu talimatlarla incelemeye göndermeyin.

Özel İngilizce erişim talimatları Console'da kaydedildi; isteğe bağlı Google/iş ortağı ek cihaz testlerinde kimlik bilgisi kullanımı kapatıldı. Genel kullanıcıya hesap/giriş şartı eklenmedi. Gerçek satış sunucusu bu adımla açılmadı.
