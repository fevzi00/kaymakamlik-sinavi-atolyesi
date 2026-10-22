/** A style audit, not a question bank, legal authority or future exam blueprint. */
export const kaymakam2025StyleReference = {
 id: 'kaymakamlik-2-2025-style-review',
 reviewedOn: '2026-10-12',
 examDate: '2025-12-06',
 previewUrl: 'https://www.scribd.com/document/1066081373/6Aralık-2025-Kaymakamlık-Sınavı-Alan-Bilgisi-Cevap-Anahtarı',
 officialAnnouncementUrl: 'https://www.osym.gov.tr/2025kaymakamlik2-sinavi-temel-soru-kitapcigi-ve-cevap-anahtari-yayimlandi',
 officialSamplePdfUrl: 'https://dokuman.osym.gov.tr/pdfdokuman/2025/KYMK-2/int_kitap06122025.pdf',
 inspectedPreviewPages: 86,
 observedDistinctQuestions: 78,
 officialFieldQuestionCount: 78,
 verification: 'partial-official-sample-comparison',
 comparedOfficialQuestions: [15, 20, 32, 40, 43, 45, 68, 71],
 repeatedOrContinuedQuestions: [5, 12, 13, 25, 28, 67, 68],
 // Inferred from the order and subject matter; not official subject labels or quotas.
 inferredSubjectBlocks: [
  { subject: 'Anayasa Hukuku', firstQuestion: 1, lastQuestion: 18 },
  { subject: 'İdare Hukuku', firstQuestion: 19, lastQuestion: 38 },
  { subject: 'Türkiye’nin İdari Yapısı', firstQuestion: 39, lastQuestion: 54 },
  { subject: 'Türkiye’de Mahalli İdareler', firstQuestion: 55, lastQuestion: 66 },
  { subject: 'Ekonomi', firstQuestion: 67, lastQuestion: 78 },
 ],
 limitation: 'Görsel dil/yapı incelemesi tamamlandı; tüm yanıtların hukuki ve matematiksel doğruluğu ayrıca doğrulanmadı. Bu üçüncü taraf yüklemesinin tamamı ÖSYM tarafından doğrulanmış sayılmaz.',
} as const;

/** Our editorial recommendations inferred from the review; no original questions/options. */
export const kaymakam2025StyleRules = `2025 ALAN BİLGİSİ REFERANSINDAN TÜRETİLEN ÜRETİM İLKELERİ
Bu ilkeler editoryal çıkarımdır; resmî ÖSYM yönergesi değildir. İncelenen önizlemedeki 86 sayfa, tekrarlar ve devam sayfalarıyla 78 soruyu gösterir. Bir sınavdan gelecek sınav için konu, biçim veya cevap harfi kotası çıkarma. Referansı yalnız dil ve ölçme yapısı için kullan; doğru yanıtı güncel birincil içerik kaynağı ve bağımsız hesapla doğrula.
Kök çeşitliliği: kaynak kapsamına göre doğrudan bilgi/kavram ayrımı, tek olumsuz kök, bağımsız önermeler, kısa olay, metinsel tablo/rol çifti ve hesap/model sorusu kullan. Her kazanımı aynı köke veya aynı basit tanıma indirgeme. Her biçimi sırf çeşitlilik için her konuda zorunlu tutma.
Hukuk sorusunda gerekiyorsa kanun numarasını/adını, ilgili tarih ve koşulu belirt; muğlak zamir veya belirsiz hukuk kaynağı bırakma. Genel kural, istisna, yetki ve süre birbirinin yerine geçmesin. Tarihsel düzenlemeyi güncel hüküm gibi sunma.
Olumsuz kökte olumsuzluğu belirgin yaz; sınırlandırıcı koşul ile olumsuzluğu ayır. Kaynakta olmayan mutlaklıklarla yapay yanlış üretme. Zorluk çift olumsuzdan veya gereksiz uzunluktan gelmesin.
Önermeli biçimde I, II, III satırlarını açıkça ayır. Her önermeyi kaynakla bağımsız kontrol et; doğru önermeler kümesini çıkarıp beş kombinasyonun yalnız birinin bu kümeyi verdiğini doğrula. Aynı kombinasyonu farklı yazımla iki seçenek yapma.
Olay sorusunda kişi/kurum, işlem, zaman ve hukuken belirleyici koşulu ver; ardından tek nesnel görev sor. İsmi/geçen tarihi/sayıyı değiştirip çıkmış soruyu yeniden yazmak özgün üretim değildir. Öğrenene hitap eden tavsiye veya sohbet anlatımı kullanma.
Çeldiriciyi yakın kavram, komşu yetkili makam, farklı işlem aşaması, süre türü veya yanlış payda/koşul ayrımından kur. Her çeldiricinin tek ve açıklanabilir bir hata nedeni olsun; farklı yorum altında doğru olabilecek seçeneği yeniden yaz. Gülünç veya konu dışı seçenekle soruyu kolaylaştırma.
Tablo ve rol çiftinde satır/sütun adlarını koru. Üye tam sayısı, toplantıya katılan, geçerli oy, teklif eden ve onaylayan rollerini açıkça ayır. Mevcut metin tabanlı çıktı için verileri etiketli satırlar, seçenek çiftlerini tek seçenek metni içinde ver; gösterilmeyen bir görsele veya eksik tabloya atıf yapma.
Ekonomide kaynak yeterliyse kavramlarla birlikte fonksiyon, yüzde değişimi, marjinal/ortalama büyüklük, optimizasyon ve model koşullarını ölç. Değişken, birim, başlangıç değeri ve varsayımları tanımla; formülü düz metinde parantez ve açık üs gösterimiyle yaz. İşlem adımlarını ve ekonomik yorumunu bağımsız hesapla denetle; işaret, payda, akım/stok ve sabit/değişken koşullarını karıştırma. İleri model için kaynak yoksa yalnız hedef adedini doldurmak amacıyla üretme.
Açıklamada seçilen yanıtın gerekçesini ve en güçlü çeldiricinin hatasını göster; hesapta ara adım ve birim bulunsun. Bütün seçenek gerekçelerini üretim sırasında denetle. Çözümler bizim öğretici metinlerimizdir, sınav kurumunun açıklaması değildir.
Altı mod aynı sınav sorusunun kopyaları olmasın: quiz biçim çeşitliliğini taşır; compass kaynakla çözülen olay uygular; trueFalse tek yargıyı sınar; fillBlank tek boşluk ve TAM DÖRT seçenek kullanır; flashcard kısa kavram/ayrım sunar; recall yanıt ipucu vermeden bilgiyi geri çağırır. Modu koru ve yalnız gerçekten desteklenen düzeyi etiketle.`;
