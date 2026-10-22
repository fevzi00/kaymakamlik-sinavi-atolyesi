# Mobil çalışma akışı — altı mod

## Güncel ürün kararı

Yarım kalan çalışma uyarısı ve ana ekran/konu listesindeki devam kartı kullanıcının isteğiyle kaldırıldı. Yeni çalışma önceki oturumu okumadan doğrudan açılır. Oturum anlık olarak bellekte yürür; tamamlanan cevapların ilerleme kayıtları korunur. Eski oturum serileştirme altyapısı geriye uyumluluk için durur, ancak kullanıcıya devam önerisi sunulmaz ve yeni oturum kontrol noktaları artık oturum kopyası yazmaz.

Karar Pusulası artık **cevap → eminlik → geri bildirim** akışıdır. “Neden bu cevap?” alanı ve gerekçe zorunluluğu kaldırıldı. Aşağıdaki ilk sürüm notlarının gerekçe ve yarım kalan kart anlatımları bu kararla geçersizdir.

Mod seçici, seçilen havuz/konu için gerçek uyumlu soru sayısını gösterir. Boş modlar ve yükleme sırasında başlatma pasiftir; seçilen uzunluktan az soru varsa gerçek oturum uzunluğu önceden gösterilir. Hızlı havuz değişimlerinde eski isteklerin sonuçları yok sayılır. Hatalarda yeniden deneme sunulur.

Tasarım yönü: Uygulamanın baştan aşağı görsel yenilenmesi kullanıcıyla birlikte yapılacak. O aşamada renk, tipografi, ekran düzeni ve etkileşimler için sorular ve seçenekler sunulacak; kapsamlı tasarım kararları tek taraflı alınmayacak. Önce çalışma işlevleri ve içerik kapsamı olgunlaştırılacak.

## Kullanım

Ana ekran → Çalışmamı hazırla veya Konular → konu seç → soru havuzu → öğrenme modu → 5/10/15 soru. Yarım kalan kart yalnızca kayıt varsa görünür; konu, mod ve tamamlanan soru sayısını gösterir. Sonuç ekranında tekrar gereken cevaplar açılarak incelenir.

Havuzlar (yeni, tümü, yanlış, zamanı gelen, işaretli) ile modlar bağımsızdır. Mod uyumlu soruları **limitten önce** filtreler; hiçbir filtreyi aşarak içerik eklemez. Havuzda az soru varsa kısa oturum, hiç yoksa açıklayıcı mesaj çıkar. İçerik üretimi/yayını bu değişiklikle otomatikleşmez.

## Altı mod

1. Çoktan seçmeli: mevcut seçenek değerlendirmesi.
2. Doğru / yanlış: mevcut önerme değerlendirmesi.
3. Boşluk doldurma: mevcut metin eşleştirmesi.
4. Bilgi kartları: mevcut açma ve öz değerlendirme.
5. Önce Hatırla: bilgi kartı veya boşluk sorusunda yanıtı görmeden serbest metin yazma → referans → öz değerlendirme. Boş cevapla “örtüşüyor” işaretlenemez. Anlamsal otomatik puanlama yoktur.
6. Karar Pusulası: çoktan seçmeli soruda seçenek + üç seviyeli eminlik + kendi gerekçesi → cevap/açıklama ve karar-eminlik geri bildirimi → karşılaştırmayı tamamlayınca kayıt. Gerekçenin doğruluğu otomatik değerlendirilmez, puanı yalnızca seçilen cevap belirler. Eminlik puanı artırmaz/azaltmaz.

Eski eşleştirme tipi silinmedi; eski/karışık oturumlarda çalışır. Yeni seçicide dört temel + iki yeni olmak üzere altı mod vardır. Mevcut başlangıç veri seti çok küçüktür ve her konu her biçimde içerik içermez. Bu nedenle boş mod/havuz birleşimleri normaldir; içerik yayını yerine örnek sorular sessizce eklenmez.

## Araştırma ve özgünlük sınırı

Önce Hatırla, cevabı yeniden okumadan önce bellekten getirme ve ardından geri bildirim alma yaklaşımının özgün kodla uyarlanmasıdır. Ticari ürün kodu, markası, ekranı veya soru içeriği kopyalanmadı.

- Pooja Agarwal: https://www.retrievalpractice.org/feedback — geri bildirimin öğrenme ve kişinin kendi bilgisini değerlendirmesindeki rolü.
- Pan & Rickard (2017), dört deney: https://pubmed.ncbi.nlm.nih.gov/28358548/ — hatırlama yararı görev ve tekrar koşullarına bağlı; tüm alanlarda aktarım garantisi yok.

Karar Pusulası bu ürün için tasarlanmış bir akış bileşimidir; dünyada hiç benzeri olmadığı veya bu uygulama üzerinde bilimsel olarak etkililiği kanıtlandığı iddia edilmez. Kullanıcı testleriyle değerlendirilecek.

## Kayıt ve gizlilik

Tamamlanan yanıtlar mevcut SQLite ilerleme sistemiyle atomik kaydedilir. Yeni `learningMode` alanı isteğe bağlıdır; eski oturumlar açılır. Mod ve görev türü uyuşmayan bozuk kayıt reddedilir. Yeni olayların module_type alanı öğrenme modunu taşır; soru havuzu oturumda ayrıca saklanır. Soru kimlikleri değişmez.

Henüz gönderilmemiş serbest cevap, gerekçe ve eminlik bu sürümde sadece ekran belleğindedir; soru terk edilince kaybolur. Uygulama bunu oturum ekranında açıklar. AI servisine veya harici bir servise metin gönderilmez. Eminlik geçmişi/uzun dönem kalibrasyon raporu sonraki adımdır.

Öz değerlendirme olayları da mevcut tekrar planını etkiler; sonuç ekranı bunları objektif sınav puanı olarak sunmaz. Genel ana ekran sayaçları hâlâ bütün çalışma olaylarını toplar.

## Doğrulama

Mobil Flutter testleri: mod uyumluluğu, eski/yeni oturum serileştirmesi, limit öncesi filtreleme, işaretli havuz izolasyonu, hatırlama cevabı gizleme, eminlik/gerekçe kapıları ve küçük ekran seçici testi. Gerçek cihazda klavye, ekran okuyucu ve farklı metin ölçekleriyle görsel kabul kontrolü ayrıca gereklidir.

Bu geliştirme sonunda uygulamadaki 26 test geçti ve Android debug APK derlendi. Statik analizde önceden mevcut Supabase anonKey kullanımdan kaldırılma bildirimi kaldı.
