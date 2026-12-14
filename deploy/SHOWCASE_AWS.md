# Showcase server on AWS

A temporary Windows server for demos and testing. It runs the same parts as the final SMKC server
(IIS, PM2, NestJS, Next.js, PostgreSQL). Final hosting stays on SMKC's own infrastructure.

**Rules for this server:** demo staff only, plus the faces of team members who agreed to it. No real
SMKC staff data (SMKC stack document, section 6). Every mobile sign-in uses one fixed code, so share
that code only with the people testing, and delete the server after the showcase.

## 1. Protect the credit

In the AWS console, open **Billing and Cost Management > Budgets** and create a monthly budget of
10 USD with an email alert. Also note the credit's expiry date on the **Credits** page.

## 2. Create the VM

Choose the region **Asia Pacific (Mumbai) ap-south-1**, then **EC2 > Launch instance**:

| Setting | Value |
| --- | --- |
| Name | `fieldops-showcase` |
| Image | Microsoft Windows Server 2022 Base (64-bit x86) |
| Instance type | `t3a.large` (2 vCPU, 8 GB). If the account's plan does not offer it, `m7i-flex.large` |
| Key pair | Create one and keep the `.pem` file safe: it decrypts the Windows password |
| Storage | 60 GB gp3 |

Security group (inbound). Do not open 3000, 3001 or 5432.

| Port | Source | Why |
| --- | --- | --- |
| 3389 (RDP) | My IP | Remote Desktop, only from you. Update it when your address changes |
| 80 | Anywhere | Certificate check, and the redirect to HTTPS |
| 443 | Anywhere | Web app and mobile app |

Then **Elastic IPs > Allocate > Associate** with the VM, so its address survives a stop and start.

## 3. Give it a name

Let's Encrypt does not issue certificates for `amazonaws.com` names. Use a domain you own (an `A`
record to the Elastic IP), or create a free name at duckdns.org, for example
`fieldops-demo.duckdns.org`, pointing to the Elastic IP. **Decide it once: it is built into the APK.**

## 4. Install and set up

Connect with Remote Desktop (user `Administrator`, password from **Connect > RDP client**). Install, from
their official sites, with the default options:

1. Node.js 22 LTS (x64)
2. PostgreSQL 16 or later (x64). Remember the `postgres` password; skip Stack Builder
3. Git for Windows
4. The Visual C++ 2015-2022 x64 redistributable (the face models need it)

Open a **new** PowerShell window as Administrator:

```powershell
npm install -g pm2
git clone --branch <branch> https://github.com/<owner>/FieldOps-v2.git C:\fieldops\app
```

Two folders are not in git. Copy them from the development PC (zip them, then paste through Remote Desktop):

| From the development PC | To the VM |
| --- | --- |
| `backend\storage\models` (about 250 MB) | `C:\fieldops\app\backend\storage\models` |
| `backend\storage\tiles` (about 80 MB) | `C:\fieldops\app\backend\storage\tiles` |

Then run the setup. It asks for the `postgres` password and for a web password you choose, and prints the
demo sign-ins at the end:

```powershell
cd C:\fieldops\app
.\deploy\setup-showcase.ps1 -HostName fieldops-demo.duckdns.org
```

## 5. HTTPS

1. Download win-acme from win-acme.com, unzip it to `C:\win-acme`, and run the command below. It asks you
   to accept the Let's Encrypt terms. Port 80 must already be open.

   ```powershell
   C:\win-acme\wacs.exe --source manual --host fieldops-demo.duckdns.org --validation selfhosting --store certificatestore --certificatestore My
   ```

2. Find the certificate's thumbprint:

   ```powershell
   Get-ChildItem Cert:\LocalMachine\My | Format-List Subject, Thumbprint, NotAfter
   ```

3. Run the IIS script. The first run enables IIS and stops, asking for **URL Rewrite 2.1** and
   **Application Request Routing 3.0**. Install both from Microsoft, then run it again:

   ```powershell
   .\deploy\install-iis.ps1 -HostName fieldops-demo.duckdns.org -CertThumbprint <thumbprint>
   ```

4. From your own PC or phone, open `https://fieldops-demo.duckdns.org`.

The certificate lasts about three months. If the showcase runs longer, get a new one and run
`install-iis.ps1` again with the new thumbprint.

## 6. Mobile app

On the development PC, create the release key once (top of `deploy\build-apk.ps1`) and back it up. Then:

```powershell
.\deploy\build-apk.ps1 -ApiBaseUrl https://fieldops-demo.duckdns.org -VersionCode 2 -VersionName 1.0.1
```

Share `deploy\out\fieldops-1.0.1-2.apk` by a Drive link or QR code. Phones must allow installing from
that source. A phone that has the earlier debug-signed test APK must uninstall it first.

## 7. Make the demo work at the venue

A punch is refused outside the worker's ward or shift. The demo ward is a square around
**Chincholi Bhose** (17.7001, 75.3114) and the field shift is **06:00 to 14:00**. Before the showcase, sign in
to the web as the admin and:

- draw a polygon around the venue on geojson.io, save it as GeoJSON, then on **Places** edit
  "Demo Ward 1919" and load that file;
- on **Staff**, set the demo workers' shift to cover the demo time.

The demo workers are placed for 7 days from the setup day. The server places the next day every evening
from 20:00 IST, so if the VM was stopped then, check **Planning** for the demo date.

Then rehearse on a real phone: sign in, privacy notice, face enrolment, check-in, live map, check-out.

## 8. Stop and delete

- **Idle:** stop the instance. The disk and Elastic IP are still charged. Everything starts again by
  itself when the instance starts.
- **Finished:** terminate the instance, check that its volume is gone, and release the Elastic IP. This
  also removes the test faces.
