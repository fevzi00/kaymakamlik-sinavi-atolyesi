import json
import re
from pathlib import Path
root = Path('tmp/pdfs/source-review-20261013')
for key in ['administrative-2026', 'administrative-citlak', 'mih-selection', 'human-rights', 'history', 'turkey-economy']:
    doc = json.loads((root / f'{key}.json').read_text(encoding='utf-8'))
    rows = []
    for page in doc['pages']:
        lines = [re.sub(r'\s+', ' ', s).strip() for s in page['text'].splitlines() if s.strip()]
        headings = [s for s in lines if len(s) > 5 and len(s) < 150 and (s.isupper() or re.match(r'^(Bölüm|ÜNİTE|\d+[.)] |[IVX]+[.)] )', s))]
        rows.append(f"PDF {page['page']:03}: " + ' | '.join(s[:125] for s in dict.fromkeys((lines[:2] + headings)[:7])))
    (root / f'{key}-index.txt').write_text('\n'.join(rows), encoding='utf-8')
    print(key, doc['source']['pages'], doc['source']['needs_ocr'])
