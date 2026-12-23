import {
  CATEGORY_META,
  type CurrencyCode,
  type Expense,
  type SpendingLimits,
} from './expenses';

interface ZipEntry {
  name: string;
  data: Uint8Array;
}

const textEncoder = new TextEncoder();

function xmlEscape(input: string): string {
  return input
    .replace(/&/g, '&amp;')
    .replace(/</g, '&lt;')
    .replace(/>/g, '&gt;')
    .replace(/"/g, '&quot;')
    .replace(/'/g, '&apos;');
}

function buildCrc32Table(): Uint32Array {
  const table = new Uint32Array(256);
  for (let i = 0; i < 256; i++) {
    let c = i;
    for (let k = 0; k < 8; k++) {
      c = (c & 1) !== 0 ? (0xedb88320 ^ (c >>> 1)) >>> 0 : c >>> 1;
    }
    table[i] = c >>> 0;
  }
  return table;
}

const CRC32_TABLE = buildCrc32Table();

export function crc32(bytes: Uint8Array): number {
  let crc = 0xffffffff;
  for (let i = 0; i < bytes.length; i++) {
    crc = (CRC32_TABLE[(crc ^ bytes[i]) & 0xff] ^ (crc >>> 8)) >>> 0;
  }
  return (crc ^ 0xffffffff) >>> 0;
}

function buildStoredZip(entries: ZipEntry[]): Uint8Array<ArrayBuffer> {
  const localParts: Uint8Array[] = [];
  const centralParts: Uint8Array[] = [];
  let offset = 0;

  for (const entry of entries) {
    const nameBytes = textEncoder.encode(entry.name);
    const crc = crc32(entry.data);
    const size = entry.data.length;

    const localHeader = new Uint8Array(30 + nameBytes.length);
    const lv = new DataView(localHeader.buffer);
    lv.setUint32(0, 0x04034b50, true); // Local file header signature
    lv.setUint16(4, 20, true); // Version needed to extract (2.0)
    lv.setUint16(6, 0x0800, true); // UTF-8 flag
    lv.setUint16(8, 0, true); // Compression method 0 = STORE
    lv.setUint16(10, 0, true); // Mod time
    lv.setUint16(12, 0x5421, true); // Mod date
    lv.setUint32(14, crc, true);
    lv.setUint32(18, size, true);
    lv.setUint32(22, size, true);
    lv.setUint16(26, nameBytes.length, true);
    lv.setUint16(28, 0, true); // Extra field length
    localHeader.set(nameBytes, 30);

    localParts.push(localHeader, entry.data);

    const centralHeader = new Uint8Array(46 + nameBytes.length);
    const cv = new DataView(centralHeader.buffer);
    cv.setUint32(0, 0x02014b50, true); // Central directory signature
    cv.setUint16(4, 20, true); // Version made by
    cv.setUint16(6, 20, true); // Version needed
    cv.setUint16(8, 0x0800, true); // UTF-8 flag
    cv.setUint16(10, 0, true); // Method 0 = STORE
    cv.setUint16(12, 0, true);
    cv.setUint16(14, 0x5421, true);
    cv.setUint32(16, crc, true);
    cv.setUint32(20, size, true);
    cv.setUint32(24, size, true);
    cv.setUint16(28, nameBytes.length, true);
    cv.setUint16(30, 0, true);
    cv.setUint16(32, 0, true);
    cv.setUint16(34, 0, true);
    cv.setUint16(36, 0, true);
    cv.setUint32(38, 0, true);
    cv.setUint32(42, offset, true);
    centralHeader.set(nameBytes, 46);

    centralParts.push(centralHeader);
    offset += localHeader.length + entry.data.length;
  }

  let centralSize = 0;
  for (const part of centralParts) {
    centralSize += part.length;
  }

  const eocd = new Uint8Array(22);
  const ev = new DataView(eocd.buffer);
  ev.setUint32(0, 0x06054b50, true); // End of central directory signature
  ev.setUint16(4, 0, true);
  ev.setUint16(6, 0, true);
  ev.setUint16(8, entries.length, true);
  ev.setUint16(10, entries.length, true);
  ev.setUint32(12, centralSize, true);
  ev.setUint32(16, offset, true);
  ev.setUint16(20, 0, true);

  const totalLength = offset + centralSize + eocd.length;
  const output = new Uint8Array(totalLength);
  let cursor = 0;
  for (const part of localParts) {
    output.set(part, cursor);
    cursor += part.length;
  }
  for (const part of centralParts) {
    output.set(part, cursor);
    cursor += part.length;
  }
  output.set(eocd, cursor);
  return output;
}

function inlineStrCell(ref: string, value: string, styleIndex = 0): string {
  return `<c r="${ref}" t="inlineStr" s="${styleIndex}"><is><t>${xmlEscape(value)}</t></is></c>`;
}

function numberCell(ref: string, value: number, styleIndex = 2): string {
  const safe = Number.isFinite(value) ? value : 0;
  return `<c r="${ref}" s="${styleIndex}"><v>${safe.toFixed(2)}</v></c>`;
}

/**
 * Generates a standards-compliant OOXML Excel (.xlsx) workbook with two formatted
 * worksheets: "Expenses" (sortable/filterable table) and "Summary" (totals & limits).
 */
export function exportExpensesXlsx(
  expenses: Expense[],
  currency: CurrencyCode,
  limits: SpendingLimits
): Uint8Array<ArrayBuffer> {
  const sorted = [...expenses].sort((a, b) => {
    if (a.date !== b.date) return b.date.localeCompare(a.date);
    return b.createdAt - a.createdAt;
  });

  const lastRow = Math.max(1, sorted.length + 1);
  let sheet1Rows =
    `<row r="1">` +
    inlineStrCell('A1', 'Date', 1) +
    inlineStrCell('B1', 'Expense Name', 1) +
    inlineStrCell('C1', 'Category', 1) +
    inlineStrCell('D1', 'Amount', 1) +
    inlineStrCell('E1', 'Currency', 1) +
    `</row>`;

  let totalSpent = 0;
  let foodTotal = 0;
  let travelTotal = 0;
  let othersTotal = 0;

  sorted.forEach((expense, index) => {
    const r = index + 2;
    totalSpent += expense.amount;
    if (expense.category === 'food') foodTotal += expense.amount;
    else if (expense.category === 'travel') travelTotal += expense.amount;
    else othersTotal += expense.amount;

    sheet1Rows +=
      `<row r="${r}">` +
      inlineStrCell(`A${r}`, expense.date, 0) +
      inlineStrCell(`B${r}`, expense.name, 0) +
      inlineStrCell(`C${r}`, CATEGORY_META[expense.category].label, 0) +
      numberCell(`D${r}`, expense.amount, 2) +
      inlineStrCell(`E${r}`, currency, 0) +
      `</row>`;
  });

  const sheet1Xml =
    `<?xml version="1.0" encoding="UTF-8" standalone="yes"?>` +
    `<worksheet xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main">` +
    `<cols>` +
    `<col min="1" max="1" width="14" customWidth="1"/>` +
    `<col min="2" max="2" width="32" customWidth="1"/>` +
    `<col min="3" max="3" width="14" customWidth="1"/>` +
    `<col min="4" max="4" width="16" customWidth="1"/>` +
    `<col min="5" max="5" width="12" customWidth="1"/>` +
    `</cols>` +
    `<sheetData>${sheet1Rows}</sheetData>` +
    `<autoFilter ref="A1:E${lastRow}"/>` +
    `</worksheet>`;

  const summaryRows =
    `<row r="1">${inlineStrCell('A1', 'Metric', 1)}${inlineStrCell('B1', 'Value', 1)}</row>` +
    `<row r="2">${inlineStrCell('A2', 'Currency', 0)}${inlineStrCell('B2', currency, 0)}</row>` +
    `<row r="3">${inlineStrCell('A3', 'Total Entries', 0)}<c r="B3" s="0"><v>${sorted.length}</v></c></row>` +
    `<row r="4">${inlineStrCell('A4', 'Total Spent', 0)}${numberCell('B4', totalSpent, 2)}</row>` +
    `<row r="5">${inlineStrCell('A5', 'Food Total', 0)}${numberCell('B5', foodTotal, 2)}</row>` +
    `<row r="6">${inlineStrCell('A6', 'Travel Total', 0)}${numberCell('B6', travelTotal, 2)}</row>` +
    `<row r="7">${inlineStrCell('A7', 'Others Total', 0)}${numberCell('B7', othersTotal, 2)}</row>` +
    `<row r="8">${inlineStrCell('A8', 'Daily Limit', 0)}${numberCell('B8', limits.daily, 2)}</row>` +
    `<row r="9">${inlineStrCell('A9', 'Weekly Limit', 0)}${numberCell('B9', limits.weekly, 2)}</row>` +
    `<row r="10">${inlineStrCell('A10', 'Monthly Limit', 0)}${numberCell('B10', limits.monthly, 2)}</row>`;

  const sheet2Xml =
    `<?xml version="1.0" encoding="UTF-8" standalone="yes"?>` +
    `<worksheet xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main">` +
    `<cols>` +
    `<col min="1" max="1" width="24" customWidth="1"/>` +
    `<col min="2" max="2" width="18" customWidth="1"/>` +
    `</cols>` +
    `<sheetData>${summaryRows}</sheetData>` +
    `</worksheet>`;

  const contentTypesXml =
    `<?xml version="1.0" encoding="UTF-8" standalone="yes"?>` +
    `<Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types">` +
    `<Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/>` +
    `<Default Extension="xml" ContentType="application/xml"/>` +
    `<Override PartName="/xl/workbook.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.sheet.main+xml"/>` +
    `<Override PartName="/xl/worksheets/sheet1.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.worksheet+xml"/>` +
    `<Override PartName="/xl/worksheets/sheet2.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.worksheet+xml"/>` +
    `<Override PartName="/xl/styles.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.styles+xml"/>` +
    `</Types>`;

  const rootRelsXml =
    `<?xml version="1.0" encoding="UTF-8" standalone="yes"?>` +
    `<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">` +
    `<Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/officeDocument" Target="xl/workbook.xml"/>` +
    `</Relationships>`;

  const workbookXml =
    `<?xml version="1.0" encoding="UTF-8" standalone="yes"?>` +
    `<workbook xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main" xmlns:r="http://schemas.openxmlformats.org/officeDocument/2006/relationships">` +
    `<sheets>` +
    `<sheet name="Expenses" sheetId="1" r:id="rId1"/>` +
    `<sheet name="Summary" sheetId="2" r:id="rId2"/>` +
    `</sheets>` +
    `</workbook>`;

  const workbookRelsXml =
    `<?xml version="1.0" encoding="UTF-8" standalone="yes"?>` +
    `<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">` +
    `<Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/worksheet" Target="worksheets/sheet1.xml"/>` +
    `<Relationship Id="rId2" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/worksheet" Target="worksheets/sheet2.xml"/>` +
    `<Relationship Id="rId3" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/styles" Target="styles.xml"/>` +
    `</Relationships>`;

  const stylesXml =
    `<?xml version="1.0" encoding="UTF-8" standalone="yes"?>` +
    `<styleSheet xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main">` +
    `<fonts count="2">` +
    `<font><sz val="11"/><name val="Calibri"/></font>` +
    `<font><b/><sz val="11"/><color rgb="FFFFFFFF"/><name val="Calibri"/></font>` +
    `</fonts>` +
    `<fills count="3">` +
    `<fill><patternFill patternType="none"/></fill>` +
    `<fill><patternFill patternType="gray125"/></fill>` +
    `<fill><patternFill patternType="solid"><fgColor rgb="FF2563EB"/><bgColor indexed="64"/></patternFill></fill>` +
    `</fills>` +
    `<borders count="1"><border><left/><right/><top/><bottom/><diagonal/></border></borders>` +
    `<cellStyleXfs count="1"><xf numFmtId="0" fontId="0" fillId="0" borderId="0"/></cellStyleXfs>` +
    `<cellXfs count="3">` +
    `<xf numFmtId="0" fontId="0" fillId="0" borderId="0" xfId="0"/>` +
    `<xf numFmtId="0" fontId="1" fillId="2" borderId="0" xfId="0" applyFont="1" applyFill="1"/>` +
    `<xf numFmtId="4" fontId="0" fillId="0" borderId="0" xfId="0" applyNumberFormat="1"/>` +
    `</cellXfs>` +
    `</styleSheet>`;

  return buildStoredZip([
    { name: '[Content_Types].xml', data: textEncoder.encode(contentTypesXml) },
    { name: '_rels/.rels', data: textEncoder.encode(rootRelsXml) },
    { name: 'xl/workbook.xml', data: textEncoder.encode(workbookXml) },
    { name: 'xl/_rels/workbook.xml.rels', data: textEncoder.encode(workbookRelsXml) },
    { name: 'xl/styles.xml', data: textEncoder.encode(stylesXml) },
    { name: 'xl/worksheets/sheet1.xml', data: textEncoder.encode(sheet1Xml) },
    { name: 'xl/worksheets/sheet2.xml', data: textEncoder.encode(sheet2Xml) },
  ]);
}
