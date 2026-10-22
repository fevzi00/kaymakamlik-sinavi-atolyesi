"""Read supplied PDFs, retaining physical page references and extraction gaps."""
import json
import hashlib
from pathlib import Path
from pypdf import PdfReader

source = Path('C:/Users/pc/Desktop/KAYMAKAMLIK')
output = Path('tmp/pdfs/source-review-20261013')
output.mkdir(parents=True, exist_ok=True)
files = [
    ('turkey-economy', '518931777-Kaymakamlık-icin-Turkiye-ekonomisi.pdf'),
    ('administrative-2026', '1062935086-I-dare-Hukuku-2026.pdf'),
    ('administrative-citlak', '1071146450-I-DARE-HUKUK-2026-ataberk-c-ıtlak.pdf'),
    ('history', 'İNKILAP-TARİHİ-VE-ATATÜRK-İLKELERİ.pdf'),
    ('human-rights', 'İNSAN-HAKLARI.pdf'),
    ('mih-selection', 'mih-secki.pdf'),
]
inventory = []
for key, name in files:
    path = source / name
    reader = PdfReader(path)
    pages = []
    for i, page in enumerate(reader.pages, 1):
        text = page.extract_text() or ''
        pages.append({'page': i, 'chars': len(text.strip()), 'text': text})
    item = {'id': key, 'path': str(path), 'name': name,
            'sha256': hashlib.sha256(path.read_bytes()).hexdigest(),
            'pages': len(pages), 'text_chars': sum(p['chars'] for p in pages),
            'needs_ocr': [p['page'] for p in pages if p['chars'] < 80],
            'metadata': {str(k):str(v) for k,v in (reader.metadata or {}).items()}}
    (output / f'{key}.json').write_text(json.dumps({'source': item, 'pages': pages}, ensure_ascii=False), encoding='utf-8')
    (output / f'{key}.txt').write_text('\n\n'.join(f'=== PDF PAGE {p["page"]} ===\n{p["text"]}' for p in pages), encoding='utf-8')
    inventory.append(item)
    print(json.dumps(item, ensure_ascii=False), flush=True)
(output / 'inventory.json').write_text(json.dumps(inventory, ensure_ascii=False, indent=2), encoding='utf-8')
