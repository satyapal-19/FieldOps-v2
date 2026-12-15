# The seven guides. Every piece is (English, Marathi). **bold** marks button and page names.
from errors import FIX
from shared import *

G = []
F = lambda a: (a, a)
TWO = lambda h, rows, w=(34, 66): ('tbl', list(w), h, rows)
PAGES = (('Page', 'पान'), ('What you do there', 'तेथे काय करता'))

G.append(dict(n='01', key='Field_Worker', acc='E05A10', tint='FEF0E6', t=('Field worker guide', 'कर्मचारी मार्गदर्शिका'), s=('Check in, do your work, and fix common problems yourself', 'हजेरी लावा, काम करा आणि नेहमीच्या अडचणी स्वतः सोडवा'), b=[
    ('key', [('Check in inside your ward, with internet and GPS on.', 'तुमच्या प्रभागात, इंटरनेट व GPS चालू ठेवून चेक-इन करा.'),
             ('You are checked in only when you see **Check-in recorded**.', '**चेक-इन नोंदवले** दिसल्यावरच चेक-इन झालेले असते.'),
             ('Be on time: up to 15 minutes after the shift starts.', 'वेळेवर या: शिफ्ट सुरू झाल्यानंतर 15 मिनिटांपर्यंत.'),
             ('Answer a spot check within 10 minutes.', 'अचानक तपासणीला 10 मिनिटांत उत्तर द्या.'),
             ('Location is recorded only while you are on duty. Your check-in photo is never stored.', 'लोकेशन फक्त कामावर असताना नोंदते. चेक-इनचा फोटो कधीही साठवला जात नाही.'),
             ('If the app fails, send a request to your supervisor the same day.', 'अ‍ॅप चालले नाही तर त्याच दिवशी वरिष्ठांना विनंती पाठवा.')]),
    *SIGNIN, *SETUP, *CHECKIN, ('fig', '01', 2, ('Check-in on the phone', 'फोनवरील चेक-इन')), *SPOT, *OTHER, *APPEAL, *APPTECH,
    ERRH, S('At check-in', 'चेक-इन करताना'), ('err', EA), S('At sign-in', 'साइन इन करताना'), ('err', EL), S('Other messages', 'इतर संदेश'), ('err', EO), *APPSYM, *HELP]))

G.append(dict(n='02', key='Inspector', acc='0E8F83', tint='E4F4F2', t=('Inspector guide', 'निरीक्षक मार्गदर्शिका'), s=('Lead your team for the day, and help them when the app does not work', 'दिवसभर टीम सांभाळा आणि अ‍ॅप न चालल्यास त्यांना मदत करा'), b=[
    ('key', [('Check in yourself first, like every field worker.', 'इतर कर्मचाऱ्यांप्रमाणे आधी स्वतः चेक-इन करा.'),
             ('**My team** shows who is placed under you today and their status.', '**माझी टीम** मध्ये आज तुमच्याखाली कोण आहे आणि त्यांची स्थिती दिसते.'),
             ('You can mark a worker only when they are with you: their code and their face are both needed.', 'कामगार तुमच्यासोबत असेल तरच त्याची हजेरी लावता येते: त्याचा कोड आणि चेहरा दोन्ही लागतात.'),
             ('Answer corrections within 24 hours. After that the ward inspector is told.', 'दुरुस्ती विनंत्यांना 24 तासांत उत्तर द्या. त्यानंतर प्रभाग निरीक्षकांना कळवले जाते.'),
             ('A rejection needs a reason the worker can read.', 'नामंजूर करताना कामगाराला वाचता येईल असे कारण द्या.')]),
    ('h1', ('Your team', 'तुमची टीम')), S('Mark a worker who cannot do it', 'स्वतः हजेरी लावू न शकणाऱ्या कामगारासाठी'), ('ol', [
        ('Open **More > My team** and tap **Check In** next to the name.', '**अधिक > माझी टीम** उघडा आणि नावापुढील **Check-in करा** वर टॅप करा.'),
        ('Ask the worker to open **More > My presence code** on their phone. Scan it, or type the 6 digits. It changes every 30 seconds.', 'कामगाराला त्यांच्या फोनवर **अधिक > माझा उपस्थिती कोड** उघडायला सांगा. तो स्कॅन करा किंवा 6 अंक टाका. कोड दर 30 सेकंदांनी बदलतो.'),
        ("Point the camera at the worker's face. They blink and smile.", 'कॅमेरा कामगाराच्या चेहऱ्याकडे धरा. ते डोळे मिचकावतात आणि हसतात.'),
        ('Wait for **Check-in recorded**. The record shows that you marked it.', '**चेक-इन नोंदवले** दिसेपर्यंत थांबा. हजेरी तुम्ही लावली हे नोंदीत दिसते.')]),
    ('fig', '02', 3, ('Code and face, both together', 'कोड आणि चेहरा, दोन्ही एकत्र')),
    S('Add a new worker', 'नवीन कामगार जोडा'), ('ol', [
        ('**My team > Add worker**: employee code, name and mobile number. Check the department and shift.', '**माझी टीम > कामगार जोडा**: कर्मचारी कोड, नाव व मोबाइल क्रमांक. विभाग आणि शिफ्ट तपासा.'),
        ('The worker signs in with that number and agrees to the privacy notice.', 'कामगाराने त्या क्रमांकाने साइन इन करून गोपनीयता सूचनेला संमती द्यावी.'),
        ('Add 3 to 5 face photos from **My team**, in good light, one person only. The ward inspector is told.', '**माझी टीम** मधून चांगल्या प्रकाशात, एकाच व्यक्तीचे 3 ते 5 फोटो जोडा. प्रभाग निरीक्षकांना कळवले जाते.')]),
    S('Corrections', 'दुरुस्ती विनंत्या'), ('p', ('**More > Corrections to review** lists requests, longest waiting first. Check that the person was really at work, then **Approve** or **Reject**.', '**अधिक > दुरुस्ती विनंत्या तपासा** मध्ये विनंत्या दिसतात, सर्वात जुनी आधी. व्यक्ती खरोखर कामावर होती का ते तपासा, नंतर **मंजूर करा** किंवा **नामंजूर करा**.')),
    S('When you get an alert', 'सूचना आल्यावर'), TWO([('Alert', 'सूचना'), ('What to do', 'काय करावे')], [
        [('Late or not checked in', 'उशिरा किंवा चेक-इन नाही'), ('Call the worker. If they are with you, mark them from My team.', 'कामगाराला फोन करा. ते तुमच्यासोबत असल्यास माझी टीम मधून हजेरी लावा.')],
        [('Spot check missed', 'तपासणी चुकली'), ('Find out why on the spot: no signal, phone off, or not at work.', 'जागेवर कारण शोधा: सिग्नल नाही, फोन बंद किंवा कामावर नाही.')],
        [('Phone silent', 'फोन गप्प'), ('Check battery and signal, then do Phone setup with the worker.', 'बॅटरी व सिग्नल तपासा, नंतर कामगारासोबत फोनची तयारी करा.')]]),
    *SIGNIN, *SETUP, *CHECKIN, *SPOT, *OTHER, *APPEAL, *APPTECH,
    ERRH, S('When you work with your team', 'टीमसोबत काम करताना'), ('err', ['COPRESENCE_FAILED', 'PRIVACY_CONSENT_MISSING', 'FACE_ENROL_PHOTO_UNUSABLE', 'FACE_ENROL_LIMIT_REACHED', 'STAFF_IDENTITY_TAKEN', 'FORBIDDEN', 'VERSION_CONFLICT']),
    S('At check-in', 'चेक-इन करताना'), ('err', EA), S('At sign-in', 'साइन इन करताना'), ('err', EL), S('Other messages', 'इतर संदेश'), ('err', EO), *APPSYM, *HELP]))

G.append(dict(n='03', key='Ward_Inspector', acc='2B62C4', tint='E8EFFB', t=('Ward inspector guide', 'प्रभाग निरीक्षक मार्गदर्शिका'), s=("Plan, watch and settle your ward's day from the website", 'वेबसाइटवरून तुमच्या प्रभागाचे नियोजन, देखरेख आणि निर्णय'), b=[
    ('key', [('Field staff cannot check in without an approved placement. Check **Planning** every evening.', 'मंजूर नेमणुकीशिवाय क्षेत्रीय कर्मचारी चेक-इन करू शकत नाहीत. रोज संध्याकाळी **नियोजन** तपासा.'),
             ('Standing squads are placed for the next day automatically at about 8 pm.', 'कायम पथकांची पुढील दिवसाची नेमणूक रात्री सुमारे 8 वाजता आपोआप होते.'),
             ('Answer corrections within 24 hours. Older ones show in red on the Dashboard.', 'दुरुस्ती विनंत्यांना 24 तासांत उत्तर द्या. जुन्या विनंत्या डॅशबोर्डवर लाल दिसतात.'),
             ('You see only your own ward.', 'तुम्हाला फक्त तुमचा प्रभाग दिसतो.'),
             ('Use the mobile app for your own check-in, and the website for the ward.', 'स्वतःच्या हजेरीसाठी मोबाइल अ‍ॅप आणि प्रभागासाठी वेबसाइट वापरा.')]),
    *WEBSIGN, ('h1', ('Your day, step by step', 'तुमचा दिवस, टप्प्याटप्प्याने')), ('ol', [
        ('**Morning:** open **Dashboard**. Look at Absent and Late, then at the latest alerts.', '**सकाळी:** **डॅशबोर्ड** उघडा. अनुपस्थित व उशिरा पाहा, नंतर नवीन सूचना.'),
        ('**During the day:** watch the **Live map**. Green is active, amber has had no update for 15 minutes, red has been silent for 30 minutes.', '**दिवसा:** **थेट नकाशा** पाहा. हिरवा म्हणजे सक्रिय, पिवळा म्हणजे 15 मिनिटे नोंद नाही, लाल म्हणजे 30 मिनिटे संपर्क नाही.'),
        ('**Requests:** clear **Leave & corrections**, oldest first.', '**विनंत्या:** **रजा व दुरुस्ती** निकाली काढा, जुनी आधी.'),
        ('**Evening:** after 8 pm, open **Planning** and check tomorrow.', '**संध्याकाळी:** 8 नंतर **नियोजन** उघडून उद्याचा दिवस तपासा.')]),
    ('h1', ('The pages', 'पाने')), TWO(list(PAGES), [
        [('Planning', 'नियोजन'), ("To move someone: **Remove** on their row, then **Place someone**. Remove an inspector's workers before the inspector. **Create from standing squads** places the squads now.", 'बदल करण्यासाठी: ओळीतील **काढा**, नंतर **नेमणूक करा**. निरीक्षकाआधी त्यांचे कामगार काढा. **कायम पथकांतून तयार करा** पथकांची लगेच नेमणूक करते.')],
        [('Attendance', 'हजेरी'), ('Daily records. Open one to see the details, then **Show route on map**. Routes are kept for 90 days.', 'दैनंदिन नोंदी. एक उघडून तपशील पाहा, नंतर **नकाशावर मार्ग दाखवा**. मार्ग 90 दिवस राहतात.')],
        [('Leave & corrections', 'रजा व दुरुस्ती'), ('**Approve**, or **Reject** with a reason.', '**मंजूर करा** किंवा कारणासह **नामंजूर करा**.')],
        [('Spot checks', 'अचानक तपासण्या'), ('**Check someone now**, choose a person on duty, **Send the check**. They have 10 minutes.', '**आत्ता तपासणी मागवा**, कामावरील व्यक्ती निवडा, **तपासणी पाठवा**. त्यांना 10 मिनिटे मिळतात.')],
        [('Complaints and Tasks', 'तक्रारी आणि कामे'), ('Send a complaint to a team member; a task is made. Check the photo, then approve the work or send it back with a reason.', 'तक्रार पथकातील व्यक्तीकडे पाठवा; काम तयार होते. फोटो तपासा, नंतर काम मंजूर करा किंवा कारणासह परत पाठवा.')],
        [('Staff', 'कर्मचारी'), ('**Add worker**, **Enrol** faces (3 to 5 photos, after consent), **Make inspector**. A new inspector must sign in again, so do it outside their shift.', '**कामगार जोडा**, चेहरा **नोंदणी** (संमतीनंतर 3 ते 5 फोटो), **निरीक्षक करा**. नव्या निरीक्षकांना पुन्हा साइन इन करावे लागते, म्हणून शिफ्टबाहेर करा.')],
        [('Alerts', 'सूचना'), ('Find the cause, act, then **Mark resolved**.', 'कारण शोधा, कार्यवाही करा, नंतर **निकाली काढा**.')],
        [('Reports', 'अहवाल'), ('Figures up to yesterday, and the monthly muster roll as PDF or CSV.', 'कालपर्यंतची आकडेवारी आणि मासिक हजेरी पत्रक PDF किंवा CSV मध्ये.')],
        [('Chat', 'संवाद'), ('Ward notices to everyone, and messages to one person.', 'सर्वांसाठी प्रभाग सूचना आणि एका व्यक्तीला संदेश.')]], (26, 74)),
    ('fig', '03', 2, ('The Live map page (sample data)', 'थेट नकाशा पान (नमुना माहिती)')),
    *WEBTECH, ERRH, S('Planning and staff', 'नियोजन आणि कर्मचारी'), ('err', ['ASSIGNMENT_EXISTS', 'ASSIGNMENT_HAS_ATTENDANCE', 'ASSIGNMENT_HAS_TEAM', 'ROSTER_WORKER_TAKEN', 'STAFF_IDENTITY_TAKEN', 'PRIVACY_CONSENT_MISSING', 'PRIVACY_OWN_ANSWER_STANDS', 'FACE_ENROL_PHOTO_UNUSABLE', 'FACE_ENROL_LIMIT_REACHED', 'SPOT_CHECK_CLOSED']),
    S('Sign-in and general', 'साइन इन आणि सामान्य'), ('err', EW),
    S('Your own check-in, or when a worker calls you', 'तुमचे चेक-इन किंवा कामगाराचा फोन आल्यावर'), ('err', EA), *WEBSYM, *HELP]))

G.append(dict(n='04', key='Office_Staff', acc='7446B8', tint='F1EBFA', t=('Office staff guide', 'कार्यालयीन कर्मचारी मार्गदर्शिका'), s=('Office attendance on the phone, complaints and chat on the website', 'फोनवर कार्यालयीन हजेरी, वेबसाइटवर तक्रारी आणि संवाद'), b=[
    ('key', [('Check in on the phone, from inside your office.', 'कार्यालयाच्या आतून फोनवर चेक-इन करा.'),
             ('GPS accuracy of 100 m or better is enough.', '100 मीटर किंवा त्याहून चांगली GPS अचूकता पुरेशी आहे.'),
             ('Your location is read only at check-in and check-out, not in between.', 'लोकेशन फक्त चेक-इन आणि चेक-आउटच्या वेळी घेतले जाते, मधल्या वेळेत नाही.'),
             ('Sundays and listed holidays are off.', 'रविवार आणि यादीतील सुट्ट्यांना सुट्टी असते.'),
             ('On the website you can read complaints. Ward teams change their status.', 'वेबसाइटवर तुम्ही तक्रारी पाहू शकता. त्यांची स्थिती प्रभाग पथके बदलतात.')]),
    *SIGNIN, ('h1', ('Check in and check out', 'चेक-इन आणि चेक-आउट')), ('ol', [
        ('Stand inside your office, near a window if GPS is weak.', 'कार्यालयाच्या आत उभे राहा; GPS कमकुवत असल्यास खिडकीजवळ.'),
        ('Tap **Check In** on Home and wait for the location step.', 'होमवर **Check-in करा** वर टॅप करा आणि लोकेशन मिळेपर्यंत थांबा.'),
        ('Blink and smile as the voice says.', 'आवाज सांगेल तसे डोळे मिचकावा आणि हसा.'),
        ('Wait for **Check-in recorded**. In the evening, **Check Out** the same way.', '**चेक-इन नोंदवले** दिसेपर्यंत थांबा. संध्याकाळी याच पद्धतीने **Check-out करा**.')]),
    ('p', ('On time is up to 15 minutes after your shift starts. Forgot to check out? The system closes the day at your shift end time.', 'शिफ्ट सुरू झाल्यानंतर 15 मिनिटांपर्यंत वेळेवर धरले जाते. चेक-आउट विसरलात? प्रणाली तुमच्या शिफ्ट संपण्याच्या वेळेने दिवस बंद करते.')),
    ('fig', '04', 2, ('Check in from your office', 'कार्यालयातून चेक-इन')),
    ('h1', ('Leave and corrections', 'रजा आणि दुरुस्ती')), ('p', ('In the app, open **Leave & corrections**. Choose **Leave** for days off, or **Correction** for a day that is marked wrongly. Follow the answer under **My requests**.', 'अ‍ॅपमध्ये **रजा व दुरुस्ती** उघडा. सुट्टीसाठी **रजा** किंवा चुकीच्या नोंदीसाठी **दुरुस्ती** निवडा. **माझे अर्ज** मध्ये उत्तर पाहा.')),
    *WEBSIGN, TWO(list(PAGES), [
        [('Dashboard', 'डॅशबोर्ड'), ('Your attendance today.', 'तुमची आजची हजेरी.')],
        [('Complaints', 'तक्रारी'), ('Find a complaint and its status to answer a caller. Ask for the tracking ID, for example SMK-2026-7K3QX9.', 'विचारणाऱ्या नागरिकाला उत्तर देण्यासाठी तक्रार व स्थिती शोधा. मागोवा क्रमांक विचारा, उदा. SMK-2026-7K3QX9.')],
        [('Chat', 'संवाद'), ('Message the administrator, with photos and voice notes.', 'प्रशासकांना संदेश पाठवा, फोटो व व्हॉइस नोटसह.')]], (26, 74)),
    *APPTECH, *WEBTECH, ERRH, S('At check-in', 'चेक-इन करताना'), ('err', [c for c in EA if c not in ('NO_ASSIGNMENT', 'ASSIGNMENT_NOT_APPROVED')]), S('At sign-in in the app', 'अ‍ॅपमध्ये साइन इन करताना'), ('err', EL), S('On the website', 'वेबसाइटवर'), ('err', EW), S('Leave and corrections', 'रजा आणि दुरुस्ती'), ('err', ['LEAVE_OVERLAP', 'REGULARIZATION_EXISTS']), *WEBSYM, *HELP]))

G.append(dict(n='05', key='Administrator', acc='B3202A', tint='F8EAEB', t=('Administrator guide', 'प्रशासक मार्गदर्शिका'), s=('Set up the city, look after accounts, and solve what others cannot', 'शहराची रचना, खात्यांची देखभाल आणि इतरांना न सुटणाऱ्या अडचणी'), b=[
    ('key', [('Set up in this order: wards, offices, staff, faces, standing squads.', 'या क्रमाने रचना करा: प्रभाग, कार्यालये, कर्मचारी, चेहरा नोंदणी, कायम पथके.'),
             ('A person can check in only with consent and an enrolled face. Field staff also need an approved placement.', 'संमती आणि नोंदवलेला चेहरा असेल तरच चेक-इन होते. क्षेत्रीय कर्मचाऱ्यांना मंजूर नेमणूकही लागते.'),
             ('Important changes are written to the audit log with your name.', 'महत्त्वाचे बदल तुमच्या नावासह ऑडिट नोंदीत जातात.'),
             ('Lost phone? Use **Sign out of all devices** on the Staff page at once.', 'फोन हरवला? कर्मचारी पानावर लगेच **सर्व उपकरणांवरून साइन आउट** वापरा.'),
             ('Delete a staff CSV file after import if it held passwords.', 'आयातीनंतर पासवर्ड असलेली CSV फाइल काढून टाका.')]),
    *WEBSIGN, ('h1', ('Set up the city', 'शहराची रचना')), ('ol', [
        ('**Wards:** **Wards and offices > Load boundaries from GeoJSON** takes the whole ward file. One ward can also be edited alone.', '**प्रभाग:** **प्रभाग व कार्यालये > GeoJSON मधून हद्दी भरा** मध्ये सर्व प्रभागांची फाइल द्या. एक प्रभाग स्वतंत्रपणेही बदलता येतो.'),
        ('**Offices:** **Add office** with the premises and the allowed distance outside it.', '**कार्यालये:** परिसर आणि त्याबाहेरील मान्य अंतरासह **कार्यालय जोडा**.'),
        ('**Holidays:** **Calendar > Add holiday**.', '**सुट्ट्या:** **दिनदर्शिका > सुट्टी जोडा**.'),
        ('**Staff:** **Staff > Import from file**. Download the template, fill one row per person, save as CSV UTF-8 and upload.', '**कर्मचारी:** **कर्मचारी > फाइलमधून आयात**. नमुना डाउनलोड करा, प्रत्येक व्यक्तीसाठी एक ओळ भरा, CSV UTF-8 म्हणून जतन करून अपलोड करा.'),
        ('Rows with problems are listed with the reason. **Download failed rows**, fix them and upload again; people already added are skipped.', 'अडचण असलेल्या ओळी कारणासह दिसतात. **अयशस्वी ओळी डाउनलोड करा**, दुरुस्त करून पुन्हा अपलोड करा; आधी जोडलेले लोक वगळले जातात.'),
        ('**Faces:** after a person agrees to the privacy notice, use **Enrol** and add 3 to 5 photos.', '**चेहरा:** व्यक्तीने गोपनीयता सूचनेला संमती दिल्यावर **नोंदणी** वापरून 3 ते 5 फोटो जोडा.'),
        ('**Squads:** on **Planning**, add workers to standing squads. From 8 pm every evening they are placed for the next day.', '**पथके:** **नियोजन** मध्ये कामगारांना कायम पथकांत जोडा. रोज रात्री 8 पासून पुढील दिवसाची नेमणूक होते.')]),
    ('fig', '05', 2, ('The Dashboard for all wards (sample data)', 'सर्व प्रभागांचा डॅशबोर्ड (नमुना माहिती)')),
    ('h1', ('Look after accounts', 'खात्यांची देखभाल')), TWO([('Situation', 'परिस्थिती'), ('What to do on the Staff page', 'कर्मचारी पानावर काय करावे')], [
        [('New mobile number', 'नवा मोबाइल क्रमांक'), ('**Edit** and change the number. The person signs in with the new one.', '**बदला** वर क्लिक करून क्रमांक बदला. व्यक्ती नव्या क्रमांकाने साइन इन करते.')],
        [('Forgotten web password', 'वेब पासवर्ड विसरला'), ('**Edit** and set a new web password: 10 or more characters with letters and digits.', '**बदला** मध्ये नवा वेब पासवर्ड ठरवा: किमान 10 अक्षरे, अक्षरे व अंक दोन्ही.')],
        [('Lost or stolen phone', 'फोन हरवला किंवा चोरीला गेला'), ('**Edit**, then **Sign out of all devices**.', '**बदला**, नंतर **सर्व उपकरणांवरून साइन आउट**.')],
        [('Person leaves', 'व्यक्ती सेवा सोडते'), ('First give their team another manager, then make the account inactive. Records are kept.', 'आधी त्यांच्या टीमला दुसरे वरिष्ठ द्या, नंतर खाते निष्क्रिय करा. नोंदी राहतात.')],
        [('No phone of their own', 'स्वतःचा फोन नाही'), ('**Enrol > Enter a signed paper form** records their consent.', '**नोंदणी > सही केलेला कागदी अर्ज नोंदवा** ने त्यांची संमती नोंदवा.')]]),
    ('h1', ('Every day', 'रोजचे काम')), ('ul', [
        ('**Dashboard:** attendance for all wards, waiting corrections and the latest alerts.', '**डॅशबोर्ड:** सर्व प्रभागांची हजेरी, प्रलंबित दुरुस्ती विनंत्या आणि नवीन सूचना.'),
        ('**Live map:** choose one ward or all.', '**थेट नकाशा:** एक किंवा सर्व प्रभाग निवडा.'),
        ('**Reports:** figures up to yesterday, 92 days at most in one go. The muster roll downloads as PDF or CSV.', '**अहवाल:** कालपर्यंतची आकडेवारी, एका वेळी जास्तीत जास्त 92 दिवस. हजेरी पत्रक PDF किंवा CSV मध्ये मिळते.'),
        ('**Chat:** corporation-wide notices reach every staff member.', '**संवाद:** महानगरपालिका प्रसारण सर्व कर्मचाऱ्यांपर्यंत पोहोचते.')]),
    *WEBTECH, ERRH, S('Setting up', 'रचना करताना'), ('err', ['INVALID_BOUNDARY', 'WARD_CODE_TAKEN', 'OFFICE_CODE_TAKEN', 'HOLIDAY_DATE_TAKEN', 'STAFF_IDENTITY_TAKEN', 'STAFF_HAS_REPORTS', 'AUTH_WEAK_PASSWORD', 'PAYLOAD_TOO_LARGE']),
    S('Planning, consent and faces', 'नियोजन, संमती आणि चेहरा'), ('err', ['ASSIGNMENT_EXISTS', 'ASSIGNMENT_HAS_ATTENDANCE', 'ASSIGNMENT_HAS_TEAM', 'ROSTER_WORKER_TAKEN', 'PRIVACY_CONSENT_MISSING', 'PRIVACY_OWN_ANSWER_STANDS', 'FACE_ENROL_PHOTO_UNUSABLE', 'FACE_ENROL_LIMIT_REACHED']),
    S('Sign-in and general', 'साइन इन आणि सामान्य'), ('err', EW + ['AUTH_OTP_DELIVERY_UNAVAILABLE', 'FACE_PROVIDER_UNAVAILABLE']), ('p', ('For every other message, see the master guide.', 'इतर सर्व संदेशांसाठी मुख्य मार्गदर्शिका पाहा.')), *WEBSYM, *HELP]))

G.append(dict(n='06', key='Citizen', acc='1F8A4C', tint='E6F5EC', t=('Citizen guide', 'नागरिक मार्गदर्शिका'), s=('Report a civic problem and follow it, without an account', 'खाते न उघडता तक्रार नोंदवा आणि तिचा मागोवा घ्या'), b=[
    ('key', [('No sign-in and no app. It works in the browser on a phone or computer.', 'साइन इन किंवा अ‍ॅप लागत नाही. फोन किंवा संगणकावरील ब्राउझरमध्ये चालते.'),
             ('Save your tracking ID. You need it to see the progress of your complaint.', 'तुमचा मागोवा क्रमांक जपून ठेवा. तक्रारीची प्रगती पाहण्यासाठी तो लागतो.'),
             ('Your name and mobile number are optional and never shown to the public.', 'नाव व मोबाइल क्रमांक ऐच्छिक आहेत आणि कधीही सार्वजनिक दाखवले जात नाहीत.'),
             ('For danger to life, call the emergency services. Do not wait for this website.', 'जिवाला धोका असल्यास आपत्कालीन सेवेला फोन करा. या वेबसाइटची वाट पाहू नका.')]),
    ('h1', ('Report a problem', 'तक्रार नोंदवा')), ('ol', [
        ('Open the citizen portal and choose **Report a problem**.', 'नागरिक पोर्टल उघडा आणि **तक्रार नोंदवा** निवडा.'),
        ('Choose what is wrong: garbage, drain, road, water, tree, stray animals or something else.', 'समस्या निवडा: कचरा, गटार, रस्ता, पाणी, झाड, भटकी जनावरे किंवा इतर.'),
        ('Describe it in at least 10 letters and name a landmark.', 'किमान 10 अक्षरांत वर्णन करा आणि जवळची खूण सांगा.'),
        ('Standing at the place? Tap **Use my current location**. Choose the ward if you know it.', 'त्या ठिकाणी उभे आहात? **माझे सध्याचे ठिकाण वापरा** वर टॅप करा. माहीत असल्यास प्रभाग निवडा.'),
        ('Send it, and write down the tracking ID, for example SMK-2026-7K3QX9.', 'पाठवा आणि मागोवा क्रमांक लिहून घ्या, उदा. SMK-2026-7K3QX9.')]),
    ('h1', ('Follow your complaint', 'तक्रारीचा मागोवा')), ('p', ('Open **Track a complaint**, type the tracking ID and tap **Check status**.', '**तक्रारीची स्थिती** उघडा, मागोवा क्रमांक टाका आणि **स्थिती पाहा** वर टॅप करा.')),
    TWO([('Status', 'स्थिती'), ('What it means', 'अर्थ')], [
        [('Received', 'प्राप्त'), ('SMKMC has your complaint.', 'तक्रार महानगरपालिकेकडे पोहोचली आहे.')],
        [('Assigned to a team', 'पथकाकडे सोपवली'), ('A ward team has been given the work.', 'प्रभागातील पथकाला काम दिले आहे.')],
        [('Work in progress', 'काम सुरू'), ('The team is working on it.', 'पथक काम करत आहे.')],
        [('Resolved', 'निकाली'), ('The work is done.', 'काम पूर्ण झाले आहे.')],
        [('Not taken up', 'स्वीकारली नाही'), ('It is not a civic matter, or it was already reported.', 'विषय नागरी नाही किंवा आधीच नोंदवला आहे.')]]),
    ('fig', '06', 3, ('From report to resolved', 'तक्रारीपासून निकालापर्यंत')),
    ('h1', ('See your ward', 'तुमचा प्रभाग पाहा')), ('p', ('Choose your ward to see how many staff were placed and present on each of the last 7 days. Only numbers are shown, never names, photos or locations.', 'प्रभाग निवडून मागील 7 दिवसांत रोज किती कर्मचारी नेमले व उपस्थित होते ते पाहा. फक्त संख्या दिसते; नावे, फोटो किंवा ठिकाणे कधीही नाही.')),
    ('h1', ('If something goes wrong', 'अडचण आल्यास')), TWO([('What you see', 'काय दिसते'), ('What to do', 'काय करावे')], [
        [('**No complaint with this tracking ID.**', '**या मागोवा क्रमांकाची तक्रार नाही.**'), ('Check every letter and digit, with the dashes.', 'प्रत्येक अक्षर, अंक आणि मधल्या रेषा तपासा.')],
        [('You lost the tracking ID', 'मागोवा क्रमांक हरवला'), ('Visit your ward office and tell them the problem, place and date. If the matter is urgent, report it again.', 'प्रभाग कार्यालयात जाऊन समस्या, ठिकाण आणि तारीख सांगा. तातडीचे असल्यास पुन्हा नोंदवा.')],
        [('The location button does not work', 'ठिकाण बटण चालत नाही'), ('Turn on Location and allow it for the browser, or just write the landmark. Location is optional.', 'Location चालू करा आणि ब्राउझरला परवानगी द्या, किंवा फक्त खूण लिहा. ठिकाण ऐच्छिक आहे.')],
        [('You sent the form and nothing happened', 'अर्ज पाठवला पण काही झाले नाही'), ('Check the internet, then look for a tracking ID. If there is none, send the form again.', 'इंटरनेट तपासा, नंतर मागोवा क्रमांक दिसतो का पाहा. तो नसल्यास अर्ज पुन्हा पाठवा.')],
        [('The page does not open', 'पान उघडत नाही'), ('Reload it. Try another browser, or try again later.', 'रीलोड करा. दुसरा ब्राउझर वापरा किंवा नंतर प्रयत्न करा.')]], (40, 60)),
    S('Messages', 'संदेश'), TWO([('Message on the screen', 'स्क्रीनवरील संदेश'), ('What to do', 'काय करावे')], [
        [('The request is not valid', 'विनंती योग्य नाही; माहिती तपासून पुन्हा प्रयत्न करा'), ('Write at least 10 letters in the description. If you gave a mobile number, check that it has 10 digits.', 'वर्णनात किमान 10 अक्षरे लिहा. मोबाइल क्रमांक दिला असल्यास त्यात 10 अंक आहेत का तपासा.')],
        [('Too many requests; try again shortly', 'खूप जास्त विनंत्या; थोड्या वेळाने पुन्हा प्रयत्न करा'), ('Wait a while and try once.', 'थोडा वेळ थांबा आणि एकदाच प्रयत्न करा.')],
        [('The service is not ready, or Something went wrong on the server', 'सेवा सध्या उपलब्ध नाही, किंवा सर्व्हरवर काहीतरी चूक झाली'), ('This is not your mistake. Try again later, or go to your ward office.', 'ही तुमची चूक नाही. नंतर पुन्हा प्रयत्न करा किंवा प्रभाग कार्यालयात जा.')]], (40, 60)),
    ('h1', ('How the portal works', 'पोर्टल कसे चालते')), ('p', ('The page opens in your browser and sends your form to the SMKMC server over the internet. The tracking ID is the proof that the complaint was saved. Only a limited number of complaints can be sent in a short time, to stop misuse.', 'हे पान तुमच्या ब्राउझरमध्ये उघडते आणि अर्ज इंटरनेटवरून महानगरपालिकेच्या सर्व्हरला पाठवते. मागोवा क्रमांक हाच तक्रार जतन झाल्याचा पुरावा आहे. गैरवापर टाळण्यासाठी थोड्या वेळात मर्यादित तक्रारीच पाठवता येतात.')), ('contact',)]))

GROUPS = [
    (('Phone and connection', 'फोन आणि नेटवर्क'), ['NETWORK', 'UNKNOWN', 'PHONE_GPS_DISABLED', 'PHONE_LOCATION_PERMISSION', 'PHONE_CAMERA_UNAVAILABLE', 'PHONE_FACE_CAPTURE_FAILED']),
    (('Sign-in', 'साइन इन'), [c for c in FIX if c.startswith('AUTH_')] + ['UNAUTHENTICATED']),
    (('Check-in, location and spot checks', 'चेक-इन, लोकेशन आणि अचानक तपासणी'), ['NO_ASSIGNMENT', 'ASSIGNMENT_NOT_APPROVED', 'OUTSIDE_SHIFT_WINDOW', 'OUTSIDE_GEOFENCE', 'OUTSIDE_WARD', 'LOCATION_TOO_INACCURATE', 'ALREADY_CHECKED_IN', 'ALREADY_CHECKED_OUT', 'NOT_CHECKED_IN', 'ON_LEAVE', 'SPOT_CHECK_CLOSED', 'COPRESENCE_FAILED']),
    (('Face and privacy', 'चेहरा आणि गोपनीयता'), ['CHALLENGE_INVALID', 'CHALLENGE_EXPIRED', 'FACE_MISMATCH', 'FACE_NOT_ENROLLED', 'FACE_PROVIDER_UNAVAILABLE', 'FACE_ENROL_PHOTO_UNUSABLE', 'FACE_ENROL_LIMIT_REACHED', 'AADHAAR_CAPTURE_FAILED', 'AADHAAR_IDENTITY_MISSING', 'PRIVACY_CONSENT_MISSING', 'PRIVACY_NOTICE_CHANGED', 'PRIVACY_OWN_ANSWER_STANDS']),
    (('Staff, planning, leave and setup', 'कर्मचारी, नियोजन, रजा आणि रचना'), ['STAFF_IDENTITY_TAKEN', 'STAFF_HAS_REPORTS', 'ROSTER_WORKER_TAKEN', 'ASSIGNMENT_EXISTS', 'ASSIGNMENT_HAS_ATTENDANCE', 'ASSIGNMENT_HAS_TEAM', 'LEAVE_OVERLAP', 'REGULARIZATION_EXISTS', 'HOLIDAY_DATE_TAKEN', 'WARD_CODE_TAKEN', 'OFFICE_CODE_TAKEN', 'INVALID_BOUNDARY']),
    (('General', 'सामान्य'), ['VALIDATION_FAILED', 'FORBIDDEN', 'NOT_FOUND', 'CONFLICT', 'VERSION_CONFLICT', 'PAYLOAD_TOO_LARGE', 'RULE_VIOLATION', 'RATE_LIMITED', 'HTTP_ERROR', 'SERVICE_UNAVAILABLE', 'INTERNAL_ERROR'])]
assert sorted(c for _, g in GROUPS for c in g) == sorted(FIX), set(FIX) ^ {c for _, g in GROUPS for c in g}

G.insert(0, dict(n='00', key='Master', acc='2B62C4', tint='EAF0FA', toc=True, t=('Master guide', 'मुख्य मार्गदर्शिका'), s=('How FieldOps works, who does what, and what to do when something goes wrong', 'FieldOps कसे चालते, कोण काय करते आणि अडचण आल्यास काय करावे'), b=[
    ('key', [('FieldOps proves three things at check-in: the right person, in the right ward, at the right time.', 'FieldOps चेक-इनच्या वेळी तीन गोष्टी सिद्ध करते: योग्य व्यक्ती, योग्य प्रभागात, योग्य वेळी.'),
             ('It has three parts: the **mobile app** for staff, the **website** for offices, and the **citizen portal** for the public.', 'त्याचे तीन भाग आहेत: कर्मचाऱ्यांसाठी **मोबाइल अ‍ॅप**, कार्यालयांसाठी **वेबसाइट** आणि जनतेसाठी **नागरिक पोर्टल**.'),
             ('The server decides. The app and website only show and send information.', 'निर्णय सर्व्हर घेतो. अ‍ॅप व वेबसाइट फक्त माहिती दाखवतात आणि पाठवतात.'),
             ('Errors show a plain message. Errors from the server also show a request ID for IT.', 'अडचण आल्यास सोपा संदेश दिसतो. सर्व्हरकडून आलेल्या अडचणीत IT साठी विनंती आयडीही दिसतो.'),
             ('Check-in needs the internet. Task updates, corrections and location points can wait on the phone.', 'चेक-इनसाठी इंटरनेट लागते. कामाची माहिती, दुरुस्ती विनंत्या व लोकेशन नोंदी फोनमध्ये थांबू शकतात.')]),
    ('h1', ('Who does what', 'कोण काय करते')), ('tbl', [21, 17, 38, 24], [('Role', 'भूमिका'), ('Uses', 'वापर'), ('Main work', 'मुख्य काम'), ('Asks for help from', 'मदत कोणाकडे')], [
        [('Field worker', 'कर्मचारी'), ('App', 'अ‍ॅप'), ('Checks in, does tasks, answers spot checks', 'चेक-इन, कामे, अचानक तपासणीला उत्तर'), ('Inspector', 'निरीक्षक')],
        [('Inspector', 'निरीक्षक'), ('App', 'अ‍ॅप'), ("Leads the day's team, marks and adds workers, answers corrections", 'दिवसाची टीम, कामगारांची हजेरी व नोंद, दुरुस्ती विनंत्या'), ('Ward inspector', 'प्रभाग निरीक्षक')],
        [('Ward inspector', 'प्रभाग निरीक्षक'), ('Website and app', 'वेबसाइट व अ‍ॅप'), ('Plans the ward, approves, handles alerts and complaints', 'प्रभागाचे नियोजन, मंजुरी, सूचना व तक्रारी'), ('Administrator', 'प्रशासक')],
        [('Office staff', 'कार्यालयीन कर्मचारी'), ('App and website', 'अ‍ॅप व वेबसाइट'), ('Office attendance, follows complaints', 'कार्यालयीन हजेरी, तक्रारींची माहिती'), ('Administrator', 'प्रशासक')],
        [('Administrator', 'प्रशासक'), ('Website', 'वेबसाइट'), ('Wards, offices, staff, holidays, reports for the city', 'प्रभाग, कार्यालये, कर्मचारी, सुट्ट्या, शहराचे अहवाल'), ('IT help desk', 'IT मदत कक्ष')],
        [('Citizen', 'नागरिक'), ('Portal', 'पोर्टल'), ('Reports and follows complaints', 'तक्रार नोंदवणे व मागोवा'), ('Ward office', 'प्रभाग कार्यालय')]]),
    ('fig', '00', 2, ('Right person, right place, right time', 'योग्य व्यक्ती, योग्य ठिकाण, योग्य वेळ')),
    ('h1', ('One working day', 'कामाचा एक दिवस')), ('p', ('Example for a 06:00 to 14:00 shift.', 'उदाहरण: 06:00 ते 14:00 शिफ्ट.')), TWO([('Time', 'वेळ'), ('What happens', 'काय होते')], [
        [F('05:00'), ('Check-in opens, 60 minutes before the shift.', 'शिफ्टच्या 60 मिनिटे आधी चेक-इन सुरू होते.')],
        [F('06:15'), ('After this, a check-in is marked late.', 'यानंतरचे चेक-इन उशिरा नोंदते.')],
        [('During the shift', 'शिफ्टमध्ये'), ('A field phone sends its location about every 10 to 15 minutes. A spot check may come, with 10 minutes to answer.', 'क्षेत्रीय कर्मचाऱ्याचा फोन सुमारे दर 10 ते 15 मिनिटांनी ठिकाण पाठवतो. अचानक तपासणी येऊ शकते; उत्तरासाठी 10 मिनिटे असतात.')],
        [F('10:00'), ('Half the shift is over. A check-in after this is a half day.', 'अर्धी शिफ्ट संपली. यानंतरचे चेक-इन अर्धा दिवस.')],
        [F('14:00'), ('Check out. Location recording stops.', 'चेक-आउट. लोकेशन नोंद थांबते.')],
        [F('15:00'), ('A forgotten check-out is closed by the system.', 'विसरलेले चेक-आउट प्रणाली बंद करते.')],
        [F('20:00'), ('Standing squads are placed for the next day.', 'कायम पथकांची पुढील दिवसाची नेमणूक होते.')],
        [('Night', 'रात्र'), ('Daily reports are prepared. Raw location older than 90 days is erased.', 'दैनंदिन अहवाल तयार होतात. 90 दिवसांपेक्षा जुन्या लोकेशन नोंदी पुसल्या जातात.')]], (22, 78)),
    *APPTECH, *WEBTECH,
    ('h1', ('Technical notes: app and website only', 'तांत्रिक माहिती: फक्त अ‍ॅप व वेबसाइट')), ('p', ('For the person who gives first-line support. The server has its own documents.', 'प्राथमिक मदत करणाऱ्या व्यक्तीसाठी. सर्व्हरची कागदपत्रे वेगळी आहेत.')),
    ('tbl', [24, 38, 38], [('Item', 'बाब'), ('Mobile app', 'मोबाइल अ‍ॅप'), ('Website', 'वेबसाइट')], [
        [('Built with', 'तंत्रज्ञान'), ('Flutter, for Android', 'Flutter, Android साठी'), ('Next.js, in the browser', 'Next.js, ब्राउझरमध्ये')],
        [('Sign-in is kept in', 'साइन इन कोठे राहते'), ("The phone's secure storage", 'फोनच्या सुरक्षित साठ्यात'), ('Secure cookies that page scripts cannot read', 'सुरक्षित cookies; पानावरील स्क्रिप्टना वाचता येत नाहीत')],
        [('Works offline', 'ऑफलाइन'), ('Map and waiting records. Not check-in.', 'नकाशा व थांबलेल्या नोंदी. चेक-इन नाही.'), ('No', 'नाही')],
        [('Sending and refresh', 'पाठवणे व अद्ययावत होणे'), ('Waiting records retry after 30 seconds, then more slowly, up to every 30 minutes', 'थांबलेल्या नोंदी 30 सेकंदांनी, नंतर हळूहळू जास्तीत जास्त 30 मिनिटांनी पुन्हा जातात'), ('Dashboard 60 seconds, Live map 30 seconds', 'डॅशबोर्ड 60 सेकंद, थेट नकाशा 30 सेकंद')],
        [('Needs', 'आवश्यक'), ('Location all the time, camera, notifications, no battery limit', 'लोकेशन नेहमी, कॅमेरा, सूचना, बॅटरी निर्बंध नको'), ('A current browser, with cookies and JavaScript on', 'अद्ययावत ब्राउझर, cookies व JavaScript चालू')],
        [('Version', 'आवृत्ती'), ('Checked at start. Too old shows **Update required**.', 'सुरू होताना तपासली जाते. जुनी असल्यास **अपडेट आवश्यक**.'), ('Reload to get the newest', 'नवीनतमसाठी रीलोड करा')],
        [('Screens in the code', 'स्क्रीनचा कोड'), F('mobile/fieldops_mobile/lib/features'), F('web/fieldops-next/app and src/features')],
        [('Connection in the code', 'जोडणीचा कोड'), F('lib/core/api, lib/core/outbox'), F('src/api, src/server')],
        [('Message texts', 'संदेशांचा मजकूर'), F('openapi/error-messages.json'), F('openapi/error-messages.json')]]),
    ('h1', ('Find the cause in five questions', 'पाच प्रश्नांत कारण शोधा')), TWO([('Ask', 'विचारा'), ('If yes', 'हो असल्यास')], [
        [('1. Does everyone have the problem?', '1. सर्वांनाच अडचण आहे का?'), ('It is the server or the network. Call IT now.', 'सर्व्हर किंवा नेटवर्कची अडचण आहे. लगेच IT ला फोन करा.')],
        [('2. Is there a message?', '2. संदेश दिसतो का?'), ('Find it in the tables below and do what it says.', 'खालील तक्त्यांत शोधा आणि तसे करा.')],
        [('3. Do other apps or websites also fail?', '3. इतर अ‍ॅप किंवा वेबसाइटही चालत नाहीत का?'), ('It is the internet connection.', 'इंटरनेटची अडचण आहे.')],
        [('4. Does it work on another phone or browser?', '4. दुसऱ्या फोनवर किंवा ब्राउझरमध्ये चालते का?'), ('It is this phone or browser. Do Phone setup, or press Ctrl + F5.', 'या फोनची किंवा ब्राउझरची अडचण आहे. फोनची तयारी करा किंवा Ctrl + F5 दाबा.')],
        [('5. Does it fail for one person everywhere?', '5. एकाच व्यक्तीला सगळीकडे अडचण येते का?'), ('It is their record: placement, consent, face or role. Check Planning and Staff.', 'त्यांच्या नोंदीची अडचण आहे: नेमणूक, संमती, चेहरा किंवा भूमिका. नियोजन व कर्मचारी पान तपासा.')]], (44, 56)),
    ('h1', ('All messages and what to do', 'सर्व संदेश आणि काय करावे')), ('p', ('The code in small letters is for IT. The last column says who can fix it.', 'लहान अक्षरांतील कोड IT साठी आहे. शेवटच्या स्तंभात कोण दुरुस्त करू शकते ते आहे.')),
    *[x for t, g in GROUPS for x in (('sub', t), ('errfull', g))], *APPSYM, *WEBSYM,
    ('h1', ('Privacy in short', 'गोपनीयता थोडक्यात')), ('ul', [
        ('The check-in photo is compared and then discarded. It is never stored.', 'चेक-इनचा फोटो जुळवून लगेच टाकून दिला जातो. तो कधीही साठवला जात नाही.'),
        ('Location is recorded only during duty, and raw points are erased after 90 days.', 'लोकेशन फक्त कामावर असताना नोंदते आणि मूळ नोंदी 90 दिवसांनी पुसल्या जातात.'),
        ('Anyone may refuse or withdraw consent. Their face data is deleted at once, and attendance goes on the paper muster.', 'कोणीही संमती नाकारू किंवा मागे घेऊ शकते. चेहऱ्याची माहिती लगेच काढली जाते आणि हजेरी कागदी हजेरीपटावर घेतली जाते.'),
        ('The public sees only daily counts, never names.', 'जनतेला फक्त दैनंदिन संख्या दिसते, नावे कधीही नाही.')]),
    *HELP]))
