# Builds the field-staff Android app for SMKC phones.
#
#   .\build-apk.ps1 -ApiBaseUrl https://fieldops.smkc.gov.in -VersionCode 2 -VersionName 1.0.1
#
# Signing: create the release key ONCE and keep it (and its passwords) safe, backed up away
# from the build PC. If it is lost, installed apps can never be updated in place.
#   keytool -genkeypair -v -keystore C:\fieldops-signing\fieldops-release.jks -keyalg RSA `
#     -keysize 4096 -validity 10000 -alias fieldops
# then write mobile\fieldops_mobile\android\key.properties (git-ignored):
#   storeFile=C:/fieldops-signing/fieldops-release.jks
#   storePassword=<store password>
#   keyAlias=fieldops
#   keyPassword=<key password>
#
# After installing the new APK on the server's download page, raise MOBILE_LATEST_VERSION_CODE
# (and MOBILE_MIN_VERSION_CODE to force the update) in the API's .env.production.
param(
  [Parameter(Mandatory = $true)][string]$ApiBaseUrl,
  [Parameter(Mandatory = $true)][int]$VersionCode,
  [string]$VersionName = '1.0.0',
  # Optional own tile server; by default the app uses the API's offline tile pack.
  [string]$TileUrl = '',
  # Optional Google satellite map: an Android key restricted to this app (see deliverable 14).
  # Without it the app shows only the satellite pictures stored inside it.
  [string]$GoogleMapsKey = $env:GOOGLE_MAPS_KEY,
  # Optional Firebase push, so spot checks ring a closed app: the google-services.json of the
  # Firebase project (its Android app is com.smkmc.fieldops_mobile). Keep it outside this folder.
  [string]$GoogleServices = $env:FIELDOPS_GOOGLE_SERVICES,
  # Optional IT help desk shown in the app. Without them it says to ask the supervisor or ward office.
  [string]$SupportPhone = '',
  [string]$SupportEmail = '',
  # Only for a test phone: build without the release key.
  [switch]$AllowDebugKey
)
$ErrorActionPreference = 'Stop'
$repo = Split-Path $PSScriptRoot -Parent
$app = Join-Path $repo 'mobile\fieldops_mobile'

if ($ApiBaseUrl -notmatch '^https://' -and -not $AllowDebugKey) {
  throw 'ApiBaseUrl must be https:// for staff phones (tokens and selfies travel over it).'
}
$ApiBaseUrl = $ApiBaseUrl.TrimEnd('/')
if (-not (Test-Path (Join-Path $app 'android\key.properties')) -and -not $AllowDebugKey) {
  throw 'android\key.properties is missing: create the release key first (see the top of this script), or pass -AllowDebugKey for a test phone.'
}

$defines = @("--dart-define=API_BASE_URL=$ApiBaseUrl", "--dart-define=APP_VERSION_CODE=$VersionCode")
if ($GoogleMapsKey) { $defines += "--dart-define=GOOGLE_MAPS_KEY=$GoogleMapsKey" }
if ($GoogleServices) {
  $firebase = Get-Content -Raw -LiteralPath $GoogleServices | ConvertFrom-Json
  $client = $firebase.client | Where-Object { $_.client_info.android_client_info.package_name -eq 'com.smkmc.fieldops_mobile' } | Select-Object -First 1
  if (-not $client) { throw "$GoogleServices has no Android app com.smkmc.fieldops_mobile." }
  $defines += "--dart-define=FCM_APP_ID=$($client.client_info.mobilesdk_app_id)"
  $defines += "--dart-define=FCM_API_KEY=$($client.api_key[0].current_key)"
  $defines += "--dart-define=FCM_SENDER_ID=$($firebase.project_info.project_number)"
  $defines += "--dart-define=FCM_PROJECT_ID=$($firebase.project_info.project_id)"
} else {
  Write-Warning 'No google-services.json: spot checks will not ring while the app is closed.'
}
if ($SupportPhone) { $defines += "--dart-define=SUPPORT_PHONE=$SupportPhone" }
if ($SupportEmail) { $defines += "--dart-define=SUPPORT_EMAIL=$SupportEmail" }
if ($TileUrl) { $defines += "--dart-define=TILE_URL=$TileUrl" }

Push-Location $app
try {
  & flutter pub get
  if ($LASTEXITCODE -ne 0) { throw 'flutter pub get failed' }
  & flutter build apk --release --target-platform=android-arm,android-arm64 --build-number=$VersionCode --build-name=$VersionName @defines
  if ($LASTEXITCODE -ne 0) { throw 'flutter build apk failed' }
} finally {
  Pop-Location
}

$out = Join-Path $PSScriptRoot 'out'
New-Item -ItemType Directory -Force $out | Out-Null
$apk = Join-Path $out "fieldops-$VersionName-$VersionCode.apk"
Copy-Item (Join-Path $app 'build\app\outputs\flutter-apk\app-release.apk') $apk -Force
$hash = (Get-FileHash -Algorithm SHA256 $apk).Hash.ToLowerInvariant()
Set-Content -Path "$apk.sha256" -Value "$hash  $(Split-Path $apk -Leaf)" -Encoding ASCII

Write-Output "Built $apk"
Write-Output "SHA-256 $hash"
if ($AllowDebugKey) { Write-Warning 'Signed with the DEBUG key: for test phones only.' }
Write-Output "Next: publish the APK, then set MOBILE_LATEST_VERSION_CODE=$VersionCode in .env.production."
