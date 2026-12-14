# Restores a FieldOps backup (run by hand, as an administrator; see the administrator manual).
#
# Safe by default: the dump goes into the schema you name (-TargetSchema, which a DBA creates
# first, for example FIELDOPS_RESTORE), so the live data is untouched until you decide to
# switch the API over (DB_USERNAME in .env.production) or copy rows back. Replacing the live
# schema's tables needs -ReplaceExisting, after stopping the API.
#
#   .\restore-oracle.ps1 -Backup 20261213-0315 -TargetSchema FIELDOPS_RESTORE -DbaUser system
#   .\restore-oracle.ps1 -Backup 20261213-0315 -TargetSchema FIELDOPS_RESTORE -DbaUser system -RestoreUploads
param(
  [Parameter(Mandatory = $true)][string]$Backup,
  [Parameter(Mandatory = $true)][string]$TargetSchema,
  [Parameter(Mandatory = $true)][string]$DbaUser,
  [string]$BackupDir = 'D:\fieldops-backups',
  [string]$DumpDir = 'D:\fieldops-backups\dumps',
  [string]$DirectoryObject = 'FIELDOPS_BACKUP',
  [string]$SourceSchema = 'FIELDOPS_APP',
  [string]$ConnectString = 'localhost:1521/FIELDOPS',
  [string]$AppRoot = 'C:\fieldops',
  # For a scripted restore: the name of an environment variable holding the DBA password.
  # Without it the script asks for the password.
  [string]$DbaPasswordEnv = '',
  [switch]$ReplaceExisting,
  # With -ReplaceExisting, skip the typed confirmation (scripted drills only; never on the live schema by accident).
  [switch]$Force,
  [switch]$RestoreUploads
)
$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot 'backup-lib.ps1')

$folder = if (Test-Path $Backup) { Get-Item $Backup } else { Get-Item (Join-Path $BackupDir $Backup) }
$stamp = $folder.Name
$log = Join-Path $BackupDir 'restore.log'

Write-BackupLog $log "Restore of $stamp into $TargetSchema requested by $env:USERNAME"
try {
$problems = Test-Checksums $folder.FullName
if ($problems) { throw "The backup is not intact, refusing to restore: $($problems -join '; ')" }
Write-BackupLog $log 'Checksums match'

if ($ReplaceExisting -and -not $Force) {
  Write-Warning "Every FieldOps table in $TargetSchema will be REPLACED with the backup of $stamp. Stop the API first."
  if ((Read-Host "Type the schema name ($TargetSchema) to continue") -ne $TargetSchema) { throw 'Cancelled.' }
}

if ($DbaPasswordEnv) {
  $password = [Environment]::GetEnvironmentVariable($DbaPasswordEnv)
  if (-not $password) { throw "Environment variable $DbaPasswordEnv is empty." }
} else {
  $secure = Read-Host "Password for $DbaUser" -AsSecureString
  $password = [System.Net.NetworkCredential]::new('', $secure).Password
}
if ($password -match '"') { throw 'The password must not contain a double quote.' }

# A dump made by the schema's own account holds no USER object, and Data Pump refuses to
# exclude an object type that is not there (ORA-39168). One made by a DBA does hold it, and
# the target user already exists, so it is excluded only then.
$expLog = Join-Path $folder.FullName "fieldops-$stamp.log"
$hasUser = (Test-Path $expLog) -and ((Get-Content $expLog -Raw) -match 'SCHEMA_EXPORT/USER\b')

$restoreName = "restore-$stamp"
$console = Join-Path $BackupDir "$restoreName-console.txt"
$dumpCopy = Join-Path $DumpDir "$restoreName.dmp"
Copy-Item (Join-Path $folder.FullName "fieldops-$stamp.dmp") $dumpCopy -Force
$par = Join-Path $env:TEMP "fieldops-restore-$stamp.par"
try {
  @"
userid=$DbaUser/"$password"@$ConnectString
directory=$DirectoryObject
dumpfile=$restoreName.dmp
logfile=$restoreName.log
remap_schema=${SourceSchema}:$TargetSchema
table_exists_action=$(if ($ReplaceExisting) { 'replace' } else { 'skip' })
$(if ($hasUser) { 'exclude=user' })
"@ | Out-File -Encoding ascii $par
  $exit = Invoke-Native -Show -OutFile $console { impdp "parfile=$par" }
} finally {
  Remove-Item $par -Force -ErrorAction SilentlyContinue
  Remove-Item $dumpCopy -Force -ErrorAction SilentlyContinue
}
$impLog = Join-Path $DumpDir "$restoreName.log"
if (Test-Path $impLog) { Move-Item $impLog (Join-Path $BackupDir "$restoreName.log") -Force }
if ($exit -ne 0) { throw "impdp ended with exit code $exit $(Get-OracleError $console). Full output: $console" }
Write-BackupLog $log "Database restored into $TargetSchema (log: $restoreName.log)"

if ($RestoreUploads) {
  $zip = Join-Path $folder.FullName 'uploads.zip'
  if (Test-Path $zip) {
    # Next to the live folder, never over it: swap the folders once you have checked them.
    $dest = Join-Path $AppRoot "backend\storage\uploads-restored-$stamp"
    Expand-Archive -Path $zip -DestinationPath $dest -Force
    Write-BackupLog $log "Uploads restored to $dest (rename it to 'uploads' with the API stopped)"
  } else {
    Write-BackupLog $log 'This backup has no uploads.zip'
  }
}
Write-BackupEvent "FieldOps backup $stamp restored into $TargetSchema by $env:USERNAME." 'Warning' 1020
} catch {
  $message = "Restore of $stamp into $TargetSchema FAILED: $(Format-BackupError $_)"
  Write-BackupLog $log $message
  Write-BackupEvent $message 'Error' 1021
  exit 1
}
