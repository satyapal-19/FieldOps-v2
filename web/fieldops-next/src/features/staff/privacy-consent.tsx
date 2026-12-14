'use client';

import { useMutation, useQuery, useQueryClient } from '@tanstack/react-query';
import Link from 'next/link';
import { useState, type FormEvent } from 'react';
import { api, unwrap, type Schemas } from '@/api/client';
import { useLocale } from '@/shared/i18n/locale';
import { ErrorBanner } from '@/shared/ui/error-banner';
import { Field, Select, TextInput } from '@/shared/ui/fields';

type State = Schemas['ConsentStateDto'];
type Paper = Schemas['RecordPaperConsentDto'];

export const consentKey = (staffId: string) => ['privacy', 'consent', staffId];

export function useConsent(staffId: string) {
  return useQuery({
    queryKey: consentKey(staffId),
    queryFn: () => unwrap(api.GET('/api/v1/privacy/consents/{staffId}', { params: { path: { staffId } } })),
  });
}

const STATUS: Record<State['status'], { en: string; mr: string }> = {
  NONE: { en: 'Has not answered the privacy notice yet', mr: 'गोपनीयता सूचनेला अजून उत्तर दिलेले नाही' },
  ACCEPTED: { en: 'Agreed to the privacy notice', mr: 'गोपनीयता सूचनेला संमती दिली आहे' },
  DECLINED: { en: 'Said no to the privacy notice', mr: 'गोपनीयता सूचनेला नकार दिला आहे' },
  WITHDRAWN: { en: 'Withdrew consent', mr: 'संमती मागे घेतली आहे' },
};

const LANGUAGES: { value: Paper['language']; label: string }[] = [
  { value: 'mr', label: 'मराठी' },
  { value: 'hi', label: 'हिंदी' },
  { value: 'en', label: 'English' },
  { value: 'kn', label: 'ಕನ್ನಡ' },
];

/**
 * A person's answer to the privacy notice. They normally answer in the app; a signed paper
 * form is entered here for staff without a phone of their own.
 */
export function PrivacyConsent({ staffId }: { staffId: string }) {
  const { pick } = useLocale();
  const L = (en: string, mr: string) => pick({ en, mr });
  const queryClient = useQueryClient();
  const consent = useConsent(staffId);
  const [decision, setDecision] = useState<'ACCEPTED' | 'WITHDRAWN' | null>(null);
  const [paperRef, setPaperRef] = useState('');
  const [language, setLanguage] = useState<Paper['language']>('mr');
  // One per opened form, reused on retries, so a form is never recorded twice.
  const [clientUuid, setClientUuid] = useState('');

  const save = useMutation({
    mutationFn: (body: Paper) =>
      unwrap(api.POST('/api/v1/privacy/consents/{staffId}/paper', { params: { path: { staffId } }, body })),
    onSuccess: async (state) => {
      queryClient.setQueryData(consentKey(staffId), state);
      setDecision(null);
      setPaperRef('');
      // Withdrawing erases the enrolled photos too.
      await queryClient.invalidateQueries({ queryKey: ['face', 'enrolments', staffId] });
    },
  });

  if (consent.isError) return <ErrorBanner error={consent.error} onRetry={() => consent.refetch()} />;
  if (!consent.data) return null;
  const state = consent.data;
  const outdated = state.status !== 'NONE' && state.needsAnswer;

  const open = (next: 'ACCEPTED' | 'WITHDRAWN') => {
    save.reset();
    setClientUuid(crypto.randomUUID());
    setDecision(next);
  };
  const submit = (e: FormEvent) => {
    e.preventDefault();
    if (!decision || save.isPending) return;
    save.mutate({ clientUuid, noticeVersion: state.currentVersion, decision, language, paperRef: paperRef.trim() });
  };

  return (
    <section className="space-y-3 rounded-lg border border-slate-200 p-3 text-sm">
      <p className={state.hasConsent ? 'font-medium text-green-700' : 'font-medium text-amber-700'} aria-live="polite">
        {pick(STATUS[state.status])}
        {outdated ? ` · ${L('for an older notice', 'जुन्या सूचनेसाठी')}` : ''}
        {state.paperRef ? ` · ${L('Paper form', 'कागदी अर्ज')}: ${state.paperRef}` : ''}
      </p>
      {!state.hasConsent ? (
        <p className="text-slate-600">
          {L(
            'Photos can be added only after this person agrees. Ask them to sign in to the app and answer there. Use a paper form only if they have no phone of their own.',
            'या व्यक्तीने संमती दिल्यानंतरच फोटो जोडता येतात. त्यांना अ‍ॅपमध्ये साइन इन करून उत्तर देण्यास सांगा. त्यांच्याकडे स्वतःचा फोन नसेल तरच कागदी अर्ज वापरा.',
          )}
        </p>
      ) : null}
      {decision ? (
        <form onSubmit={submit} className="space-y-3">
          <p className="text-slate-600">
            {decision === 'ACCEPTED'
              ? L(
                  'Enter this only when you have the form signed by the person. Your name is recorded with it.',
                  'त्या व्यक्तीने सही केलेला अर्ज तुमच्याकडे असेल तरच ही नोंद करा. तुमचे नाव नोंदीसोबत राहते.',
                )
              : L(
                  'This deletes the person’s face data now. They cannot check in with the app afterwards.',
                  'यामुळे या व्यक्तीच्या चेहऱ्याची माहिती लगेच काढून टाकली जाते. त्यानंतर त्यांना अ‍ॅपवरून चेक-इन करता येत नाही.',
                )}
          </p>
          <div className="grid grid-cols-1 gap-3 sm:grid-cols-2">
            <Field label={L('Where the form is filed', 'अर्ज कोठे ठेवला आहे')}>
              <TextInput required maxLength={60} value={paperRef} onChange={(e) => setPaperRef(e.target.value)} />
            </Field>
            <Field label={L('Language of the form', 'अर्जाची भाषा')}>
              <Select
                value={language}
                onChange={(e) => setLanguage(e.target.value as Paper['language'])}
                options={LANGUAGES}
              />
            </Field>
          </div>
          {save.isError ? <ErrorBanner error={save.error} /> : null}
          <div className="flex flex-wrap gap-2">
            <button type="submit" className="btn-primary" disabled={save.isPending || paperRef.trim() === ''}>
              {decision === 'ACCEPTED'
                ? L('Record signed consent', 'सही केलेली संमती नोंदवा')
                : L('Record withdrawal', 'संमती मागे घेतल्याची नोंद करा')}
            </button>
            <button type="button" className="btn-secondary" onClick={() => setDecision(null)}>
              {L('Cancel', 'रद्द करा')}
            </button>
          </div>
        </form>
      ) : (
        <div className="flex flex-wrap items-center gap-3">
          <button
            type="button"
            className="btn-secondary"
            onClick={() => open(state.hasConsent ? 'WITHDRAWN' : 'ACCEPTED')}
          >
            {state.hasConsent
              ? L('Withdraw by paper form', 'कागदी अर्जाने संमती मागे घ्या')
              : L('Enter a signed paper form', 'सही केलेला कागदी अर्ज नोंदवा')}
          </button>
          <Link href="/citizen/privacy" target="_blank" className="text-smkc underline">
            {L('Read or print the notice', 'सूचना वाचा किंवा छापा')}
          </Link>
        </div>
      )}
    </section>
  );
}
