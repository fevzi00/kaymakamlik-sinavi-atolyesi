import type { Draft } from './editorial.ts';
import { kaymakam2025StyleRules } from './content/kaymakam2025-style-reference.ts';

/** Editorial guidance inferred from public samples, not an official ÖSYM rubric. */
export const kaymakamWritingGuide = `KAYMAKAMLIK YAZIM STANDARDI
Gerçek sınav sorusunu veya seçeneklerini kopyalama, yakın yeniden yazım yapma. Yalnız kaynak metinden özgün içerik oluştur. Resmî ÖSYM ürünü veya eşdeğer zorluk garantisi iddiası kullanma.
Soru kökü nesnel ve üçüncü kişi anlatımıyla yazılsın. Gerektiğinde ilgili mevzuatı başta belirt. "Ne dersin?", "nasıl düzeltirsin?", "arkadaşına ne söylersin?" gibi sohbet kalıpları kullanma.
single_choice için TAM BEŞ seçenek ve TEK doğru cevap üret. Seçenekler aynı kavram/kurum/işlem sınıfından, paralel dil bilgisi yapısında ve benzer ayrıntı düzeyinde olsun. Dört çeldiricinin neden yanlış olduğunu kaynakla denetle; ilgisiz veya gülünç seçenek üretme. Uzun doğru seçenekle cevap ipucu verme.
Olumsuz kökü yalnız gerektiğinde kullan; çift olumsuzdan kaçın. Önermeli soruda I, II, III ifadelerinin her birini bağımsız doğrula; kombinasyonlarda tek doğru seçenek bulunsun. Zorluk kelime oyunundan değil kapsam, koşul, yetki veya kavram ayrımından gelsin.
Karar Pusulası: kısa, hukuken anlamlı olay + nesnel soru kökü + beş seçenek. Öğrenci/arkadaş sohbeti ve cevabı ima eden olay anlatımı kullanma.
true_false: tek yargı içeren açık alan bilgisi cümlesi. fill_blank: tek boşluk, dil bilgisi bakımından uyumlu TAM DÖRT seçenek. flashcard/recall: kısa, resmî öğretim dili; her kartı beş seçenekli sınav sorusuna dönüştürme.
Açıklama: doğru kural + ölçülen ayrım/çeldiricinin hatası + madde/bölüm dayanağı. Açıklamalar bize ait öğretici metinlerdir; ÖSYM çözümü gibi sunulmaz. Kaynakta gerekçe yoksa uydurma; eksik kaynağı bildir.

${kaymakam2025StyleRules}`;

export function examStyleWarnings(d: Draft): string[] {
 const result: string[] = [];
 if (d.kind === 'single_choice' && d.options.length !== 5) result.push('Sınav dili: çoktan seçmeli içerikte beş seçenek önerilir.');
 if (/ne dersin|nasıl düzeltirsin|hangi düzeltmeyi yaparsın|arkadaşına|ne söylersin|belleğinden|hatırla\./iu.test(d.prompt)) result.push('Sınav dili: sohbet/koçluk ifadesini nesnel anlatıma dönüştür.');
 return result;
}
