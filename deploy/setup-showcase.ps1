# Sets up a temporary SHOWCASE server (demo data only) on a fresh Windows Server 2022 VM.
# Run as Administrator from the repository root. Steps before and after: deploy\SHOWCASE_AWS.md
#
#   .\deploy\setup-showcase.ps1 -HostName fieldops-demo.duckdns.org
#
# It creates the PostgreSQL database and account, writes backend\.env.production with random
# secrets, builds the API and web app, runs the migrations, creates an administrator and the demo
# staff, and starts everything under PM2 (also after a reboot). Safe to run again: existing
# settings and demo data are kept.
#
# NOT for real staff: every sign-in code is the same fixed code (OTP_FIXED_CODE), because there
# is no SMS gateway. Anyone who knows it and a staff phone number can sign in as that person.
#Requires -RunAsAdministrator
param(
  # Public name of the site, without https://. The certificate and the APK must use the same one.
  [Parameter(Mandatory = $true)][ValidatePattern('^[a-z0-9-]+(\.[a-z0-9-]+)+$')][string]$HostName,
  # The main demo worker's sign-in number. Made up by default; no SMS is ever sent to it.
  [ValidatePattern('^[6-9]\d{9}$')][string]$DemoPhone = '9999999911',
  [string]$DbName = 'fieldops',
  [string]$DbUser = 'fieldops_app',
  [string]$PgBin = ''
)
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$backend = Join-Path $root 'backend'
$envFile = Join-Path $backend '.env.production'

function Assert-Success([string]$What) {
  if ($LASTEXITCODE -ne 0) { throw "$What failed (exit code $LASTEXITCODE)" }
}

function New-RandomHex([int]$Bytes) {
  $buffer = New-Object byte[] $Bytes
  $rng = [System.Security.Cryptography.RandomNumberGenerator]::Create()
  try { $rng.GetBytes($buffer) } finally { $rng.Dispose() }
  return -join ($buffer | ForEach-Object { $_.ToString('x2') })
}

function ConvertTo-Plain([System.Security.SecureString]$Value) {
  return [System.Net.NetworkCredential]::new('', $Value).Password
}

function Get-EnvValue([string]$Name) {
  $line = Get-Content $envFile | Where-Object { $_ -like "$Name=*" } | Select-Object -First 1
  if (-not $line) { throw "$Name is missing in $envFile" }
  return $line.Substring($Name.Length + 1)
}

# SQL goes in on standard input, so passwords never appear on a command line.
function Invoke-Sql([string]$User, [string]$Password, [string]$Database, [string]$Sql) {
  $env:PGPASSWORD = $Password
  try {
    $result = $Sql | & $psql -X -h localhost -U $User -d $Database -v ON_ERROR_STOP=1 -At -f -
    Assert-Success 'psql'
    return $result
  } finally {
    Remove-Item Env:PGPASSWORD
  }
}

# ---- 1. Check everything first, so a missing piece stops the script before it changes anything.
foreach ($tool in 'node', 'npm', 'pm2') {
  if (-not (Get-Command $tool -ErrorAction SilentlyContinue)) {
    throw "$tool is not installed. See deploy\SHOWCASE_AWS.md (after installing, open a new PowerShell window)."
  }
}
$nodeMajor = [int]((& node -p 'process.versions.node') -split '\.')[0]
if ($nodeMajor -lt 20) { throw "Node.js 20 or later is needed; this is $nodeMajor." }

if ($PgBin) { $psql = Join-Path $PgBin 'psql.exe' } else {
  $psql = Get-ChildItem "$env:ProgramFiles\PostgreSQL\*\bin\psql.exe" -ErrorAction SilentlyContinue |
    Sort-Object { [int]($_.Directory.Parent.Name -replace '\D', '') } -Descending |
    Select-Object -First 1 -ExpandProperty FullName
}
if (-not $psql -or -not (Test-Path $psql)) { throw 'psql.exe not found: install PostgreSQL 16 or later, or pass -PgBin.' }

# These two folders are not in git; copy them from the development PC.
$needed = @(
  'storage\models\face_detection_yunet_2023mar.onnx',
  'storage\models\glintr100.onnx',
  'storage\models\minifas_antispoof_int8.onnx',
  'storage\tiles\manifest.json'
)
$missing = $needed | Where-Object { -not (Test-Path (Join-Path $backend $_)) }
if ($missing) { throw "Copy these into backend\ from the development PC first: $($missing -join ', ')" }

# ---- 2. Database and settings (first run only).
if (Test-Path $envFile) {
  if ((Get-EnvValue 'CORS_ORIGINS') -ne "https://$HostName") {
    throw "$envFile was written for another address. Edit CORS_ORIGINS in it, or delete the file to create new settings."
  }
  Write-Output 'Keeping the existing backend\.env.production.'
} else {
  $superuser = ConvertTo-Plain (Read-Host 'Password of the PostgreSQL "postgres" account (chosen when installing it)' -AsSecureString)
  $dbPassword = New-RandomHex 24
  $roleExists = Invoke-Sql 'postgres' $superuser 'postgres' "SELECT 1 FROM pg_roles WHERE rolname = '$DbUser';"
  $verb = if ($roleExists) { 'ALTER' } else { 'CREATE' }
  Invoke-Sql 'postgres' $superuser 'postgres' "$verb ROLE $DbUser LOGIN PASSWORD '$dbPassword';" | Out-Null
  $dbExists = Invoke-Sql 'postgres' $superuser 'postgres' "SELECT 1 FROM pg_database WHERE datname = '$DbName';"
  if (-not $dbExists) {
    Invoke-Sql 'postgres' $superuser 'postgres' "CREATE DATABASE $DbName OWNER $DbUser ENCODING 'UTF8' TEMPLATE template0;" | Out-Null
  }

  # Six random digits: a guessable code such as 123456 would open the server to anyone.
  $otp = ([Convert]::ToUInt32((New-RandomHex 4), 16) % 900000) + 100000
  $settings = @"
# Showcase server, demo data only. Written by deploy/setup-showcase.ps1.
NODE_ENV=production
PORT=3000
LOG_LEVEL=info
CORS_ORIGINS=https://$HostName
SWAGGER_ENABLED=false
DB_TYPE=postgres
DB_HOST=localhost
DB_PORT=5432
DB_NAME=$DbName
DB_USERNAME=$DbUser
DB_PASSWORD=$dbPassword
DB_POOL_MAX=20
DB_SSL=false
AUTH_TEST_LOGIN_ENABLED=false
JWT_ACCESS_SECRET=$(New-RandomHex 32)
JWT_REFRESH_SECRET=$(New-RandomHex 32)
OTP_SENDER=disabled
OTP_FIXED_CODE=$otp
TRUST_PROXY=loopback
JOBS_ENABLED=true
TILE_DIR=storage/tiles
FACE_PROVIDER=local
FACE_MODEL_DIR=storage/models
FACE_MAX_PARALLEL=1
FACE_THREADS=2
SILENT_GAP_ALERTS=info
"@
  # Without a byte order mark, which dotenv would read as part of the first name.
  [System.IO.File]::WriteAllText($envFile, $settings, (New-Object System.Text.UTF8Encoding $false))
  icacls $envFile /inheritance:r /grant:r '*S-1-5-18:F' '*S-1-5-32-544:F' | Out-Null
  Assert-Success 'icacls'
}

# ---- 3. Build. Stop the running copies first: they keep files in node_modules locked.
$running = & pm2 jlist | Out-String
foreach ($name in 'fieldops-api', 'fieldops-web') {
  if ($running -match "`"name`":`"$name`"") { & pm2 delete $name | Out-Null }
}
Push-Location $root
try { & (Join-Path $PSScriptRoot 'build-release.ps1') } finally { Pop-Location }

# ---- 4. Migrations, administrator and demo staff.
$previousNodeEnv = $env:NODE_ENV
$env:NODE_ENV = 'production'
Push-Location $backend
try {
  & npm run migration:run
  Assert-Success 'Migrations'

  $appPassword = Get-EnvValue 'DB_PASSWORD'
  $hasAdmin = Invoke-Sql $DbUser $appPassword $DbName "SELECT 1 FROM staff WHERE role = 'ADMIN' LIMIT 1;"
  $hasDemo = Invoke-Sql $DbUser $appPassword $DbName "SELECT 1 FROM staff WHERE employee_code = 'DEMO-MAIN';"
  if (-not $hasAdmin -or -not $hasDemo) {
    $webPassword = ConvertTo-Plain (Read-Host 'Choose the web password for the demo accounts (10 to 72 letters and digits)' -AsSecureString)
    if ($webPassword -notmatch '^(?=.*[A-Za-z])(?=.*\d)[A-Za-z0-9@_.-]{10,72}$') {
      throw 'Use 10 to 72 characters with at least one letter and one digit (also allowed: @ _ . -). Run the script again.'
    }
    if (-not $hasAdmin) {
      $env:ADMIN_INITIAL_PASSWORD = $webPassword
      try { & node dist/database/seed/create-first-admin.js --code SMK-ADM-001 --name 'Showcase Administrator' --phone 9999999900 }
      finally { Remove-Item Env:ADMIN_INITIAL_PASSWORD }
      Assert-Success 'Creating the administrator'
    }
    & node dist/database/seed/run-demo.js --phone $DemoPhone --name 'Demo Main Worker' --password $webPassword --allow-production
    Assert-Success 'Demo data'
  }
} finally {
  Pop-Location
  $env:NODE_ENV = $previousNodeEnv
}

# ---- 5. Start, and start again after every reboot (the VM is stopped when idle).
$env:FIELDOPS_API_INSTANCES = '1'  # one copy of the face models: enough for a demo on 8 GB
& pm2 start (Join-Path $PSScriptRoot 'ecosystem.config.js')
Assert-Success 'pm2 start'
& pm2 save
Assert-Success 'pm2 save'
$pm2 = (Get-Command pm2.cmd).Source
$action = New-ScheduledTaskAction -Execute "$env:windir\System32\cmd.exe" -Argument "/c `"`"$pm2`" resurrect`""
$trigger = New-ScheduledTaskTrigger -AtStartup
$trigger.Delay = 'PT30S'  # let PostgreSQL start first
$principal = New-ScheduledTaskPrincipal -UserId "$env:USERDOMAIN\$env:USERNAME" -LogonType S4U -RunLevel Highest
$taskSettings = New-ScheduledTaskSettingsSet -ExecutionTimeLimit ([TimeSpan]::Zero)
Register-ScheduledTask -TaskName 'FieldOps showcase start' -Action $action -Trigger $trigger -Principal $principal -Settings $taskSettings -Force | Out-Null

$ready = $false
foreach ($attempt in 1..30) {
  try {
    if ((Invoke-RestMethod 'http://127.0.0.1:3000/api/v1/ready' -TimeoutSec 5).status -eq 'ready') { $ready = $true; break }
  } catch { }
  Start-Sleep -Seconds 2
}
if (-not $ready) { throw 'The API did not become ready. Look at: pm2 logs fieldops-api' }
Invoke-WebRequest 'http://127.0.0.1:3001/login' -UseBasicParsing -TimeoutSec 30 | Out-Null

Write-Output ''
Write-Output 'The API and web app are running on this machine.'
Write-Output "  Web sign-in:    phone 9999999901 (admin) or 9999999902 (ward inspector), the password you chose"
# The fixed code is absent once real SMS is set up (OTP_SENDER=twilio_verify refuses to start with it).
$hasFixedCode = Get-Content $envFile | Where-Object { $_ -like 'OTP_FIXED_CODE=?*' }
$codeText = if ($hasFixedCode) { "code $(Get-EnvValue 'OTP_FIXED_CODE')" } else { "code sent by OTP_SENDER=$(Get-EnvValue 'OTP_SENDER')" }
Write-Output "  Mobile sign-in: phone $DemoPhone (worker) or 9999999904 (inspector), $codeText"
Write-Output "Next: certificate and IIS for https://$HostName (deploy\SHOWCASE_AWS.md, step 5)."
