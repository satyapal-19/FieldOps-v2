# Saves the Twilio Verify settings in a backend env file (git-ignored). Nothing typed here is
# shown or sent anywhere. Run from any folder:
#   powershell -ExecutionPolicy Bypass -File scripts\set-twilio-env.ps1
param(
  [string]$EnvFile = (Join-Path $PSScriptRoot '..\backend\.env.development'),
  [string]$Sid = (Read-Host 'API key SID (SK...) or Account SID (AC...)'),
  [SecureString]$Secret = (Read-Host 'Its secret / auth token (hidden)' -AsSecureString),
  [string]$ServiceSid = (Read-Host 'Verify Service SID (VA...)')
)
$ErrorActionPreference = 'Stop'

if (-not (Test-Path -LiteralPath $EnvFile)) { throw "Not found: $EnvFile" }
$EnvFile = (Resolve-Path -LiteralPath $EnvFile).Path
$Sid = $Sid.Trim()
$ServiceSid = $ServiceSid.Trim()
$plain = (New-Object System.Net.NetworkCredential('', $Secret)).Password.Trim()

if ($Sid -notmatch '^(AC|SK)[0-9a-f]{32}$') { throw 'The SID must be AC or SK followed by 32 characters (0-9, a-f).' }
if ($ServiceSid -notmatch '^VA[0-9a-f]{32}$') { throw 'The Verify Service SID must be VA followed by 32 characters (0-9, a-f).' }
if ($plain -notmatch '^[A-Za-z0-9]+$') { throw 'The secret must be letters and digits only.' }

# Other settings stay as they are; old values of these and the fixed code go.
$old = '^\s*(OTP_SENDER|OTP_FIXED_CODE|TWILIO_ACCOUNT_SID|TWILIO_AUTH_TOKEN|TWILIO_VERIFY_SERVICE_SID)\s*='
$kept = @([IO.File]::ReadAllLines($EnvFile) | Where-Object { $_ -notmatch $old })
$lines = $kept + @(
  'OTP_SENDER=twilio_verify',
  "TWILIO_ACCOUNT_SID=$Sid",
  "TWILIO_AUTH_TOKEN=$plain",
  "TWILIO_VERIFY_SERVICE_SID=$ServiceSid"
)
[IO.File]::WriteAllLines($EnvFile, [string[]]$lines, (New-Object System.Text.UTF8Encoding($false)))
Write-Output "Saved in $EnvFile. Restart the API to use Twilio."
