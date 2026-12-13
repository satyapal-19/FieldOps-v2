'use client';

import { useMutation, useQuery, useQueryClient } from '@tanstack/react-query';
import { useState } from 'react';
import { api, unwrap, type Schemas } from '@/api/client';
import { useLocale } from '@/shared/i18n/locale';
import { Badge } from '@/shared/ui/badge';
import { DataTable, type Column } from '@/shared/ui/data-table';
import { Dialog } from '@/shared/ui/dialog';
import { ErrorBanner } from '@/shared/ui/error-banner';
import { Field, Select, TextInput } from '@/shared/ui/fields';
import { PageHeader } from '@/shared/ui/page-header';

type Ward = Schemas['WardDto'];
type Office = Schemas['OfficeDto'];
type Zone = Ward['zone'];
const ZONES: Zone[] = ['SANGLI', 'MIRAJ', 'KUPWAD'];

type Shape = Record<string, unknown>;
type GeoObject = { type?: string; features?: unknown[]; geometry?: unknown; properties?: Record<string, unknown> };

/** Reads a GeoJSON file: one shape (Polygon, MultiPolygon or Feature) or a FeatureCollection. */
async function readGeoJson(file: File): Promise<GeoObject> {
  const value = JSON.parse(await file.text()) as GeoObject;
  if (!value || typeof value !== 'object' || !value.type) throw new Error('Not a GeoJSON file');
  return value;
}

const prop = (p: Record<string, unknown> | undefined, ...names: string[]) => {
  for (const n of names) {
    const hit = Object.entries(p ?? {}).find(([k]) => k.toLowerCase() === n.toLowerCase());
    if (hit && hit[1] !== null && hit[1] !== undefined && String(hit[1]).trim()) return String(hit[1]).trim();
  }
  return undefined;
};

/** Wards (prabhags, with boundaries) and corporation offices: ADMIN only. */
export function PlacesPage() {
  const { pick } = useLocale();
  const L = (en: string, mr: string) => pick({ en, mr });
  const [tab, setTab] = useState<'wards' | 'offices'>('wards');

  return (
    <div>
      <PageHeader title={L('Wards and offices', 'प्रभाग व कार्यालये')} />
      <div className="mb-4 flex gap-2">
        <button type="button" className={tab === 'wards' ? 'btn-primary' : 'btn-secondary'} onClick={() => setTab('wards')}>
          {L('Wards', 'प्रभाग')}
        </button>
        <button type="button" className={tab === 'offices' ? 'btn-primary' : 'btn-secondary'} onClick={() => setTab('offices')}>
          {L('Offices', 'कार्यालये')}
        </button>
      </div>
      {tab === 'wards' ? <WardsSection /> : <OfficesSection />}
    </div>
  );
}

function WardsSection() {
  const { t, pick } = useLocale();
  const L = (en: string, mr: string) => pick({ en, mr });
  const [editing, setEditing] = useState<Ward | 'new' | null>(null);
  const [bulk, setBulk] = useState(false);
  const list = useQuery({
    queryKey: ['wards', 'all'],
    queryFn: () => unwrap(api.GET('/api/v1/wards', { params: { query: { pageSize: 100 } } })),
  });

  const columns: Column<Ward>[] = [
    { key: 'code', header: L('Code', 'कोड'), cell: (w) => <span className="font-mono">{w.code}</span> },
    { key: 'name', header: t('name'), cell: (w) => pick({ en: w.name, mr: w.nameMr }) },
    { key: 'zone', header: L('Zone', 'विभाग'), cell: (w) => w.zone },
    {
      key: 'shape',
      header: L('Boundary', 'हद्द'),
      cell: (w) => String((w.boundary as { type?: string })?.type ?? '—'),
    },
    {
      key: 'status',
      header: t('status'),
      cell: (w) => <Badge tone={w.isActive ? 'green' : 'slate'}>{w.isActive ? t('active') : t('inactive')}</Badge>,
    },
  ];

  return (
    <div>
      <div className="mb-3 flex justify-end gap-2">
        <button type="button" className="btn-secondary" onClick={() => setBulk(true)}>
          {L('Load boundaries from GeoJSON', 'GeoJSON मधून हद्दी भरा')}
        </button>
        <button type="button" className="btn-primary" onClick={() => setEditing('new')}>
          {L('Add ward', 'प्रभाग जोडा')}
        </button>
      </div>
      {list.isError ? <ErrorBanner error={list.error} onRetry={() => list.refetch()} /> : null}
      <DataTable
        columns={columns}
        rows={list.data?.items}
        rowKey={(w) => w.id}
        loading={list.isPending}
        empty={t('noRecords')}
        onRowClick={(w) => setEditing(w)}
      />
      <Dialog
        open={editing !== null}
        title={editing === 'new' ? L('Add ward', 'प्रभाग जोडा') : L('Edit ward', 'प्रभाग बदला')}
        onClose={() => setEditing(null)}
      >
        {editing !== null ? (
          <PlaceForm kind="ward" key={editing === 'new' ? 'new' : editing.id} place={editing === 'new' ? null : editing} onDone={() => setEditing(null)} />
        ) : null}
      </Dialog>
      <Dialog open={bulk} wide title={L('Load ward boundaries', 'प्रभाग हद्दी भरा')} onClose={() => setBulk(false)}>
        {bulk ? <WardBulkLoad wards={list.data?.items ?? []} onDone={() => setBulk(false)} /> : null}
      </Dialog>
    </div>
  );
}

function OfficesSection() {
  const { t, pick } = useLocale();
  const L = (en: string, mr: string) => pick({ en, mr });
  const [editing, setEditing] = useState<Office | 'new' | null>(null);
  const list = useQuery({ queryKey: ['offices', 'all'], queryFn: () => unwrap(api.GET('/api/v1/offices')) });

  const columns: Column<Office>[] = [
    { key: 'code', header: L('Code', 'कोड'), cell: (o) => <span className="font-mono">{o.code}</span> },
    { key: 'name', header: t('name'), cell: (o) => pick({ en: o.name, mr: o.nameMr }) },
    { key: 'zone', header: L('Zone', 'विभाग'), cell: (o) => o.zone },
    { key: 'buffer', header: L('Buffer (m)', 'अंतर (मी)'), cell: (o) => o.bufferMeters },
    {
      key: 'status',
      header: t('status'),
      cell: (o) => <Badge tone={o.isActive ? 'green' : 'slate'}>{o.isActive ? t('active') : t('inactive')}</Badge>,
    },
  ];

  return (
    <div>
      <div className="mb-3 flex justify-end">
        <button type="button" className="btn-primary" onClick={() => setEditing('new')}>
          {L('Add office', 'कार्यालय जोडा')}
        </button>
      </div>
      {list.isError ? <ErrorBanner error={list.error} onRetry={() => list.refetch()} /> : null}
      <DataTable columns={columns} rows={list.data} rowKey={(o) => o.id} loading={list.isPending} empty={t('noRecords')} onRowClick={(o) => setEditing(o)} />
      <Dialog
        open={editing !== null}
        title={editing === 'new' ? L('Add office', 'कार्यालय जोडा') : L('Edit office', 'कार्यालय बदला')}
        onClose={() => setEditing(null)}
      >
        {editing !== null ? (
          <PlaceForm kind="office" key={editing === 'new' ? 'new' : editing.id} place={editing === 'new' ? null : editing} onDone={() => setEditing(null)} />
        ) : null}
      </Dialog>
    </div>
  );
}

/** Create or edit one ward or office. The shape comes from a GeoJSON file; the API validates it. */
function PlaceForm({ kind, place, onDone }: { kind: 'ward' | 'office'; place: Ward | Office | null; onDone(): void }) {
  const { t, pick } = useLocale();
  const L = (en: string, mr: string) => pick({ en, mr });
  const queryClient = useQueryClient();
  const office = kind === 'office' ? (place as Office | null) : null;
  const [code, setCode] = useState(place?.code ?? '');
  const [name, setName] = useState(place?.name ?? '');
  const [nameMr, setNameMr] = useState(place?.nameMr ?? '');
  const [zone, setZone] = useState<Zone>(place?.zone ?? 'SANGLI');
  const [buffer, setBuffer] = useState(String(office?.bufferMeters ?? 100));
  const [active, setActive] = useState(place?.isActive ?? true);
  const [shape, setShape] = useState<unknown>(null);
  const [fileError, setFileError] = useState('');

  const save = useMutation({
    mutationFn: async () => {
      const common = { name: name.trim(), nameMr: nameMr.trim(), zone };
      if (kind === 'ward') {
        if (!place) {
          return unwrap(api.POST('/api/v1/wards', { body: { ...common, code: code.trim(), boundary: shape as Shape } }));
        }
        return unwrap(
          api.PATCH('/api/v1/wards/{id}', {
            params: { path: { id: place.id } },
            body: { ...common, expectedVersion: place.version, isActive: active, ...(shape ? { boundary: shape as Shape } : {}) },
          }),
        );
      }
      const bufferMeters = Number(buffer);
      if (!place) {
        return unwrap(api.POST('/api/v1/offices', { body: { ...common, code: code.trim(), premises: shape as Shape, bufferMeters } }));
      }
      return unwrap(
        api.PATCH('/api/v1/offices/{id}', {
          params: { path: { id: place.id } },
          body: { ...common, bufferMeters, expectedVersion: place.version, isActive: active, ...(shape ? { premises: shape as Shape } : {}) },
        }),
      );
    },
    onSuccess: async () => {
      await queryClient.invalidateQueries({ queryKey: [kind === 'ward' ? 'wards' : 'offices'] });
      onDone();
    },
  });

  const pickFile = async (file: File | undefined) => {
    setFileError('');
    setShape(null);
    if (!file) return;
    try {
      const geo = await readGeoJson(file);
      if (geo.type === 'FeatureCollection') {
        if (geo.features?.length !== 1) throw new Error(L('This file has several shapes: use “Load boundaries from GeoJSON”.', 'या फाइलमध्ये अनेक आकार आहेत: “GeoJSON मधून हद्दी भरा” वापरा.'));
        setShape(geo.features[0]);
      } else {
        setShape(geo);
      }
    } catch (e) {
      setFileError(e instanceof Error ? e.message : String(e));
    }
  };

  const needsShape = !place && !shape;
  return (
    <form
      className="space-y-3"
      onSubmit={(e) => {
        e.preventDefault();
        save.mutate();
      }}
    >
      <Field label={L('Code', 'कोड')}>
        <TextInput value={code} disabled={!!place} required onChange={(e) => setCode(e.target.value)} />
      </Field>
      <Field label={L('Name (English)', 'नाव (इंग्रजी)')}>
        <TextInput value={name} required onChange={(e) => setName(e.target.value)} />
      </Field>
      <Field label={L('Name (Marathi)', 'नाव (मराठी)')}>
        <TextInput value={nameMr} required onChange={(e) => setNameMr(e.target.value)} />
      </Field>
      <Field label={L('Zone', 'विभाग')}>
        <Select value={zone} onChange={(e) => setZone(e.target.value as Zone)} options={ZONES.map((z) => ({ value: z, label: z }))} />
      </Field>
      {kind === 'office' ? (
        <Field label={L('Allowed distance outside the premises (m)', 'परिसराबाहेर मान्य अंतर (मी)')}>
          <TextInput type="number" min={0} max={500} value={buffer} onChange={(e) => setBuffer(e.target.value)} />
        </Field>
      ) : null}
      <Field
        label={kind === 'ward' ? L('Boundary (GeoJSON file)', 'हद्द (GeoJSON फाइल)') : L('Premises (GeoJSON file)', 'परिसर (GeoJSON फाइल)')}
        hint={place ? L('Leave empty to keep the current shape.', 'सध्याचा आकार ठेवायचा असल्यास रिकामे ठेवा.') : L('A Polygon or MultiPolygon, in longitude/latitude (WGS 84).', 'Polygon किंवा MultiPolygon, रेखांश/अक्षांश (WGS 84).')}
      >
        <input type="file" accept=".geojson,.json,application/geo+json,application/json" onChange={(e) => pickFile(e.target.files?.[0])} className="block w-full text-sm" />
      </Field>
      {fileError ? <p className="text-sm text-red-700">{fileError}</p> : null}
      {place ? (
        <label className="flex items-center gap-2 text-sm">
          <input type="checkbox" checked={active} onChange={(e) => setActive(e.target.checked)} />
          {t('active')}
        </label>
      ) : null}
      {save.isError ? <ErrorBanner error={save.error} /> : null}
      <div className="flex justify-end gap-2 pt-2">
        <button type="button" className="btn-secondary" onClick={onDone}>
          {L('Cancel', 'रद्द करा')}
        </button>
        <button type="submit" className="btn-primary" disabled={save.isPending || needsShape}>
          {L('Save', 'जतन करा')}
        </button>
      </div>
    </form>
  );
}

type BulkResult = { code: string; status: 'CREATED' | 'UPDATED' | 'FAILED'; reason?: string };

/**
 * Creates or updates every ward in a GeoJSON FeatureCollection (for example SMKMC's official
 * prabhag file). Each feature needs a `code` property; name, name_mr and zone fill new wards
 * and, when present, update existing ones.
 */
function WardBulkLoad({ wards, onDone }: { wards: Ward[]; onDone(): void }) {
  const { pick } = useLocale();
  const L = (en: string, mr: string) => pick({ en, mr });
  const queryClient = useQueryClient();
  const [features, setFeatures] = useState<GeoObject[]>([]);
  const [fileError, setFileError] = useState('');
  const [results, setResults] = useState<BulkResult[] | null>(null);
  const [running, setRunning] = useState(false);

  const pickFile = async (file: File | undefined) => {
    setFileError('');
    setResults(null);
    setFeatures([]);
    if (!file) return;
    try {
      const geo = await readGeoJson(file);
      if (geo.type !== 'FeatureCollection' || !Array.isArray(geo.features)) throw new Error('Expected a FeatureCollection');
      setFeatures(geo.features as GeoObject[]);
    } catch (e) {
      setFileError(e instanceof Error ? e.message : String(e));
    }
  };

  const run = async () => {
    setRunning(true);
    const out: BulkResult[] = [];
    for (const [i, f] of features.entries()) {
      const code = prop(f.properties, 'code', 'ward_code', 'prabhag', 'ward_no')?.toUpperCase();
      if (!code) {
        out.push({ code: `#${i + 1}`, status: 'FAILED', reason: 'no code property' });
        continue;
      }
      const name = prop(f.properties, 'name', 'name_en', 'ward_name');
      const nameMr = prop(f.properties, 'name_mr', 'namemr', 'name_marathi');
      const zone = prop(f.properties, 'zone')?.toUpperCase() as Zone | undefined;
      const feature = { type: 'Feature', geometry: f.geometry, properties: {} };
      const existing = wards.find((w) => w.code.toUpperCase() === code);
      try {
        if (existing) {
          await unwrap(
            api.PATCH('/api/v1/wards/{id}', {
              params: { path: { id: existing.id } },
              body: { expectedVersion: existing.version, boundary: feature, ...(name ? { name } : {}), ...(nameMr ? { nameMr } : {}), ...(zone ? { zone } : {}) },
            }),
          );
          out.push({ code, status: 'UPDATED' });
        } else {
          if (!name || !nameMr || !zone) throw new Error('a new ward needs name, name_mr and zone properties');
          await unwrap(api.POST('/api/v1/wards', { body: { code, name, nameMr, zone, boundary: feature } }));
          out.push({ code, status: 'CREATED' });
        }
      } catch (e) {
        out.push({ code, status: 'FAILED', reason: e instanceof Error ? e.message : String(e) });
      }
    }
    setResults(out);
    setRunning(false);
    await queryClient.invalidateQueries({ queryKey: ['wards'] });
  };

  return (
    <div className="space-y-4 text-sm">
      <p className="text-slate-700">
        {L(
          'Choose a GeoJSON FeatureCollection with one feature per ward. Each feature needs a code property; new wards also need name, name_mr and zone (SANGLI, MIRAJ or KUPWAD). Wards whose code is already on file get the new boundary.',
          'प्रत्येक प्रभागासाठी एक feature असलेली GeoJSON FeatureCollection निवडा. प्रत्येक feature ला code आवश्यक; नवीन प्रभागांना name, name_mr आणि zone (SANGLI, MIRAJ किंवा KUPWAD) देखील. आधी नोंद असलेल्या प्रभागांची हद्द बदलली जाईल.',
        )}
      </p>
      <input type="file" accept=".geojson,.json,application/geo+json,application/json" disabled={running} onChange={(e) => pickFile(e.target.files?.[0])} className="block w-full" />
      {fileError ? <p className="text-red-700">{fileError}</p> : null}
      {features.length > 0 && !results ? <p>{L(`${features.length} shapes in the file.`, `फाइलमध्ये ${features.length} आकार.`)}</p> : null}
      {results ? (
        <div className="max-h-64 overflow-auto rounded border">
          <table className="w-full text-left text-xs">
            <tbody>
              {results.map((r, i) => (
                <tr key={i} className="border-t">
                  <td className="p-2 font-mono">{r.code}</td>
                  <td className="p-2">
                    <Badge tone={r.status === 'FAILED' ? 'red' : 'green'}>{r.status}</Badge>
                  </td>
                  <td className="p-2">{r.reason}</td>
                </tr>
              ))}
            </tbody>
          </table>
        </div>
      ) : null}
      <div className="flex justify-end gap-2">
        <button type="button" className="btn-secondary" onClick={onDone} disabled={running}>
          {L('Close', 'बंद करा')}
        </button>
        <button type="button" className="btn-primary" onClick={run} disabled={running || features.length === 0 || results !== null}>
          {running ? L('Loading…', 'भरत आहे…') : L('Load', 'भरा')}
        </button>
      </div>
    </div>
  );
}
