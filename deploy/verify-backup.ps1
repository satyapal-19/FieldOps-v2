# FieldOps weekly backup check (run by Task Scheduler; see install-backup-tasks.ps1).
#
#   1. The newest backup is no older than -MaxAgeHours (a silent nightly job is a failure too).
#   2. Every file still matches SHA256SUMS.txt (catches disk damage and tampering).
#   3. Oracle reads the whole dump back (impdp SQLFILE: nothing is imported, nothing changes),
#      proving the dump can be restored, and the table count matches the export.
#   4. The second copy (-OffsiteDir) matches too: checksums, or a 7-Zip archive test.
# Results go to verify.log and the event log (1010 = good, 1011 = problem).
param(
  [string]$BackupDir = 'D:\fieldops-backups',
  [string]$DumpDir = 'D:\fieldops-backups\dumps',
  [string]$DirectoryObject = 'FIELDOPS_BACKUP',
  [string]$Schema = 'FIELDOPS_APP',
  [string]$ConnectString = 'localhost:1521/FIELDOPS',
  [string]$OffsiteDir = '',
  # One backup folder name (yyyyMMdd-HHmm); the newest complete one when empty.
  [string]$Backup = '',
  [int]$MaxAgeHours = 26
)
$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot 'backup-lib.ps1')

$log = Join-Path $BackupDir 'verify.log'
$problems = @()
$par = $null
$copied = @()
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

  $dump = Join-Path $folder.FullName "fieldops-$stamp.dmp"
  if (Test-Path $dump) {
    $password = Get-BackupSecret 'backup-db' 'FIELDOPS_DB_PASSWORD'
    if (-not $password) { throw 'No database password saved for the backup account.' }
    # Data Pump reads only from its directory object, so the dump is copied there for the test.
    $verifyName = "verify-$stamp"
    Copy-Item $dump (Join-Path $DumpDir "$verifyName.dmp") -Force
    $copied += (Join-Path $DumpDir "$verifyName.dmp")
    $par = Join-Path $env:TEMP "fieldops-impdp-$stamp.par"
    @"
userid=$Schema/"$password"@$ConnectString
directory=$DirectoryObject
dumpfile=$verifyName.dmp
logfile=$verifyName.log
sqlfile=$verifyName.sql
"@ | Out-File -Encoding ascii $par
    $console = Join-Path $BackupDir 'verify-impdp-console.txt'
    $exit = Invoke-Native -OutFile $console { impdp "parfile=$par" }
    Remove-Item $par -Force -ErrorAction SilentlyContinue
    $par = $null
    $copied += (Join-Path $DumpDir "$verifyName.log"), (Join-Path $DumpDir "$verifyName.sql")

    $impLog = Join-Path $DumpDir "$verifyName.log"
    $impText = if (Test-Path $impLog) { Get-Content $impLog -Raw } else { '' }
    if ($exit -ne 0 -or $impText -notmatch 'successfully completed' -or $impText -match 'ORA-\d+') {
      $oraError = ([regex]::Match($impText, 'ORA-\d+[^\r\n]*')).Value
      if (-not $oraError) { $oraError = Get-OracleError $console }
      $problems += "Oracle could not read the dump back (exit code $exit) $oraError (output: $console)"
    } else {
      $sql = Get-Content (Join-Path $DumpDir "$verifyName.sql") -Raw
      $tablesInDump = ([regex]::Matches($sql, 'CREATE TABLE ')).Count
      $expText = Get-Content (Join-Path $folder.FullName "fieldops-$stamp.log") -Raw
      $tablesExported = ([regex]::Matches($expText, '\. \. exported ')).Count
      if ($tablesExported -gt 0 -and $tablesInDump -lt $tablesExported) {
        $problems += "the dump holds $tablesInDump tables but the export listed $tablesExported"
      } else {
        Write-BackupLog $log "Dump read back by Oracle: $tablesInDump tables"
      }
    }
  } else {
    $problems += 'the dump file is missing'
  }

  if ($OffsiteDir) {
    $archive = Join-Path $OffsiteDir "fieldops-$stamp.7z"
    $copy = Join-Path $OffsiteDir $stamp
    if (Test-Path $archive) {
      $passphrase = Get-BackupSecret 'backup-archive'
      $sevenZip = @("$env:ProgramFiles\7-Zip\7z.exe", "${env:ProgramFiles(x86)}\7-Zip\7z.exe") | Where-Object { $_ -and (Test-Path $_) } | Select-Object -First 1
      if (-not $passphrase -or -not $sevenZip) { $problems += 'cannot test the encrypted copy: 7-Zip or the passphrase is missing' }
      else {
        if ((Invoke-Native { & $sevenZip t "-p$passphrase" $archive }) -ne 0) { $problems += "the encrypted copy $archive is damaged" }
      }
    } elseif (Test-Path $copy) {
      $problems += Test-Checksums $copy | ForEach-Object { "second copy: $_" }
    } else {
      $problems += "no second copy of $stamp in $OffsiteDir"
    }
  }

  if ($problems) { throw ($problems -join '; ') }
  Write-BackupLog $log "Backup $stamp is intact and restorable"
  Write-BackupEvent "FieldOps backup $stamp verified: intact and restorable." 'Information' 1010
} catch {
  $message = "Backup check FAILED: $(Format-BackupError $_)"
  Write-BackupLog $log $message
  Write-BackupEvent $message 'Error' 1011
  exit 1
} finally {
  if ($par -and (Test-Path $par)) { Remove-Item $par -Force -ErrorAction SilentlyContinue }
  foreach ($f in $copied) { Remove-Item $f -Force -ErrorAction SilentlyContinue }
}
