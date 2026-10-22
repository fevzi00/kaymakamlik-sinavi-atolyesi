import sys,re
from pathlib import Path
from pypdf import PdfReader
law=sys.argv[1]
if not re.fullmatch(r'\d+',law):raise ValueError('Registered numeric id required')
text='\n'.join(p.extract_text() or '' for p in PdfReader(Path('.local/source-review-20261013c')/f'{law}.pdf').pages)
matches=list(re.finditer(r'(?:^|\n)\s*(?:MADDE|Madde)\s+(\d+)\s*[-–—]',text))
missing=False
for n in sys.argv[2:]:
 if not re.fullmatch(r'\d+',n):raise ValueError('Numeric article required')
 sections=[m for m in matches if m.group(1)==n]
 if not sections:
  print(f'MISSING ARTICLE {n} — automatic extraction is not evidence of reading')
  missing=True
  continue
 m=sections[0];i=matches.index(m);end=matches[i+1].start() if i+1<len(matches) else len(text)
 print(text[m.start():end])
if missing:sys.exit(1)
