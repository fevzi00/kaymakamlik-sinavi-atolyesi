# 12 Ekim 2026 — Üretim, maliyet ve firma kararları

2025 alan bilgisi dil/yapı incelemesinden sonraki ilk özgün parti: **60 taslak etkinlik**, altı modda onar. Önceki 1122 etkinlik korunur; hazırlanmış toplam **1182**, mod başına **197**, özgün paket sayısı **20**. Ekonomi dört paketle **240 etkinlik**, her modda **40** içerir. Bunlar editör onayı/yayın sayıları değildir; aynı kazanımın altı yöntemle pekiştirilmesi altı ayrı iktisadi bilgi diye sayılmaz.

## Panelde erişim

Paneli yenile. **Soru kontrolü → Eksik paketleri ekle** ile yalnız eksik paketleri yükle; ders filtresinde **Ekonomi**, konuda **Üretim, maliyet ve firma kararları** seç. Alternatif: **Konu kütüphanesi** ekranındaki **Ekonomi · Üretim, maliyet ve firma kararları taslaklarını aç** düğmesi. Tekrar açmak düzenlemeleri, onayları, arşivlemeleri veya silmeleri sıfırlamaz. Tarayıcıdaki veriler bu geliştirmede değiştirilmedi.

## Kapsam ve biçim

- Kısa–uzun dönem, ek emek katkısı, toplam üretim.
- Sabit/değişken/toplam maliyet; birim başına büyüklükler, sonlu fark ve noktasal MC ayrımı.
- Açık/örtük maliyet; muhasebe/ekonomik kâr.
- Fiyat alıcılığı, hasıla, kârın ençoklaştırılması, Q=0 seçeneği.
- Kaçınılamayan sabit maliyet altında durdurma, zarar azaltma ve kayıtsızlık.
- Uzun dönem ölçek ve aynı çıktıyı sağlayan teknikler arasında maliyet karşılaştırması.

Çoktan seçmeli ve Karar Pusulası beş, boşluk doldurma dört seçeneklidir. Klasik sorularda önermeler, tek olumsuz kök, etiketli metin verileri ve fonksiyon çözümü birlikte bulunur. Karar Pusulası nesnel karar/uygulama olayları kullanır. Kart ve Önce Hatırla kendi öğretim amaçlarını korur. Açıklamalar sonucu, hesap adımlarını ve önemli bir karıştırma nedenini gösterir. İleri etiketi kelime uzunluğuna değil birden fazla ilişkiyi kullanmaya verilmiştir; psikometrik olarak ölçülmüş sınav zorluğu değildir.

## Kavram kontrolü için okunan kaynaklar

OpenStax / Rice University, *Principles of Economics 3e* HTML bölümleri, 12 Ekim 2026:

- [7.1 — Açık/örtük maliyet ve kâr](https://openstax.org/books/principles-economics-3e/pages/7-1-explicit-and-implicit-costs-and-accounting-and-economic-profit)
- [7.2 — Kısa dönem üretim](https://openstax.org/books/principles-economics-3e/pages/7-2-production-in-the-short-run)
- [7.3 — Kısa dönem maliyet](https://openstax.org/books/principles-economics-3e/pages/7-3-costs-in-the-short-run)
- [7.5 — Uzun dönem maliyet](https://openstax.org/books/principles-economics-3e/pages/7-5-costs-in-the-long-run)
- [8.1 — Tam rekabet](https://openstax.org/books/principles-economics-3e/pages/8-1-perfect-competition-and-why-it-matters)
- [8.2 — Firma üretim/durdurma kararı](https://openstax.org/books/principles-economics-3e/pages/8-2-how-perfectly-competitive-firms-make-output-decisions)

Kaynak bağlantıları temel iktisadi ilişkilerin kontrolünü gösterir; devlet/ÖSYM onayı değildir. Depolanan kısa kesitler alıntı veya bölüm çevirisi değil kendi editoryal notlarımızdır. Kitap soruları, örnek olayları, görselleri ve açıklamaları uygulamaya aktarılmadı veya yakın yeniden yazılmadı. ÖSYM metni yalnız dil/yapı referansıdır; cevapların olgusal kaynağı değildir. Açık erişim ticari kopyalama izni diye sunulmaz.

## Varsayımlar ve kontrol kaydı

Sayısal veriler ve modeller bu parti için özgün ve varsayımsaldır. Aynı dönem ve birimler, çıktı/kalite eşitliği ve bütün satışların yapılması gerekli yerde belirtilir. Sürekli miktar gereken sorularda Q sıfır veya pozitif reel miktardır. Maliyetler aksi belirtilmedikçe ekonomik maliyettir; muhasebe ayrımı açık/örtük maliyet sorularında ayrıca kurulur.

Özellikle şu sınırlar korundu:

1. Azalan pozitif marjinal ürün toplam üretimi azaltmaz.
2. Çok birimli ΔTC/ΔQ aralık ortalaması, noktasal türev diye sunulmaz.
3. MR=MC tek başına maksimum garantisi değildir. Özgün ikinci derece kâr modelleri kare tamamlamayla çözülür; Q=0 ve kesikli tablodaki bütün alternatifler karşılaştırılır.
4. Üretmeme zararının −FC olması için sabit maliyetin kaçınılamazlığı ve VC(0)=0 belirtilir. TR=VC durumunda zorunlu durdurma değil kayıtsızlık vardır.
5. Uzun dönem ölçek ekonomisi kısa dönem sabit maliyet paylaşımıyla özdeşleştirilmez.

Testler sayıları bağımsız hesaplarla, tek doğru seçenek ve önermeli doğruluk kümelerini kayıtlarla karşılaştırır; kimlik/tekrar, altı mod, kaynak kesiti, yedek ve tekrar açmada veri koruması da denetlenir. Bu kontroller uzman incelemesi veya çeldiricilerin ölçülmüş ayırt ediciliği yerine geçmez. Kullanıcı incelemesi bekler. Mobil yayın yoktur. Tekel/oligopol, ileri tüketici teorisi ve bütün ekonomi dersi tamamlanmış değildir.

İçerik: `apps/admin/src/content/production-costs.ts`.
Hesap kontrolü: `apps/admin/tests/production-costs.test.mjs`.
