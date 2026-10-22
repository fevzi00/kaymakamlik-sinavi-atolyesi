// Export the same offline app policy as a standalone, tracker-free HTML document.
// Does not publish or contact a hosting provider.
import {readFileSync, mkdirSync, writeFileSync} from 'node:fs';
import {fileURLToPath} from 'node:url';
const source = new URL('../apps/kaymakam_app/assets/legal/privacy-tr.txt', import.meta.url);
const folder = new URL(process.argv.includes('--site')
  ? '../sites/kaymakam-privacy/dist/'
  : '../.local/store/privacy/', import.meta.url);
const escape = s => s.replaceAll('&', '&amp;').replaceAll('<', '&lt;').replaceAll('>', '&gt;').replaceAll('"', '&quot;');
const paragraphs = readFileSync(source, 'utf8').trim().split(/\r?\n\r?\n/);
const html = `<!doctype html>
<html lang="tr"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<meta name="description" content="Kaymakamlık Sınavı Atölyesi gizlilik politikası — Serena Ed-Tech">
<title>Gizlilik politikası · Kaymakamlık Sınavı Atölyesi</title>
<style>body{margin:0;background:#faf9f6;color:#252529;font:17px/1.75 system-ui,sans-serif}main{max-width:760px;margin:auto;padding:40px 22px 72px}h1{font-size:26px;line-height:1.3}p{white-space:pre-line;overflow-wrap:anywhere}footer{margin-top:36px;border-top:1px solid #ddd;padding-top:16px;color:#555}a{color:#6540a0}</style></head>
<body><main><h1>Gizlilik politikası</h1>${paragraphs.map(p => `<p>${escape(p)}</p>`).join('\n')}
<footer>Serena Ed-Tech · <a href="mailto:fevziucak.dev@gmail.com">fevziucak.dev@gmail.com</a></footer></main></body></html>`;
mkdirSync(folder, {recursive: true});
writeFileSync(new URL('index.html', folder), html, 'utf8');
console.log(fileURLToPath(new URL('index.html', folder)));
