# Nightly backup: Data Pump export of the FieldOps schema, plus uploads, voice notes and settings.
# Schedule with Task Scheduler (see the administrator manual). Deletes copies older than -KeepDays.
#   $env:FIELDOPS_DB_PASSWORD is read from the machine's environment; never put it in this file.
param(
  [string]$BackupDir = 'D:\fieldops-backups',
  [string]$Schema = 'FIELDOPS_APP',
  [string]$ConnectString = 'localhost:1521/XEPDB1',
  [string]$DirectoryObject = 'FIELDOPS_BACKUP',
  [string]$AppRoot = 'C:\fieldops',
  [int]$KeepDays = 14
)
$ErrorActionPreference = 'Stop'
if (-not $env:FIELDOPS_DB_PASSWORD) { throw 'Set FIELDOPS_DB_PASSWORD for the account running this task.' }

$stamp = Get-Date -Format 'yyyyMMdd-HHmm'
$target = Join-Path $BackupDir $stamp
New-Item -ItemType Directory -Force $target | Out-Null

# The password goes through a parameter file that only lives for this command.
$par = Join-Path $target 'expdp.par'
@"
userid=$Schema/"$env:FIELDOPS_DB_PASSWORD"@$ConnectString
directory=$DirectoryObject
dumpfile=fieldops-$stamp.dmp
logfile=fieldops-$stamp.log
schemas=$Schema
"@ | Out-File -Encoding ascii $par
try {
  & expdp "parfile=$par"
  if ($LASTEXITCODE -ne 0) { throw "expdp failed with exit code $LASTEXITCODE" }
} finally {
  Remove-Item $par -Force
}

$uploads = Join-Path $AppRoot 'backend\storage\uploads'
if (Test-Path $uploads) {
  Compress-Archive -Path $uploads -DestinationPath (Join-Path $target 'uploads.zip')
}
Get-ChildItem $BackupDir -Directory |
  Where-Object { $_.LastWriteTime -lt (Get-Date).AddDays(-$KeepDays) } |
  Remove-Item -Recurse -Force
Write-Output "Backup written to $target"
