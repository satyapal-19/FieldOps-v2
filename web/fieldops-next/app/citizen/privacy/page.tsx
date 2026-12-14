import { CITIZEN_TEXT } from '@/features/citizen/citizen-text';
import { serverLocale } from '@/server/locale';
import { publicApi } from '@/server/public-api';
import { errorText } from '@/shared/i18n/error-text';

export const dynamic = 'force-dynamic';

const LANGUAGE_NAME = { mr: 'मराठी', hi: 'हिंदी', en: 'English', kn: 'ಕನ್ನಡ' } as const;

/** Lines of the paper form, for staff without a phone of their own. */
const FORM = {
  mr: ['नाव', 'कर्मचारी कोड', 'सही किंवा अंगठा', 'दिनांक'],
  hi: ['नाम', 'कर्मचारी कोड', 'हस्ताक्षर या अंगूठा', 'दिनांक'],
  en: ['Name', 'Employee code', 'Signature or thumbprint', 'Date'],
  kn: ['ಹೆಸರು', 'ಸಿಬ್ಬಂದಿ ಕೋಡ್', 'ಸಹಿ ಅಥವಾ ಹೆಬ್ಬೆಟ್ಟು', 'ದಿನಾಂಕ'],
} as const;

/**
 * The published staff privacy notice (DPDP Act 2023), the same text the app asks staff to
 * answer. Printed, it carries signature lines and serves as the paper consent form.
 */
export default async function PrivacyPage({ searchParams }: { searchParams: Promise<{ lang?: string }> }) {
  const { lang, pick } = await serverLocale();
  const { data: notice, error } = await (await publicApi()).GET('/api/v1/public/privacy-notice');
  if (!notice) {
    const problem = error as { code?: string; title?: string } | undefined;
    return (
      <p role="alert" className="rounded-md border border-red-200 bg-red-50 p-4 text-sm text-red-800">
        {errorText(problem?.code ?? 'INTERNAL_ERROR', lang, problem?.title)}
      </p>
    );
  }
  const asked = (await searchParams).lang;
  const text =
    notice.texts.find((t) => t.language === asked) ??
    notice.texts.find((t) => t.language === lang) ??
    notice.texts[0];

  return (
    <article lang={text.language} className="space-y-5 rounded-lg border border-slate-200 bg-white p-5 print:border-0 print:p-0">
      <nav className="flex flex-wrap gap-2 print:hidden" aria-label={pick({ en: 'Language', mr: 'भाषा' })}>
        {notice.texts.map((t) => (
          <a
            key={t.language}
            href={`?lang=${t.language}`}
            lang={t.language}
            aria-current={t.language === text.language ? 'true' : undefined}
            className={`rounded-md border px-3 py-1.5 text-sm ${
              t.language === text.language ? 'border-smkc bg-smkc text-white' : 'border-slate-300 hover:border-smkc'
            }`}
          >
            {LANGUAGE_NAME[t.language]}
          </a>
        ))}
      </nav>
      <header>
        <p className="text-sm text-slate-500">
          {pick(CITIZEN_TEXT.staffPrivacy)} · {pick({ en: 'Version', mr: 'आवृत्ती' })} {notice.version} · {notice.publishedOn}
        </p>
        <h1 className="text-xl font-semibold text-smkc">{text.title}</h1>
      </header>
      {text.sections.map((s) => (
        <section key={s.key}>
          <h2 className="font-semibold">{s.heading}</h2>
          <p className="mt-1 leading-relaxed text-slate-700">{s.body}</p>
        </section>
      ))}
      <section>
        <h2 className="font-semibold">{pick({ en: 'Contact', mr: 'संपर्क' })}</h2>
        <p className="mt-1 text-slate-700">
          {notice.contactName
            ? [notice.contactName, notice.contactPhone, notice.contactEmail].filter(Boolean).join(' · ')
            : pick({
                en: 'Ask at your ward office until SMKMC names a contact.',
                mr: 'महानगरपालिका संपर्क व्यक्ती नेमेपर्यंत तुमच्या प्रभाग कार्यालयात विचारा.',
              })}
        </p>
      </section>
      <section className="hidden break-inside-avoid print:block">
        <p className="font-semibold">{text.consent}</p>
        <dl className="mt-6 space-y-6">
          {FORM[text.language].map((label) => (
            <div key={label} className="flex items-end gap-3">
              <dt className="w-48 shrink-0">{label}</dt>
              <dd className="h-8 flex-1 border-b border-slate-500" />
            </div>
          ))}
        </dl>
      </section>
    </article>
  );
}
