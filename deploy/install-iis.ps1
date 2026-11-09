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

$isServer = (Get-CimInstance Win32_OperatingSystem).ProductType -ne 1
if ($isServer) {
  Install-WindowsFeature Web-Server, Web-WebSockets, Web-Mgmt-Console | Out-Null
} else {
  'IIS-WebServerRole', 'IIS-WebServer', 'IIS-WebSockets', 'IIS-ManagementConsole' | ForEach-Object {
    Enable-WindowsOptionalFeature -Online -FeatureName $_ -All -NoRestart | Out-Null
  }
}

$appcmd = Join-Path $env:windir 'System32\inetsrv\appcmd.exe'
if (-not (Test-Path (Join-Path $env:windir 'System32\inetsrv\rewrite.dll'))) {
  throw 'URL Rewrite is not installed. Install it and Application Request Routing, then run this again.'
}

# ARR as a proxy that passes the real client address and leaves redirects alone.
& $appcmd set config -section:system.webServer/proxy /enabled:True /preserveHostHeader:True /reverseRewriteHostInResponseHeaders:False /commit:apphost
foreach ($variable in 'HTTP_X_FORWARDED_PROTO', 'HTTP_X_FORWARDED_HOST') {
  & $appcmd set config -section:system.webServer/rewrite/allowedServerVariables "/+[name='$variable']" /commit:apphost 2>$null
}

New-Item -ItemType Directory -Force $SitePath | Out-Null
Copy-Item (Join-Path $PSScriptRoot 'iis\web.config') (Join-Path $SitePath 'web.config') -Force

Import-Module WebAdministration
if (Test-Path "IIS:\Sites\$SiteName") { Remove-Website -Name $SiteName }
New-Website -Name $SiteName -PhysicalPath $SitePath -HostHeader $HostName -Port 80 | Out-Null
New-WebBinding -Name $SiteName -Protocol https -Port 443 -HostHeader $HostName -SslFlags 1
(Get-WebBinding -Name $SiteName -Protocol https).AddSslCertificate($CertThumbprint, 'My')
Start-Website -Name $SiteName
Write-Output "IIS site $SiteName is serving https://$HostName"
