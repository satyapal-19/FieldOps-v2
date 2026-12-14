# FieldOps nightly backup of an ORACLE database; PostgreSQL uses backup-postgres.ps1 (run by Task Scheduler; see install-backup-tasks.ps1 and the
# administrator manual).
#
#   1. Consistent Data Pump export of the FieldOps schema (one point in time, while the app runs).
#   2. The export log is checked; any ORA- error fails the backup.
#   3. Uploaded photos and voice notes are zipped next to the dump.
#   4. SHA-256 checksums of every file go into SHA256SUMS.txt.
#   5. Optional copy to a second disk or network share (-OffsiteDir), re-checked after copying,
#      and encrypted with 7-Zip AES-256 when a passphrase is saved.
#   6. Old backups are removed: the last 14 daily, 8 weekly and 12 monthly are kept.
# Every run writes to backup.log; success and failure go to the Windows Application event log
# (source FieldOps-Backup, event 1000 = success, 1001 = failure).
#
# The database password comes from the DPAPI-protected file saved by
# install-backup-tasks.ps1 -SaveSecrets (or $env:FIELDOPS_DB_PASSWORD). Never put it here.
param(
  [string]$BackupDir = 'D:\fieldops-backups',
  # The folder of the Oracle directory object, as this machine sees it (a UNC path if the
  # database runs on another server). The dump is moved from here into the dated folder.
  [string]$DumpDir = 'D:\fieldops-backups\dumps',
  [string]$DirectoryObject = 'FIELDOPS_BACKUP',
  [string]$Schema = 'FIELDOPS_APP',
  [string]$ConnectString = 'localhost:1521/FIELDOPS',
  [string]$AppRoot = 'C:\fieldops',
  # A second disk or network share (\\nas\fieldops-backups). Empty = no second copy (not recommended).
  [string]$OffsiteDir = '',
  [int]$KeepDaily = 14,
  [int]$KeepWeekly = 8,
  [int]$KeepMonthly = 12
)
$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot 'backup-lib.ps1')

New-Item -ItemType Directory -Force $BackupDir | Out-Null
$log = Join-Path $BackupDir 'backup.log'
$stamp = Get-Date -Format 'yyyyMMdd-HHmm'
$target = Join-Path $BackupDir $stamp
$lock = $null
$par = $null

try {
  # One backup at a time: a second run while one is going fails here instead of colliding.
  $lock = [System.IO.File]::Open((Join-Path $BackupDir 'backup.lock'), 'OpenOrCreate', 'ReadWrite', 'None')
  Write-BackupLog $log "Backup $stamp started"

  $password = Get-BackupSecret 'backup-db' 'FIELDOPS_DB_PASSWORD'
  if (-not $password) { throw 'No database password: run install-backup-tasks.ps1 -SaveSecrets as the backup account.' }
  if ($password -match '"') { throw 'The database password must not contain a double quote (Data Pump parameter files cannot carry it).' }

  New-Item -ItemType Directory -Force $target | Out-Null
  $started = Get-Date

  # SYS_EXPORT_% are Data Pump's own job tables: an interrupted run keeps exporting inside Oracle
  # and leaves one in the schema, which must not end up in the backup.
  # The parameter file holds the password for the length of one command, in the account's
  # own temp folder (not in the backup), and is deleted straight after.
  $par = Join-Path $env:TEMP "fieldops-expdp-$stamp.par"
  @"
userid=$Schema/"$password"@$ConnectString
directory=$DirectoryObject
dumpfile=fieldops-$stamp.dmp
logfile=fieldops-$stamp.log
schemas=$Schema
flashback_time=systimestamp
reuse_dumpfiles=no
exclude=table:"LIKE 'SYS_EXPORT_%'"
"@ | Out-File -Encoding ascii $par
  # Data Pump's own console output, kept: when it writes no log, the ORA- error is only here.
  $console = Join-Path $target 'expdp-console.txt'
  $exit = Invoke-Native -OutFile $console { expdp "parfile=$par" }
  Remove-Item $par -Force -ErrorAction SilentlyContinue
  $par = $null

  foreach ($name in "fieldops-$stamp.dmp", "fieldops-$stamp.log") {
    $source = Join-Path $DumpDir $name
    if (Test-Path $source) { Move-Item $source (Join-Path $target $name) }
  }
  $expLog = Join-Path $target "fieldops-$stamp.log"
  if (-not (Test-Path $expLog)) {
    throw "Data Pump wrote no log (exit code $exit) $(Get-OracleError $console). Check that directory ${DirectoryObject} exists, that the Oracle service can write to its folder, and that -DumpDir ($DumpDir) is that folder. Full output: $console"
  }
  $text = Get-Content $expLog -Raw
  if ($exit -ne 0 -or $text -notmatch 'successfully completed' -or $text -match 'ORA-\d+') {
    $firstError = ([regex]::Match($text, 'ORA-\d+[^\r\n]*')).Value
    throw "Data Pump export failed (exit code $exit) $firstError"
  }
  if (-not (Test-Path (Join-Path $target "fieldops-$stamp.dmp"))) { throw 'The dump file is missing after a successful export.' }

  Get-OrphanDumps $DumpDir | ForEach-Object {
    Remove-Item $_.FullName -Force
    Write-BackupLog $log "Removed $($_.Name), left in $DumpDir by an interrupted run"
  }

  Complete-Backup -Stamp $stamp -Started $started -Details ([ordered]@{ database = 'oracle'; schema = $Schema }) `
    -BackupDir $BackupDir -AppRoot $AppRoot -OffsiteDir $OffsiteDir -LogFile $log `
    -KeepDaily $KeepDaily -KeepWeekly $KeepWeekly -KeepMonthly $KeepMonthly
} catch {
  $message = "Backup $stamp FAILED: $(Format-BackupError $_)"
  Write-BackupLog $log $message
  Write-BackupEvent $message 'Error' 1001
  # A failed run leaves its folder for inspection; retention removes it after a day.
  exit 1
} finally {
  if ($par -and (Test-Path $par)) { Remove-Item $par -Force -ErrorAction SilentlyContinue }
  if ($lock) { $lock.Close() }
}
