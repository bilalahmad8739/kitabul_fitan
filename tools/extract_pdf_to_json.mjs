import fs from 'fs';
import path from 'path';
import { createCanvas } from '@napi-rs/canvas';
import { createWorker } from 'tesseract.js';
import { getDocument } from 'pdfjs-dist/legacy/build/pdf.mjs';

const inputPath = process.argv[2];
const outputPath = process.argv[3];
const maxPagesArg = Number(process.argv[4] || '0');
const startPageArg = Number(process.argv[5] || '1');

if (!inputPath || !outputPath) {
  console.error('Usage: node tools/extract_pdf_to_json.mjs <input-pdf> <output-json> [max-pages] [start-page]');
  process.exit(1);
}

const loadingTask = getDocument({
  url: inputPath,
  useSystemFonts: true,
});

function normalizePageText(items) {
  const lines = [];
  let currentY = null;
  let currentLine = [];

  for (const item of items) {
    if (!('str' in item) || !item.str.trim()) {
      continue;
    }

    const y = item.transform?.[5] ?? 0;

    if (currentY !== null && Math.abs(y - currentY) > 4) {
      if (currentLine.length > 0) {
        lines.push(currentLine.join(' ').replace(/\s+/g, ' ').trim());
      }
      currentLine = [];
    }

    currentY = y;
    currentLine.push(item.str);
  }

  if (currentLine.length > 0) {
    lines.push(currentLine.join(' ').replace(/\s+/g, ' ').trim());
  }

  return lines.join('\n').trim();
}

try {
  const pdf = await loadingTask.promise;
  const pages = [];
  const worker = await createWorker('urd');
  const startPage = Math.max(1, startPageArg);
  const endPage = maxPagesArg > 0
    ? Math.min(pdf.numPages, startPage + maxPagesArg - 1)
    : pdf.numPages;

  for (let pageNumber = startPage; pageNumber <= endPage; pageNumber += 1) {
    const page = await pdf.getPage(pageNumber);
    const textContent = await page.getTextContent();
    let text = normalizePageText(textContent.items);

    if (!text) {
      const viewport = page.getViewport({ scale: 2.5 });
      const canvas = createCanvas(viewport.width, viewport.height);
      const context = canvas.getContext('2d');

      await page.render({
        canvasContext: context,
        viewport,
      }).promise;

      const imageBuffer = await canvas.encode('png');
      const result = await worker.recognize(imageBuffer);
      text = result.data.text.replace(/\r\n/g, '\n').trim();
    }

    pages.push({
      page: pageNumber,
      text,
    });

    console.log(`Processed page ${pageNumber}/${endPage}`);
  }

  await worker.terminate();

  const output = {
    source: path.basename(inputPath),
    totalPagesInPdf: pdf.numPages,
    extractedFromPage: startPage,
    extractedToPage: endPage,
    extractedPageCount: pages.length,
    pages,
  };

  fs.mkdirSync(path.dirname(outputPath), { recursive: true });
  fs.writeFileSync(outputPath, JSON.stringify(output, null, 2), 'utf8');

  console.log(`Extracted pages ${startPage}-${endPage} to ${outputPath}`);
} catch (error) {
  console.error('PDF extraction failed.');
  console.error(error?.message ?? error);
  process.exit(1);
}
