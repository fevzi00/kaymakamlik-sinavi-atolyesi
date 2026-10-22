import sys
import re
from pathlib import Path
from zipfile import ZipFile
from lxml import etree

law = sys.argv[1]
numbers = {int(x) for x in sys.argv[2:]}
if law not in {'4734', '4735'}:
    raise ValueError('Registered law required')
ns = {'w': 'http://schemas.openxmlformats.org/wordprocessingml/2006/main'}
with ZipFile(Path('.local/source-review-20261013b') / f'{law}.docx') as z:
    root = etree.fromstring(z.read('word/document.xml'))
    active = None
    for p in root.xpath('.//w:body//w:p', namespaces=ns):
        text = ''.join(p.xpath('.//w:t[not(ancestor::w:del)]/text()', namespaces=ns))
        # Consolidated copies append provisions from OTHER amendment laws.
        # Their article numbers must not be read as articles of the selected law.
        if re.search(r'KANUNA\s+İŞLENEMEYEN', text, re.IGNORECASE):
            break
        match = re.match(r'^\s*(?:Madde|MADDE)\s+(\d+)\s*[-–—]', text)
        if match:
            active = int(match[1])
        if active in numbers:
            print(text)
    if 'word/footnotes.xml' in z.namelist():
        notes = etree.fromstring(z.read('word/footnotes.xml'))
        for note in notes.xpath('.//w:footnote', namespaces=ns):
            text = ''.join(note.xpath('.//w:t/text()', namespaces=ns))
            if any(re.search(rf'\b{x}\s*(?:inci|nci|üncü|uncu|ıncı|ınci)', text) for x in numbers):
                print('DİPNOT:', text)
