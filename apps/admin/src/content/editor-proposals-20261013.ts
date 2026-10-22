import type { Draft } from '../editorial.ts';

export type RevisionPatch = Pick<Draft, 'prompt'|'explanation'> & Partial<Pick<Draft,'answer'|'options'>>;
export interface EditorProposal {id:string; before:Draft; patch:RevisionPatch; reason:string; sourceUrl:string; checkedOn:string}

// Separate suggestions, never an import into the user's live question bank.
// Exact original record guards against replacing newer user edits, notes or decisions.
export const editorProposals: EditorProposal[] = [
  {
    "id": "constitution-20261009-01-trueFalse-001",
    "before": {
      "id": "constitution-20261009-01-trueFalse-001",
      "kind": "true_false",
      "productionMode": "trueFalse",
      "difficulty": 1,
      "prompt": "Cumhuriyet, Anayasa’nın devlet şekline ilişkin tercihidir.",
      "answer": "true",
      "explanation": "Madde 1 Türkiye Devletinin Cumhuriyet olduğunu düzenler.",
      "options": [],
      "status": "review",
      "source": {
        "title": "Türkiye Cumhuriyeti Anayasası — AYM",
        "location": "https://www.anayasa.gov.tr/tr/mevzuat/anayasa/",
        "checkedAt": "2026-10-09"
      },
      "sourceReference": "Türkiye Cumhuriyeti Anayasası m.1",
      "learningObjective": "Devlet şeklini tanır.",
      "editorialReview": {
        "checks": [],
        "note": "dil ve soru kalıbı uygun değil",
        "reviewedAt": "",
        "contentSnapshot": "[\"true_false\",\"Cumhuriyet, Anayasa’nın devlet şekline ilişkin tercihidir.\",\"true\",[],\"Madde 1 Türkiye Devletinin Cumhuriyet olduğunu düzenler.\",{\"title\":\"Türkiye Cumhuriyeti Anayasası — AYM\",\"location\":\"https://www.anayasa.gov.tr/tr/mevzuat/anayasa/\",\"checkedAt\":\"2026-10-09\"},1,\"trueFalse\",\"Devlet şeklini tanır.\",\"Türkiye Cumhuriyeti Anayasası m.1\"]"
      }
    },
    "patch": {
      "prompt": "1982 Anayasası’na göre Türkiye Devleti’nin şekli Cumhuriyettir.",
      "explanation": "Anayasa’nın 1. maddesi devletin şeklini düzenler. Cumhuriyetin nitelikleri ise 2. maddede ayrıca belirtilir."
    },
    "reason": "“Anayasa’nın tercihi” biçimindeki yorumlayıcı anlatım yerine dayanağı açık, nesnel bir önerme kullanıldı.",
    "sourceUrl": "https://anayasa.gov.tr/tr/mevzuat/anayasa/",
    "checkedOn": "2026-10-13"
  },
  {
    "id": "constitution-20261009-01-fillBlank-014",
    "before": {
      "id": "constitution-20261009-01-fillBlank-014",
      "kind": "fill_blank",
      "productionMode": "fillBlank",
      "difficulty": 2,
      "prompt": "Yürütme, Anayasaya ve ___ uygun kullanılmalıdır.",
      "answer": "kanunlara",
      "explanation": "Madde 8 iki norm kaynağına uygunluğu birlikte gerektirir.",
      "options": [
        "yalnız geleneklere",
        "yalnız parti kararlarına",
        "yalnız anketlere",
        "kanunlara"
      ],
      "status": "review",
      "source": {
        "title": "Türkiye Cumhuriyeti Anayasası — AYM",
        "location": "https://www.anayasa.gov.tr/tr/mevzuat/anayasa/",
        "checkedAt": "2026-10-09"
      },
      "sourceReference": "Türkiye Cumhuriyeti Anayasası m.8",
      "learningObjective": "Yürütmenin aktörünü ve normlara uygunluğunu açıklar.",
      "editorialReview": {
        "checks": [],
        "note": "doğru cevap dışındaki şıklar aşırı alakasız. diğer şıklar düzenlensin!",
        "reviewedAt": "",
        "contentSnapshot": "[\"fill_blank\",\"Yürütme, Anayasaya ve ___ uygun kullanılmalıdır.\",\"kanunlara\",[\"yalnız geleneklere\",\"yalnız parti kararlarına\",\"yalnız anketlere\",\"kanunlara\"],\"Madde 8 iki norm kaynağına uygunluğu birlikte gerektirir.\",{\"title\":\"Türkiye Cumhuriyeti Anayasası — AYM\",\"location\":\"https://www.anayasa.gov.tr/tr/mevzuat/anayasa/\",\"checkedAt\":\"2026-10-09\"},2,\"fillBlank\",\"Yürütmenin aktörünü ve normlara uygunluğunu açıklar.\",\"Türkiye Cumhuriyeti Anayasası m.8\"]"
      }
    },
    "patch": {
      "prompt": "1982 Anayasası’nın 8. maddesine göre yürütme yetkisi ve görevi, Cumhurbaşkanı tarafından Anayasaya ve ___ uygun olarak kullanılır ve yerine getirilir.",
      "options": [
        "Cumhurbaşkanlığı kararnamelerine",
        "yönetmeliklere",
        "genelgelere",
        "kanunlara"
      ],
      "explanation": "8. maddede belirtilen uygunluk ölçütü Anayasa ve kanunlardır. Diğer seçenekler de hukuk düzenindeki norm veya işlem türleridir; ancak maddede boş bırakılan kavramın yerine geçmez."
    },
    "reason": "Anket ve parti kararı gibi konu dışı seçenekler yerine birbiriyle karıştırılabilecek norm ve işlem türleri kullanıldı.",
    "sourceUrl": "https://anayasa.gov.tr/tr/mevzuat/anayasa/",
    "checkedOn": "2026-10-13"
  },
  {
    "id": "constitution-20261009-01-fillBlank-019",
    "before": {
      "id": "constitution-20261009-01-fillBlank-019",
      "kind": "fill_blank",
      "productionMode": "fillBlank",
      "difficulty": 2,
      "prompt": "Anayasa hükümleri, diğer kuruluş ve ___ de bağlar.",
      "answer": "kişileri",
      "explanation": "Madde 11’in bağlayıcılığı devlet organlarıyla sınırlı değildir.",
      "options": [
        "yalnız mahkemeleri",
        "yalnız meclisleri",
        "kişileri",
        "yalnız bakanlıkları"
      ],
      "status": "review",
      "source": {
        "title": "Türkiye Cumhuriyeti Anayasası — AYM",
        "location": "https://www.anayasa.gov.tr/tr/mevzuat/anayasa/",
        "checkedAt": "2026-10-09"
      },
      "sourceReference": "Türkiye Cumhuriyeti Anayasası m.11",
      "learningObjective": "Anayasanın bağlayıcılığı ve üstünlüğünü açıklar.",
      "editorialReview": {
        "checks": [],
        "note": "doğru cevap dışındaki cevaplar sorudan çok alakasız. diğer şıklar düzeltilmeli ! ",
        "reviewedAt": "",
        "contentSnapshot": "[\"fill_blank\",\"Anayasa hükümleri, diğer kuruluş ve ___ de bağlar.\",\"kişileri\",[\"yalnız mahkemeleri\",\"yalnız meclisleri\",\"kişileri\",\"yalnız bakanlıkları\"],\"Madde 11’in bağlayıcılığı devlet organlarıyla sınırlı değildir.\",{\"title\":\"Türkiye Cumhuriyeti Anayasası — AYM\",\"location\":\"https://www.anayasa.gov.tr/tr/mevzuat/anayasa/\",\"checkedAt\":\"2026-10-09\"},2,\"fillBlank\",\"Anayasanın bağlayıcılığı ve üstünlüğünü açıklar.\",\"Türkiye Cumhuriyeti Anayasası m.11\"]"
      }
    },
    "patch": {
      "prompt": "1982 Anayasası’nın 11. maddesine göre Anayasa hükümleri; yasama, yürütme ve yargı organlarını, idare makamlarını ve diğer kuruluş ve ___ bağlayan temel hukuk kurallarıdır.",
      "answer": "kişileri",
      "options": [
        "kamu görevlilerini",
        "kamu tüzel kişilerini",
        "kişileri",
        "siyasi partileri"
      ],
      "explanation": "11. madde, bağlayıcılığın muhataplarını sayarken genel olarak kişileri kapsar. Kamu görevlileri, kamu tüzel kişileri veya siyasi partiler bu kapsamdaki daha dar gruplardır; seçeneklerde bunların bağlayıcılık dışında olduğu ileri sürülmemektedir. Aranan, hükümdeki genel ifadedir."
    },
    "reason": "Seçenekler bağlayıcılığın muhataplarından seçildi. Soru, birden fazla gruba uygulanabilen kuralı belirsiz biçimde sormak yerine 11. maddedeki genel ifadeyi tamamlattırıyor.",
    "sourceUrl": "https://anayasa.gov.tr/tr/mevzuat/anayasa/",
    "checkedOn": "2026-10-13"
  },
  {
    "id": "constitution-20261009-01-fillBlank-020",
    "before": {
      "id": "constitution-20261009-01-fillBlank-020",
      "kind": "fill_blank",
      "productionMode": "fillBlank",
      "difficulty": 2,
      "prompt": "Kanunlar ___ aykırı olamaz.",
      "answer": "Anayasaya",
      "explanation": "Bu kural madde 11’de Anayasanın üstünlüğünü ifade eder.",
      "options": [
        "her geleneksel kabule",
        "Anayasaya",
        "her siyasi görüşe",
        "her kişisel tercihe"
      ],
      "status": "review",
      "source": {
        "title": "Türkiye Cumhuriyeti Anayasası — AYM",
        "location": "https://www.anayasa.gov.tr/tr/mevzuat/anayasa/",
        "checkedAt": "2026-10-09"
      },
      "sourceReference": "Türkiye Cumhuriyeti Anayasası m.11",
      "learningObjective": "Anayasanın bağlayıcılığı ve üstünlüğünü açıklar.",
      "editorialReview": {
        "checks": [],
        "note": "doğru cevap dışındaki cevaplar sorudan çok alakasız. diğer şıklar düzeltilmeli ! ",
        "reviewedAt": "",
        "contentSnapshot": "[\"fill_blank\",\"Kanunlar ___ aykırı olamaz.\",\"Anayasaya\",[\"her geleneksel kabule\",\"Anayasaya\",\"her siyasi görüşe\",\"her kişisel tercihe\"],\"Bu kural madde 11’de Anayasanın üstünlüğünü ifade eder.\",{\"title\":\"Türkiye Cumhuriyeti Anayasası — AYM\",\"location\":\"https://www.anayasa.gov.tr/tr/mevzuat/anayasa/\",\"checkedAt\":\"2026-10-09\"},2,\"fillBlank\",\"Anayasanın bağlayıcılığı ve üstünlüğünü açıklar.\",\"Türkiye Cumhuriyeti Anayasası m.11\"]"
      }
    },
    "patch": {
      "prompt": "1982 Anayasası’nın üstünlük hükmüne göre kanunlar ___ aykırı olamaz.",
      "options": [
        "yönetmeliklere",
        "Anayasaya",
        "Cumhurbaşkanlığı kararnamelerine",
        "genelgelere"
      ],
      "explanation": "11. madde, kanunların Anayasaya uygun olmasını gerektirir. Yönetmelik veya genelge, kanunun üstünde bir uygunluk ölçütü değildir. Cumhurbaşkanlığı kararnamesi de kanunun yerine üst norm olarak konulamaz."
    },
    "reason": "Kişisel tercih ve siyasi görüş yerine normlar arasındaki ilişkiyi ölçen, dil bilgisi bakımından paralel seçenekler yazıldı.",
    "sourceUrl": "https://anayasa.gov.tr/tr/mevzuat/anayasa/",
    "checkedOn": "2026-10-13"
  },
  {
    "id": "population-indicators-20261009-01-fillBlank-9",
    "before": {
      "id": "population-indicators-20261009-01-fillBlank-9",
      "kind": "fill_blank",
      "productionMode": "fillBlank",
      "difficulty": 2,
      "prompt": "Ortalama hanehalkı büyüklüğü hanehalkı nüfusunun ___ bölünmesiyle bulunur.",
      "answer": "hane sayısına",
      "explanation": "Her hanede ortalama kaç kişi bulunduğunu ölçer.",
      "options": [
        "hane sayısına",
        "il sayısına",
        "yaşlı nüfusa",
        "yüzölçümüne"
      ],
      "status": "review",
      "source": {
        "title": "TÜİK — 2025 ADNKS sonuçları ve metaveri (53899)",
        "location": "https://veriportali.tuik.gov.tr/en/press/53899/metadata · TÜİK 53899 — metaveri / hanehalkı",
        "checkedAt": "2026-10-09"
      },
      "sourceReference": "TÜİK 53899 — metaveri / hanehalkı",
      "learningObjective": "Hanehalkını aileyle ve ortalama büyüklüğü toplam nüfusla ayırır.",
      "editorialReview": {
        "checks": [],
        "note": "yanlış cevaplar çok alakasız",
        "reviewedAt": "",
        "contentSnapshot": "[\"fill_blank\",\"Ortalama hanehalkı büyüklüğü hanehalkı nüfusunun ___ bölünmesiyle bulunur.\",\"hane sayısına\",[\"hane sayısına\",\"il sayısına\",\"yaşlı nüfusa\",\"yüzölçümüne\"],\"Her hanede ortalama kaç kişi bulunduğunu ölçer.\",{\"title\":\"TÜİK — 2025 ADNKS sonuçları ve metaveri (53899)\",\"location\":\"https://veriportali.tuik.gov.tr/en/press/53899/metadata · TÜİK 53899 — metaveri / hanehalkı\",\"checkedAt\":\"2026-10-09\"},2,\"fillBlank\",\"Hanehalkını aileyle ve ortalama büyüklüğü toplam nüfusla ayırır.\",\"TÜİK 53899 — metaveri / hanehalkı\"]"
      }
    },
    "patch": {
      "prompt": "Ortalama hanehalkı büyüklüğü hesaplanırken toplam hanehalkı nüfusu ___ bölünür.",
      "answer": "toplam hanehalkı sayısına",
      "options": [
        "toplam hanehalkı nüfusuna",
        "toplam hanehalkı sayısına",
        "tek kişilik hanehalkı sayısına",
        "ortalama hanehalkı büyüklüğüne"
      ],
      "explanation": "Ortalama, toplam hanehalkı nüfusunun toplam hanehalkı sayısına bölünmesiyle bulunur. Paydada nüfus kullanmak nüfusu kendisine böler; yalnız tek kişilik haneleri kullanmak diğer haneleri dışarıda bırakır. Ortalama büyüklüğün kendisi ise hesaplanacak sonuçtur."
    },
    "reason": "İl, yaşlı nüfus ve yüzölçümü yerine aynı hesabın payı, paydası, alt kümesi ve sonucu karşılaştırılıyor.",
    "sourceUrl": "https://data.tuik.gov.tr/Bulten/Index?p=Adrese-Dayali-Nufus-Kayit-Sistemi-Sonuclari-2025-53899",
    "checkedOn": "2026-10-13"
  },
  {
    "id": "migration-labor-20261010-01-fillBlank-2",
    "before": {
      "id": "migration-labor-20261010-01-fillBlank-2",
      "kind": "fill_blank",
      "productionMode": "fillBlank",
      "difficulty": 1,
      "prompt": "Bir ilin diğer illerden kendisine gelen nüfusu, o ilin ___ göçünü oluşturur.",
      "answer": "aldığı",
      "explanation": "Gelen hareket, varış alanı açısından alınan göçtür.",
      "options": [
        "verdiği",
        "uluslararası verdiği",
        "doğal artış kaynaklı",
        "aldığı"
      ],
      "status": "review",
      "source": {
        "title": "TÜİK — İç Göç 2024 ve İşgücü metaveri kesitleri",
        "location": "https://veriportali.tuik.gov.tr/Bulten/Index?p=Adrese-Dayali-Nufus-Kayit-Sistemi-Sonuclari-2025-54082 · TÜİK 54082 — Aldığı ve verdiği göç",
        "checkedAt": "2026-10-10"
      },
      "sourceReference": "TÜİK 54082 — Aldığı ve verdiği göç",
      "learningObjective": "Aynı hareketi çıkış ve varış alanlarına göre sınıflandırır.",
      "editorialReview": {
        "checks": [],
        "note": "yanlış seçenekler çok alakasız ",
        "reviewedAt": "",
        "contentSnapshot": "[\"fill_blank\",\"Bir ilin diğer illerden kendisine gelen nüfusu, o ilin ___ göçünü oluşturur.\",\"aldığı\",[\"verdiği\",\"uluslararası verdiği\",\"doğal artış kaynaklı\",\"aldığı\"],\"Gelen hareket, varış alanı açısından alınan göçtür.\",{\"title\":\"TÜİK — İç Göç 2024 ve İşgücü metaveri kesitleri\",\"location\":\"https://veriportali.tuik.gov.tr/Bulten/Index?p=Adrese-Dayali-Nufus-Kayit-Sistemi-Sonuclari-2025-54082 · TÜİK 54082 — Aldığı ve verdiği göç\",\"checkedAt\":\"2026-10-10\"},1,\"fillBlank\",\"Aynı hareketi çıkış ve varış alanlarına göre sınıflandırır.\",\"TÜİK 54082 — Aldığı ve verdiği göç\"]"
      }
    },
    "patch": {
      "prompt": "Bir yıl içinde diğer illerden A iline taşınanların sayısı, A ilinin ___ büyüklüğünü gösterir.",
      "answer": "aldığı göç",
      "options": [
        "verdiği göç",
        "net göç",
        "aldığı ve verdiği toplam göç",
        "aldığı göç"
      ],
      "explanation": "Varış ili açısından gelenlerin sayısı alınan göçtür. Verilen göç, ilden ayrılanları; net göç, alınan ile verilen göç arasındaki farkı ifade eder. Alınan ve verilen göçün toplamı ise iki yönü birlikte sayar. Soruda yalnız A iline gelenler verilmiştir."
    },
    "reason": "Uluslararası göç ve doğal artış yerine aynı ildeki giriş, çıkış, fark ve toplam ayrımı kullanıldı.",
    "sourceUrl": "https://veriportali.tuik.gov.tr/tr/press/54082",
    "checkedOn": "2026-10-13"
  },
  {
    "id": "urban-development-20261011-01-quiz-2",
    "before": {
      "id": "urban-development-20261011-01-quiz-2",
      "kind": "single_choice",
      "productionMode": "quiz",
      "difficulty": 2,
      "prompt": "Yeni kent-kır sınıflamasında birlikte kullanılan temel veri kaynakları hangileridir?",
      "answer": "MAKS ve ADNKS",
      "explanation": "Mekânsal adres ve nüfus kayıtları birlikte kullanılır.",
      "options": [
        "Yalnız işgücü anketi ve ücret kayıtları",
        "Yalnız dış ticaret ve gümrük kayıtları",
        "Yalnız bütçe ve vergi kayıtları",
        "Yalnız ihracat ve turizm kayıtları",
        "MAKS ve ADNKS"
      ],
      "status": "review",
      "source": {
        "title": "TÜİK — Kent-Kır 2022 tanımları; OKA — Ulusal Planlar",
        "location": "https://veriportali.tuik.gov.tr/Bulten/Index?dil=1&p=Kent-Kir-Nufus-Istatistikleri2022-49755 · TÜİK 49755 — DEGURBA ve veri kaynakları",
        "checkedAt": "2026-10-11"
      },
      "sourceReference": "TÜİK 49755 — DEGURBA ve veri kaynakları",
      "learningObjective": "Kentleşme derecesi yöntemini ve iki veri kaynağını tanır.",
      "editorialReview": {
        "checks": [],
        "note": "yanlış cevaplar doğru cevapla tamamen bağımsız",
        "reviewedAt": "",
        "contentSnapshot": "[\"single_choice\",\"Yeni kent-kır sınıflamasında birlikte kullanılan temel veri kaynakları hangileridir?\",\"MAKS ve ADNKS\",[\"Yalnız işgücü anketi ve ücret kayıtları\",\"Yalnız dış ticaret ve gümrük kayıtları\",\"Yalnız bütçe ve vergi kayıtları\",\"Yalnız ihracat ve turizm kayıtları\",\"MAKS ve ADNKS\"],\"Mekânsal adres ve nüfus kayıtları birlikte kullanılır.\",{\"title\":\"TÜİK — Kent-Kır 2022 tanımları; OKA — Ulusal Planlar\",\"location\":\"https://veriportali.tuik.gov.tr/Bulten/Index?dil=1&p=Kent-Kir-Nufus-Istatistikleri2022-49755 · TÜİK 49755 — DEGURBA ve veri kaynakları\",\"checkedAt\":\"2026-10-11\"},2,\"quiz\",\"Kentleşme derecesi yöntemini ve iki veri kaynağını tanır.\",\"TÜİK 49755 — DEGURBA ve veri kaynakları\"]"
      }
    },
    "patch": {
      "prompt": "TÜİK’in 2022 referans yıllı Kent-Kır Nüfus İstatistikleri bültenine göre, kentleşme derecesi esaslı sınıflamada birlikte kullanılan iki veri kaynağı aşağıdakilerden hangisidir?",
      "answer": "MAKS ve ADNKS",
      "options": [
        "MAKS ve UAVT",
        "MERNİS ve ADNKS",
        "MAKS ve MERNİS",
        "UAVT ve MERNİS",
        "MAKS ve ADNKS"
      ],
      "explanation": "Bültende birlikte kullanılan kaynaklar MAKS (Mekânsal Adres Kayıt Sistemi) ve ADNKS (Adrese Dayalı Nüfus Kayıt Sistemi) olarak belirtilir. UAVT ve MERNİS adres/nüfus altyapısıyla ilişkili olsa da soruda aranan, bültende bu sınıflama için adları birlikte verilen çifttir."
    },
    "reason": "Bütçe ve dış ticaret gibi uzak alanlar yerine adres/nüfus kayıt sistemlerinden oluşan, aynı yapıda beş çift yazıldı. Referans yılı belirtilerek kapsam sınırlandırıldı.",
    "sourceUrl": "https://veriportali.tuik.gov.tr/Bulten/Index?dil=1&p=Kent-Kir-Nufus-Istatistikleri2022-49755",
    "checkedOn": "2026-10-13"
  }
];

export function editorProposal(draft:Draft):EditorProposal|undefined {
  if(draft.status!=='review'||draft.archived)return undefined;
  return editorProposals.find(p=>p.id===draft.id&&JSON.stringify(p.before)===JSON.stringify(draft));
}
export function proposedDraft(draft:Draft,proposal:EditorProposal):Draft {
  if(editorProposal(draft)!==proposal)throw new Error('Soru veya not değişti; bu öneri artık geçerli değil.');
  return {...draft,...structuredClone(proposal.patch)};
}
export function hasDeletionNote(draft:Draft):boolean {
  return draft.status==='review'&&!draft.archived&&/\b(?:silinecek|silincek|silelim)\b/iu.test(draft.editorialReview?.note??'');
}

