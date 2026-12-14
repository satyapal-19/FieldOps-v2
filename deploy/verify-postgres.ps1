# FieldOps weekly check of a PostgreSQL backup (run by Task Scheduler; see install-backup-tasks.ps1).
#
#   1. The newest backup is no older than -MaxAgeHours (a silent nightly job is a failure too).
#   2. Every file still matches SHA256SUMS.txt (catches disk damage and tampering).
#   3. pg_restore reads the whole dump, every row of every table, and discards the result, and
#      the table count matches the one recorded at backup time. The database is not touched.
#   4. The second copy (-OffsiteDir) matches too: checksums, or a 7-Zip archive test.
# This shows the dump is complete and readable; only a practice restore (restore-postgres.ps1
# into a scratch database) proves it loads. Results go to verify.log and the event log
# (1010 = good, 1011 = problem).
param(
  [string]$BackupDir = 'D:\fieldops-backups',
  [string]$PgBin = '',
  [string]$OffsiteDir = '',
  # One backup folder name (yyyyMMdd-HHmm); the newest complete one when empty.
  [string]$Backup = '',
  [int]$MaxAgeHours = 26
)
$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot 'backup-lib.ps1')

$log = Join-Path $BackupDir 'verify.log'
$problems = @()
try {
  $folders = Get-BackupFolders $BackupDir | Where-Object { Test-Path (Join-Path $_.FullName 'SHA256SUMS.txt') }
  $folder = if ($Backup) { $folders | Where-Object Name -eq $Backup } else { $folders | Select-Object -First 1 }
  if (-not $folder) { throw "No complete backup found in $BackupDir" }
  $stamp = $folder.Name
  Write-BackupLog $log "Checking backup $stamp"

  $culture = [System.Globalization.CultureInfo]::InvariantCulture
  $age = (Get-Date) - [datetime]::ParseExact($stamp, 'yyyyMMdd-HHmm', $culture)
  if (-not $Backup -and $age.TotalHours -gt $MaxAgeHours) {
    $problems += "the newest backup is $([int]$age.TotalHours) hours old"
  }

  $problems += Test-Checksums $folder.FullName

  $dump = Join-Path $folder.FullName "fieldops-$stamp.dump"
  if (Test-Path $dump) {
    $pgRestore = Get-PgTool 'pg_restore' $PgBin
    $console = Join-Path $BackupDir 'verify-pg_restore-console.txt'
    $exit = Invoke-Native -OutFile $console { & $pgRestore --file=NUL $dump }
    if ($exit -ne 0) {
      $problems += "pg_restore could not read the dump back (exit code $exit) $(Get-PostgresError $console) (output: $console)"
    } else {
      $tables = Get-DumpTableCount $pgRestore $dump $console
      $expected = (Get-Content (Join-Path $folder.FullName 'manifest.json') -Raw | ConvertFrom-Json).tables
      if ($tables -ne $expected) { $problems += "the dump holds $tables tables but $expected were backed up" }
      else { Write-BackupLog $log "Dump read back in full: $tables tables" }
    }
  } else {
    $problems += 'the dump file is missing'
  }

  if ($OffsiteDir) { $problems += Test-SecondCopy $OffsiteDir $stamp }

  if ($problems) { throw ($problems -join '; ') }
  Write-BackupLog $log "Backup $stamp is intact and readable"
  Write-BackupEvent "FieldOps backup $stamp verified: intact and readable." 'Information' 1010
} catch {
  $message = "Backup check FAILED: $(Format-BackupError $_)"
  Write-BackupLog $log $message
  Write-BackupEvent $message 'Error' 1011
  exit 1
}
