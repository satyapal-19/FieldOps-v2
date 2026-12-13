# Sets up the IIS reverse proxy. Run as Administrator on the server, after installing:
#   URL Rewrite 2.1 and Application Request Routing 3.0 (Microsoft's IIS downloads).
#   .\install-iis.ps1 -HostName fieldops.example.gov.in -CertThumbprint <thumbprint> -SitePath C:\inetpub\fieldops
param(
  [Parameter(Mandatory = $true)][string]$HostName,
  [Parameter(Mandatory = $true)][string]$CertThumbprint,
  [string]$SitePath = 'C:\inetpub\fieldops',
  [string]$SiteName = 'FieldOps'
)
$ErrorActionPreference = 'Stop'

$identity = [Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()
if (-not $identity.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
  throw 'Run this from PowerShell opened with "Run as administrator". Nothing was changed.'
}
if (-not (Get-ChildItem "Cert:\LocalMachine\My\$CertThumbprint" -ErrorAction SilentlyContinue)) {
  throw "No certificate with thumbprint $CertThumbprint in the machine store. Nothing was changed."
}

$isServer = (Get-CimInstance Win32_OperatingSystem).ProductType -ne 1
if ($isServer) {
  # Web-Scripting-Tools provides the WebAdministration module used below.
  Install-WindowsFeature Web-Server, Web-WebSockets, Web-Mgmt-Console, Web-Scripting-Tools | Out-Null
} else {
  'IIS-WebServerRole', 'IIS-WebServer', 'IIS-WebSockets', 'IIS-ManagementConsole', 'IIS-ManagementScriptingTools' | ForEach-Object {
    Enable-WindowsOptionalFeature -Online -FeatureName $_ -All -NoRestart | Out-Null
  }
}

$appcmd = Join-Path $env:windir 'System32\inetsrv\appcmd.exe'
$hasRewrite = Test-Path (Join-Path $env:windir 'System32\inetsrv\rewrite.dll')
$hasArr = Test-Path (Join-Path $env:ProgramFiles 'IIS\Application Request Routing')
if (-not ($hasRewrite -and $hasArr)) {
  # Both installers need IIS, which the step above has now enabled.
  throw 'IIS is enabled. Now install URL Rewrite 2.1 and Application Request Routing 3.0, then run this script again.'
}

# ARR as a proxy that passes the real client address and leaves redirects alone. By default ARR adds
# the client's port to X-Forwarded-For, which would make every connection look like a new address to
# the audit log and the per-address rate limits.
& $appcmd set config -section:system.webServer/proxy /enabled:True /preserveHostHeader:True /reverseRewriteHostInResponseHeaders:False /includePortInXForwardedFor:False /commit:apphost
# On a second run these already exist and appcmd reports an error, which is fine.
$ErrorActionPreference = 'Continue'
foreach ($variable in 'HTTP_X_FORWARDED_PROTO', 'HTTP_X_FORWARDED_HOST') {
  cmd /c "`"$appcmd`" set config -section:system.webServer/rewrite/allowedServerVariables `"/+[name='$variable']`" /commit:apphost >nul 2>&1"
}
$ErrorActionPreference = 'Stop'

New-Item -ItemType Directory -Force $SitePath | Out-Null
Copy-Item (Join-Path $PSScriptRoot 'iis\web.config') (Join-Path $SitePath 'web.config') -Force

Import-Module WebAdministration
if (Test-Path "IIS:\Sites\$SiteName") { Remove-Website -Name $SiteName }
New-Website -Name $SiteName -PhysicalPath $SitePath -HostHeader $HostName -Port 80 | Out-Null
New-WebBinding -Name $SiteName -Protocol https -Port 443 -HostHeader $HostName -SslFlags 1
(Get-WebBinding -Name $SiteName -Protocol https).AddSslCertificate($CertThumbprint, 'My')
Start-Website -Name $SiteName
Write-Output "IIS site $SiteName is serving https://$HostName"
