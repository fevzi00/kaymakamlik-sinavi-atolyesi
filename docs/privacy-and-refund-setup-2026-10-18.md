# Gizlilik yayını ve saatlik iade kontrolü

0.1.7+8 sonrasında yapılan sunucu/web çalışması. Yeni AAB üretilmedi veya telefona kurulmadı; onaylı soru bankası ve mobil uygulama kodu değişmedi.

## Gizlilik sayfası tamamlandı

- Canlı, herkese açık ve girişsiz HTTPS: https://serena-kaymakam-gizlilik.greenrhea513.chatgpt.site/
- Sites projesi: `appgprj_6ad4af9607ac81919856ff6139907cfb`.
- Kaydedilen v1: `appgprj_6ad4af9607ac81919856ff6139907cfb~appgver_bd43d5dc5b6c81918c65f3ac0aa9d9d4`.
- Yayın: `appgdep_6ad4b23378248191a258c19753870583`, durum `succeeded`.
- Kaynak commit: `e1c792439b1fb1d8e3ac274227be1dc2dcd773d3`.
- Kaynak klasörü: `sites/kaymakam-privacy`; Site kimliğini tekrar oluşturmadan koruyun.
- Kaynak ve arşiv yalnız gizlilik sayfasını içeriyor; soru bankası veya servis anahtarı yok. Uygulamanın paketindeki mevcut gizlilik metniyle aynı içerik.
- Oturumsuz HTTP kontrolü: 200, `text/html`, yayıncı ve destek bilgileri doğru. Tarayıcıda metin ve sayfa düzeni incelendi.
- Sites'ın oluşturduğu, yalnız bu Site deposuna ait geçici kimliğin resmî yardımcıya aktarımı kullanıcı tarafından ayrıca onaylandı. Kaynak kimliği dosyaya yazılmadı.
- Windows yardımcıları için Git Bash PATH'e öne alındı ve GNU tar'da `TAR_OPTIONS=--force-local` kullanıldı. WSL kurulmadı.

## Saatlik iade kontrolü kuruldu

- Yalnız Supabase `hblatgplacvdaaokxiwr` hedeflendi. Eski ödeme/inceleme kayıtları silinmedi.
- Anahtar Vault içinde üretildi; Edge Function yalnız sunucuya açık özeti doğruluyor. `PLAY_RECONCILE_SECRET` isimli ayrı Edge secret'ı gerekmiyor.
- Tek aktif iş: `kaymakam-play-reconcile-hourly`, `17 * * * *` (her saat 17. dakika).
- Final çağrı: `public.run_play_reconciliation()` → sabit HTTPS `play-reconcile` → Google Play Voided Purchases → iade özeti ve son başarı zamanı.
- İlk pg_net yönteminde kuyruğun PUBLIC izni eklenti sahibi tarafından verildiği için postgres rolüyle REVOKE etkili olmadı. Anahtarı kuyrukta tutmayan doğrudan `http` eklentisine geçildi. Kuyruk izinlerinin kapatıldığı iddia edilmiyor; final iş bu kuyruğu kullanmıyor.
- Doğrudan kontrol sonucu: `status:complete`, `processed:0`; son başarı güncel. “0” iade taramasının sonuç sayısıdır, toplam satın alım veya soru sayısı değildir.
- Görevi çalıştırma yetkisi anon/authenticated rollerine kapalı; tek aktif iş ve kuyruk kullanmaması doğrulandı. TLS sertifika kontrolü kapatılmadı.
- Yerel doğrulama: 27 Node testi, 17 SQL entegrasyon testi geçti; Deno tip kontrolü temiz. Mobil kod değişmediği için önceki 142 Flutter testi tekrar çalıştırılmadı.
- Eski kuyruk denemesinin anahtarı, kullanıcının açık onayıyla `scripts/rotate-play-reconciliation-key.sql` üzerinden Vault içinde yenilendi. Aynı işlem eski anahtar özetinin artık doğrulanmadığını denetledi; yeni anahtar ekrana veya yerel dosyaya yazılmadı. Sonraki doğrudan HTTPS kontrolü de yeni anahtarla çalıştırıldı.

## Kalan dış adımlar

1. Canlı gizlilik adresini Play Console → Uygulama içeriği → Gizlilik politikası alanına kaydetmek. Bu alana bizim tarafımızdan yazılmadı.
2. Google Cloud authenticated Pub/Sub/RTDN hattını kurmak. Mevcut tarayıcı oturumu Google giriş ekranında olduğundan Cloud proje kimliği ve yapılandırmasına erişilemiyor. Şifre veya JSON anahtarını sohbete göndermek gerekmez.
3. `docs/play-live-activation.md` RTDN adımları ve gerçek test mesajının 204 teslimi; işletim hata alarmı henüz bağlanmadı.
4. Play Console veri güvenliği ve mağaza beyanları; son paketle cihazda satın alma/geri yükleme/iade kabul testleri. Gerçek satış bayrağı hâlâ kapalı.

Son durum belgesi olarak bu dosya, `release-readiness-0.1.7.md` içindeki daha önce tamamlanmamış gizlilik/saatlik kontrol maddelerini günceller. Üretim yayını yapılmadı.
