'use client';

import { useMutation, useQuery, useQueryClient } from '@tanstack/react-query';
import { useState, type FormEvent } from 'react';
import { api, unwrap } from '@/api/client';
import { useLocale } from '@/shared/i18n/locale';
import { ErrorBanner } from '@/shared/ui/error-banner';
import { Field, Select, TextInput } from '@/shared/ui/fields';

const EMPTY = {
  employeeCode: '',
  fullName: '',
  fullNameMr: '',
  phone: '',
  inspectorId: '',
  department: '',
  shiftStart: '',
  shiftEnd: '',
};

/**
 * A ward inspector adds a worker to a squad in their ward. Role, ward and reporting line come
 * from the server; the worker is active at once and the administrators are notified.
 */
export function WorkerForm({ onDone }: { onDone(): void }) {
  const { t, pick } = useLocale();
  const L = (en: string, mr: string) => pick({ en, mr });
  const queryClient = useQueryClient();
  const [f, setF] = useState(EMPTY);
  const set = (key: keyof typeof EMPTY, value: string) => setF((s) => ({ ...s, [key]: value }));

  // The API limits this list to the caller's own ward.
  const inspectors = useQuery({
    queryKey: ['staff', 'inspectors'],
    queryFn: () =>
      unwrap(api.GET('/api/v1/staff', { params: { query: { role: 'INSPECTOR', isActive: true, pageSize: 100 } } })),
  });

  const save = useMutation({
    mutationFn: () =>
      unwrap(
        api.POST('/api/v1/staff/workers', {
          body: {
            employeeCode: f.employeeCode.trim(),
            fullName: f.fullName.trim(),
            fullNameMr: f.fullNameMr.trim() || undefined,
            phone: f.phone.trim(),
            inspectorId: f.inspectorId,
            department: f.department.trim() || undefined,
            shiftStart: f.shiftStart,
            shiftEnd: f.shiftEnd,
          },
        }),
      ),
    onSuccess: () => queryClient.invalidateQueries({ queryKey: ['staff'] }),
  });

  /** The squad's usual department and shift, ready to be changed. */
  const chooseInspector = (id: string) => {
    const lead = inspectors.data?.items.find((p) => p.id === id);
    setF((s) => ({
      ...s,
      inspectorId: id,
      department: lead?.department ?? s.department,
      shiftStart: lead?.shiftStart ?? s.shiftStart,
      shiftEnd: lead?.shiftEnd ?? s.shiftEnd,
    }));
  };

  const submit = (e: FormEvent) => {
    e.preventDefault();
    if (!save.isPending) save.mutate();
  };

  if (save.isSuccess) {
    const { staff, placedToday } = save.data;
    return (
      <div className="space-y-4 text-sm">
        <p className="font-medium text-green-700" role="status">
          {L(
            `${staff.fullName} (${staff.employeeCode}) is added and active.`,
            `${staff.fullNameMr ?? staff.fullName} (${staff.employeeCode}) यांना जोडले असून ते सक्रिय आहेत.`,
          )}{' '}
          {placedToday
            ? L('They are in today’s team.', 'ते आजच्या पथकात आहेत.')
            : L(
                'They join the team when the day’s placements are generated.',
                'दिवसाचे नियोजन तयार केल्यावर ते पथकात येतील.',
              )}
        </p>
        <p className="text-slate-600">
          {L('Before the first check-in:', 'पहिल्या चेक-इनपूर्वी:')}
        </p>
        <ol className="list-decimal space-y-1 pl-5 text-slate-600">
          <li>
            {L(
              'The worker signs in to the app with this mobile number and agrees to the privacy notice.',
              'कामगाराने या मोबाइल क्रमांकाने अ‍ॅपमध्ये साइन इन करून गोपनीयता सूचनेला संमती द्यावी.',
            )}
          </li>
          <li>{L('You enrol their face with Enrol on this page.', 'तुम्ही या पानावरील नोंदणी बटणाने त्यांचा चेहरा नोंदवा.')}</li>
        </ol>
        <div className="flex justify-end gap-2">
          <button
            type="button"
            className="btn-secondary"
            onClick={() => {
              save.reset();
              setF((s) => ({ ...s, employeeCode: '', fullName: '', fullNameMr: '', phone: '' }));
            }}
          >
            {L('Add another', 'आणखी एक जोडा')}
          </button>
          <button type="button" className="btn-primary" onClick={onDone}>
            {L('Done', 'पूर्ण')}
          </button>
        </div>
      </div>
    );
  }

  return (
    <form onSubmit={submit} className="space-y-4">
      <div className="grid grid-cols-1 gap-3 sm:grid-cols-2">
        <Field label={L('Reports to (inspector)', 'वरिष्ठ (निरीक्षक)')}>
          <Select
            required
            value={f.inspectorId}
            onChange={(e) => chooseInspector(e.target.value)}
            placeholder="—"
            options={(inspectors.data?.items ?? []).map((p) => ({
              value: p.id,
              label: `${pick({ en: p.fullName, mr: p.fullNameMr })} (${p.employeeCode})`,
            }))}
          />
        </Field>
        <Field label={L('Employee code', 'कर्मचारी कोड')}>
          <TextInput
            required
            minLength={2}
            maxLength={20}
            value={f.employeeCode}
            onChange={(e) => set('employeeCode', e.target.value)}
          />
        </Field>
        <Field label={L('Full name (English)', 'पूर्ण नाव (इंग्रजी)')}>
          <TextInput required minLength={2} maxLength={100} value={f.fullName} onChange={(e) => set('fullName', e.target.value)} />
        </Field>
        <Field label={L('Full name (Marathi, optional)', 'पूर्ण नाव (मराठी, ऐच्छिक)')}>
          <TextInput maxLength={100} value={f.fullNameMr} onChange={(e) => set('fullNameMr', e.target.value)} />
        </Field>
        <Field
          label={L('Mobile number', 'मोबाइल क्रमांक')}
          hint={L('The worker signs in to the app with it', 'कामगार याच क्रमांकाने अ‍ॅपमध्ये साइन इन करतो')}
        >
          <TextInput required inputMode="tel" minLength={10} maxLength={16} value={f.phone} onChange={(e) => set('phone', e.target.value)} />
        </Field>
        <Field label={L('Department (optional)', 'विभाग (ऐच्छिक)')}>
          <TextInput maxLength={100} value={f.department} onChange={(e) => set('department', e.target.value)} />
        </Field>
        <Field label={L('Shift start', 'शिफ्ट सुरू')}>
          <TextInput type="time" required value={f.shiftStart} onChange={(e) => set('shiftStart', e.target.value)} />
        </Field>
        <Field label={L('Shift end', 'शिफ्ट संपते')}>
          <TextInput type="time" required value={f.shiftEnd} onChange={(e) => set('shiftEnd', e.target.value)} />
        </Field>
      </div>
      {inspectors.isError ? <ErrorBanner error={inspectors.error} onRetry={() => inspectors.refetch()} /> : null}
      {inspectors.data?.items.length === 0 ? (
        <p className="text-sm text-amber-700">
          {L(
            'Your ward has no inspector yet. Make one of the workers an inspector first.',
            'तुमच्या प्रभागात अजून निरीक्षक नाही. आधी एखाद्या कामगाराला निरीक्षक करा.',
          )}
        </p>
      ) : null}
      {save.isError ? <ErrorBanner error={save.error} /> : null}
      <div className="flex justify-end gap-2">
        <button type="button" className="btn-secondary" onClick={onDone}>
          {t('cancel')}
        </button>
        <button type="submit" className="btn-primary" disabled={save.isPending}>
          {save.isPending ? t('saving') : L('Add worker', 'कामगार जोडा')}
        </button>
      </div>
    </form>
  );
}
