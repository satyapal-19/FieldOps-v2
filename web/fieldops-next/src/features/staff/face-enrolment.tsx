'use client';

import { useMutation, useQuery, useQueryClient } from '@tanstack/react-query';
import { useRef, useState, type ChangeEvent } from 'react';
import { api, unwrap, type Schemas } from '@/api/client';
import { useLocale } from '@/shared/i18n/locale';
import { ErrorBanner } from '@/shared/ui/error-banner';
import { PrivacyConsent, useConsent } from './privacy-consent';

/** The API's limit for one photo, in base64 characters (it stays under the 100 kB body limit). */
const MAX_BASE64 = 96_000;
const MAX_SIDE = 1024;

/**
 * Shrinks a photo in the browser until it fits the API's limit. The file never leaves this
 * page in any other form, and the server keeps only the face data it computes from it.
 */
async function photoAsBase64(file: File): Promise<string> {
  const bitmap = await createImageBitmap(file, { imageOrientation: 'from-image' });
  try {
    let side = Math.min(MAX_SIDE, Math.max(bitmap.width, bitmap.height));
    for (let attempt = 0; attempt < 6; attempt++, side = Math.round(side * 0.8)) {
      const scale = side / Math.max(bitmap.width, bitmap.height);
      const canvas = document.createElement('canvas');
      canvas.width = Math.round(bitmap.width * scale);
      canvas.height = Math.round(bitmap.height * scale);
      canvas.getContext('2d')?.drawImage(bitmap, 0, 0, canvas.width, canvas.height);
      const base64 = canvas.toDataURL('image/jpeg', 0.85).split(',')[1] ?? '';
      if (base64.length > 0 && base64.length <= MAX_BASE64) return base64;
    }
  } finally {
    bitmap.close();
  }
  throw new Error('The photo could not be made small enough');
}

/** A person's enrolment photos: add up to five, or clear them to start again. */
export function FaceEnrolment({ staff }: { staff: Schemas['StaffProfileDto'] }) {
  const { pick } = useLocale();
  const L = (en: string, mr: string) => pick({ en, mr });
  const queryClient = useQueryClient();
  const input = useRef<HTMLInputElement>(null);
  const [added, setAdded] = useState(false);
  const consent = useConsent(staff.id);
  const key = ['face', 'enrolments', staff.id];

  const list = useQuery({
    queryKey: key,
    queryFn: () =>
      unwrap(api.GET('/api/v1/face/enrolments/{staffId}', { params: { path: { staffId: staff.id } } })),
  });

  const enrol = useMutation({
    mutationFn: async (file: File) =>
      unwrap(
        api.POST('/api/v1/face/enrolments', {
          body: { staffId: staff.id, imageBase64: await photoAsBase64(file) },
        }),
      ),
    onSuccess: () => {
      setAdded(true);
      return queryClient.invalidateQueries({ queryKey: key });
    },
  });

  const clear = useMutation({
    mutationFn: () =>
      unwrap(api.DELETE('/api/v1/face/enrolments/{staffId}', { params: { path: { staffId: staff.id } } })),
    onSuccess: () => {
      setAdded(false);
      return queryClient.invalidateQueries({ queryKey: key });
    },
  });

  const onFile = (event: ChangeEvent<HTMLInputElement>) => {
    const file = event.target.files?.[0];
    event.target.value = '';
    setAdded(false);
    if (file) enrol.mutate(file);
  };

  const count = list.data?.items.length ?? 0;
  const remaining = list.data?.remaining ?? 0;
  const busy = enrol.isPending || clear.isPending;

  return (
    <div className="space-y-4">
      <PrivacyConsent staffId={staff.id} />
      <p className="text-sm text-slate-600">
        {L(
          'Use 3 to 5 clear photos of this person alone, facing the camera. The photos are not kept; only the face data computed from them is stored.',
          'या व्यक्तीचे ३ ते ५ स्पष्ट फोटो वापरा, चेहरा कॅमेऱ्याकडे आणि फोटोत एकटीच व्यक्ती असावी. फोटो जतन केले जात नाहीत; त्यांवरून काढलेली चेहऱ्याची माहितीच जतन होते.',
        )}
      </p>
      {list.isError ? <ErrorBanner error={list.error} onRetry={() => list.refetch()} /> : null}
      {enrol.isError ? <ErrorBanner error={enrol.error} /> : null}
      {clear.isError ? <ErrorBanner error={clear.error} /> : null}
      {list.data ? (
        <p className="font-medium" aria-live="polite">
          {L(`${count} of 5 photos enrolled`, `५ पैकी ${count} फोटो नोंदवले`)}
          {added ? ` · ${L('Photo added', 'फोटो जोडला')}` : ''}
        </p>
      ) : null}
      <input ref={input} type="file" accept="image/*" className="hidden" onChange={onFile} />
      <div className="flex flex-wrap gap-2">
        <button
          type="button"
          className="btn-primary"
          disabled={busy || !list.data || remaining === 0 || !consent.data?.hasConsent}
          onClick={() => input.current?.click()}
        >
          {enrol.isPending ? L('Checking photo…', 'फोटो तपासत आहे…') : L('Add photo', 'फोटो जोडा')}
        </button>
        <button
          type="button"
          className="btn-secondary"
          disabled={busy || count === 0}
          onClick={() => {
            if (window.confirm(L('Remove all enrolled photos for this person?', 'या व्यक्तीचे सर्व नोंदवलेले फोटो काढायचे?'))) {
              clear.mutate();
            }
          }}
        >
          {L('Remove all', 'सर्व काढा')}
        </button>
      </div>
    </div>
  );
}
