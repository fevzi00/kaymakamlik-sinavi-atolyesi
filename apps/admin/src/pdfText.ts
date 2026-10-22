import * as pdfjs from 'pdfjs-dist';
import workerUrl from 'pdfjs-dist/build/pdf.worker.min.mjs?url';
pdfjs.GlobalWorkerOptions.workerSrc = workerUrl;

export async function extractPdf(file: File, start: number, end: number, forceOcr: boolean, signal: AbortSignal, progress: (text: string) => void) {
  if (file.size > 50 * 1024 * 1024) throw new Error('PDF en fazla 50 MB olabilir.');
  if (!Number.isInteger(start) || !Number.isInteger(end) || start < 1 || end < start || end - start >= 20) throw new Error('Bir işlemde en fazla 20 sayfalık geçerli bir aralık seç.');
  const task = pdfjs.getDocument({ data: await file.arrayBuffer() });
  let worker: Awaited<ReturnType<typeof import('tesseract.js')['createWorker']>> | undefined;
  const abort = () => { void task.destroy(); void worker?.terminate(); };
  signal.addEventListener('abort', abort, { once: true });
  try {
    if (signal.aborted) throw new Error('İptal edildi.');
    const pdf = await task.promise;
    if (end > pdf.numPages) throw new Error(`PDF ${pdf.numPages} sayfa; aralığı düzelt.`);
    const output: string[] = [];
    for (let n = start; n <= end; n++) {
      if (signal.aborted) throw new Error('İptal edildi.');
      progress(`Sayfa ${n}/${end} okunuyor…`);
      const page = await pdf.getPage(n);
      const content = await page.getTextContent();
      let text = content.items.map(item => 'str' in item ? item.str + (item.hasEOL ? '\n' : ' ') : '').join('');
      if (forceOcr || text.trim().length < 30) {
        if (!worker) {
          progress('Ücretsiz OCR dil dosyaları hazırlanıyor (ilk kullanımda internet gerekir)…');
          const { createWorker } = await import('tesseract.js');
          worker = await createWorker(['tur', 'eng']);
        }
        if (signal.aborted) throw new Error('İptal edildi.');
        progress(`Sayfa ${n}/${end}: cihazda OCR çalışıyor…`);
        const natural = page.getViewport({ scale: 1 });
        const viewport = page.getViewport({ scale: Math.min(2, 2400 / Math.max(natural.width, natural.height)) });
        const canvas = document.createElement('canvas');
        canvas.width = Math.ceil(viewport.width); canvas.height = Math.ceil(viewport.height);
        await page.render({ canvas, viewport }).promise;
        text = (await worker.recognize(canvas)).data.text;
        canvas.width = canvas.height = 0;
      }
      output.push(`[Sayfa ${n}]\n${text}`);
      page.cleanup();
    }
    return output.join('\n\n');
  } finally { signal.removeEventListener('abort', abort); await worker?.terminate(); await task.destroy(); }
}
