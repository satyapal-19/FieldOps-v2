# FieldOps nightly backup of a PostgreSQL database (run by Task Scheduler; see
# install-backup-tasks.ps1 and the administrator manual). Oracle uses backup-oracle.ps1.
#
#   1. pg_dump of the whole database: one consistent point in time, while the app runs.
#   2. Any pg_dump error, or a dump that cannot be listed, fails the backup.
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
  [string]$DbHost = 'localhost',
  [int]$DbPort = 5432,
  [string]$DbName = 'fieldops',
  [string]$DbUser = 'fieldops_app',
  # The bin folder of PostgreSQL. Empty = the newest version under Program Files.
  [string]$PgBin = '',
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

try {
  # One backup at a time: a second run while one is going fails here instead of colliding.
  $lock = [System.IO.File]::Open((Join-Path $BackupDir 'backup.lock'), 'OpenOrCreate', 'ReadWrite', 'None')
  Write-BackupLog $log "Backup $stamp started (PostgreSQL database $DbName on ${DbHost}:$DbPort)"

  $password = Get-BackupSecret 'backup-db' 'FIELDOPS_DB_PASSWORD'
  if (-not $password) { throw 'No database password: run install-backup-tasks.ps1 -SaveSecrets as an administrator.' }
  $pgDump = Get-PgTool 'pg_dump' $PgBin
  $pgRestore = Get-PgTool 'pg_restore' $PgBin

  New-Item -ItemType Directory -Force $target | Out-Null
  $started = Get-Date
  $dump = Join-Path $target "fieldops-$stamp.dump"
  $console = Join-Path $target 'pg_dump-console.txt'

  # The password goes to pg_dump through this process's environment only, never the command line.
  $env:PGPASSWORD = $password
  $exit = Invoke-Native -OutFile $console {
    & $pgDump --host=$DbHost --port=$DbPort --username=$DbUser --no-password --format=custom --file=$dump $DbName
  }
  $env:PGPASSWORD = $null
  if ($exit -ne 0) { throw "pg_dump failed (exit code $exit) $(Get-PostgresError $console). Full output: $console" }
  if (-not (Test-Path $dump)) { throw 'The dump file is missing after a successful pg_dump.' }

  $tables = Get-DumpTableCount $pgRestore $dump (Join-Path $target 'contents.txt')
  if ($tables -eq 0) { throw "The dump of $DbName holds no tables. Is -DbName right, and were the migrations run?" }

  Complete-Backup -Stamp $stamp -Started $started -Details ([ordered]@{ database = 'postgres'; name = $DbName; tables = $tables }) `
    -BackupDir $BackupDir -AppRoot $AppRoot -OffsiteDir $OffsiteDir -LogFile $log `
    -KeepDaily $KeepDaily -KeepWeekly $KeepWeekly -KeepMonthly $KeepMonthly
} catch {
  $message = "Backup $stamp FAILED: $(Format-BackupError $_)"
  Write-BackupLog $log $message
  Write-BackupEvent $message 'Error' 1001
  # A failed run leaves its folder for inspection; retention removes it after a day.
  exit 1
} finally {
  $env:PGPASSWORD = $null
  if ($lock) { $lock.Close() }
}
