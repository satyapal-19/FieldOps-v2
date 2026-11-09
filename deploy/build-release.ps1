# Builds the API and the web app for production from a clean checkout. Run from the repository root.
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot

Push-Location (Join-Path $root 'backend')
npm ci
if ($LASTEXITCODE -ne 0) { throw 'backend npm ci failed' }
npm run build
if ($LASTEXITCODE -ne 0) { throw 'backend build failed' }
Pop-Location

$web = Join-Path $root 'web\fieldops-next'
Push-Location $web
npm ci
if ($LASTEXITCODE -ne 0) { throw 'web npm ci failed' }
npm run build
if ($LASTEXITCODE -ne 0) { throw 'web build failed' }
# The standalone server does not include static files; they are copied next to it.
Copy-Item '.next\static' '.next\standalone\.next\static' -Recurse -Force
if (Test-Path 'public') { Copy-Item 'public' '.next\standalone\public' -Recurse -Force }
Pop-Location

Write-Output 'Build complete. Next: run the migrations, then pm2 start deploy/ecosystem.config.js'
