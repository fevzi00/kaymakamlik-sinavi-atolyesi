# Soru kontrolü — kısa kullanım rehberi

12 Ekim 2026: panelin varsayılan giriş ekranı **Soru kontrolü**. Yerel adres: http://localhost:5173/. Sayfa ekrana sığar; karar düğmeleri ve not alanı hep görünür. Uzun soru, kaynak veya düzenleme alanı kendi panelinde kaydırılır.

1. Gerekiyorsa **Eksik paketleri ekle** ile hazırlanmış içerikleri yükle. Mevcut paketler, silinen sorular, arşivler ve onaylar sıfırlanmaz. Bu düğme soru onaylamaz.
2. **Ders → konu/paket → mod** filtrelerini seç. Durum başlangıçta **Onay bekleyenler**. Soruyu, işaretlenmiş doğru cevabı, açıklamayı ve ilgili kaynak kesitini aynı sayfada incele.
3. **Resmî kaynağı aç**: dayanak madde/bölüm, tarih, koşul ve sayısal hesabı asıl belgeyle karşılaştır. Paketteki metin editoryal özet olabilir; kaynağa erişim tarihi senin kontrol tarihin değildir.
4. Uygunsa **Onayla**: tek tıkla kaydeder ve sıradakine geçer. Kutucuk yoktur. Düzeltme gerekiyorsa not yazıp **Düzenlenmesi için gönder** seç: notuyla birlikte yerel düzenleme kuyruğuna alınır, dışarıya mesaj gönderilmez. **Durum → Düzenleme bekliyor** ile bu soruları bulabilirsin. Soruyu istemiyorsan **Sil**; listeden ve yayın seçiminden çıkarılır. **Son silmeyi geri al** veya gelişmiş editörde **Arşivdekiler → Arşivden çıkar** ile geri getirilebilir. Eski silinme notları otomatik silme talimatı sayılmaz.

**En kısa kalite ölçütü:** Kaynak doğru mu? Tek doğru cevap var mı? Açıklama yeterli mi? Dil ve seviye uygun mu? Kart/hatırlama modunda seçenek kontrolü yerine yanıtın yeterli ve ipucunun uygun olup olmadığını değerlendir.

## Düzenleme ve eski paket

Sağdaki **Soruyu / cevabı düzenle** sekmesinde soru, seçenek, doğru cevap, açıklama, seviye, mod, kazanım ve kaynak bilgilerini değiştir. Değişiklikleri **Onayla** ile aynı anda kaydedip onaylayabilirsin. **Düzenlemeyi / notu kaydet** ile yalnız kaydedersen, metin değişikliği önceki onayı kaldırır; yalnız not değişikliği mevcut kararı korur. Başka bir sekme kaydı değiştirmişse üzerine yazılmaz; yedek alıp yenile. Filtreler ve kaldığın soru aynı sekmede hatırlanır.

İlk Anayasa paketindeki bazı çoktan seçmeli kayıtlar dört seçeneklidir. Kontrol ekranı beş seçenek olmadan bu soruları onaylamaz. **Hazır beş seçenekli dil revizyonunu kullan** düğmesi, önceden yazılmış alternatif metni aynı kayda getirir; yeni soru eklemez. Bu bir öneridir: inceleyip onayla veya yalnız kaydet. İstersen seçenekleri kendin düzenle. Ayrı 40 revizyon kaydı varsayılan kuyruğa alınmaz; aynı sorunun iki sürümü birlikte onaylanmasın diye.

## Saklama ve yayın sınırı

**Yayına hazır**, senin editör onayındır; `approved` durumuyla yerel kütüphaneye kaydedilir. Bu işlem mobil uygulamaya veya mağazaya yayın yapmaz. Not ve onay zamanı kaydedilir. Önceki onaylar, düzenlemeler, notlar ve eski kontrol kayıtları korunur; yeni onaylar dört kutu işaretlenmiş gibi kayıt üretmez. Eksik cevap, yanlış seçenek sayısı gibi teknik hatalar onayı engellemeye devam eder.

**Her oturum sonunda kütüphane yedeği indir.** Hep aynı tarayıcı ve `localhost:5173` adresini kullan. `127.0.0.1`, başka port veya gizli pencere farklı depolama alanıdır. Tarayıcı verilerini silmek içerikleri kaybettirebilir. Yerel depolama hatasında veya sekme çatışmasında kayıt başarıyla tamamlanmış gibi gösterilmez.
