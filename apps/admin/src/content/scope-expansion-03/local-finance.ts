import {pack,section,adminPdf} from './shared.ts';
const province='https://www.icisleri.gov.tr/illeridaresi/ozel-idare1?v=1.0.26';
const municipal='https://cdn.tbmm.gov.tr/KKBSPublicFile/D22/Y3/T1/KanunMetni/9df50352-880c-4072-8dd7-29deb3942567.html';
export const localFinanceSpec=pack('local-finance','Türkiye’de Mahalli İdareler','Yerel bütçede görev ayrımı ve hizmet alanı',adminPdf,province,{
 a:section('PDF s.112–113, 118–119; 5302 m.6, 10, 26, 30','İl özel idaresinde mali karar ve uygulamayı ayırır.','İl genel meclisi bütçe ve kesin hesabı kabul eder; il encümeni inceleyip görüş bildirir; vali bütçeyi uygular. Vali il özel idaresinin başı ve temsilcisidir. Görev listelerinde bazı hizmetler il sınırlarında, imar/yol/su gibi sayılı hizmetler belediye sınırları dışında düzenlenir. Özel kanun ve büyükşehir rejimi ayrıca değerlendirilir.',province),
 b:section('5393 m.18, 34, 38; belediyelerin resmî açıklamaları','Belediyede mali yetkileri ayırır.','Belediye meclisi bütçe ve kesin hesabı kabul eder. Encümen bütçe ve kesin hesabı inceleyip meclise görüş bildirir. Belediye başkanı bütçeyi hazırlayıp uygular, meclis ve encümen kararlarını uygular. Hazırlama, görüş bildirme ve kabul aynı yetki değildir.',municipal),
 c:section('PDF s.139; 5216 m.25 · bütçe kesiti','Büyükşehir ile ilçe bütçesi ilişkisini ayırır.','Büyükşehir ve ilçe belediye bütçeleri büyükşehir meclisinde aynı toplantı döneminde birlikte görüşülür. Büyükşehir meclisi kanuna aykırı bütçe hükümlerini düzeltme, tahsile yetkili olunmayan gelirleri çıkarma ve kanuni koşullarla eksik ödenek ekleme yetkilerine sahiptir. Bu, ilçe bütçesinin her yönüyle sınırsız değiştirilmesi değildir.',`Kullanıcı kaynağı: ${adminPdf}`),
},{quiz:[
 [1,'a','İl özel idaresinin bütçe ve kesin hesabını kabul eden organ hangisidir?','İl genel meclisi','İnceleme/görüş encümene, uygulama valiye aittir.',['İl encümeni','Vali','Belediye başkanı','İlçe idare kurulu']],
 [1,'b','Belediye bütçesini kabul etme yetkisi hangi organdadır?','Belediye meclisi','Başkan hazırlayıp uygular.',['Belediye başkanı','Belediye encümeni','Mahalle muhtarı','İl idare kurulu']],
 [1,'a','İl özel idaresi bütçesini uygulayan organ hangisidir?','Vali','Mali kabul yetkisinden farklıdır.',['İl genel meclisi başkanı','Belediye meclisi','Mahalle ihtiyar heyeti','Birlik meclisi']],
 [2,'a','İl özel idaresi bütçesini inceleyerek il genel meclisine görüş bildiren organ hangisidir?','İl encümeni','Görüş bildirme kabul etme değildir.',['İl genel meclisi','İlçe idare kurulu','Belediye encümeni','Mahalle ihtiyar heyeti']],
 [2,'b','Belediye bütçesini hazırlama ve uygulama yetkisini birlikte hangi organ taşır?','Belediye başkanı','Meclisin kabul görevinden ayrılır.',['Belediye meclisi','Belediye encümeni','İl genel meclisi','İl encümeni']],
 [2,'b','Belediye encümeninin bütçe ve kesin hesaba ilişkin görevi hangisidir?','İnceleyip belediye meclisine görüş bildirmek','Nihai kabul encümende değildir.',['Tek başına bütçeyi kesin kabul etmek','Meclisin yerine bütün harcamaları belirlemek','Belediye başkanının tüm yetkisini kaldırmak','İl özel idaresi bütçesini kabul etmek']],
 [2,'c','Büyükşehir ve ilçe belediye bütçeleri için hangi ifade doğrudur?','Büyükşehir meclisinde aynı toplantı döneminde birlikte görüşülür','5216’nın özel mali ilişkisidir.',['Yalnız il idare kurulunda görüşülür','Yalnız köy derneğinde kabul edilir','Büyükşehir bütçesi hiç görüşülmez','İlçe bütçeleri kanuni inceleme dışındadır']],
 [3,'a','İl özel idaresi bulunan bir ilde 5302 m.6’daki yol ve su hizmetleri için belirtilen genel görev alanı hangisidir?','Belediye sınırları dışı','Sayılı hizmetlerde alan ayrımı vardır; özel rejimler saklıdır.',['Bütün ülkedeki belediye içleri','Yalnız büyükşehir merkezleri','Yalnız yabancı ülkeler','Yalnız bakanlık merkez binası']],
 [3,'c','İlçe bütçesinde belediyenin tahsil yetkisi olmayan gelir yazılmıştır. Büyükşehir meclisinin bütçe incelemesinde uygun yaklaşım hangisidir?','Yetkisiz geliri bütçeden çıkarmak','5216 m.25’in sayılı düzeltme yetkisidir.',['Yetkisiz gelirle yeni vergi yetkisi yaratmak','İlçe bütçesinin bütün kanunlardan muaflığını kabul etmek','Yetkisiz geliri zorunlu iki katına çıkarmak','Bütçe kararıyla kanuni tahsil yetkisini genişletmek']],
 [3,'a','İl özel idaresindeki mali süreç hangi sırayla doğru eşleştirilir?','İnceleme/görüş: encümen; kabul: il genel meclisi; uygulama: vali','Üç ayrı yetki bir organa toplanmaz.',['İnceleme: vali; kabul: encümen; uygulama: il genel meclisi','İnceleme: belediye başkanı; kabul: vali; uygulama: encümen','İnceleme: il genel meclisi; kabul: vali; uygulama: muhtar','İnceleme: muhtar; kabul: encümen; uygulama: belediye meclisi']],
 ],trueFalse:[
 [1,'b','Belediye bütçesini kabul eden organ belediye meclisidir.','true','Başkanın hazırlama görevinden ayrı.'],
 [2,'a','İl encümeninin görüş bildirmesi bütçenin nihai kabulüdür.','false','Nihai kabul il genel meclisinde.'],
 [3,'c','Büyükşehir meclisinin ilçe bütçesi inceleme yetkisi sınırsız kanun değiştirme yetkisi değildir.','true','Kanuni bütçe yetkisiyle sınırlıdır.'],
 ],fillBlank:[
 [1,'a','İl özel idaresinde bütçe ve kesin hesabı ___ kabul eder.','il genel meclisi','Encümen görüş bildirir.',['vali','il encümeni','ilçe idare kurulu']],
 [2,'b','Belediyede bütçeyi hazırlayıp uygulayan ___dır.','belediye başkanı','Meclis kabul eder.',['belediye meclisi','belediye encümeni','mahalle muhtarı']],
 [3,'c','Büyükşehir meclisi ilçe bütçesinde tahsile yetkili olunmayan geliri ___.','çıkarabilir','Kanuni mali düzeltme yetkisi.',['yeni vergiye çevirebilir','sınırsız artırabilir','kanundan muaf tutabilir']],
 ],flashcard:[
 [1,'a','Kart: İl özel idaresi mali üçlü','Encümen: inceleme/görüş. Meclis: kabul. Vali: uygulama.','İşlem türünü önce belirle.'],
 [2,'b','Kart: Belediye mali üçlü','Başkan: hazırlama/uygulama. Encümen: inceleme/görüş. Meclis: kabul.','Aynı organ sanma.'],
 [3,'c','Kart: Büyükşehir bütçe incelemesi','İlçe bütçeleri birlikte görüşülür; düzeltme yetkisi kanuni çerçevede kullanılır.','Sınırsız yerine geçme değildir.'],
 ],recall:[
 [1,'b','Belediye bütçesinde görüş ile kabul hangi organlardır?','Encümen ve belediye meclisi.','İki yetki farklı.'],
 [2,'a','İl özel idaresinde bütçeyi kabul eden ve uygulayanı ayır.','İl genel meclisi kabul eder; vali uygular.','Vali ayrıca baş ve temsilcidir.'],
 [3,'a','İl özel idaresinin tüm görevleri için aynı coğrafi alanı varsaymak neden yanlıştır?','5302’de hizmet türüne göre il sınırı ve belediye sınırı dışı ayrımları vardır; özel rejimler de incelenir.','Görev ve alan birlikte okunur.'],
 ],compass:[
 [1,'a','İl özel idaresi kesin hesabının kabul mercii aranıyor. Hangisini seçersin?','İl genel meclisini','Encümen inceleme görüş merciidir.',['Valiyi','İl encümenini','Belediye başkanını','İlçe idare kurulunu']],
 [2,'b','Belediye encümeni bütçe görüşünü hazırlamış. Sonraki kabul mercii hangisidir?','Belediye meclisi','Mali yetki ayrımıdır.',['Mahalle muhtarı','İl encümeni','İl idare kurulu','Köy ihtiyar meclisi']],
 [3,'c','İlçe bütçesinde kanuna aykırı gelir var. Ne kontrol edersin?','Büyükşehir meclisinin kanuni düzeltme kapsamını','Kanuni yetki gelir yaratmayla aynı değil.',['Meclisin sınırsız yeni vergi koyabileceğini','Bütçenin bütün kanunları değiştirebileceğini','İlçenin vergi kanunlarından muaflığını','Yetkisiz gelirin zorunlu artırılacağını']],
 ]});
