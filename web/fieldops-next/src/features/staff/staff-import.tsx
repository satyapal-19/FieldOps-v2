'use client';

import { useQueryClient } from '@tanstack/react-query';
import { useState } from 'react';
import { api, unwrap, type Schemas } from '@/api/client';
import { csvRecords, downloadText, toCsv } from '@/shared/csv';
import { useLocale } from '@/shared/i18n/locale';
import { Badge } from '@/shared/ui/badge';
import { ErrorBanner } from '@/shared/ui/error-banner';

type Row = Schemas['ImportStaffRowDto'];
type Result = Schemas['ImportStaffRowResultDto'];

/** The API takes at most this many rows per request. */
const CHUNK = 500;

/** Columns of the template, in order; the file's header may use any case or spacing. */
const COLUMNS: { key: keyof Row; required?: boolean }[] = [
  { key: 'employeeCode', required: true },
  { key: 'fullName', required: true },
  { key: 'fullNameMr' },
  { key: 'phone', required: true },
  { key: 'role', required: true },
  { key: 'wardCode' },
  { key: 'officeCode' },
  { key: 'reportsToCode' },
  { key: 'department' },
  { key: 'shiftStart' },
  { key: 'shiftEnd' },
  { key: 'initialPassword' },
];

const EXAMPLE = [
  ['SMK-WI-001', 'Ramesh Jadhav', 'रमेश जाधव', '9800000001', 'WARD_INSPECTOR', 'W01', '', '', 'Sanitation', '06:00', '14:00', 'Change-Me-2026!'],
  ['SMK-I-001', 'Suresh Pawar', 'सुरेश पवार', '9800000002', 'INSPECTOR', 'W01', '', 'SMK-WI-001', 'Sanitation', '06:00', '14:00', ''],
  ['SMK-W-001', 'Sunil Patil', 'सुनील पाटील', '9800000003', 'WORKER', 'W01', '', 'SMK-I-001', 'Sanitation', '06:00', '14:00', ''],
  ['SMK-OS-001', 'Anita Kulkarni', 'अनिता कुलकर्णी', '9800000004', 'OFFICE_STAFF', '', 'HQ', '', 'Administration', '10:00', '18:00', 'Change-Me-2026!'],
];

const normalise = (key: string) => key.toLowerCase();

function toRows(records: Record<string, string>[]): Row[] {
  return records.map((r) => {
    const row = {} as Record<string, string>;
    for (const { key } of COLUMNS) {
      const value = r[normalise(key)];
      if (value) row[key] = value;
    }
    return {
      employeeCode: row.employeeCode ?? '',
      fullName: row.fullName ?? '',
      phone: row.phone ?? '',
      role: row.role ?? '',
      ...row,
    } as Row;
  });
}

/**
 * Creates many staff at once from a CSV file (Excel: "Save as CSV UTF-8"). Rows go to
 * POST /staff/import in batches of 500, each row checked by the same rules as the form.
 * Rows already on file are left alone, so a fixed file can be uploaded again.
 */
export function StaffImport({ onDone }: { onDone(): void }) {
  const { pick } = useLocale();
  const L = (en: string, mr: string) => pick({ en, mr });
  const queryClient = useQueryClient();
  const [fileName, setFileName] = useState('');
  const [rows, setRows] = useState<Row[]>([]);
  const [missing, setMissing] = useState<string[]>([]);
  const [results, setResults] = useState<Result[] | null>(null);
  const [sent, setSent] = useState(0);
  const [running, setRunning] = useState(false);
  const [error, setError] = useState<unknown>(null);

  const readFile = async (file: File | undefined) => {
    setResults(null);
    setError(null);
    if (!file) return;
    setFileName(file.name);
    const { headers, records } = csvRecords(await file.text());
    const have = new Set(headers.map((h) => h.toLowerCase().replace(/[\s_-]/g, '')));
    setMissing(COLUMNS.filter((c) => c.required && !have.has(normalise(c.key))).map((c) => c.key));
    setRows(toRows(records));
  };

  const run = async () => {
    setRunning(true);
    setError(null);
    setSent(0);
    const all: Result[] = [];
    try {
      for (let start = 0; start < rows.length; start += CHUNK) {
        const chunk = rows.slice(start, start + CHUNK);
        const res = await unwrap(api.POST('/api/v1/staff/import', { body: { rows: chunk } }));
        // Row numbers in the answer count within the chunk; turn them into file rows.
        all.push(...res.results.map((r) => ({ ...r, row: r.row + start })));
        setSent(start + chunk.length);
      }
    } catch (e) {
      setError(e);
    } finally {
      setResults(all);
      setRunning(false);
      await queryClient.invalidateQueries({ queryKey: ['staff'] });
    }
  };

  const failed = results?.filter((r) => r.status === 'FAILED') ?? [];
  const count = (status: Result['status']) => results?.filter((r) => r.status === status).length ?? 0;

  const downloadFailed = () => {
    const header = [...COLUMNS.map((c) => c.key), 'error'];
    const lines = failed.map((f) => {
      const source = rows[f.row - 1] as Record<string, string | undefined>;
      // Passwords are not written back out: type them again in the fixed file.
      return [...COLUMNS.map((c) => (c.key === 'initialPassword' ? '' : (source?.[c.key] ?? ''))), f.reason ?? f.code ?? ''];
    });
    downloadText('staff-import-errors.csv', toCsv([header, ...lines]));
  };

  return (
    <div className="space-y-4 text-sm">
      <ol className="list-decimal space-y-1 pl-5 text-slate-700">
        <li>
          {L('Download the template and fill one row per person.', 'नमुना फाइल डाउनलोड करा आणि प्रत्येक व्यक्तीसाठी एक ओळ भरा.')}{' '}
          <button
            type="button"
            className="text-smkc underline"
            onClick={() => downloadText('staff-import-template.csv', toCsv([COLUMNS.map((c) => c.key), ...EXAMPLE]))}
          >
            {L('Download template', 'नमुना डाउनलोड करा')}
          </button>
        </li>
        <li>
          {L(
            'Roles: ADMIN, WARD_INSPECTOR, INSPECTOR, WORKER, OFFICE_STAFF. Field roles need wardCode, office staff need officeCode. reportsToCode is the manager’s employee code (one rank up).',
            'भूमिका: ADMIN, WARD_INSPECTOR, INSPECTOR, WORKER, OFFICE_STAFF. क्षेत्रीय कर्मचाऱ्यांना wardCode, कार्यालयीन कर्मचाऱ्यांना officeCode आवश्यक. reportsToCode म्हणजे वरिष्ठांचा कर्मचारी कोड.',
          )}
        </li>
        <li>
          {L(
            'initialPassword only for ADMIN, WARD_INSPECTOR and OFFICE_STAFF (web sign-in). Delete the file after importing.',
            'initialPassword फक्त ADMIN, WARD_INSPECTOR आणि OFFICE_STAFF साठी (वेब लॉगिन). आयात झाल्यावर फाइल हटवा.',
          )}
        </li>
        <li>{L('In Excel save as “CSV UTF-8”, then choose the file below.', 'Excel मध्ये “CSV UTF-8” म्हणून जतन करा आणि खाली फाइल निवडा.')}</li>
      </ol>

      <input
        type="file"
        accept=".csv,text/csv"
        disabled={running}
        onChange={(e) => readFile(e.target.files?.[0])}
        className="block w-full text-sm"
      />

      {fileName && results === null ? (
        missing.length > 0 ? (
          <p className="rounded bg-red-50 p-3 text-red-800">
            {L('Missing columns: ', 'हे स्तंभ नाहीत: ')}
            <span className="font-mono">{missing.join(', ')}</span>
          </p>
        ) : (
          <p className="text-slate-700">
            {L(`${rows.length} people in ${fileName}.`, `${fileName} मध्ये ${rows.length} व्यक्ती.`)}
          </p>
        )
      ) : null}

      {running ? (
        <p className="text-slate-700">
          {L(`Importing… ${sent} of ${rows.length}`, `आयात सुरू… ${rows.length} पैकी ${sent}`)}
        </p>
      ) : null}

      {error ? <ErrorBanner error={error} /> : null}

      {results ? (
        <div className="space-y-3">
          <div className="flex flex-wrap gap-2">
            <Badge tone="green">{L(`${count('CREATED')} created`, `${count('CREATED')} नवीन`)}</Badge>
            <Badge tone="slate">{L(`${count('EXISTS')} already on file`, `${count('EXISTS')} आधीच नोंद`)}</Badge>
            <Badge tone={failed.length ? 'red' : 'slate'}>{L(`${failed.length} failed`, `${failed.length} अयशस्वी`)}</Badge>
          </div>
          {failed.length > 0 ? (
            <>
              <div className="max-h-64 overflow-auto rounded border">
                <table className="w-full text-left text-xs">
                  <thead className="bg-slate-50">
                    <tr>
                      <th className="p-2">{L('Row', 'ओळ')}</th>
                      <th className="p-2">{L('Code', 'कोड')}</th>
                      <th className="p-2">{L('Problem', 'अडचण')}</th>
                    </tr>
                  </thead>
                  <tbody>
                    {failed.map((f) => (
                      <tr key={f.row} className="border-t">
                        <td className="p-2 font-mono">{f.row + 1}</td>
                        <td className="p-2 font-mono">{f.employeeCode}</td>
                        <td className="p-2">{f.reason ?? f.code}</td>
                      </tr>
                    ))}
                  </tbody>
                </table>
              </div>
              <p className="text-xs text-slate-600">
                {L(
                  'Row numbers match the spreadsheet (row 1 is the header). Fix the rows and upload the file again: people already created are skipped.',
                  'ओळ क्रमांक स्प्रेडशीटप्रमाणे (ओळ 1 शीर्षक). चुका दुरुस्त करून फाइल पुन्हा अपलोड करा: आधी तयार झालेले वगळले जातील.',
                )}
              </p>
              <button type="button" className="btn-secondary" onClick={downloadFailed}>
                {L('Download failed rows', 'अयशस्वी ओळी डाउनलोड करा')}
              </button>
            </>
          ) : null}
        </div>
      ) : null}

      <div className="flex justify-end gap-2 pt-2">
        <button type="button" className="btn-secondary" onClick={onDone} disabled={running}>
          {L('Close', 'बंद करा')}
        </button>
        <button
          type="button"
          className="btn-primary"
          disabled={running || rows.length === 0 || missing.length > 0 || results !== null}
          onClick={run}
        >
          {L(`Import ${rows.length || ''}`.trim(), `${rows.length || ''} आयात करा`.trim())}
        </button>
      </div>
    </div>
  );
}
