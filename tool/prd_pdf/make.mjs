// Turns docs/prd/*.md into PDFs in docs/prd/pdf/. README.md becomes 00-overview.pdf.
// Needs Google Chrome. Set CHROME if it isn't in the default Windows folder.
import { execFileSync } from 'node:child_process';
import fs from 'node:fs';
import os from 'node:os';
import path from 'node:path';
import { fileURLToPath, pathToFileURL } from 'node:url';
import { marked } from 'marked';

const chrome =
  process.env.CHROME ?? 'C:/Program Files/Google/Chrome/Application/chrome.exe';
const here = path.dirname(fileURLToPath(import.meta.url));
const source = path.resolve(here, '../../docs/prd');
const output = path.join(source, 'pdf');

const css = `
@page { size: A4; margin: 18mm 16mm; }
body { font: 10.5pt/1.5 "Segoe UI", Arial, sans-serif; color: #1c2430; margin: 0; }
h1 { font-size: 21pt; margin: 0 0 10pt; color: #17406d; }
h2 { font-size: 13.5pt; margin: 18pt 0 6pt; color: #17406d; break-after: avoid; }
p { margin: 5pt 0; }
ul, ol { margin: 5pt 0; padding-left: 18pt; }
li { margin: 2pt 0; }
p:has(+ table), p:has(+ ul), p:has(+ ol) { break-after: avoid; }
table { border-collapse: collapse; width: 100%; margin: 7pt 0; font-size: 9.5pt; }
th, td { border: 1px solid #c3cbd6; padding: 4pt 6pt; text-align: left; vertical-align: top; }
th { background: #eaf0f7; }
tr { break-inside: avoid; }
thead { display: table-header-group; }
.id { white-space: nowrap; }
code { font-family: Consolas, monospace; font-size: 9.2pt; }
img { display: block; margin: 8pt auto; max-height: 105mm; max-width: 85%; }
`;

fs.mkdirSync(output, { recursive: true });
const temp = fs.mkdtempSync(path.join(os.tmpdir(), 'prd-pdf-'));
try {
  for (const file of fs.readdirSync(source).filter((f) => f.endsWith('.md'))) {
    const name = file === 'README.md' ? '00-overview' : path.parse(file).name;
    const markdown = fs.readFileSync(path.join(source, file), 'utf8');
    const title = markdown.match(/^# (.*)/)[1];
    const body = marked
      .parse(markdown)
      .replace(/<a href="[^"]*\.md">(.*?)<\/a>/g, '$1')
      .replace(/<td>([A-Z]+(?:-US)?-\d+)<\/td>/g, '<td class="id">$1</td>');
    const html = path.join(temp, `${name}.html`);
    fs.writeFileSync(
      html,
      `<!DOCTYPE html><html lang="en"><head><meta charset="utf-8">` +
        `<base href="${pathToFileURL(source).href}/"><title>${title}</title>` +
        `<style>${css}</style></head><body>${body}</body></html>`,
    );
    const pdf = path.join(output, `${name}.pdf`);
    fs.rmSync(pdf, { force: true });
    execFileSync(
      chrome,
      [
        '--headless=new',
        `--user-data-dir=${path.join(temp, 'profile')}`,
        '--no-pdf-header-footer',
        `--print-to-pdf=${pdf}`,
        pathToFileURL(html).href,
      ],
      { stdio: 'ignore' },
    );
    if (!fs.existsSync(pdf)) throw new Error(`Chrome did not create ${pdf}`);
    console.log(`docs/prd/pdf/${name}.pdf`);
  }
} finally {
  fs.rmSync(temp, { recursive: true, force: true, maxRetries: 10, retryDelay: 300 });
}
