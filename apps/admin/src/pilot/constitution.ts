import data from '../../../../packages/pilot_content/assets/constitution.json';
import { emptyWorkspace, importDrafts } from '../editorial';
import type { Workspace } from '../editorial';

export function constitutionPilot(): Workspace {
  const w = emptyWorkspace();
  w.source = {
    title: 'Anayasa Mahkemesi — Türkiye Cumhuriyeti Anayasası (pilot taslak)',
    location: 'https://www.anayasa.gov.tr/tr/mevzuat/anayasa/ | Genel Esaslar, m.1–11; AYM metni 08.10.2026 tarihinde okundu. Mevzuat Bilgi Sistemi çapraz kontrolü erişim hatası nedeniyle BEKLİYOR.',
    checkedAt: '',
    text: '',
  };
  const imported = importDrafts(JSON.stringify(data), w.source);
  return { ...w, ...imported, drafts: imported.drafts.map((d, i) => ({ ...d, source: { ...d.source, location: `${w.source.location} | Soru dayanağı: m.${data.questions[i].article}` } })) };
}
