/**
 * The staff privacy notice (DPDP Act 2023, section 5): what the app collects, why, for how long,
 * and how to say no. One text for the app and the web page, so nobody agrees to other words than
 * the published ones.
 *
 * Any change of meaning needs PRIVACY_NOTICE_VERSION + 1, which asks everyone again. The spec
 * keeps a fingerprint of the text so a change cannot slip in without that decision.
 */
export const PRIVACY_NOTICE_VERSION = 2;
export const PRIVACY_NOTICE_DATE = '2026-12-15';

export const NOTICE_LANGUAGES = ['mr', 'hi', 'en', 'kn'] as const;
export type NoticeLanguage = (typeof NOTICE_LANGUAGES)[number];

/** Backups keep 12 monthly copies (administrator manual), so erased data can live on that long. */
export const BACKUP_RETENTION_MONTHS = 12;

export interface NoticeSection {
  key: string;
  heading: string;
  body: string;
}

export interface NoticeText {
  language: NoticeLanguage;
  title: string;
  sections: NoticeSection[];
  /** The sentence the person agrees to. */
  consent: string;
}

export interface NoticeNumbers {
  pingDays: number;
  voiceDays: number;
  backupMonths: number;
}

type Template = Omit<NoticeText, 'language'>;

const TEXT: Record<NoticeLanguage, Template> = {
  en: {
    title: 'Your face data and location: what we use and why',
    sections: [
      {
        key: 'what',
        heading: 'What we collect',
        body: 'Face data: numbers computed from 1 to 5 photos of your face. The photos themselves are not kept. Location: where you check in and out, and points along the way during your shift. We also keep your name, phone number, attendance, leave and tasks.',
      },
      {
        key: 'why',
        heading: 'Why',
        body: 'To confirm that it is you who checks in or answers a spot check, that you are in your ward or office, and to prepare attendance records. It is not used for anything else.',
      },
      {
        key: 'when',
        heading: 'When location is recorded',
        body: 'For field and office staff, about every 10 minutes, only between check-in and check-out. The app shows “Location tracking is on” during that time. There is no tracking before check-in, after check-out or on leave. If you leave your ward or office during that time, you, your seniors and the administrators get a message.',
      },
      {
        key: 'who',
        heading: 'Who can see it',
        body: 'Your supervisors and SMKMC administrators. Nobody can see your face data as a picture. Face data and location stay on SMKMC’s own server and are not given to any private company.',
      },
      {
        key: 'retention',
        heading: 'How long we keep it',
        body: 'Location points: {pingDays} days. Voice notes: {voiceDays} days. Face data: until you withdraw consent or leave service. Attendance records, with the place of check-in and check-out, stay with your service record. Deleted data can remain in protected backups for up to {backupMonths} months.',
      },
      {
        key: 'choice',
        heading: 'You can say no',
        body: 'You can refuse now, or withdraw later from More > Privacy. Your face data is then deleted and you cannot check in with the app. Ask your supervisor to record your attendance on the paper muster.',
      },
      {
        key: 'rights',
        heading: 'Your rights',
        body: 'You can see your attendance in the app, ask for a wrong record to be corrected, and complain to the contact below. If that does not help, you can complain to the Data Protection Board of India.',
      },
    ],
    consent:
      'I have read this notice. I agree that SMKMC may use my face data and my location during my shift for attendance.',
  },
  mr: {
    title: 'तुमच्या चेहऱ्याची माहिती व लोकेशन: काय वापरतो आणि का',
    sections: [
      {
        key: 'what',
        heading: 'आम्ही काय घेतो',
        body: 'चेहऱ्याची माहिती: तुमच्या चेहऱ्याच्या १ ते ५ फोटोंवरून काढलेले आकडे. मूळ फोटो जतन केले जात नाहीत. लोकेशन: तुम्ही चेक-इन व चेक-आउट कुठे केले ते आणि शिफ्टदरम्यानची ठिकाणे. तसेच तुमचे नाव, फोन नंबर, हजेरी, रजा व कामे यांची नोंद ठेवतो.',
      },
      {
        key: 'why',
        heading: 'कशासाठी',
        body: 'चेक-इन करणारी किंवा अचानक तपासणीला उत्तर देणारी व्यक्ती तुम्हीच आहात आणि तुम्ही तुमच्या प्रभागात किंवा कार्यालयात आहात याची खात्री करण्यासाठी व हजेरीची नोंद तयार करण्यासाठी. इतर कशासाठीही वापर होत नाही.',
      },
      {
        key: 'when',
        heading: 'लोकेशन कधी नोंदवले जाते',
        body: 'क्षेत्रीय व कार्यालयीन कर्मचाऱ्यांसाठी सुमारे दर १० मिनिटांनी, फक्त चेक-इन ते चेक-आउट या वेळेत. त्या वेळी अ‍ॅपमध्ये “लोकेशन नोंद सुरू आहे” असे दिसते. चेक-इनपूर्वी, चेक-आउटनंतर किंवा रजेवर असताना नोंद होत नाही. त्या वेळेत तुम्ही प्रभाग किंवा कार्यालयाबाहेर गेल्यास तुम्हाला, तुमच्या वरिष्ठांना व प्रशासकांना संदेश जातो.',
      },
      {
        key: 'who',
        heading: 'कोण पाहू शकते',
        body: 'तुमचे वरिष्ठ आणि महानगरपालिकेचे प्रशासक. तुमच्या चेहऱ्याची माहिती कोणालाही चित्र म्हणून दिसत नाही. चेहऱ्याची माहिती व लोकेशन महानगरपालिकेच्या स्वतःच्या सर्व्हरवरच राहते; कोणत्याही खाजगी कंपनीला दिले जात नाही.',
      },
      {
        key: 'retention',
        heading: 'किती काळ ठेवतो',
        body: 'लोकेशनची ठिकाणे: {pingDays} दिवस. व्हॉइस नोट: {voiceDays} दिवस. चेहऱ्याची माहिती: तुम्ही संमती मागे घेईपर्यंत किंवा सेवा सोडेपर्यंत. चेक-इन व चेक-आउटच्या ठिकाणासह हजेरीची नोंद तुमच्या सेवा नोंदीसोबत राहते. काढून टाकलेली माहिती सुरक्षित बॅकअपमध्ये जास्तीत जास्त {backupMonths} महिने राहू शकते.',
      },
      {
        key: 'choice',
        heading: 'तुम्ही नकार देऊ शकता',
        body: 'तुम्ही आता नकार देऊ शकता किंवा नंतर अधिक > गोपनीयता येथून संमती मागे घेऊ शकता. त्यानंतर तुमच्या चेहऱ्याची माहिती काढून टाकली जाते आणि अ‍ॅपवरून चेक-इन करता येत नाही. तुमची हजेरी कागदी हजेरीपटावर नोंदवण्यास वरिष्ठांना सांगा.',
      },
      {
        key: 'rights',
        heading: 'तुमचे हक्क',
        body: 'तुम्ही तुमची हजेरी अ‍ॅपमध्ये पाहू शकता, चुकीची नोंद दुरुस्त करण्याची मागणी करू शकता आणि खालील संपर्काकडे तक्रार करू शकता. त्याने निराकरण न झाल्यास भारतीय डेटा संरक्षण मंडळाकडे तक्रार करू शकता.',
      },
    ],
    consent:
      'मी ही सूचना वाचली आहे. हजेरीसाठी माझ्या चेहऱ्याची माहिती आणि शिफ्टदरम्यानचे माझे लोकेशन महानगरपालिकेने वापरण्यास माझी संमती आहे.',
  },
  hi: {
    title: 'आपके चेहरे की जानकारी और लोकेशन: क्या लेते हैं और क्यों',
    sections: [
      {
        key: 'what',
        heading: 'हम क्या लेते हैं',
        body: 'चेहरे की जानकारी: आपके चेहरे की 1 से 5 फोटो से निकाले गए अंक. मूल फोटो नहीं रखी जातीं. लोकेशन: आपने चेक-इन और चेक-आउट कहाँ किया और शिफ्ट के दौरान की जगहें. साथ ही आपका नाम, फोन नंबर, हाजिरी, छुट्टी और काम का रिकॉर्ड रखते हैं.',
      },
      {
        key: 'why',
        heading: 'किसलिए',
        body: 'यह पक्का करने के लिए कि चेक-इन करने वाले या अचानक जाँच का जवाब देने वाले आप ही हैं और आप अपने वार्ड या कार्यालय में हैं, और हाजिरी का रिकॉर्ड बनाने के लिए. इसका कोई और उपयोग नहीं होता.',
      },
      {
        key: 'when',
        heading: 'लोकेशन कब दर्ज होती है',
        body: 'फील्ड और कार्यालय कर्मचारियों के लिए लगभग हर 10 मिनट में, केवल चेक-इन से चेक-आउट तक. उस समय ऐप में “लोकेशन दर्ज हो रही है” दिखता है. चेक-इन से पहले, चेक-आउट के बाद या छुट्टी पर कुछ दर्ज नहीं होता. उस समय वार्ड या कार्यालय से बाहर जाने पर आपको, आपके वरिष्ठों और प्रशासकों को संदेश जाता है.',
      },
      {
        key: 'who',
        heading: 'कौन देख सकता है',
        body: 'आपके वरिष्ठ और महानगरपालिका के प्रशासक. आपके चेहरे की जानकारी किसी को तस्वीर के रूप में नहीं दिखती. चेहरे की जानकारी और लोकेशन महानगरपालिका के अपने सर्वर पर ही रहती है; किसी निजी कंपनी को नहीं दी जाती.',
      },
      {
        key: 'retention',
        heading: 'कितने समय तक रखते हैं',
        body: 'लोकेशन की जगहें: {pingDays} दिन. वॉइस नोट: {voiceDays} दिन. चेहरे की जानकारी: जब तक आप सहमति वापस न लें या सेवा न छोड़ें. चेक-इन और चेक-आउट की जगह के साथ हाजिरी का रिकॉर्ड आपके सेवा रिकॉर्ड के साथ रहता है. हटाई गई जानकारी सुरक्षित बैकअप में अधिकतम {backupMonths} महीने रह सकती है.',
      },
      {
        key: 'choice',
        heading: 'आप मना कर सकते हैं',
        body: 'आप अभी मना कर सकते हैं या बाद में अधिक > गोपनीयता से सहमति वापस ले सकते हैं. तब आपके चेहरे की जानकारी हटा दी जाती है और आप ऐप से चेक-इन नहीं कर सकते. अपनी हाजिरी कागजी मस्टर पर दर्ज करने के लिए अपने वरिष्ठ से कहें.',
      },
      {
        key: 'rights',
        heading: 'आपके अधिकार',
        body: 'आप ऐप में अपनी हाजिरी देख सकते हैं, गलत रिकॉर्ड सुधारने की माँग कर सकते हैं और नीचे दिए संपर्क से शिकायत कर सकते हैं. उससे हल न निकले तो भारतीय डेटा संरक्षण बोर्ड से शिकायत कर सकते हैं.',
      },
    ],
    consent:
      'मैंने यह सूचना पढ़ ली है. हाजिरी के लिए मेरे चेहरे की जानकारी और शिफ्ट के दौरान मेरी लोकेशन के उपयोग के लिए महानगरपालिका को मेरी सहमति है.',
  },
  kn: {
    title: 'ನಿಮ್ಮ ಮುಖದ ಮಾಹಿತಿ ಮತ್ತು ಸ್ಥಳ: ಏನು ಬಳಸುತ್ತೇವೆ ಮತ್ತು ಏಕೆ',
    sections: [
      {
        key: 'what',
        heading: 'ನಾವು ಏನು ಸಂಗ್ರಹಿಸುತ್ತೇವೆ',
        body: 'ಮುಖದ ಮಾಹಿತಿ: ನಿಮ್ಮ ಮುಖದ 1 ರಿಂದ 5 ಫೋಟೋಗಳಿಂದ ಲೆಕ್ಕ ಹಾಕಿದ ಸಂಖ್ಯೆಗಳು. ಮೂಲ ಫೋಟೋಗಳನ್ನು ಇಟ್ಟುಕೊಳ್ಳುವುದಿಲ್ಲ. ಸ್ಥಳ: ನೀವು ಚೆಕ್-ಇನ್ ಮತ್ತು ಚೆಕ್-ಔಟ್ ಮಾಡಿದ ಜಾಗ ಹಾಗೂ ಶಿಫ್ಟ್ ಸಮಯದ ಜಾಗಗಳು. ನಿಮ್ಮ ಹೆಸರು, ಫೋನ್ ಸಂಖ್ಯೆ, ಹಾಜರಾತಿ, ರಜೆ ಮತ್ತು ಕೆಲಸಗಳ ದಾಖಲೆಯನ್ನೂ ಇಡುತ್ತೇವೆ.',
      },
      {
        key: 'why',
        heading: 'ಯಾವುದಕ್ಕಾಗಿ',
        body: 'ಚೆಕ್-ಇನ್ ಮಾಡುವವರು ಅಥವಾ ದಿಢೀರ್ ತಪಾಸಣೆಗೆ ಉತ್ತರಿಸುವವರು ನೀವೇ ಎಂದು ಮತ್ತು ನೀವು ನಿಮ್ಮ ವಾರ್ಡ್ ಅಥವಾ ಕಚೇರಿಯಲ್ಲಿದ್ದೀರಿ ಎಂದು ಖಚಿತಪಡಿಸಲು ಹಾಗೂ ಹಾಜರಾತಿ ದಾಖಲೆ ತಯಾರಿಸಲು. ಬೇರೆ ಯಾವುದಕ್ಕೂ ಬಳಸುವುದಿಲ್ಲ.',
      },
      {
        key: 'when',
        heading: 'ಸ್ಥಳ ಯಾವಾಗ ದಾಖಲಾಗುತ್ತದೆ',
        body: 'ಕ್ಷೇತ್ರ ಮತ್ತು ಕಚೇರಿ ಸಿಬ್ಬಂದಿಗೆ ಸುಮಾರು ಪ್ರತಿ 10 ನಿಮಿಷಕ್ಕೊಮ್ಮೆ, ಚೆಕ್-ಇನ್‌ನಿಂದ ಚೆಕ್-ಔಟ್‌ವರೆಗೆ ಮಾತ್ರ. ಆ ಸಮಯದಲ್ಲಿ ಆ್ಯಪ್‌ನಲ್ಲಿ “ಸ್ಥಳ ದಾಖಲಾತಿ ನಡೆಯುತ್ತಿದೆ” ಎಂದು ಕಾಣುತ್ತದೆ. ಚೆಕ್-ಇನ್‌ಗೆ ಮೊದಲು, ಚೆಕ್-ಔಟ್ ನಂತರ ಅಥವಾ ರಜೆಯಲ್ಲಿ ದಾಖಲಾಗುವುದಿಲ್ಲ. ಆ ಸಮಯದಲ್ಲಿ ನೀವು ವಾರ್ಡ್ ಅಥವಾ ಕಚೇರಿಯಿಂದ ಹೊರಗೆ ಹೋದರೆ ನಿಮಗೆ, ನಿಮ್ಮ ಮೇಲಧಿಕಾರಿಗಳಿಗೆ ಮತ್ತು ಆಡಳಿತಾಧಿಕಾರಿಗಳಿಗೆ ಸಂದೇಶ ಹೋಗುತ್ತದೆ.',
      },
      {
        key: 'who',
        heading: 'ಯಾರು ನೋಡಬಹುದು',
        body: 'ನಿಮ್ಮ ಮೇಲಧಿಕಾರಿಗಳು ಮತ್ತು ಮಹಾನಗರಪಾಲಿಕೆಯ ಆಡಳಿತಾಧಿಕಾರಿಗಳು. ನಿಮ್ಮ ಮುಖದ ಮಾಹಿತಿ ಯಾರಿಗೂ ಚಿತ್ರವಾಗಿ ಕಾಣುವುದಿಲ್ಲ. ಮುಖದ ಮಾಹಿತಿ ಮತ್ತು ಸ್ಥಳ ಮಹಾನಗರಪಾಲಿಕೆಯ ಸ್ವಂತ ಸರ್ವರ್‌ನಲ್ಲೇ ಇರುತ್ತದೆ; ಯಾವುದೇ ಖಾಸಗಿ ಕಂಪನಿಗೆ ನೀಡುವುದಿಲ್ಲ.',
      },
      {
        key: 'retention',
        heading: 'ಎಷ್ಟು ಕಾಲ ಇಡುತ್ತೇವೆ',
        body: 'ಸ್ಥಳದ ದಾಖಲೆಗಳು: {pingDays} ದಿನ. ಧ್ವನಿ ಸಂದೇಶ: {voiceDays} ದಿನ. ಮುಖದ ಮಾಹಿತಿ: ನೀವು ಒಪ್ಪಿಗೆ ಹಿಂಪಡೆಯುವವರೆಗೆ ಅಥವಾ ಸೇವೆ ಬಿಡುವವರೆಗೆ. ಚೆಕ್-ಇನ್ ಮತ್ತು ಚೆಕ್-ಔಟ್ ಜಾಗದೊಂದಿಗೆ ಹಾಜರಾತಿ ದಾಖಲೆ ನಿಮ್ಮ ಸೇವಾ ದಾಖಲೆಯೊಂದಿಗೆ ಇರುತ್ತದೆ. ಅಳಿಸಿದ ಮಾಹಿತಿ ಸುರಕ್ಷಿತ ಬ್ಯಾಕಪ್‌ನಲ್ಲಿ ಗರಿಷ್ಠ {backupMonths} ತಿಂಗಳು ಇರಬಹುದು.',
      },
      {
        key: 'choice',
        heading: 'ನೀವು ನಿರಾಕರಿಸಬಹುದು',
        body: 'ಈಗಲೇ ನಿರಾಕರಿಸಬಹುದು ಅಥವಾ ನಂತರ ಇನ್ನಷ್ಟು > ಗೌಪ್ಯತೆ ಇಲ್ಲಿಂದ ಒಪ್ಪಿಗೆ ಹಿಂಪಡೆಯಬಹುದು. ಆಗ ನಿಮ್ಮ ಮುಖದ ಮಾಹಿತಿ ಅಳಿಸಲಾಗುತ್ತದೆ ಮತ್ತು ಆ್ಯಪ್‌ನಿಂದ ಚೆಕ್-ಇನ್ ಮಾಡಲು ಆಗುವುದಿಲ್ಲ. ನಿಮ್ಮ ಹಾಜರಾತಿಯನ್ನು ಕಾಗದದ ಹಾಜರಿ ಪಟ್ಟಿಯಲ್ಲಿ ದಾಖಲಿಸಲು ಮೇಲಧಿಕಾರಿಗೆ ತಿಳಿಸಿ.',
      },
      {
        key: 'rights',
        heading: 'ನಿಮ್ಮ ಹಕ್ಕುಗಳು',
        body: 'ಆ್ಯಪ್‌ನಲ್ಲಿ ನಿಮ್ಮ ಹಾಜರಾತಿ ನೋಡಬಹುದು, ತಪ್ಪು ದಾಖಲೆ ಸರಿಪಡಿಸಲು ಕೇಳಬಹುದು ಮತ್ತು ಕೆಳಗಿನ ಸಂಪರ್ಕಕ್ಕೆ ದೂರು ನೀಡಬಹುದು. ಅದರಿಂದ ಪರಿಹಾರ ಸಿಗದಿದ್ದರೆ ಭಾರತೀಯ ಡೇಟಾ ಸಂರಕ್ಷಣಾ ಮಂಡಳಿಗೆ ದೂರು ನೀಡಬಹುದು.',
      },
    ],
    consent:
      'ನಾನು ಈ ಸೂಚನೆಯನ್ನು ಓದಿದ್ದೇನೆ. ಹಾಜರಾತಿಗಾಗಿ ನನ್ನ ಮುಖದ ಮಾಹಿತಿ ಮತ್ತು ಶಿಫ್ಟ್ ಸಮಯದ ನನ್ನ ಸ್ಥಳವನ್ನು ಮಹಾನಗರಪಾಲಿಕೆ ಬಳಸಲು ನನ್ನ ಒಪ್ಪಿಗೆ ಇದೆ.',
  },
};

const DEVANAGARI = '०१२३४५६७८९';

/** Marathi text uses Devanagari digits throughout, like the rest of the app. */
function localNumber(value: number, language: NoticeLanguage): string {
  const text = String(value);
  return language === 'mr' ? text.replace(/\d/g, (d) => DEVANAGARI[Number(d)]) : text;
}

/** The notice in every language, with this server's real retention periods filled in. */
export function noticeTexts(numbers: NoticeNumbers): NoticeText[] {
  return NOTICE_LANGUAGES.map((language) => {
    const fill = (text: string) =>
      text.replace(/\{(\w+)\}/g, (_match, key: string) =>
        localNumber(numbers[key as keyof NoticeNumbers], language),
      );
    const t = TEXT[language];
    return {
      language,
      title: t.title,
      sections: t.sections.map((s) => ({ ...s, body: fill(s.body) })),
      consent: t.consent,
    };
  });
}
