# 13 Ekim 2026 — Kontrol kayıtlarının geri getirilmesi

Kullanıcının 300'den fazla soruyu kontrol ettiği kopya, açık Codex tarayıcısındaki 4. revizyonla aynı değildi. O kopyada 1122 taslak ve sıfır onay vardı; bu gözlem kullanıcının kararlarının kaybolduğunu göstermiyordu.

İndirilenler klasöründe `kutuphane-2026-10-12T20-25-31-449Z.json` bulundu ve uygulamanın `validateLibrary` kontrolünden geçirildi. 446. revizyondaki yedek:

- 1182 toplam kayıt: 368 onaylı, 18 düzenleme talebi, 776 aktif taslak, 20 arşiv.
- `kaymakam-752fe5ca-a5b0-4fc4-8672-edaec3e95873` yayıncısının 1. sürüm aktarım kaydı.
- Aynı klasördeki mobil JSON: 368 içerik, geçerli SHA-256 özeti, aynı yayıncı/sürüm.

Açık tarayıcı kütüphanesi önce `kutuphane-2026-10-13T11-59-02-797Z.json` olarak indirildi. Bu kopyada editör kararı veya yedekte bulunmayan soru yoktu. Doğrulanmış yedek mevcut kütüphane yükleme akışıyla geri getirildi. Önceki kopya ayrıca `library-before-restore` anahtarında korunur. Mobil uygulama tekrar yayımlanmadı, yeni onay üretilmedi.

Panelin ana işleri Soru kontrolü, Mobil aktarım ve Yedekler oldu. Konu/kaynak/üretim araçları kapalı bir menü altında; eski bulut girişine giden yol kaldırıldı. Onaylılar ve düzenleme talepleri üstteki durum düğmelerinden açılır. Varsayılan kontrol kuyruğu yalnız taslakları gösterir. Konum ve filtre artık oturum yerine aynı tarayıcının kalıcı yerel alanında saklanır; başka tarayıcıya otomatik eşitlenmez.

Kütüphane yedeği kararları ve notları içerir. Mobil paket onun yerine geçmez. Güncel çalışmanın sonunda Yedekler bölümünden yeni yedek indir. Site verilerini temizleme.
