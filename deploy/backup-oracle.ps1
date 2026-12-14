# FieldOps nightly backup (run by Task Scheduler; see install-backup-tasks.ps1 and the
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

  # Photos and voice notes (face models and the map tile pack can be reinstalled, so they are left out).
  $uploads = Join-Path $AppRoot 'backend\storage\uploads'
  if (Test-Path $uploads) {
    Compress-Archive -Path (Join-Path $uploads '*') -DestinationPath (Join-Path $target 'uploads.zip') -CompressionLevel Optimal
  }

  $version = ''
  $packageJson = Join-Path $AppRoot 'backend\package.json'
  if (Test-Path $packageJson) { $version = (Get-Content $packageJson -Raw | ConvertFrom-Json).version }
  [ordered]@{
    backup        = $stamp
    schema        = $Schema
    appVersion    = $version
    consistentAt  = $started.ToUniversalTime().ToString('o')
    host          = $env:COMPUTERNAME
    exportSeconds = [int]((Get-Date) - $started).TotalSeconds
  } | ConvertTo-Json | Set-Content -Path (Join-Path $target 'manifest.json') -Encoding UTF8

  Write-Checksums $target | Out-Null
  $problems = Test-Checksums $target
  if ($problems) { throw "Checksum check failed right after writing: $($problems -join '; ')" }
  $sizeMb = [math]::Round(((Get-ChildItem $target -File -Recurse | Measure-Object Length -Sum).Sum / 1MB), 1)
  Write-BackupLog $log "Backup $stamp written and checked ($sizeMb MB)"

  # Second copy, off this disk.
  if ($OffsiteDir) {
    New-Item -ItemType Directory -Force $OffsiteDir | Out-Null
    $passphrase = Get-BackupSecret 'backup-archive'
    $sevenZip = @("$env:ProgramFiles\7-Zip\7z.exe", "${env:ProgramFiles(x86)}\7-Zip\7z.exe") | Where-Object { $_ -and (Test-Path $_) } | Select-Object -First 1
    if ($passphrase -and $sevenZip) {
      # AES-256 with encrypted file names; 7-Zip tests the archive (all CRCs) after writing.
      $archive = Join-Path $OffsiteDir "fieldops-$stamp.7z"
      $code = Invoke-Native { & $sevenZip a -t7z -mhe=on "-p$passphrase" -mx=5 $archive (Join-Path $target '*') }
      if ($code -ne 0) { throw "7-Zip could not write $archive (exit code $code)" }
      $code = Invoke-Native { & $sevenZip t "-p$passphrase" $archive }
      if ($code -ne 0) { throw "7-Zip test of $archive failed (exit code $code)" }
      Copy-Item (Join-Path $target 'SHA256SUMS.txt') (Join-Path $OffsiteDir "fieldops-$stamp.SHA256SUMS.txt")
      Write-BackupLog $log "Encrypted copy written and tested: $archive"
      # Keep the same number of encrypted copies as local backups.
      $keepNames = (Get-BackupFolders $BackupDir | Select-Object -ExpandProperty Name)
      Get-ChildItem $OffsiteDir -File -Filter 'fieldops-*.7z' |
        Where-Object { $_.BaseName.Substring(9) -notin $keepNames -and $_.LastWriteTime -lt (Get-Date).AddDays(-$KeepDaily) } |
        ForEach-Object {
          Remove-Item $_.FullName -Force
          Remove-Item (Join-Path $OffsiteDir "$($_.BaseName).SHA256SUMS.txt") -Force -ErrorAction SilentlyContinue
        }
    } else {
      if ($passphrase -and -not $sevenZip) { Write-BackupLog $log 'WARNING: an archive passphrase is saved but 7-Zip is not installed; copying without encryption.' }
      $copy = Join-Path $OffsiteDir $stamp
      $code = Invoke-Native { robocopy $target $copy /E /R:2 /W:10 /NP /NFL /NDL }
      if ($code -ge 8) { throw "robocopy to $copy failed (exit code $code)" }
      $problems = Test-Checksums $copy
      if ($problems) { throw "The copy in $copy does not match: $($problems -join '; ')" }
      Write-BackupLog $log "Copy written and checked: $copy"
      Select-ExpiredBackups (Get-BackupFolders $OffsiteDir) $KeepDaily $KeepWeekly $KeepMonthly |
        ForEach-Object { Remove-Item $_.FullName -Recurse -Force }
    }
  } else {
    Write-BackupLog $log 'WARNING: no -OffsiteDir; this backup exists only on this server.'
  }

  # Retention runs only after a good backup, so failures never shrink what is kept.
  Select-ExpiredBackups (Get-BackupFolders $BackupDir) $KeepDaily $KeepWeekly $KeepMonthly | ForEach-Object {
    Remove-Item $_.FullName -Recurse -Force
    Write-BackupLog $log "Removed old backup $($_.Name)"
  }

  Get-OrphanDumps $DumpDir | ForEach-Object {
    Remove-Item $_.FullName -Force
    Write-BackupLog $log "Removed $($_.Name), left in $DumpDir by an interrupted run"
  }

  $drive = (Get-Item $BackupDir).PSDrive
  if ($drive -and $drive.Free -lt 3 * $sizeMb * 1MB) {
    Write-BackupLog $log "WARNING: only $([math]::Round($drive.Free / 1GB, 1)) GB free on the backup disk."
    Write-BackupEvent "FieldOps backup disk is nearly full ($([math]::Round($drive.Free / 1GB, 1)) GB free)." 'Warning' 1002
  }

  Set-Content -Path (Join-Path $BackupDir 'last-success.txt') -Value "$stamp $sizeMb MB" -Encoding ASCII
  Write-BackupLog $log "Backup $stamp finished"
  Write-BackupEvent "FieldOps backup $stamp finished ($sizeMb MB)." 'Information' 1000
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
