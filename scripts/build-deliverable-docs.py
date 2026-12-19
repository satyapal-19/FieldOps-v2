"""Writes the SMKC deliverable documents as Word files in docs/deliverables/. Re-run after changes."""
import pathlib
from docx import Document
from docx.enum.text import WD_ALIGN_PARAGRAPH
from docx.oxml.ns import qn
from docx.shared import Cm, Pt, RGBColor

OUT = pathlib.Path(__file__).resolve().parent.parent / 'docs' / 'deliverables'
OUT.mkdir(parents=True, exist_ok=True)
GREEN = RGBColor(0x1B, 0x5E, 0x20)
FONT = 'Nirmala UI'  # Has Latin and Devanagari, so English and Marathi match.


def new_doc(title, subtitle):
    d = Document()
    for s in d.sections:
        s.left_margin = s.right_margin = Cm(2.2)
        s.top_margin = s.bottom_margin = Cm(2.2)
    for name, size in (('Normal', 10.5), ('Heading 1', 15), ('Heading 2', 12), ('List Bullet', 10.5), ('List Number', 10.5)):
        st = d.styles[name]
        st.font.name = FONT
        st.font.size = Pt(size)
        st.element.get_or_add_rPr().get_or_add_rFonts().set(qn('w:cs'), FONT)
        st.element.get_or_add_rPr().get_or_add_rFonts().set(qn('w:eastAsia'), FONT)
    for name in ('Heading 1', 'Heading 2'):
        d.styles[name].font.color.rgb = GREEN
        d.styles[name].font.bold = True
    p = d.add_paragraph()
    r = p.add_run(title)
    r.bold = True
    r.font.size = Pt(21)
    r.font.color.rgb = GREEN
    d.add_paragraph(subtitle)
    d.add_paragraph('FieldOps SMKMC · SMKC Civic Innovation Forum 2026, Problem #03 · 8 November 2026')
    return d


def h1(d, t):
    d.add_heading(t, 1)


def h2(d, t):
    d.add_heading(t, 2)


def para(d, t):
    d.add_paragraph(t)


def bullets(d, items):
    for i in items:
        d.add_paragraph(i, style='List Bullet')


def steps(d, items):
    # Each list restarts at 1 by writing the number into a plain paragraph.
    for n, i in enumerate(items, 1):
        p = d.add_paragraph(f'{n}.  {i}')
        p.paragraph_format.left_indent = Cm(0.8)
        p.paragraph_format.first_line_indent = Cm(-0.6)


def code(d, text):
    for line in text.strip('\n').split('\n'):
        p = d.add_paragraph()
        p.paragraph_format.space_after = Pt(0)
        p.paragraph_format.left_indent = Cm(0.6)
        r = p.add_run(line)
        r.font.name = 'Consolas'
        r.font.size = Pt(9)
    d.add_paragraph()


def table(d, header, rows, widths=None):
    t = d.add_table(rows=1, cols=len(header))
    t.style = 'Light Grid Accent 3'
    for i, h in enumerate(header):
        t.rows[0].cells[i].text = h
    for row in rows:
        cells = t.add_row().cells
        for i, v in enumerate(row):
            cells[i].text = str(v)
    if widths:
        for row in t.rows:
            for i, w in enumerate(widths):
                row.cells[i].width = Cm(w)
    d.add_paragraph()


def save(d, name):
    d.save(OUT / name)
    print(name)


# ---------------------------------------------------------------- 05
d = new_doc('Deliverable 05: AI source code and models', 'What the face system is, where its parts are, and how to run it.')
h1(d, 'How a face check works')
para(d, 'The phone proves a live person is present. The server decides who it is. Nothing personal goes to a public cloud or AI service.')
steps(d, [
    'The phone asks the server for a one-time challenge, valid for 2 minutes, and runs the blink and smile prompts with Google ML Kit on the device.',
    'The phone sends a JPEG crop of the face over HTTPS with the challenge ID and the GPS fix.',
    'YuNet finds the face and five landmarks. A photo with no face or more than one is refused.',
    'MiniFAS scores whether the face is real or a printed photo or screen.',
    'The face is aligned to 112 x 112 pixels and AuraFace turns it into 512 numbers.',
    'Those numbers are compared by cosine similarity with the person\'s enrolled templates. The photo is then dropped from memory; only the score and decision are kept.',
])
h1(d, 'Models')
table(d, ['File', 'Purpose', 'Source', 'Licence'], [
    ['glintr100.onnx (261 MB)', 'Face embedding', 'Hugging Face: fal/AuraFace-v1', 'Apache-2.0'],
    ['face_detection_yunet_2023mar.onnx', 'Detection and landmarks', 'Hugging Face: opencv/face_detection_yunet', 'MIT'],
    ['minifas_antispoof_int8.onnx', 'Anti-spoofing', 'GitHub: SuriAI/face-antispoof-onnx (models/best_model_quantized.onnx, renamed)', 'Apache-2.0 (repository)'],
    ['Google ML Kit Face Detection', 'Liveness on the phone', 'Dependency of the mobile app', 'Google ML Kit terms; runs on the device'],
], [5, 3.2, 5.5, 3])
para(d, 'The team trained no model. The three server files are copied to the folder set by FACE_MODEL_DIR and are not stored in Git because of their size. Their sources are above so they can be fetched and checked.')
h1(d, 'Source code')
table(d, ['Path', 'What'], [
    ['backend/src/modules/face/local/onnx-face.engine.ts', 'Runs the three models through ONNX Runtime'],
    ['backend/src/modules/face/local/face-geometry.ts', 'Image resampling, detector decoding, alignment (tested)'],
    ['backend/src/modules/face/face.policy.ts', 'Matching rules (tested)'],
    ['backend/src/modules/face/face-enrolment.service.ts', 'Enrolment and template storage'],
    ['backend/src/modules/face/aadhaar/', 'Optional Aadhaar FaceRD provider, off by default'],
    ['mobile/fieldops_mobile/lib/core/services/face_liveness.dart', 'Liveness tracking and face crop on the phone'],
    ['scripts/face-smoke.mjs', 'Runs the real models through a local API'],
], [9.5, 7])
h1(d, 'Measured results and their limits')
table(d, ['Check', 'Result', 'Status'], [
    ['Same person, live selfie vs enrolled photo', 'Score 0.70 against threshold 0.45 (one person, one phone)', 'Passed once; not a statistical result'],
    ['Accuracy benchmark from the D4 plan', 'Needs about 30 consenting people with 10 photos each', 'NOT RUN'],
    ['Anti-spoofing benchmark', 'Needs printed and screen replays of 10 people', 'NOT RUN'],
    ['Speed target: 10 faces per second on 4 vCPU', '1 to 3.5 faces per second on the development laptop, single-face p50 of 0.3 to 1 s', 'NOT MET on this machine'],
], [6.5, 6.5, 3.5])
para(d, 'FACE_MATCH_THRESHOLD stays at its starting value of 0.45 until the benchmark sets it. If the speed target is not met on the SMKC server, the plan is to switch the embedding step to OpenCV SFace (Apache-2.0).')
save(d, 'FieldOps_Deliverable_05_AI_Source_Code_and_Models_2026-11-08.docx')

# ---------------------------------------------------------------- 11
d = new_doc('Deliverable 11: Installation and deployment guide', 'Windows Server, IIS, Node.js services and PostgreSQL.')
h1(d, 'What you need')
table(d, ['Item', 'Minimum', 'Notes'], [
    ['Server', '4 vCPU, 16 GB RAM, 100 GB disk', 'Each API instance loads about 300 MB of face models'],
    ['Operating system', 'Windows Server 2012 R2 or later', 'ONNX Runtime does not list Server 2012 as supported; test it first (see Risks)'],
    ['Node.js', '18.18 or later; a current LTS is better', 'Rehearsed on Node 24. Node 18 no longer gets security updates'],
    ['Database', 'PostgreSQL 16 or later', 'Tested on PostgreSQL 18. It needs Windows 10 or Windows Server 2016 or later, so it does not go on a Server 2012 machine: use a newer server for the database. Oracle 12c is the alternative (see Using Oracle instead)'],
    ['Web server', 'IIS with URL Rewrite 2.1 and Application Request Routing 3.0', 'Free Microsoft downloads'],
    ['Certificate', 'TLS certificate for the site name', 'Supplied by SMKC'],
    ['Database tools', 'pg_dump, pg_restore and psql on the server', 'For backups. They come with PostgreSQL and must not be older than the database server'],
], [3.5, 6, 7])
h1(d, 'Install')
h2(d, '1. Create the database')
para(d, 'Install PostgreSQL 16 or later with its default settings. As the postgres superuser, in psql (the second command asks for a strong password):')
code(d, """
CREATE ROLE fieldops_app LOGIN;
\\password fieldops_app
CREATE DATABASE fieldops OWNER fieldops_app ENCODING 'UTF8' TEMPLATE template0;
REVOKE ALL ON DATABASE fieldops FROM PUBLIC;
""")
para(d, 'UTF8 is required for Marathi text. If the API is on the same server, set listen_addresses = \'localhost\' in postgresql.conf and restart PostgreSQL. If not, allow only the API server in pg_hba.conf (hostssl, scram-sha-256) and set DB_SSL=true.')
h2(d, '2. Get the code and build it')
code(d, """
git clone <repository> C:\\fieldops
cd C:\\fieldops
powershell -ExecutionPolicy Bypass -File deploy\\build-release.ps1
""")
h2(d, '3. Install the face models')
para(d, 'Copy the three model files listed in deliverable 05 to backend\\storage\\models. The API answers FACE_PROVIDER_UNAVAILABLE until they are there.')
para(d, 'Map tiles: copy the backend\\storage\\tiles folder (28,046 files, 36 MB) to the same place on the server, or build it there as backend\\README.md describes, and set TILE_DIR=storage/tiles in the API settings. Without it the maps fall back to the public OpenStreetMap server.')
h2(d, '4. Write the settings')
para(d, 'Copy backend\\env-templates\\production.example to backend\\.env.production and fill it in. Generate each JWT secret with at least 32 random characters, and use different values for the two. Restrict the file to the account that runs the services. Set PRIVACY_CONTACT_NAME, PRIVACY_CONTACT_PHONE and PRIVACY_CONTACT_EMAIL to the person who answers privacy questions; the public privacy notice prints them. For the web app, set API_INTERNAL_URL through the PM2 file, which already points to this machine.')
para(d, 'The server refuses to start with the test login on, equal JWT secrets, or OTP_SENDER=log. OTP sign-in for field staff needs SMKC\'s SMS gateway (OTP_SENDER=sms_http); with it disabled, field staff cannot sign in.')
h2(d, '5. Create the tables and first administrator')
code(d, """
cd C:\\fieldops\\backend
set NODE_ENV=production
npm run migration:run
set ADMIN_INITIAL_PASSWORD=<10 to 72 characters>
npm run admin:create -- --code SMK-ADM-001 --name "Administrator name" --phone 9XXXXXXXXX
set ADMIN_INITIAL_PASSWORD=
""")
para(d, 'admin:create refuses to run if an administrator already exists.')
h2(d, '6. Start the services')
code(d, """
npm install -g pm2
cd C:\\fieldops
pm2 start deploy\\ecosystem.config.js
pm2 save
""")
para(d, 'To start PM2 at boot on Windows, register "pm2 resurrect" with Task Scheduler at system start under the service account, or use NSSM. This boot step has not been rehearsed.')
h2(d, '7. Set up IIS and HTTPS')
code(d, """
# As Administrator, after installing URL Rewrite and ARR, with the certificate in the machine store:
powershell -ExecutionPolicy Bypass -File deploy\\install-iis.ps1 -HostName <site name> -CertThumbprint <thumbprint>
""")
para(d, 'One HTTPS site serves both clients: requests from the mobile app (which send X-App-Version) go straight to the API on port 3000, and everything else goes to Next.js on port 3001. Do not open ports 3000 or 3001 in the firewall.')
para(d, 'The database must never be reachable from the Internet (SMKC security rule). Block the database port at the firewall (5432 for PostgreSQL, 1521 for Oracle), and if the database is on another machine allow it only from the API server. The IIS site also sends a one-year HSTS header, so browsers keep to HTTPS once they have seen a valid certificate: install the real certificate before opening the site to users.')
h2(d, '8. Check it')
bullets(d, [
    'https://<site name>/citizen opens the public portal.',
    'The staff sign-in works with the administrator account.',
    'pm2 list shows fieldops-api with 2 instances and fieldops-web with 1, all online.',
    'After 15 minutes, the job_locks table shows one row per job, each with status OK.',
    'A worker can check in on the phone inside their ward.',
])
h2(d, '9. Set up backups')
para(d, 'Before any real data goes in, set up the nightly backup and the weekly check (deliverable 13, Backups):')
code(d, """
# As Administrator; the second copy goes to another disk or a network share:
powershell -ExecutionPolicy Bypass -File deploy\\install-backup-tasks.ps1 -SaveSecrets -OffsiteDir \\\\<nas>\\fieldops-backups
""")
h2(d, '10. Remove the demo data and trial settings')
bullets(d, [
    'npm run db:remove-demo shows the demo and test staff, wards and office; npm run db:remove-demo -- --apply deactivates them.',
    'Remove OTP_FIXED_CODE from backend\\.env.production once SMKC\'s SMS gateway is set up (OTP_SENDER=sms_http), then pm2 restart fieldops-api.',
])
h1(d, 'Using Oracle instead')
para(d, 'The same code and migrations run on Oracle, so SMKC can install on Oracle 12c Release 1 or later, or move there later. It was tested on Oracle XE 21c, not on 12.1 itself. These steps differ:')
bullets(d, [
    'Step 1: a DBA creates the account in the pluggable database, as below.',
    'Step 4: set DB_TYPE=oracle, DB_PORT=1521 and DB_SERVICE_NAME, and remove DB_NAME. The settings template shows the lines.',
    'Step 9: add -Database oracle and -ConnectString to install-backup-tasks.ps1 (deliverable 13). expdp and impdp must be on the server.',
])
code(d, """
CREATE USER fieldops_app IDENTIFIED BY "<password>"
  DEFAULT TABLESPACE users QUOTA UNLIMITED ON users;
GRANT CREATE SESSION, CREATE TABLE, CREATE VIEW, CREATE SEQUENCE TO fieldops_app;
""")
para(d, 'To move a running PostgreSQL installation to Oracle, the migrations create the tables there, but copying the rows across is a separate step that has no script yet.')
h1(d, 'Rehearsal results, 8 November 2026')
para(d, 'Run on a Windows 11 laptop (12 logical CPUs) with Oracle XE 21c on the same machine, before PostgreSQL was chosen for production. On 14 December 2026 the API also started in production mode on PostgreSQL 18, on a database restored from a backup, and reported ready. The PM2 and IIS rehearsal has not been repeated with PostgreSQL.')
table(d, ['Check', 'Result'], [
    ['All 18 migrations on PostgreSQL 18 and Oracle XE 21c', 'Passed (14 December 2026)'],
    ['All 335 end-to-end tests on PostgreSQL 18 and on Oracle XE 21c', 'Passed (14 December 2026)'],
    ['Production build under PM2, 2 API instances and 1 web', 'Ran with 0 restarts during the test'],
    ['Swagger and test login in production', 'Both answer 404'],
    ['Start with test login enabled in production', 'Refused'],
    ['First administrator script', 'Created one; refused a second'],
    ['Web sign-in through Next.js', 'Worked; session cookies are httpOnly'],
    ['Write without the web header', 'Refused with 403'],
    ['Real-model check-in on the cluster with Oracle', 'Accepted, 550 ms'],
    ['Scheduled jobs under 2 instances', 'One lock row per job, status OK'],
    ['IIS with URL Rewrite and ARR, self-signed certificate', 'install-iis.ps1 ran on Windows 11; site served over HTTPS'],
    ['HTTP through IIS', 'Redirected to HTTPS with 301'],
    ['Browser route through IIS', 'Pages and scripts load; cookies Secure and httpOnly; wrong Origin refused with 403'],
    ['Mobile route through IIS', 'Sign-in and real-model check-in in about 390 ms; test login answers 404'],
    ['Body over the API limit through IIS', 'Answers 413 (it answered 500 until fixed)'],
    ['A faked X-Forwarded-For header', 'Not recorded as the client address'],
    ['Client address in the audit log through IIS', 'Real LAN address, no port'],
    ['70 bad sign-ins from one address through IIS', '30 refused as wrong (401), then 40 rate limited (429)'],
], [10, 6.5])
h2(d, 'Check after installing IIS')
para(d, 'ARR adds the client port to X-Forwarded-For, which would make each connection look like a new address to the audit log and the per-address rate limits. install-iis.ps1 asks ARR not to, but on the rehearsal machine the port was still sent after that, so the API also strips it. Confirm it: after a sign-in, the ip column of the newest audit_log row must show the client address with no port.')
h2(d, 'Load test: 4,000 staff, 50 check-ins per second, 7 ping batches per second')
table(d, ['Measure', 'Target', 'PostgreSQL', 'Oracle XE 21c'], [
    ['Check-in p95', 'under 500 ms', '10.8 ms', '14.2 ms'],
    ['Ping batch p95', 'under 300 ms', '12.1 ms', '12.3 ms'],
    ['Failed check-ins', 'under 1%', '0 of 3,819', '0 of 3,819'],
    ['Retried punches returned as the same punch', 'all', '77 of 77', '77 of 77'],
    ['Duplicate attendance rows', '0', '0', '0'],
], [6, 3, 3.7, 3.8])
para(d, 'This test used one API process with the database on the same machine, and bypassed the face models and IIS. It shows the API and database meet the targets; the face step is the slower part (see deliverable 05). It is repeatable with backend/test/load.')
h1(d, 'Not rehearsed')
bullets(d, [
    'IIS on Windows Server: it was rehearsed on Windows 11 with a self-signed certificate, tested from the same machine and its LAN address only.',
    'Windows Server 2012 itself, Oracle 12.1 itself, and Node 18.',
    'A 4 vCPU server of the assumed size.',
    'Backup and restore on the SMKC server. Full drills passed on the development PC on 14 December 2026, on PostgreSQL 18 and Oracle XE 21c (see deliverable 13).',
    'The complete installation (PM2, IIS and scheduled backups together) with PostgreSQL.',
])
h1(d, 'Assumptions to check, because SMKC could not be contacted')
table(d, ['Unknown', 'Assumed'], [
    ['Server OS and Node', 'Windows Server 2012 or R2 for the application; Node 18.18+. The PostgreSQL server needs Windows Server 2016 or later'],
    ['Oracle, for a later move', '12c Release 1 limits: 30-character names, no BOOLEAN or JSON, no PL/SQL'],
    ['Capacity', '4 vCPU, 8 to 16 GB RAM'],
    ['Internet from the server', 'May be restricted; nothing core needs it'],
    ['SMS and WhatsApp', 'None approved; adapters off until configured. OTP sign-in needs a gateway'],
    ['Ward boundaries', 'SMKMC supplies them; the sample data is not official'],
    ['Certificate', 'Supplied by SMKC'],
], [6, 10.5])
h1(d, 'Risks')
bullets(d, [
    'ONNX Runtime on Windows Server 2012 is unsupported by its makers. If it fails there, the face step needs a newer OS or OpenCV\'s DNN module.',
    'The onnxruntime-node version in use was tested on Node 24 only. Confirm it loads on the Node version you install.',
])
save(d, 'FieldOps_Deliverable_11_Installation_and_Deployment_Guide_2026-11-08.docx')

# ---------------------------------------------------------------- 12
d = new_doc('Deliverable 12: User manual / वापरकर्ता पुस्तिका', 'For field workers, inspectors, ward inspectors, office staff and citizens. English, then Marathi.')
h1(d, 'Field worker')
h2(d, 'Sign in')
steps(d, [
    'Open the FieldOps app and enter your mobile number.',
    'Tap Send OTP and enter the code you receive.',
    'No code? Wait for the Resend OTP button (30 seconds). Each new code replaces the old one, and only 3 codes can be sent in 15 minutes.',
    'Read the privacy notice, or tap Listen to hear it. It says what is recorded and for how long. Tap I agree or I do not agree.',
])
para(d, 'Your face can be enrolled only after you agree. If you do not agree, the rest of the app works but check-in is off: ask your supervisor to use the paper muster. You can read the notice again or withdraw your consent at any time under More, Privacy. Withdrawing deletes your face data at once, so check out first if you are on shift.')
para(d, 'While your location is being recorded, the app shows Location tracking is on at the bottom of the screen. It stops when you check out, and at the latest one hour after your shift ends.')
h2(d, 'Prepare your phone (once)')
para(d, 'If the home screen says Finish phone setup, open it and follow the steps: allow location all the time, allow FieldOps to run without battery restriction, and on Xiaomi, Vivo, Oppo, Realme, OnePlus and Samsung phones open the maker\'s own battery setting and turn FieldOps on. Otherwise the phone may close the app during your shift. The same page is under More, Phone setup.')
h2(d, 'Check in and check out')
steps(d, [
    'Stand in your ward with a clear view of the sky, and tap Check In on the home screen.',
    'Wait for the location step. The app needs accuracy of 50 m or better.',
    'Follow the blink and smile prompts with your whole face in the frame, in good light.',
    'Read the result. The server records the time, so changing the phone\'s clock has no effect.',
    'At the end of the shift, tap Check Out and repeat these steps.',
])
h2(d, 'How your day is marked')
table(d, ['When you check in', 'Mark'], [
    ['Up to 15 minutes after your shift starts', 'Present'],
    ['After that, up to half the shift', 'Late'],
    ['After half the shift', 'Half day'],
    ['Not at all', 'Absent'],
], [10, 6.5])
para(d, 'Leaving before you have worked half the shift also makes it a half day. If you forget to check out, the system closes your shift an hour after it ends. Your office may adjust the times. Ask your supervisor to correct a wrong mark through a regularization request.')
h2(d, 'If check-in does not work')
para(d, 'On the failure screen tap This is not working: tell my supervisor. The reason and time are filled in; add a note if you like and send. It works without a network too: the request waits and sends itself. Your supervisor has 24 hours to answer. After that it goes to the next senior. You can ask for today or the last 7 days, and see the answer under Leave & corrections.')
h2(d, 'Spot checks')
para(d, 'A red full-screen alert may appear during your shift while the app is open. Tap Answer now and repeat the location and face steps. You have 10 minutes and can ask for 10 more once. A missed check is reported to your supervisor.')
h2(d, 'Other things in the app')
bullets(d, [
    'Tasks: see your work, and send updates with a photo. Updates wait and send themselves if there is no network.',
    'Leave: apply for leave and see your requests.',
    'Messages: your team for the day, ward and corporation notices, and messages to your supervisor, including photos and voice notes.',
    'Map: see every ward with its code (yours has the thick line), your location and today\'s route. The round button goes to where you are. Tap Satellite for a picture from space; it is stored in the app and needs no network. It shows roads, fields and the river, not single houses. If SMKMC has turned on Google\'s map, a sharper picture appears while you are online, and the stored one when you are not.',
    'My presence code: show this to your inspector if they mark you. It changes every 30 seconds.',
    'Voice: the app speaks every step of the face check in Marathi, Hindi, English or Kannada. For the clearest voice, install the Marathi and Hindi voices once: Settings, Text-to-speech output, Speech Services by Google, Install voice data. The speaker button turns the voice off.',
])
h1(d, 'Inspector')
bullets(d, [
    'You check in and use the app the same way as a worker.',
    'My team shows who is placed under you today and their status.',
    'To mark a team member who cannot do it themselves: tap Check In next to their name, scan their presence code or type the six digits, then point the camera at their face. They must be with you.',
    'Corrections to review (on the home screen or under More) lists your workers\' attendance corrections, longest waiting first. Answer within 24 hours: after that the ward inspector is told. A rejection needs a reason.',
    'To add a new worker to your squad: My team, Add worker. Fill in the employee code, name and mobile number, and check the department and shift. The worker is active at once and in today\'s team if you are placed today. Before their first check-in they must sign in and agree to the privacy notice. Then tap the face icon next to their name in My team and take 3 to 5 photos of their face. The ward inspector is told about each photo and can clear wrong ones.',
    'You get alerts when a team member is late, has not checked in, or misses a spot check.',
])
h1(d, 'Ward inspector and office staff (web dashboard)')
bullets(d, [
    'Sign in on the website with your employee code and password.',
    'Dashboard: today\'s numbers. Live map: staff on duty, refreshed every 30 seconds. Attendance: daily records and route playback.',
    'Approvals: leave and correction requests. The dashboard shows how many corrections wait for you and how many have passed their 24 hours. Alerts: review and resolve them. Spot checks: order one for someone on duty.',
    'Planning: standing squads are placed for the next day automatically at about 8 pm. To move someone, tap Remove on their row and then Place someone. Remove an inspector\'s workers before the inspector.',
    'Ward inspectors also assign tasks, handle complaints and enrol faces for their ward\'s field staff.',
    'Ward inspectors add workers with Add worker on the Staff page and choose the inspector they report to. Make inspector turns a worker of the ward into an inspector who reports to you; they must sign in again, so do it outside their shift. Administrators are notified of both.',
    'Office staff check in at their office with an accuracy limit of 100 m, and are off on Sundays and listed holidays.',
])
h1(d, 'Citizens (public website)')
bullets(d, [
    'File a complaint on the public portal without signing in, and note the tracking ID.',
    'Use the tracking ID to see its progress.',
    'Ward pages show only daily counts, never staff names, photos or locations.',
])
d.add_page_break()
h1(d, 'क्षेत्रीय कर्मचारी')
h2(d, 'साइन इन')
steps(d, [
    'FieldOps ॲप उघडा आणि तुमचा मोबाइल क्रमांक टाका.',
    'OTP पाठवा वर टॅप करा आणि मिळालेला कोड टाका.',
    'कोड आला नाही? OTP पुन्हा पाठवा बटण सुरू होईपर्यंत (३० सेकंद) थांबा. प्रत्येक नवा कोड जुना रद्द करतो आणि १५ मिनिटांत फक्त ३ कोड पाठवता येतात.',
    'गोपनीयता सूचना वाचा किंवा ऐका वर टॅप करून ऐका. काय नोंदवले जाते आणि किती काळ ठेवले जाते ते त्यात आहे. मी सहमत आहे किंवा मी सहमत नाही वर टॅप करा.',
])
para(d, 'तुम्ही संमती दिल्यानंतरच तुमचा चेहरा नोंदवता येतो. संमती न दिल्यास ॲपचा इतर भाग चालतो, पण चेक-इन बंद राहते: हजेरी कागदी हजेरीपटावर घेण्यास वरिष्ठांना सांगा. अधिक, गोपनीयता येथे सूचना पुन्हा वाचता येते आणि संमती कधीही मागे घेता येते. संमती मागे घेतल्यावर चेहऱ्याची माहिती लगेच काढून टाकली जाते, म्हणून शिफ्ट सुरू असल्यास आधी चेक-आउट करा.')
para(d, 'तुमचे लोकेशन नोंदवले जात असताना स्क्रीनच्या खालच्या भागात लोकेशन नोंद सुरू आहे असे दिसते. चेक-आउट केल्यावर ते थांबते आणि जास्तीत जास्त शिफ्ट संपल्यानंतर एका तासाने आपोआप थांबते.')
h2(d, 'फोनची तयारी (एकदाच)')
para(d, 'होम स्क्रीनवर फोनची तयारी पूर्ण करा असे दिसल्यास ते उघडा आणि पायऱ्या पूर्ण करा: लोकेशनला नेहमी परवानगी द्या, FieldOps वरील बॅटरी निर्बंध काढा आणि Xiaomi, Vivo, Oppo, Realme, OnePlus व Samsung फोनमध्ये कंपनीची बॅटरी सेटिंग उघडून FieldOps चालू करा. नाहीतर शिफ्टमध्ये फोन ॲप बंद करू शकतो. हेच पान अधिक, फोनची तयारी येथे आहे.')
h2(d, 'चेक-इन आणि चेक-आउट')
steps(d, [
    'तुमच्या प्रभागात मोकळ्या जागी उभे राहा आणि होम स्क्रीनवरील चेक-इन वर टॅप करा.',
    'स्थान मिळेपर्यंत थांबा. ॲपला ५० मीटर किंवा त्याहून अचूक स्थान लागते.',
    'चांगल्या प्रकाशात, पूर्ण चेहरा चौकटीत ठेवून डोळे मिचकावणे आणि हसणे या सूचना पाळा.',
    'निकाल वाचा. वेळ सर्व्हर नोंदवतो, त्यामुळे फोनचे घड्याळ बदलून काही फरक पडत नाही.',
    'शिफ्ट संपल्यावर चेक-आउट वर टॅप करा आणि याच पायऱ्या पुन्हा करा.',
])
h2(d, 'तुमची हजेरी कशी नोंदते')
table(d, ['चेक-इन केव्हा केले', 'नोंद'], [
    ['शिफ्ट सुरू झाल्यापासून १५ मिनिटांपर्यंत', 'हजर'],
    ['त्यानंतर अर्ध्या शिफ्टपर्यंत', 'उशिरा'],
    ['अर्धी शिफ्ट उलटून गेल्यावर', 'अर्धा दिवस'],
    ['चेक-इन केलेच नाही', 'अनुपस्थित'],
], [10, 6.5])
para(d, 'अर्ध्या शिफ्टपेक्षा कमी काम करून निघाल्यासही अर्धा दिवस नोंदतो. चेक-आउट विसरल्यास शिफ्ट संपल्यानंतर एका तासाने प्रणाली ती बंद करते. कार्यालय या वेळा बदलू शकते. नोंद चुकली असल्यास दुरुस्ती विनंतीसाठी वरिष्ठांना सांगा.')
h2(d, 'चेक-इन होत नसेल तर')
para(d, 'अयशस्वी झाल्याच्या स्क्रीनवर हे चालत नाही: वरिष्ठांना कळवा वर टॅप करा. कारण व वेळ आधीच भरलेली असते; हवे असल्यास टीप लिहून पाठवा. नेटवर्क नसले तरी चालते: विनंती नंतर आपोआप जाते. वरिष्ठांना उत्तरासाठी २४ तास असतात. त्यानंतर ती पुढील वरिष्ठांकडे जाते. आजची किंवा मागील ७ दिवसांची दुरुस्ती मागता येते आणि उत्तर रजा व दुरुस्ती मध्ये दिसते.')
h2(d, 'अचानक तपासणी')
para(d, 'ॲप उघडे असताना शिफ्टमध्ये लाल रंगाची पूर्ण स्क्रीन सूचना येऊ शकते. आता उत्तर द्या वर टॅप करा आणि स्थान व चेहरा या पायऱ्या पुन्हा करा. तुम्हाला १० मिनिटे मिळतात आणि एकदा आणखी १० मिनिटे मागता येतात. तपासणी चुकल्यास वरिष्ठांना कळवले जाते.')
h2(d, 'ॲपमधील इतर सुविधा')
bullets(d, [
    'कामे: तुमची कामे पाहा आणि फोटोसह माहिती पाठवा. नेटवर्क नसल्यास ती थांबून नंतर आपोआप जाते.',
    'रजा: रजेसाठी अर्ज करा आणि तुमचे अर्ज पाहा.',
    'संदेश: आजची टीम, प्रभाग व महानगरपालिका सूचना आणि वरिष्ठांना संदेश, फोटो व व्हॉइस नोटसह.',
    'नकाशा: तुमच्या प्रभागाची हद्द, तुमचे स्थान आणि आजचा मार्ग पाहा. उपग्रह वर टॅप केल्यास उपग्रह चित्र दिसते; ते ॲपमध्येच असल्याने नेटवर्क लागत नाही. त्यात रस्ते, शेते व नदी दिसते, एकेक घर नाही.',
    'माझा उपस्थिती कोड: निरीक्षक तुमची हजेरी लावत असताना हा कोड दाखवा. तो दर ३० सेकंदांनी बदलतो.',
    'आवाज: चेहरा तपासणीची प्रत्येक पायरी ॲप मराठी, हिंदी, इंग्रजी किंवा कन्नडमध्ये बोलून सांगते. स्पष्ट आवाजासाठी एकदा मराठी व हिंदी आवाज डाउनलोड करा: सेटिंग्ज, टेक्स्ट-टू-स्पीच, Speech Services by Google, Install voice data. स्पीकर बटणाने आवाज बंद करता येतो.',
])
h1(d, 'निरीक्षक')
bullets(d, [
    'तुम्ही कामगारांप्रमाणेच चेक-इन करता आणि ॲप वापरता.',
    'माझी टीम मध्ये आज तुमच्याखाली कोण आहे आणि त्यांची स्थिती दिसते.',
    'स्वतः हजेरी लावू न शकणाऱ्या सदस्यासाठी: नावापुढील चेक-इन वर टॅप करा, त्यांचा उपस्थिती कोड स्कॅन करा किंवा सहा अंक टाका, आणि कॅमेरा त्यांच्या चेहऱ्याकडे धरा. ते तुमच्यासोबत असणे आवश्यक आहे.',
    'दुरुस्ती विनंत्या तपासा (होम स्क्रीनवर किंवा अधिक मध्ये) येथे तुमच्या कामगारांच्या हजेरी दुरुस्ती विनंत्या दिसतात, सर्वात जुनी आधी. २४ तासांत उत्तर द्या: त्यानंतर प्रभाग निरीक्षकांना कळवले जाते. नामंजूर करताना कारण द्यावे लागते.',
    'पथकात नवीन कामगार जोडण्यासाठी: माझी टीम, कामगार जोडा. कर्मचारी कोड, नाव व मोबाइल क्रमांक भरा आणि विभाग व शिफ्ट तपासा. कामगार लगेच सक्रिय होतो आणि तुमचे आजचे नियोजन झाले असल्यास आजच्या पथकात येतो. पहिल्या चेक-इनपूर्वी त्याने साइन इन करून गोपनीयता सूचनेला संमती द्यावी आणि प्रभाग निरीक्षकाने त्याचा चेहरा नोंदवावा.',
    'सदस्य उशिरा आल्यास, अजून चेक-इन न केल्यास किंवा अचानक तपासणी चुकवल्यास तुम्हाला सूचना मिळते.',
])
h1(d, 'प्रभाग निरीक्षक आणि कार्यालयीन कर्मचारी (वेब डॅशबोर्ड)')
bullets(d, [
    'वेबसाइटवर तुमचा कर्मचारी कोड आणि पासवर्ड वापरून साइन इन करा.',
    'डॅशबोर्ड: आजची आकडेवारी. थेट नकाशा: कामावर असलेले कर्मचारी, दर ३० सेकंदांनी अद्ययावत. हजेरी: दैनंदिन नोंदी आणि मार्ग.',
    'मंजुरी: रजा व दुरुस्ती विनंत्या. किती दुरुस्ती विनंत्या तुमच्या उत्तराची वाट पाहत आहेत आणि किती २४ तासांपेक्षा जुन्या आहेत ते डॅशबोर्डवर दिसते. सूचना: पाहून निकाली काढा. अचानक तपासणी: कामावरील व्यक्तीसाठी तपासणी सुरू करा.',
    'नियोजन: नियमित पथकांची दुसऱ्या दिवसाची नेमणूक रोज रात्री सुमारे ८ वाजता आपोआप होते. कोणाला हलवायचे असल्यास त्यांच्या ओळीतील Remove आणि नंतर Place someone वर क्लिक करा. निरीक्षकाला काढण्यापूर्वी त्यांच्या कामगारांना काढा.',
    'प्रभाग निरीक्षक कामे देतात, तक्रारी हाताळतात आणि प्रभागातील क्षेत्रीय कर्मचाऱ्यांची चेहरा नोंदणी करतात.',
    'प्रभाग निरीक्षक कर्मचारी पानावरील कामगार जोडा बटणाने कामगार जोडतात आणि त्याचा निरीक्षक निवडतात. निरीक्षक करा बटणाने प्रभागातील कामगार निरीक्षक होतो व तुम्हाला रिपोर्ट करतो; त्याला पुन्हा साइन इन करावे लागते, म्हणून शिफ्ट नसताना हे करा. दोन्हींची सूचना प्रशासकांना जाते.',
    'कार्यालयीन कर्मचारी कार्यालयात १०० मीटर अचूकतेने चेक-इन करतात. त्यांना रविवारी व जाहीर सुट्ट्यांना सुट्टी असते.',
])
h1(d, 'नागरिक (सार्वजनिक वेबसाइट)')
bullets(d, [
    'साइन इन न करता सार्वजनिक पोर्टलवर तक्रार नोंदवा आणि ट्रॅकिंग आयडी लिहून ठेवा.',
    'ट्रॅकिंग आयडी वापरून तक्रारीची प्रगती पाहा.',
    'प्रभागाच्या पानांवर फक्त दैनंदिन आकडेवारी दिसते; कर्मचाऱ्यांची नावे, फोटो किंवा स्थान कधीही दिसत नाही.',
])
save(d, 'FieldOps_Deliverable_12_User_Manual_English_Marathi_2026-11-08.docx')

# ---------------------------------------------------------------- 13
d = new_doc('Deliverable 13: Administrator manual', 'Running FieldOps day to day.')
h1(d, 'Setting up the organisation')
steps(d, [
    'Dummy data for training and trials (never in production): stop the API, set SEED_WEB_PASSWORD in backend\\.env.development and run npm run db:seed:dummy. It plays two weeks of work by 40 invented people (codes TST-) through the real services. Run it again later to add the days since; npm run db:remove-demo switches these people off.',
    'Wards: on the Wards and offices page, Load boundaries from GeoJSON takes SMKMC\'s prabhag file (a FeatureCollection, one feature per ward with properties code, name, name_mr and zone) and creates or updates every ward at once. One ward can also be added or edited with its own GeoJSON file. The pilot boundaries are approximate.',
    'Offices: on the same page, with the premises as a GeoJSON polygon and the allowed distance around it. Holidays: on the Calendar page.',
    'Staff: on the Staff page, Import from file creates many people from a CSV file (Excel: Save as CSV UTF-8). Download the template there; each row has employeeCode, fullName, fullNameMr, phone, role, wardCode or officeCode, reportsToCode (the manager\'s employee code), department, shift times and, for web roles only, initialPassword. Managers are created before their staff whatever the row order. Rows with problems are listed with the reason and can be downloaded, fixed and uploaded again: people already created are skipped. Delete the file afterwards if it held passwords. Single people can be added with Add staff. Inspectors (in the app) and ward inspectors (on the Staff page) also add workers under them, active at once, and ward inspectors can make a worker an inspector. You are notified each time under the bell; check these entries, because nobody approves them first. The audit log shows who added whom.',
    'Shifts: set each person\'s shift times on their record, and use a shift override for a single day.',
    'Rosters: create standing rosters of worker and inspector on the planning page. From 20:00 every evening the server places all of them for the next day. To change a day, use Remove and Place someone on the planning page, or Create from standing squads to place a squad now. A placement with attendance, or an inspector who still has workers that day, cannot be removed. Nobody can check in without an approved placement.',
    'Faces: on the Staff page, tap Enrol and add 3 to 5 clear photos of the person alone. Photos can be added only after the person has agreed to the privacy notice, normally in the app (see Privacy below). Only the computed face data is stored.',
])
h1(d, 'Attendance rules you can change')
table(d, ['Setting', 'Default', 'Meaning'], [
    ['ATTENDANCE_LATE_GRACE_MINUTES', '15', 'On time up to this long after the shift starts'],
    ['ATTENDANCE_HALF_DAY_AFTER_PERCENT', '50', 'Past this share of the shift, a check-in is a half day and no check-in shows ABSENT'],
    ['SPOT_CHECK_DAILY_RATE', '1', 'Share of checked-in field staff who get a random check per shift (1 = every shift)'],
    ['COPRESENCE_REQUIRED', 'false', 'Whether proxy punches must carry the worker\'s code'],
    ['PING_RETENTION_DAYS', '90', 'How long raw locations are kept'],
    ['REGULARIZATION_REVIEW_HOURS', '24', 'Time to answer an attendance correction before it goes to the next senior'],
    ['SILENT_GAP_ALERTS', 'info', 'info lists silent phones quietly; alert notifies supervisors. Keep info until the pilot has measured false alarms'],
    ['FACE_MATCH_THRESHOLD', '0.45', 'Minimum face score; not yet calibrated'],
    ['FACE_LIVENESS_THRESHOLD', '0.5', 'Minimum anti-spoofing score'],
], [7, 1.8, 7.7])
para(d, 'These settings are in backend\\.env.production. Run pm2 restart fieldops-api after changing one. They apply to all staff.')
para(d, 'A mid-shift ABSENT is provisional: if the person arrives before the shift ends, the day becomes HALF_DAY and the alerts close. Use reports for closed days.')
h1(d, 'What runs by itself')
table(d, ['Job', 'When', 'What it does'], [
    ['Daily placements', 'From 20:00 IST, tried every 30 min until 06:00', 'Places every standing squad for the next day, once. People already placed are left as they are, and a placement removed afterwards stays removed'],
    ['Not checked in', 'Every 15 min', 'Alerts supervisors once the grace has passed'],
    ['Day close', 'Every 30 min', 'Writes absent, leave and holiday days'],
    ['Auto check-out', 'Every 30 min', 'Closes shifts 60 minutes after they end'],
    ['Silent phones', 'Every 15 min', 'Lists phones with no ping for 30 minutes (quietly while SILENT_GAP_ALERTS=info; the entry closes when the phone is heard again)'],
    ['Overdue corrections', 'Every 15 min', 'Passes unanswered corrections to the next senior, once. Nothing is approved automatically'],
    ['Roll-up', '01:30 IST', 'Daily route and ward summaries'],
    ['Purge', '02:30 IST', 'Deletes old raw pings and challenges, and any face data of people who left'],
], [4, 3, 9.5])
para(d, 'The job_locks table shows each job\'s last run and status. A failed run is retried at the next slot.')
h1(d, 'Backups')
para(d, 'Backups run by themselves once installed. Every night deploy\\backup-postgres.ps1 dumps the database at one consistent point in time (pg_dump, while the app keeps running), zips the uploaded photos and voice notes, and records a SHA-256 checksum of every file. Every Sunday deploy\\verify-postgres.ps1 checks those checksums and reads every row of the dump back without loading it, so a damaged or unreadable backup is found before it is needed.')
table(d, ['What', 'How'], [
    ['Schedule', 'FieldOps backup, daily 03:15 (after the app\'s own night jobs); FieldOps backup check, Sundays 05:00. Both run as SYSTEM in Task Scheduler'],
    ['Kept', 'The last 14 daily, 8 weekly and 12 monthly backups; a failed night never removes older backups'],
    ['Second copy', 'Copied to -OffsiteDir (another disk or a network share) and checked again there. With 7-Zip installed and a passphrase saved, the copy is encrypted (AES-256, file names hidden)'],
    ['Protection', 'Backup and secrets folders open only to SYSTEM and Administrators; the database password is stored with Windows DPAPI for this machine, never in a script; put the backup disk on BitLocker'],
    ['Alerts', 'Windows Application log, source FieldOps-Backup: 1000 backup done, 1001 backup failed, 1002 disk nearly full, 1010 check passed, 1011 check failed. Attach an e-mail or SMS action to 1001, 1002 and 1011 in Task Scheduler or the monitoring tool'],
    ['Logs', 'backup.log, verify.log and restore.log in the backup folder; last-success.txt names the newest good backup'],
], [3.5, 13])
para(d, 'Install once, as Administrator. It asks for the password of the database account fieldops_app:')
code(d, """
powershell -ExecutionPolicy Bypass -File deploy\\install-backup-tasks.ps1 -SaveSecrets ^
  -DbHost localhost -DbName fieldops -OffsiteDir \\\\<nas>\\fieldops-backups
Start-ScheduledTask 'FieldOps backup'      # first backup now; then read backup.log
""")
para(d, 'Write the 7-Zip passphrase down and keep it in a safe away from the server: without it the encrypted copies cannot be opened. The PostgreSQL tools must be on the server that runs the backup; pass -PgBin if they are not under Program Files.')
h2(d, 'Restoring')
para(d, 'restore-postgres.ps1 checks the checksums first and refuses a damaged backup. It restores into an empty database that the postgres superuser creates, so the live data is untouched while you check the restored copy; then point DB_NAME at it or copy rows back. The restore is one transaction: if anything fails, nothing is changed. Uploads are unpacked next to the live folder, never over it.')
code(d, """
CREATE DATABASE fieldops_restore OWNER fieldops_app ENCODING 'UTF8' TEMPLATE template0;

.\\restore-postgres.ps1 -Backup 20261213-0315 -TargetDatabase fieldops_restore -RestoreUploads
""")
para(d, 'Replacing the live tables needs -ReplaceExisting with the API stopped, and asks you to type the database name. Practise a restore into a scratch database once a quarter.')
h2(d, 'If a backup fails')
bullets(d, [
    'backup.log and the event log name the first error. The full output is in pg_dump-console.txt in that night\'s backup folder (verify-pg_restore-console.txt and restore-<backup>-console.txt for the check and the restore).',
    'Password authentication failed: the saved password is out of date. Run install-backup-tasks.ps1 -SaveSecrets again, with the same options as before.',
    'Server version mismatch: pg_dump is older than the database server. Install the tools of the server\'s version, or pass -PgBin.',
])
h2(d, 'With Oracle')
para(d, 'On Oracle the same schedule, checks, copies and retention apply, through backup-oracle.ps1, verify-oracle.ps1 and restore-oracle.ps1 (Data Pump). A DBA first creates the directory object; the installer prints these two lines:')
code(d, """
CREATE OR REPLACE DIRECTORY FIELDOPS_BACKUP AS 'D:\\fieldops-backups\\dumps';
GRANT READ, WRITE ON DIRECTORY FIELDOPS_BACKUP TO FIELDOPS_APP;

powershell -ExecutionPolicy Bypass -File deploy\\install-backup-tasks.ps1 -Database oracle -SaveSecrets ^
  -ConnectString <host>:1521/<service> -OffsiteDir \\\\<nas>\\fieldops-backups
""")
para(d, 'To restore, a DBA (such as SYSTEM; a lesser account fails with ORA-31685) creates the target schema, then runs the script:')
code(d, """
CREATE USER FIELDOPS_RESTORE IDENTIFIED BY "<password>" DEFAULT TABLESPACE users QUOTA UNLIMITED ON users;
GRANT CREATE SESSION, CREATE TABLE, CREATE VIEW, CREATE SEQUENCE TO FIELDOPS_RESTORE;

.\\restore-oracle.ps1 -Backup 20261213-0315 -TargetSchema FIELDOPS_RESTORE -DbaUser system -RestoreUploads
""")
bullets(d, [
    'ORA-39070 or ORA-29283: the Oracle service cannot use the directory object\'s folder. Point the directory object, and -DumpDir, at the folder of DATA_PUMP_DIR (select directory_path from dba_directories).',
    'An export prints nothing for several minutes. Do not stop it: the export carries on inside Oracle. The next backup leaves out its job table, and its unfinished files are removed after a day.',
    'If the database runs on another server, pass -DumpDir as the network path of the directory object\'s folder.',
])
h2(d, 'Tested so far')
para(d, 'PostgreSQL 18 on a development PC, 14 December 2026 (scripts\\postgres-backup-drill.ps1): the backup, the second copy, the check, and a restore into a separate server all passed. Every row of the restored copy matched the source (33 tables, 36,296 rows, 114 indexes, 457 constraints), and the API started on it in production mode and reported ready. A dump with one changed byte was refused, a restore over existing tables was refused, and -ReplaceExisting replaced them. The backup took 18 seconds and the restore 2; real data will take longer.')
para(d, 'Oracle XE 21c on the same PC and day (scripts\\oracle-backup-drill.ps1): the backup, the second copy, the check and a restore into a separate schema passed, the row, index and constraint counts matched, and the API reported ready on the restored copy. 28 of the 33 tables were empty in that drill.')
para(d, 'Not tested yet, so do this on the SMKC server before go-live:')
bullets(d, [
    'Windows Server, and Oracle 12c if it is used.',
    'A full-size database: 4,000 staff produce about 190,000 location rows a day.',
    'install-backup-tasks.ps1 and the two scheduled tasks.',
    'The second copy on a network share, and the encrypted 7-Zip copy.',
    'On Oracle, replacing live tables with -ReplaceExisting.',
])
h1(d, 'Everyday operation')
table(d, ['Task', 'How'], [
    ['See service status and logs', 'pm2 list, then pm2 logs fieldops-api'],
    ['Check health', 'GET /api/v1/health and /api/v1/ready'],
    ['Sign someone out of all devices', 'POST /api/v1/auth/staff/{id}/revoke-sessions'],
    ['Someone is locked out of web sign-in', 'After 5 wrong passwords in a row sign-in locks for 15 minutes and then reopens by itself (AUTH_MAX_FAILED_LOGINS, AUTH_LOCK_MINUTES). The audit log records LOGIN_LOCKED; repeated locks on one account may mean someone is guessing'],
    ['Force an app update', 'Raise MOBILE_MIN_VERSION_CODE and set MOBILE_UPDATE_URL'],
    ['Trials before the SMS gateway', 'OTP_FIXED_CODE=<6 digits> makes every sign-in code that number and sends nothing. Anyone who knows a staff phone number can then sign in as them, so use it only for trials and remove it before real use'],
    ['Someone left', 'Untick Active on their staff record: they are signed out everywhere, their face data is deleted, and they are no longer expected at work, even if placements were already planned. If they return, enrol their face again'],
    ['Take out the demo data', 'npm run db:remove-demo (preview), then npm run db:remove-demo -- --apply (deactivates demo and test staff, wards and office)'],
    ['Find who changed what', 'The audit_log table, kept in the same transaction as each change'],
    ['Update the software', 'Back up, git pull, run build-release.ps1 and migrations, then pm2 reload all'],
], [6.5, 10])
h1(d, 'Privacy')
bullets(d, [
    'Selfies are processed in memory and never stored. Face templates, GPS and photos stay on the SMKC server.',
    'Everyone reads the privacy notice in the app at first sign-in, in Marathi, Hindi, English or Kannada, and agrees or refuses. The server refuses face enrolment without agreement. The same notice is public at /citizen/privacy.',
    'Staff without a phone of their own: open Enrol on the Staff page, print the notice (the printout has signature lines), have it signed, file it, and enter the file reference with Enter a signed paper form. A paper form cannot overturn a refusal the person gave in the app.',
    'When someone refuses or withdraws, their face data is deleted at once and they cannot check in with the app. Their office must record attendance on the paper muster. Deleted data remains in backups until those expire, up to 12 months.',
    'Every answer is kept in the privacy_consents table with the notice version, language, time and who recorded it, and in the audit log.',
    'Set PRIVACY_CONTACT_NAME, PRIVACY_CONTACT_PHONE and PRIVACY_CONTACT_EMAIL. Until then the notice sends people to their ward office.',
    'The optional Google satellite map (off unless the app is built with a key) lets Google see which map area a phone is viewing. It opens on the ward or the whole city, and goes to the person only when they tap the my-location button. The privacy notice does not mention Google yet: before turning it on, have the legal officer decide whether the notice needs a new version.',
    'Field staff locations are recorded only while they are checked in: the app stops at check-out or an hour after the shift ends, and the server discards positions from outside a shift.',
    'Before real use, SMKMC\'s legal officer must approve the notice, and a native speaker must check each translation. A change of meaning needs a new notice version (backend/src/modules/privacy/privacy-notice.ts), which asks everyone again.',
])
save(d, 'FieldOps_Deliverable_13_Administrator_Manual_2026-11-08.docx')

# ---------------------------------------------------------------- 14
d = new_doc('Deliverable 14: Source-code build instructions', 'Backend, web and mobile, from a clean checkout.')
h1(d, 'Tools')
table(d, ['Tool', 'Version used', 'For'], [
    ['Node.js', '24.11 (minimum 18.18)', 'Backend, web'],
    ['PostgreSQL', '16 or later (18 on the dev PC)', 'Development, tests and production'],
    ['Oracle XE', '21c', 'Portability checks'],
    ['Flutter', 'Dart 3.11 toolchain', 'Mobile'],
    ['Android SDK, Java', 'SDK with platform tools, JDK 21', 'Mobile'],
    ['k6', '1.3.0', 'Load test'],
], [5, 6, 5.5])
h1(d, 'Backend')
code(d, """
docker compose up -d postgres      # or scripts\\setup-local-postgres.bat
cd backend
copy env-templates\\development.example .env.development
copy env-templates\\test.example .env.test
npm install
npm run lint
npm test
npm run db:migrate:test
npm run test:e2e
npm run db:migrate:dev
npm run db:seed:dev
npm run start:dev                  # http://localhost:3000/api/v1, Swagger at /api/docs
""")
para(d, 'Do not run a build command while start:dev is running: it replaces dist and stops the server.')
h1(d, 'Web')
code(d, """
cd web\\fieldops-next
npm install
npm run lint
npm run typecheck
npm run build
npm run dev                        # http://localhost:3001
""")
h1(d, 'Mobile')
code(d, """
cd mobile\\fieldops_mobile
flutter pub get
flutter analyze
flutter test
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:3000 --dart-define=APP_VERSION_CODE=1
flutter build apk --release --dart-define=API_BASE_URL=https://<site name> --dart-define=APP_VERSION_CODE=1
""")
para(d, 'To test on a real phone over USB, run adb reverse tcp:3000 tcp:3000 and use API_BASE_URL=http://localhost:3000 in a debug build.')
para(d, 'Release builds for staff phones go through deploy\\build-apk.ps1, which needs an https:// address and the release key. Create the key once with keytool (see the top of the script) and describe it in mobile\\fieldops_mobile\\android\\key.properties, which git ignores. Keep the key and its passwords backed up away from the build PC: if they are lost, installed apps cannot be updated. The script writes deploy\\out\\fieldops-<version>.apk with its SHA-256.')
code(d, """
powershell -ExecutionPolicy Bypass -File deploy\\build-apk.ps1 -ApiBaseUrl https://<site name> -VersionCode 2 -VersionName 1.0.1
""")
h2(d, 'Google satellite map (optional)')
para(d, 'Without a key the app never contacts Google and shows the satellite pictures stored inside it. With a key, the Satellite button shows Google\'s sharper pictures while the phone is online. To turn it on:')
steps(d, [
    'In Google Cloud, create a project for SMKMC with a billing account, and enable only Maps SDK for Android.',
    'Create an API key. Under Application restrictions choose Android apps and add the package com.smkmc.fieldops_mobile with the SHA-1 of the release key (command below). Under API restrictions choose only Maps SDK for Android. Anyone can read the key inside an app, so these restrictions are what protect it.',
    'Set a budget alert on the billing account.',
    'Build with -GoogleMapsKey, or set GOOGLE_MAPS_KEY in the build PC\'s environment. Never write the key into a file in Git.',
])
code(d, """
keytool -list -v -keystore C:\\fieldops-signing\\fieldops-release.jks -alias fieldops
powershell -ExecutionPolicy Bypass -File deploy\\build-apk.ps1 -ApiBaseUrl https://<site name> -VersionCode 3 -VersionName 1.0.2 -GoogleMapsKey <key>
""")
para(d, 'If the key or its restrictions are wrong, Google shows an empty map with only its logo. Build without the key to go back to the stored pictures.')
h1(d, 'API clients')
para(d, 'The web types and Dart client are generated from the API. After changing an endpoint, run these at the repository root. Never edit the generated folders.')
code(d, """
npm run api:sync
cd mobile\\fieldops_mobile\\packages\\fieldops_api
dart run build_runner build --delete-conflicting-outputs
""")
h1(d, 'Oracle and load tests')
code(d, """
# Against Oracle: real environment variables override the file.
set NODE_ENV=test
set DB_TYPE=oracle
set DB_HOST=localhost
set DB_PORT=1521
set DB_USERNAME=fieldops_test
set DB_PASSWORD=<password>
set DB_SERVICE_NAME=XEPDB1
npx typeorm -d dist/shared/database/data-source.js migration:run
npx jest --config ./test/jest-e2e.json --runInBand --forceExit --testTimeout=60000

# Load test: compile the tools, seed 4,000 staff, start the server, then run k6.
npx tsc -p tsconfig.load.json
node dist/load/test/load/seed-load.js
node dist/load/test/load/server-load.js
k6 run -e BASE=http://localhost:3100 test/load/checkin-burst.k6.js
node dist/load/test/load/verify-load.js
""")
para(d, 'Start the load server with RATE_LIMIT_PER_MINUTE and SIGN_IN_RATE_LIMIT_PER_MINUTE set high, and seed shortly before the run, because the shift starts at seeding time. The seed wipes the test database.')
h1(d, 'Regenerating the deliverable files')
code(d, """
set PG_DUMP=C:\\Program Files\\PostgreSQL\\18\\bin\\pg_dump.exe
set ORACLE_PASSWORD=<fieldops_test password>
node scripts\\export-deliverables.mjs
python scripts\\render-er-diagram.py
python scripts\\build-deliverable-docs.py
""")
save(d, 'FieldOps_Deliverable_14_Source_Code_Build_Instructions_2026-11-08.docx')

# ---------------------------------------------------------------- 15 16 17
d = new_doc('Deliverables 15, 16 and 17: Licences, paid services, database features', 'What the system depends on, what it costs, and what is database-specific.')
h1(d, '15. Third-party libraries and licences')
para(d, 'The full list of every package and version is in Deliverable_10_15_Dependencies_and_Licences.csv, which is also deliverable 10. It is generated from the lock files, and development-only packages are left out.')
SUMMARY_MARK = d.add_paragraph('LICENCE_SUMMARY')
h2(d, 'Licences that need a closer look')
table(d, ['Item', 'Licence', 'Note'], [
    ['sharp and libvips (optional image optimiser of Next.js)', 'Apache-2.0, LGPL-3.0', 'Used as unmodified dynamic libraries. Keep the licence notices when redistributing'],
    ['MiniFAS weights', 'Apache-2.0 on the repository', 'The repository does not state a separate licence for the weights; confirm before production'],
    ['AuraFace training data', 'Described as a commercial dataset, not named', 'Weights are Apache-2.0; recorded as stated by the publisher'],
    ['Google ML Kit', 'Google ML Kit terms', 'Not open source. Runs on the phone and sends no face data'],
    ['caniuse-lite', 'CC-BY-4.0', 'Browser data used by the web tooling'],
    ['Packages listed "See package"', 'Checked by hand', 'flutter, flutter_web_plugins and sky_engine are the Flutter SDK (BSD-3-Clause). fieldops_api is our generated client. png-js has no licence field and was not checked further; it comes through the PDF library'],
], [6, 3.7, 6.8])
para(d, 'react-leaflet was removed on 8 November 2026 because its Hippocratic-2.1 licence is not an open-source licence and adds conditions unsuited to a government handover. The maps now use Leaflet directly (BSD-2-Clause).')
h2(d, 'Map data')
para(d, 'Map data is © OpenStreetMap contributors under the Open Database Licence, and the maps show this credit. The app and web use the offline SMKMC tile pack served by our own backend, built from OpenStreetMap data with scripts/build-tile-pack.py, so no map request leaves the network. If no pack is installed they fall back to the public OpenStreetMap tile server, and then only tile requests leave the network, never staff data.')
para(d, 'The satellite view in the app uses Copernicus Sentinel-2 pictures of 9 December 2026 (10 m per pixel), built into the app by scripts/build-satellite-pack.py (615 tiles, 6.9 MB). Sentinel data is free to use and redistribute with a credit, and the map shows it: Contains modified Copernicus Sentinel data 2026. Google and Esri pictures are sharper, but their terms do not allow shipping them inside an app.')
h2(d, 'External APIs')
table(d, ['Service', 'Use', 'State'], [
    ['SMKC SMS gateway', 'OTP sign-in and high-priority messages', 'Needs configuring. Field staff cannot sign in without it in production'],
    ['Firebase Cloud Messaging', 'Push to wake the app', 'Off. Carries IDs only, no names or places'],
    ['WhatsApp through SMKC\'s gateway', 'Notifications', 'Off'],
    ['Google Maps SDK for Android', 'Sharper satellite pictures while online', 'Off unless the app is built with a key. The app sends Google no names, attendance or GPS records, but Google sees which map area a phone views, its internet address and device details'],
    ['UIDAI Aadhaar FaceRD', 'Optional face provider', 'Off. Needs SMKC\'s AUA onboarding; the phone side is not built'],
], [5, 6, 5.5])
h1(d, '16. Paid services, APIs and subscriptions')
para(d, 'FieldOps needs no paid software or subscription. The costs below belong to SMKC only if it uses these options, and we have no quotes for them.')
table(d, ['Item', 'Paid?', 'Note'], [
    ['PostgreSQL', 'No charge', 'Open source (PostgreSQL Licence)'],
    ['Oracle Database', 'SMKC\'s existing licence, if used', 'Optional. XE was used for testing'],
    ['SMS gateway', 'Yes, per message, through SMKC\'s provider', 'Needed for OTP sign-in'],
    ['TLS certificate', 'Depends on SMKC\'s supplier', ''],
    ['Google Play', 'One-time developer fee, if used', 'The app can also be installed from SMKC\'s own download page'],
    ['Google Maps SDK for Android', 'No charge listed', 'Optional. Google\'s price list showed unlimited free use in December 2026, but it needs a Google Cloud billing account. Check the price list before turning it on. The app works without it'],
    ['FCM, OpenStreetMap data', 'No charge', 'The offline tile pack avoids relying on the public tile server and its usage policy'],
], [5, 5.5, 6])
h1(d, '17. Database-specific features used')
para(d, 'None in the application. The database stores only tables, keys, constraints, indexes and transactions. There are no triggers, stored procedures, RLS, PostGIS, pgvector, pg_cron, JSONB, arrays or TIMESTAMPTZ. Geofencing runs in application code.')
table(d, ['Topic', 'How it is handled'], [
    ['Names', 'At most 30 characters, enforced by the naming strategy, which throws if exceeded'],
    ['Booleans', 'Stored as 0 or 1 with a check constraint'],
    ['UUIDs', 'VARCHAR(36), generated in Node'],
    ['Times', 'TIMESTAMP in UTC. IST is used only for shift dates and display'],
    ['Locations', 'Plain latitude, longitude, time and accuracy in metres (DECIMAL). Accuracy is empty when the device gave none, and for complaints, task updates, chat locations and tamper events recorded before 14 December 2026'],
    ['Long text', 'TEXT on PostgreSQL, CLOB on Oracle, through one column helper'],
    ['Marathi text', 'VARCHAR on PostgreSQL, NVARCHAR2 on Oracle'],
    ['Face templates', 'Base64 text in VARCHAR2(4000), about 2.7 KB per photo'],
    ['Oracle session date format', 'Each connection sets NLS_DATE_FORMAT to YYYY-MM-DD, because queries bind dates as text. Found by the first Oracle test run'],
    ['Oracle driver', 'node-oracledb in Thin mode, which needs Oracle 12.1 or later'],
    ['Backups', 'Scripts outside the application: pg_dump for PostgreSQL, Data Pump for Oracle'],
    ['Moving to Oracle 12c', 'Set DB_TYPE=oracle and run the same migrations to create the tables. Copying existing rows across has no script yet'],
], [5, 11.5])
para(d, 'All 18 migrations and 335 end-to-end tests pass on PostgreSQL and Oracle XE 21c (14 December 2026). They have not been run on Oracle 12.1 itself, so check the first migration run there. Identity columns in the TypeORM migrations table need 12.1.')
save_name = 'FieldOps_Deliverable_15_16_17_Licences_Paid_Services_Database_Features_2026-11-08.docx'
import json
summary = json.loads((OUT / 'licence-summary.json').read_text(encoding='utf8'))
total = sum(summary.values())
SUMMARY_MARK.text = f'{total} packages in production use: ' + ', '.join(f'{k} ({v})' for k, v in summary.items()) + '.'
save(d, save_name)

# ---------------------------------------------------------------- 18
d = new_doc('Deliverable 18: Test credentials and sample data', 'Accounts for trying the system. For development and test environments only.')
h1(d, 'Loading the sample data')
code(d, """
cd backend
set SEED_WEB_PASSWORD=<a password you choose, 10+ characters with letters and digits>
npm run db:migrate:dev
npm run db:seed:dev
""")
para(d, 'Or load database\\exports\\sample-data-postgres.sql (deliverable 07) into a migrated PostgreSQL database. That file has no passwords, so web sign-in needs the seed above. It has fake names and 6000... numbers that reach nobody. The seed refuses to run in production. The sample has 4 wards and 39 staff with synthetic boundaries.')
h1(d, 'Accounts, one per role')
table(d, ['Role', 'Employee code', 'Sign in'], [
    ['Admin', 'SMK-ADM-001', 'Web, with SEED_WEB_PASSWORD'],
    ['Ward inspector', 'SMK-WI-04', 'Web, with SEED_WEB_PASSWORD'],
    ['Office staff', 'SMK-OF-001', 'Web, with SEED_WEB_PASSWORD'],
    ['Inspector', 'SMK-IN-041', 'App: its 6000... number; the code prints to the API log'],
    ['Worker', 'SMK-WK-0411', 'App: its 6000... number; the code prints to the API log'],
    ['Citizen', 'No account', 'Public portal'],
], [4, 4, 8.5])
para(d, 'API testers can use POST /api/v1/auth/test-login with an employee code in development and test. The production server refuses to start with it on. Passwords are not listed here on purpose: you set them when seeding.')
para(d, 'Phone numbers are on the Staff page of the dashboard. Without an enrolled face, a check-in answers FACE_NOT_ENROLLED, so enrol one first.')
h1(d, 'Demo data for trials')
para(d, 'npm run db:seed:demo -- --phone <10-digit number> --name "Name" --password <web password> adds a demo ward (D1919), 20 demo prabhags (D01-D20), a demo office, ten demo staff in every role (DEMO-ADM, DEMO-WI, DEMO-OS, DEMO-IN1, DEMO-IN2, DEMO-WK1 to DEMO-WK5, phones 9999999901-910) and one main worker on the given phone, with a week of placements, tasks and two holidays. The web roles sign in with the given password. On a trial server without SMS, set OTP_FIXED_CODE so app sign-in works. Take it out with npm run db:remove-demo -- --apply.')
h1(d, 'Field test data')
para(d, 'npm run db:seed:pilot -- --name "Name" --phone <number> --photo <file.jpg> adds an approximate grid of 20 prabhags and test ward 1919 with one tester. Do not load it into production.')
save(d, 'FieldOps_Deliverable_18_Test_Credentials_and_Sample_Data_2026-11-08.docx')

# ---------------------------------------------------------------- 19
d = new_doc('Deliverable 19: Final demonstration script', 'A scripted demonstration of about 15 minutes, to record.')
h1(d, 'Before you start')
bullets(d, [
    'API and web running; sample and pilot data loaded; tester\'s face enrolled.',
    'Phone connected, standing inside the test ward, with good GPS and light.',
    'A second person or printed photo for the refusal steps, with their consent.',
])
h1(d, 'Script')
table(d, ['#', 'Show', 'Expected', 'Say'], [
    ['1', 'Worker signs in on the phone with an OTP', 'Home screen, shift shown', 'Field staff need no password'],
    ['2', 'Check-in inside the ward', 'Live prompts, then accepted with the server time', 'The phone proves liveness; the server decides who it is'],
    ['3', 'Live map on the web', 'Worker appears on the map', 'OpenStreetMap, no paid maps'],
    ['4', 'Attendance page', 'Status and face score', 'Late and half-day follow the shift automatically'],
    ['5', 'Hold up a printed photo at check-in', 'Refused', 'Liveness and anti-spoofing'],
    ['6', 'Someone else attempts the check-in', 'FACE_MISMATCH', 'No fail-open: no match, no mark'],
    ['7', 'Check-in from outside the ward, or show the location check', 'Marked out of zone', 'The server checks the geofence'],
    ['8', 'Order a spot check from the web', 'Red alert within a minute; answer it', 'Random checks stop ghost workers'],
    ['9', 'Worker\'s presence code, inspector scans it', 'Proxy punch accepted', 'The worker must be there'],
    ['10', 'Dashboard after a no-show', 'Not-checked-in alert, then ABSENT past half the shift', 'Marks need no one to act'],
    ['11', 'Team chat with a voice note', 'Delivered to the squad', 'Stays on SMKC\'s server'],
    ['12', 'Citizen files and tracks a complaint', 'Tracking ID, then a task', 'No sign-in or personal data shown'],
    ['13', 'Muster roll download', 'CSV or PDF for the month', 'Ready for payroll offices'],
    ['14', 'Swagger page and migration on Oracle', 'API list; tables created', 'Portable to Oracle; clients never touch the database'],
    ['15', 'Load test summary', '50 check-ins/s, zero duplicates', 'Built for 4,000 staff; state that the face step was measured separately'],
], [0.8, 6, 5, 4.7])
h1(d, 'Be honest about')
bullets(d, [
    'Face accuracy has not been benchmarked on a group.',
    'Face checks ran at 1 to 3.5 per second on the laptop, below the target of 10.',
    'Steps 5, 6, 8, 9 and 11 have not yet been rehearsed on a real phone. Rehearse them before recording.',
])
para(d, 'The recording itself still has to be made.')
save(d, 'FieldOps_Deliverable_19_Final_Demonstration_Script_2026-11-08.docx')
