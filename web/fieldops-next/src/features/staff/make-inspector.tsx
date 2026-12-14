'use client';

import { useMutation, useQueryClient } from '@tanstack/react-query';
import { api, unwrap, type Schemas } from '@/api/client';
import { useLocale } from '@/shared/i18n/locale';
import { ErrorBanner } from '@/shared/ui/error-banner';

/** A ward inspector confirms making one of their ward's workers an inspector. */
export function MakeInspector({ staff, onDone }: { staff: Schemas['StaffProfileDto']; onDone(): void }) {
  const { t, pick } = useLocale();
  const L = (en: string, mr: string) => pick({ en, mr });
  const queryClient = useQueryClient();
  const save = useMutation({
    mutationFn: () =>
      unwrap(
        api.POST('/api/v1/staff/{id}/make-inspector', {
          params: { path: { id: staff.id } },
          body: { expectedVersion: staff.version },
        }),
      ),
    onSuccess: async () => {
      await queryClient.invalidateQueries({ queryKey: ['staff'] });
      onDone();
    },
  });

  return (
    <div className="space-y-4 text-sm">
      <ul className="list-disc space-y-1 pl-5 text-slate-700">
        <li>{L('They will report to you and leave their present squad.', 'ते तुम्हाला रिपोर्ट करतील आणि सध्याच्या पथकातून बाहेर येतील.')}</li>
        <li>
          {L(
            'They can lead a team from today, and add workers to it.',
            'ते आजपासून पथकाचे नेतृत्व करू शकतील आणि त्यात कामगार जोडू शकतील.',
          )}
        </li>
        <li>
          {L(
            'They are signed out and must sign in again, so do this outside their shift if you can.',
            'ते साइन आउट होतील व पुन्हा साइन इन करावे लागेल, म्हणून शक्यतो त्यांची शिफ्ट नसताना हे करा.',
          )}
        </li>
        <li>{L('Only an administrator can change this back.', 'हे फक्त प्रशासक पूर्ववत करू शकतात.')}</li>
      </ul>
      {save.isError ? <ErrorBanner error={save.error} /> : null}
      <div className="flex justify-end gap-2">
        <button type="button" className="btn-secondary" onClick={onDone}>
          {t('cancel')}
        </button>
        <button type="button" className="btn-primary" disabled={save.isPending} onClick={() => save.mutate()}>
          {save.isPending ? t('saving') : L('Make inspector', 'निरीक्षक करा')}
        </button>
      </div>
    </div>
  );
}
