# İl idaresi ve belediye içeriklerinin kaynak kaydı

Araştırma ve paket tarihi: 9 Ekim 2026. İki ayrı çalışma alanında toplam 72 özgün öğretim taslağı. Altı modun her birinde paket başına altı kayıt var; 72 farklı hüküm öğrenildiği veya derslerin tamamlandığı iddiası yoktur.

## Kaynağa erişim ve doğrulama sınırı

Mevzuat.gov.tr PDF bağlantılarına erişim denemeleri bağlantı hatası verdi; bu dosyalardan okuma yapıldığı iddia edilmez. Adalet Bakanlığının halka açık portalındaki istemci kodundan belge servisinin okuma isteği incelendi. Portalın kullandığı `https://bedesten.adalet.gov.tr/mevzuat/getDocumentContent` isteğiyle HTML belge alındı; UTF-8 içerik çözümlenerek maddeler ve dipnotlar okundu. Bunlar yayınevi soru bankası değil, resmî kanun metinleridir. Haricî hesaba giriş, ücretli API veya yazma işlemi yapılmadı.

- [5442 sayılı İl İdaresi Kanunu](https://mevzuat.adalet.gov.tr/mevzuat/104572): resmî kanun numarası araması 104572 kaydını döndürdü. Belge servisi `version: 4` bildirdi.
- [5393 sayılı Belediye Kanunu](https://mevzuat.adalet.gov.tr/mevzuat/102940): belge servisi `version: 32` bildirdi.

Bu sürüm numaraları portalın belge sürümleridir; hukuki yürürlük tarihi değildir. Kaynak kontrol tarihi yalnız metnin okunduğu tarihi gösterir. Bağımsız ikinci resmî metin ve son değişikliklerin tam karşılaştırması henüz tamamlanmadı; paketler buna rağmen onaylı/yayımlanmış sayılmaz. Kanunun başka bir maddesinin okunmuş olması o maddenin soruya dayanak seçildiği anlamına gelmez.

## 5442 kapsamı

Seçilen dayanaklar: m.2/A; m.3/1 ve 3/3; m.4; m.9/1, A, B ve Ç; m.27–28; m.31/A–C, F ve G.

Kazanımlar: kuruluş işlem türü, yetki genişliği, vali ve kaymakamın farklı sıfatları, teşkilatın istisnaları, yazışma yolları, genel emirler, teşkilatı bulunmayan işin yürütülmesi ve uzman personelden yararlanma.

Metindeki değişiklik ve uygulama dipnotları nedeniyle atama, disiplin, bucakların güncel durumu ve çapraz mevzuat gerektiren kolluk soruları üretilmedi. Özellikle eski disiplin hükümlerini yalnız metinde görünüyor diye güncel kural olarak öğretmekten kaçınıldı. Kaynak kesitleri tarihsel dilin yer yer korunduğu, açıkça kapsamı belirtilmiş alıntı/parçalardır; kanunun tamamı veya bağımsız bir konsolidasyon değildir.

## 5393 kapsamı

Seçilen dayanaklar: m.3; m.13/1; m.17; m.18/a–b; m.20/1–4; m.21/1; m.22/1–2; m.23/1–4; m.33/1; m.34/a; m.35/1–3; m.37.

Kazanımlar: organ ve statü, hemşehrilik, meclis/encümen bütçe görev ayrımı, toplantı takvimi, açıklık, gündem, ilk ve ertelenen toplantı, karar yeter sayısı, iade/kesinleşme/gönderme ve başkanın sıfatı.

Büyükşehir özel rejimi, kuruluş usulü, parasal sınırlar, görevden uzaklaştırma ve imar hükümleri bu paket dışında. İl belediyesi encümen örneğinde büyükşehir olmadığı açıkça belirtilir. Yeter sayı örneklerinde üye tam sayısı doğrudan verilmiştir; seçim mevzuatından üye sayısı türetilmez. m.23'ün iptal edilen beşinci fıkrasına dayalı soru yoktur.

Sayısal inceleme: üye tam sayısı 28 ise ilk toplantının salt çoğunluğu 15, ertelenen toplantının dörtte bir alt sınırı 7'dir. Ertelenen toplantıya 8 kişi katıldığında genel karar yeter sayısı `max(floor(8/2)+1, ceil(28/4)) = 7` olur; beş kabul oyu yeterli değildir. Özel çoğunluk gerektiren kararlar bu örneğin dışında tutulur.

## Dil, onay ve teknik kontroller

Soru ve seçenekler özgün yazıldı; önceki ÖSYM dil incelemesindeki nesnel kök, mevzuat atfı, beş seçenek, tek doğru yanıt ve kısa olay yapısı kullanıldı. Gerçek ÖSYM soruları kopyalanmadı; resmî ÖSYM içeriği veya eşdeğer ölçülmüş zorluk iddiası yoktur. Çoktan seçmeli çeldiriciler için ayrıca editör incelemesi gerekir.

Her kayıtta madde/bent dayanağı, kazanım, önerilen seviye ve kaynak okuma tarihi bulunur. Teknik testler 36×2 dağılımı, tekil kimlik ve kökler, seçenek/yanıt tutarlılığı, kaynak eşleşmesi, örnek aritmetiği, yedek dönüşü ve tekrar açmada veri korumasını kontrol eder. Hukuki doğruluğu, tüm anlamsal tekrarları veya pedagojik kaliteyi otomatik kanıtlamaz.

Hazırlanmış dosyalar ayrı çalışma alanlarına eklenir. Mevcut kullanıcı çalışmaları değiştirilmez; yeniden açılış düzenleme, onay, arşiv ve silmeleri geri almaz. Otomatik onay/yayın yoktur. Derslerin tamamı için hedefler ancak yeni kazanımlar ve kaynak kapsamı belirlendikçe genişletilir.
