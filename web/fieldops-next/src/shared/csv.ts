/**
 * Small RFC 4180 CSV reader and writer for spreadsheet imports and exports.
 * Handles quoted fields, doubled quotes, commas and line breaks inside quotes,
 * CRLF or LF line ends and a UTF-8 byte-order mark (Excel's "CSV UTF-8").
 */
export function parseCsv(text: string): string[][] {
  const rows: string[][] = [];
  let row: string[] = [];
  let field = '';
  let quoted = false;
  const input = text.charCodeAt(0) === 0xfeff ? text.slice(1) : text;

  for (let i = 0; i < input.length; i++) {
    const c = input[i];
    if (quoted) {
      if (c === '"') {
        if (input[i + 1] === '"') {
          field += '"';
          i++;
        } else {
          quoted = false;
        }
      } else {
        field += c;
      }
    } else if (c === '"' && field === '') {
      quoted = true;
    } else if (c === ',') {
      row.push(field);
      field = '';
    } else if (c === '\n' || c === '\r') {
      if (c === '\r' && input[i + 1] === '\n') i++;
      row.push(field);
      rows.push(row);
      row = [];
      field = '';
    } else {
      field += c;
    }
  }
  if (field !== '' || row.length > 0) {
    row.push(field);
    rows.push(row);
  }
  // Drop blank lines (a trailing newline, or empty rows Excel leaves at the end).
  return rows.filter((r) => r.some((cell) => cell.trim() !== ''));
}

/** Header row plus data rows as objects keyed by header (case and spaces ignored). */
export function csvRecords(text: string): { headers: string[]; records: Record<string, string>[] } {
  const [head = [], ...body] = parseCsv(text);
  const headers = head.map((h) => h.trim());
  const keys = headers.map((h) => h.toLowerCase().replace(/[\s_-]/g, ''));
  const records = body.map((cells) => {
    const record: Record<string, string> = {};
    keys.forEach((key, i) => {
      if (key) record[key] = (cells[i] ?? '').trim();
    });
    return record;
  });
  return { headers, records };
}

const escape = (value: string) => (/[",\r\n]/.test(value) ? `"${value.replace(/"/g, '""')}"` : value);

/** CSV text with a byte-order mark, so Excel opens Marathi text correctly. */
export function toCsv(rows: readonly (readonly string[])[]): string {
  return '﻿' + rows.map((r) => r.map(escape).join(',')).join('\r\n') + '\r\n';
}

/** Starts a browser download of [text] as a file. */
export function downloadText(fileName: string, text: string, type = 'text/csv;charset=utf-8'): void {
  const url = URL.createObjectURL(new Blob([text], { type }));
  const a = document.createElement('a');
  a.href = url;
  a.download = fileName;
  a.click();
  setTimeout(() => URL.revokeObjectURL(url), 1000);
}

/** Saves rows as a CSV file (used by the reports page). */
export function downloadCsv(fileName: string, header: readonly string[], rows: readonly (string | number)[][]): void {
  downloadText(fileName, toCsv([header, ...rows.map((r) => r.map(String))]));
}
