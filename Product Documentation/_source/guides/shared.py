# Sections used by more than one guide. Every piece is (English, Marathi). **bold** marks button and page names.
def S(en, mr):
    return ('sub', (en, mr))


SIGNIN = [('h1', ('First time: sign in', 'पहिल्यांदा: साइन इन')), ('ol', [
    ('Open FieldOps and type your 10-digit mobile number. It must be the number your office has on record.', 'FieldOps उघडा आणि तुमचा 10-अंकी मोबाइल नंबर टाका. हा नंबर कार्यालयाच्या नोंदीतील असावा.'),
    ('Tap **Get OTP**, type the 6-digit code from the SMS, and tap **Verify & Login**.', '**OTP मिळवा** वर टॅप करा, SMS मधील 6-अंकी कोड टाका आणि **सत्यापित करून लॉगिन करा** वर टॅप करा.'),
    ('No code? Wait 30 seconds and tap **Resend OTP**. Only 3 codes can be sent in 15 minutes.', 'कोड आला नाही? 30 सेकंद थांबा आणि **OTP पुन्हा पाठवा** वर टॅप करा. 15 मिनिटांत फक्त 3 कोड पाठवता येतात.'),
    ('Read the privacy notice, or tap **Listen**. Then tap **I agree** or **I do not agree**. Without agreement, check-in in the app stays off.', 'गोपनीयता सूचना वाचा किंवा **ऐका** वर टॅप करा. नंतर **मी सहमत आहे** किंवा **मी सहमत नाही** वर टॅप करा. संमतीशिवाय अ‍ॅपवरून चेक-इन बंद राहते.'),
    ('Photos of your face are added once, by the person who manages your account. Check-in works only after that.', 'तुमचे खाते सांभाळणारी व्यक्ती तुमच्या चेहऱ्याचे फोटो एकदाच जोडते. त्यानंतरच चेक-इन होते.'),
])]

SETUP = [('h1', ('Prepare your phone (once)', 'फोनची तयारी (एकदाच)')),
    ('p', ('Open **More > Phone setup** and finish every step. If you skip it, the phone may close the app during your shift.', '**अधिक > फोनची तयारी** उघडा आणि प्रत्येक पायरी पूर्ण करा. हे न केल्यास शिफ्टमध्ये फोन अ‍ॅप बंद करू शकतो.')),
    ('tbl', [32, 68], [('Setting', 'सेटिंग'), ('What to choose', 'काय निवडायचे')], [
        [('Location', 'लोकेशन'), ('**Allow all the time**. It is recorded only between check-in and check-out.', '**Allow all the time**. नोंद फक्त चेक-इन ते चेक-आउट या वेळेतच होते.')],
        [('Battery', 'बॅटरी'), ('**Allow**, so the phone does not close the app.', '**Allow**, म्हणजे फोन अ‍ॅप बंद करणार नाही.')],
        [('Ring for spot checks', 'तपासणीसाठी रिंग'), ('Allow notifications and full-screen alerts.', 'सूचना आणि पूर्ण-स्क्रीन अलर्टला परवानगी द्या.')],
        [("Phone maker's battery setting", 'फोन कंपनीची बॅटरी सेटिंग'), ('Xiaomi, Vivo, Oppo, Realme, OnePlus and Samsung have one more setting. Open it and turn FieldOps on.', 'Xiaomi, Vivo, Oppo, Realme, OnePlus व Samsung फोनमध्ये आणखी एक सेटिंग असते. ती उघडून FieldOps चालू करा.')],
    ]),
    ('note', ('Do not swipe FieldOps away from recent apps during a shift. Do not uninstall it or clear its data while records are waiting to be sent: they would be lost.', 'शिफ्टमध्ये अलीकडील अ‍ॅप्समधून FieldOps बंद करू नका. नोंदी पाठवायच्या बाकी असताना अ‍ॅप काढू नका किंवा त्याचा डेटा पुसू नका: त्या नोंदी जातील.'))]

CHECKIN = [('h1', ('Check in and check out', 'चेक-इन आणि चेक-आउट')), ('ol', [
    ('Go inside your ward, to a place with open sky. Turn on mobile data and GPS.', 'तुमच्या प्रभागात मोकळ्या जागी जा. मोबाइल डेटा आणि GPS चालू करा.'),
    ('On Home, tap **Check In**.', 'होम स्क्रीनवर **Check-in करा** वर टॅप करा.'),
    ('**Location:** wait until the accuracy is 50 m or better. It can take up to 45 seconds.', '**लोकेशन:** अचूकता 50 मीटर किंवा त्याहून चांगली होईपर्यंत थांबा. 45 सेकंदांपर्यंत वेळ लागू शकतो.'),
    ('**Face:** keep your face in the circle and do what the voice says: blink, then smile. Finish within 2 minutes.', '**चेहरा:** चेहरा वर्तुळात ठेवा आणि आवाज सांगेल तसे करा: डोळे मिचकावा, मग हसा. 2 मिनिटांत पूर्ण करा.'),
    ('**Result:** wait for **Check-in recorded**. If you do not see it, you are not checked in.', '**निकाल:** **चेक-इन नोंदवले** दिसेपर्यंत थांबा. ते दिसले नाही तर चेक-इन झालेले नाही.'),
    ('When work is over, tap **Check Out** and repeat the same steps.', 'काम संपल्यावर **Check-out करा** वर टॅप करून याच पायऱ्या पुन्हा करा.')]),
    S('How your day is marked', 'तुमचा दिवस कसा नोंदतो'),
    ('tbl', [66, 34], [('When you check in', 'केव्हा चेक-इन केले'), ('Mark', 'नोंद')], [
        [('From 60 minutes before the shift to 15 minutes after it starts', 'शिफ्टच्या 60 मिनिटे आधीपासून सुरू झाल्यानंतर 15 मिनिटांपर्यंत'), ('Present', 'उपस्थित')],
        [('After that, up to the middle of the shift', 'त्यानंतर, शिफ्टच्या मध्यापर्यंत'), ('Late', 'उशिरा')],
        [('After the middle of the shift, or leaving before half is worked', 'शिफ्टच्या मध्यानंतर, किंवा अर्धी शिफ्ट होण्याआधी निघाल्यास'), ('Half day', 'अर्धा दिवस')],
        [('No check-in', 'चेक-इन नाही'), ('Absent', 'अनुपस्थित')]]),
    ('p', ('If you forget to check out, the system closes the shift one hour after it ends. Your office may change these times.', 'चेक-आउट विसरल्यास प्रणाली शिफ्ट संपल्यानंतर एका तासाने ती बंद करते. कार्यालय या वेळा बदलू शकते.'))]

SPOT = [('h1', ('Spot checks', 'अचानक तपासणी')),
    ('p', ('A red full-screen alert can come at any time in your shift. Tap **Answer now** and do the location and face steps again. You have 10 minutes. **Wait 10 minutes** can be used once. If you miss it, your supervisor is told.', 'शिफ्टमध्ये कधीही लाल पूर्ण-स्क्रीन सूचना येऊ शकते. **आता उत्तर द्या** वर टॅप करून लोकेशन व चेहरा या पायऱ्या पुन्हा करा. तुमच्याकडे 10 मिनिटे असतात. **१० मिनिटे थांबा** हे एकदाच वापरता येते. तपासणी चुकल्यास वरिष्ठांना कळवले जाते.')),
    ('note', ('Open the app now and then during the shift. If the phone has no signal, the alert may appear only when the app opens.', 'शिफ्टमध्ये अधूनमधून अ‍ॅप उघडा. सिग्नल नसल्यास सूचना अ‍ॅप उघडल्यावरच दिसू शकते.'))]

OTHER = [('h1', ('Everything else in the app', 'अ‍ॅपमधील इतर गोष्टी')), ('tbl', [28, 72], [('Where', 'कोठे'), ('What you can do', 'काय करता येते')], [
    [('Tasks', 'कामे'), ('See your work. Tap **Start**, do the job, add a photo and a short note, then **Submit work**. Only live camera photos are accepted.', 'तुमचे काम पाहा. **सुरू करा** वर टॅप करा, काम करा, फोटो व छोटी टीप जोडा आणि **काम पूर्ण पाठवा**. फक्त थेट कॅमेऱ्याचे फोटो चालतात.')],
    [('Map', 'नकाशा'), ('Your ward has the thick border. The round button shows where you are. The map works without a network.', 'तुमच्या प्रभागाची हद्द जाड असते. गोल बटण तुमचे ठिकाण दाखवते. नकाशा नेटवर्कशिवाय चालतो.')],
    [('Messages', 'संदेश'), ("Today's team, ward and corporation notices, and messages to your supervisor, with photos and voice notes.", 'आजची टीम, प्रभाग व महानगरपालिका सूचना आणि वरिष्ठांना संदेश, फोटो व व्हॉइस नोटसह.')],
    [('More > Apply Leave', 'अधिक > रजा अर्ज'), ('Ask for leave, and see the answer under **My requests**.', 'रजेसाठी अर्ज करा आणि **माझे अर्ज** मध्ये उत्तर पाहा.')],
    [('More > Attendance History', 'अधिक > उपस्थिती इतिहास'), ('Check your own days and times.', 'तुमचे दिवस आणि वेळा तपासा.')],
    [('More > Language', 'अधिक > भाषा'), ('Marathi, Hindi, English or Kannada. The voice follows the language.', 'मराठी, हिंदी, इंग्रजी किंवा कन्नड. आवाजही त्याच भाषेत येतो.')],
    [('More > Privacy', 'अधिक > गोपनीयता'), ('Read the notice again or withdraw your consent. Check out first: after withdrawal you cannot check in or out with the app.', 'सूचना पुन्हा वाचा किंवा संमती मागे घ्या. आधी चेक-आउट करा: संमती मागे घेतल्यावर अ‍ॅपवरून चेक-इन किंवा चेक-आउट करता येत नाही.')]])]

APPEAL = [('h1', ('When check-in does not work', 'चेक-इन होत नसेल तर')), ('ol', [
    ('Read the message and look it up in the tables in this guide. Try again.', 'संदेश वाचा आणि या मार्गदर्शिकेतील तक्त्यात शोधा. पुन्हा प्रयत्न करा.'),
    ('Still failing? Tap **This is not working: tell my supervisor**. The reason and time are filled in for you. Tap **Send request**.', 'तरीही होत नाही? **हे चालत नाही: वरिष्ठांना कळवा** वर टॅप करा. कारण व वेळ आपोआप भरलेली असते. **विनंती पाठवा** वर टॅप करा.'),
    ('It works without a network: the request waits and sends itself.', 'नेटवर्क नसले तरी चालते: विनंती थांबते आणि नंतर आपोआप जाते.'),
    ('Your supervisor has 24 hours to answer. After that it goes to the next senior. You can ask for today or the last 7 days.', 'वरिष्ठांना उत्तरासाठी 24 तास असतात. त्यानंतर ती पुढील वरिष्ठांकडे जाते. आज किंवा मागील 7 दिवसांसाठी विनंती करता येते.')])]

APPTECH = [('h1', ('How the app works, in simple terms', 'अ‍ॅप कसे चालते, सोप्या शब्दांत')),
    ('p', ('A check-in passes through five steps. Find the step that stopped, and you know what to fix.', 'चेक-इन पाच टप्प्यांतून जाते. कोणता टप्पा थांबला ते ओळखा, म्हणजे काय दुरुस्त करायचे ते कळते.')), ('img', 'app'),
    ('tbl', [22, 39, 39], [('Part of the app', 'अ‍ॅपचा भाग'), ('What it does', 'काय करतो'), ('If it has a problem', 'अडचण आल्यास')], [
        [('GPS', 'GPS'), ('Finds where you are. Works without internet, but not well indoors.', 'तुमचे ठिकाण शोधतो. इंटरनेटशिवाय चालतो, पण इमारतीत नीट नाही.'), ('Go outside, turn Location off and on, wait 45 seconds.', 'बाहेर जा, Location बंद-चालू करा, 45 सेकंद थांबा.')],
        [('Camera', 'कॅमेरा'), ('The phone checks that a live person blinks and smiles.', 'समोर खरी व्यक्ती आहे हे फोन मिचकावणे व हसणे पाहून तपासतो.'), ('Better light, clean lens, allow the camera.', 'चांगला प्रकाश, स्वच्छ लेन्स, कॅमेऱ्याला परवानगी.')],
        [('Internet', 'इंटरनेट'), ('Carries the check-in to the SMKMC server. Check-in cannot be done offline.', 'चेक-इन महानगरपालिकेच्या सर्व्हरपर्यंत नेतो. ऑफलाइन चेक-इन होत नाही.'), ('Move to a place with signal; check your data balance.', 'सिग्नल असलेल्या जागी जा; डेटा शिल्लक तपासा.')],
        [('Server', 'सर्व्हर'), ('Decides: right face, right place, right time. The clock on your phone does not matter.', 'ठरवतो: योग्य चेहरा, योग्य ठिकाण, योग्य वेळ. फोनच्या घड्याळाने फरक पडत नाही.'), ('Everyone has the problem together. Tell your supervisor.', 'सर्वांना एकाच वेळी अडचण येते. वरिष्ठांना सांगा.')],
        [('Waiting records', 'थांबलेल्या नोंदी'), ('Location points, task updates with photos, and corrections wait on the phone and send themselves.', 'लोकेशन नोंदी, फोटोसह कामाची माहिती व दुरुस्ती विनंत्या फोनमध्ये थांबतात आणि आपोआप जातात.'), ('Home shows **records waiting to upload**. Open the app where there is signal and wait.', 'होमवर **नोंदी पाठवायच्या बाकी** दिसते. सिग्नल असलेल्या जागी अ‍ॅप उघडून थांबा.')]])]

APPSYM = [S('Problems without a message', 'संदेश न दिसणाऱ्या अडचणी'), ('tbl', [38, 62], [('What you see', 'काय दिसते'), ('What to do', 'काय करावे')], [
    [('The app says **Update required**', '**अपडेट आवश्यक** दिसते'), ('Tap **Update now**. Old versions stop working on purpose.', '**आता अपडेट करा** वर टॅप करा. जुन्या आवृत्त्या मुद्दाम बंद केल्या जातात.')],
    [('The app closes during the shift, or your supervisor says the phone was silent', 'शिफ्टमध्ये अ‍ॅप बंद पडते किंवा फोन गप्प होता असे वरिष्ठ सांगतात'), ('Do **More > Phone setup** again, all steps.', '**अधिक > फोनची तयारी** पुन्हा पूर्ण करा, सर्व पायऱ्या.')],
    [('No voice', 'आवाज येत नाही'), ('Raise the media volume and check the speaker button. Install the voice: phone Settings > Text-to-speech output > Speech Services by Google > Install voice data. Check-in works without voice too.', 'मीडिया आवाज वाढवा आणि स्पीकर बटण तपासा. आवाज डाउनलोड करा: फोन Settings > Text-to-speech output > Speech Services by Google > Install voice data. आवाजाशिवायही चेक-इन होते.')],
    [('The map is blank', 'नकाशा कोरा दिसतो'), ('Open the app once on a good network and leave it open for a minute. The map is then kept on the phone.', 'चांगल्या नेटवर्कवर अ‍ॅप एकदा उघडून एक मिनिट तसेच ठेवा. नंतर नकाशा फोनमध्ये राहतो.')],
    [('The screen is stuck', 'स्क्रीन अडकली आहे'), ('Close the app and open it again. If needed, restart the phone. Waiting records stay on the phone.', 'अ‍ॅप बंद करून पुन्हा उघडा. गरज पडल्यास फोन पुन्हा सुरू करा. थांबलेल्या नोंदी फोनमध्ये राहतात.')],
    [('Phone clock is wrong', 'फोनची वेळ चुकीची'), ('Set date and time to automatic.', 'तारीख व वेळ स्वयंचलित ठेवा.')],
    [('New phone or new number', 'नवा फोन किंवा नवा नंबर'), ('New phone: install and sign in. New number: an administrator must change it first.', 'नवा फोन: अ‍ॅप घ्या आणि साइन इन करा. नवा नंबर: आधी प्रशासकांनी तो बदलावा लागतो.')]])]

HELP = [('h1', ('How to report a problem', 'अडचण कशी कळवावी')), ('p', ('A good report is solved faster. Send these five things:', 'नीट कळवलेली अडचण लवकर सुटते. या पाच गोष्टी पाठवा:')), ('ul', [
    ('A screenshot of the message.', 'संदेशाचा स्क्रीनशॉट.'),
    ('The **request ID**, the long code next to the message. With it, IT can find the exact record on the server.', '**विनंती आयडी**, संदेशाजवळील लांब कोड. त्यावरून IT ला सर्व्हरवरील नेमकी नोंद सापडते.'),
    ('The date and time it happened.', 'अडचण आली ती तारीख आणि वेळ.'),
    ('Your employee code and ward or office.', 'तुमचा कर्मचारी कोड आणि प्रभाग किंवा कार्यालय.'),
    ('Whether it happens to you only, or to others too.', 'फक्त तुम्हाला येते की इतरांनाही येते.')]),
    ('note', ('Never send your OTP or password to anyone, not even to IT.', 'तुमचा OTP किंवा पासवर्ड कोणालाही पाठवू नका, IT ला सुद्धा नाही.')), ('contact',)]

WEBSIGN = [('h1', ('Sign in to the website', 'वेबसाइटवर साइन इन')), ('ol', [
    ('Open the FieldOps website in Chrome or Edge. Your administrator gives you the address.', 'Chrome किंवा Edge मध्ये FieldOps वेबसाइट उघडा. पत्ता प्रशासक देतात.'),
    ('Enter your employee code or mobile number and your password, then **Sign in**.', 'कर्मचारी कोड किंवा मोबाइल क्रमांक आणि पासवर्ड टाका, नंतर **साइन इन**.'),
    ('Change the language with the Marathi / English button.', 'मराठी / English बटणाने भाषा बदला.'),
    ('On a shared computer, always **Sign out** when you finish.', 'सामायिक संगणकावर काम झाल्यावर नेहमी **साइन आउट** करा.')])]

WEBTECH = [('h1', ('How the website works, in simple terms', 'वेबसाइट कशी चालते, सोप्या शब्दांत')), ('img', 'web'),
    ('tbl', [22, 39, 39], [('Part', 'भाग'), ('What it does', 'काय करतो'), ('If it has a problem', 'अडचण आल्यास')], [
        [('Browser', 'ब्राउझर'), ('Shows the pages. Cookies must be allowed, because they keep you signed in.', 'पाने दाखवतो. Cookies ला परवानगी हवी, कारण त्यांमुळे साइन इन टिकते.'), ('Update the browser, allow cookies, reload with Ctrl + F5.', 'ब्राउझर अपडेट करा, cookies ला परवानगी द्या, Ctrl + F5 ने रीलोड करा.')],
        [('Sign-in', 'साइन इन'), ('Renews itself while you work. It ends after 30 days without use, or when your role changes.', 'काम करत असताना आपोआप वाढते. 30 दिवस न वापरल्यास किंवा भूमिका बदलल्यास संपते.'), ('Sign in again.', 'पुन्हा साइन इन करा.')],
        [('Page data', 'पानावरील माहिती'), ('Dashboard refreshes every 60 seconds, Live map every 30 seconds.', 'डॅशबोर्ड दर 60 सेकंदांनी, थेट नकाशा दर 30 सेकंदांनी अद्ययावत होतो.'), ('Click **Try again** in the red box.', 'लाल चौकटीतील **पुन्हा प्रयत्न करा** वर क्लिक करा.')],
        [('Red box', 'लाल चौकट'), ('Shows what went wrong and a **Request ID**.', 'काय चुकले ते आणि **विनंती आयडी** दाखवते.'), ('Look the message up in the tables. Copy the Request ID when you report it.', 'संदेश तक्त्यात शोधा. कळवताना विनंती आयडी कॉपी करा.')],
        [('Server', 'सर्व्हर'), ('Checks your role and saves every change.', 'तुमची भूमिका तपासतो आणि प्रत्येक बदल जतन करतो.'), ('If nobody can open the site, call IT.', 'कोणालाच साइट उघडत नसेल तर IT ला फोन करा.')]])]

WEBSYM = [S('Website problems without a message', 'वेबसाइटवरील, संदेश न दिसणाऱ्या अडचणी'), ('tbl', [38, 62], [('What you see', 'काय दिसते'), ('What to do', 'काय करावे')], [
    [('The page is blank or looks broken', 'पान कोरे किंवा विस्कळीत दिसते'), ('Press Ctrl + F5. Then try Chrome or Edge, or a private window.', 'Ctrl + F5 दाबा. नंतर Chrome किंवा Edge, किंवा खाजगी विंडो वापरून पाहा.')],
    [('You are sent back to sign-in again and again', 'पुन्हा पुन्हा साइन इन पानावर जाता'), ('Cookies are blocked. Allow cookies for this site.', 'Cookies बंद आहेत. या साइटसाठी त्यांना परवानगी द्या.')],
    [('A menu item is missing', 'मेनूमधील पान दिसत नाही'), ('Your role does not include it.', 'ते तुमच्या भूमिकेत येत नाही.')],
    [('The map is grey, but the dots show', 'नकाशा राखाडी, पण ठिपके दिसतात'), ('Map pictures did not load. Check the internet and reload. The dots are still right.', 'नकाशाची चित्रे आली नाहीत. इंटरनेट तपासून रीलोड करा. ठिपके बरोबर असतात.')],
    [('Marathi letters look wrong in Excel', 'Excel मध्ये मराठी अक्षरे चुकीची दिसतात'), ('Open Excel first, then Data > From Text/CSV and choose UTF-8.', 'आधी Excel उघडा, नंतर Data > From Text/CSV आणि UTF-8 निवडा.')]])]

EA = ['NETWORK', 'PHONE_GPS_DISABLED', 'PHONE_LOCATION_PERMISSION', 'LOCATION_TOO_INACCURATE', 'OUTSIDE_GEOFENCE', 'PHONE_CAMERA_UNAVAILABLE', 'PHONE_FACE_CAPTURE_FAILED', 'FACE_MISMATCH', 'CHALLENGE_EXPIRED', 'FACE_NOT_ENROLLED', 'NO_ASSIGNMENT', 'ASSIGNMENT_NOT_APPROVED', 'OUTSIDE_SHIFT_WINDOW', 'ALREADY_CHECKED_IN', 'NOT_CHECKED_IN', 'ON_LEAVE']
EL = ['AUTH_OTP_INVALID', 'AUTH_OTP_EXPIRED', 'AUTH_OTP_TOO_MANY_ATTEMPTS', 'AUTH_OTP_RATE_LIMITED', 'AUTH_OTP_DELIVERY_UNAVAILABLE', 'AUTH_SESSION_REVOKED', 'AUTH_ACCOUNT_INACTIVE']
EO = ['LEAVE_OVERLAP', 'REGULARIZATION_EXISTS', 'SPOT_CHECK_CLOSED', 'PAYLOAD_TOO_LARGE', 'RATE_LIMITED', 'FACE_PROVIDER_UNAVAILABLE', 'SERVICE_UNAVAILABLE', 'INTERNAL_ERROR', 'UNKNOWN']
EW = ['AUTH_INVALID_CREDENTIALS', 'AUTH_ACCOUNT_LOCKED', 'AUTH_SESSION_REVOKED', 'UNAUTHENTICATED', 'FORBIDDEN', 'VALIDATION_FAILED', 'VERSION_CONFLICT', 'RATE_LIMITED', 'SERVICE_UNAVAILABLE', 'INTERNAL_ERROR']
ERRH = ('h1', ('Messages and what to do', 'संदेश आणि काय करावे'))
