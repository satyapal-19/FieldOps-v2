# Saves the Firebase service account in a backend env file, so spot checks ring phones whose app is
# closed. Only ids are ever sent to Google. The key is never shown. On the server:
#   powershell -ExecutionPolicy Bypass -File scripts\set-firebase-env.ps1 -KeyFile <service-account>.json -EnvFile backend\.env.production
param(
  [Parameter(Mandatory = $true)][string]$KeyFile,
  [string]$EnvFile = (Join-Path $PSScriptRoot '..\backend\.env.development')
)
$ErrorActionPreference = 'Stop'

if (-not (Test-Path -LiteralPath $EnvFile)) { throw "Not found: $EnvFile" }
$EnvFile = (Resolve-Path -LiteralPath $EnvFile).Path
$key = Get-Content -Raw -LiteralPath $KeyFile | ConvertFrom-Json
if ($key.type -ne 'service_account' -or -not $key.project_id -or -not $key.client_email -or -not $key.private_key) {
  throw "$KeyFile is not a service account key (Firebase: Project settings > Service accounts > Generate new private key)."
}

# Other settings stay as they are. The key goes on one line, with \n for its line ends.
$old = '^\s*#?\s*(FCM_PROJECT_ID|FCM_CLIENT_EMAIL|FCM_PRIVATE_KEY)\s*='
$kept = @([IO.File]::ReadAllLines($EnvFile) | Where-Object { $_ -notmatch $old })
$oneLine = $key.private_key.Replace("`r", '').Replace("`n", '\n')
$lines = $kept + @(
  "FCM_PROJECT_ID=$($key.project_id)",
  "FCM_CLIENT_EMAIL=$($key.client_email)",
  "FCM_PRIVATE_KEY=`"$oneLine`""
)
[IO.File]::WriteAllLines($EnvFile, [string[]]$lines, (New-Object System.Text.UTF8Encoding($false)))
Write-Output "Saved for project $($key.project_id) in $EnvFile. Restart the API, then delete $KeyFile from this computer."
