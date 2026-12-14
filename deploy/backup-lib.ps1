# Shared helpers for the FieldOps backup, verify and restore scripts. Dot-source it:
#   . (Join-Path $PSScriptRoot 'backup-lib.ps1')
# Windows PowerShell 5.1 on Windows Server 2012 R2 or later; no modules beyond the built-in ones.

$script:EventSource = 'FieldOps-Backup'
$script:SecretsDir = 'C:\fieldops\secrets'  # secret-scan: allow (a folder path, not a secret)

function Write-BackupLog([string]$LogFile, [string]$Message) {
  $line = '{0}  {1}' -f (Get-Date -Format 'yyyy-MM-dd HH:mm:ss'), $Message
  Write-Output $line
  if ($LogFile) { Add-Content -Path $LogFile -Value $line -Encoding UTF8 }
}

# Writes to the Windows Application log, so the server's monitoring (or a scheduled
# "on event" task that emails the administrator) sees failures. Silent if the source
# was never registered (install-backup-tasks.ps1 registers it as administrator).
function Write-BackupEvent([string]$Message, [ValidateSet('Information', 'Warning', 'Error')][string]$Type = 'Information', [int]$Id = 1000) {
  try {
    if ([System.Diagnostics.EventLog]::SourceExists($script:EventSource)) {
      Write-EventLog -LogName Application -Source $script:EventSource -EntryType $Type -EventId $Id -Message $Message
    }
  } catch { }
}

Add-Type -AssemblyName System.Security

# Secrets saved by install-backup-tasks.ps1 -SaveSecrets: encrypted with Windows DPAPI for
# this machine (useless if copied elsewhere) in a folder only SYSTEM and Administrators can open.
function Save-BackupSecret([string]$Name, [System.Security.SecureString]$Value) {
  New-Item -ItemType Directory -Force $script:SecretsDir | Out-Null
  $plain = [System.Net.NetworkCredential]::new('', $Value).Password
  $bytes = [System.Text.Encoding]::UTF8.GetBytes($plain)
  $protected = [System.Security.Cryptography.ProtectedData]::Protect($bytes, $null, 'LocalMachine')
  [System.IO.File]::WriteAllBytes((Join-Path $script:SecretsDir "$Name.bin"), $protected)
}

# Returns the saved secret, or the environment variable $EnvFallback (older installs), or $null.
function Get-BackupSecret([string]$Name, [string]$EnvFallback) {
  $file = Join-Path $script:SecretsDir "$Name.bin"
  if (Test-Path $file) {
    $bytes = [System.Security.Cryptography.ProtectedData]::Unprotect([System.IO.File]::ReadAllBytes($file), $null, 'LocalMachine')
    return [System.Text.Encoding]::UTF8.GetString($bytes)
  }
  if ($EnvFallback) {
    $value = [Environment]::GetEnvironmentVariable($EnvFallback)
    if ($value) { return $value }
  }
  return $null
}

# One line of a native tool's output as text. A blank stderr line arrives as an error record
# without a message, which would otherwise print as its type name.
function Get-NativeText($Item) {
  if ($Item -is [System.Management.Automation.ErrorRecord]) { return [string]$Item.TargetObject }
  return [string]$Item
}

# Runs a native tool (expdp, impdp, 7z, robocopy, icacls) and returns its exit code.
# Windows PowerShell 5.1 turns any stderr line of a native command into an error record, and
# under $ErrorActionPreference = 'Stop' that aborts the script. Data Pump writes its banner to
# stderr, so the scripts would fail with an empty message before the export even starts. Here the
# preference is 'Continue' for the call only; the exit code and the tool's log decide success.
# -Show keeps the tool's output on the console (restore, run by hand); -OutFile saves it (so an
# ORA- error is still visible when Data Pump writes no log); with neither it is discarded.
function Invoke-Native([scriptblock]$Command, [switch]$Show, [string]$OutFile) {
  $previous = $ErrorActionPreference
  $ErrorActionPreference = 'Continue'
  try {
    if ($Show) {
      $lines = & $Command 2>&1 | ForEach-Object { $text = Get-NativeText $_; Write-Host $text; $text }
      $code = $LASTEXITCODE
      if ($OutFile) { $lines | Out-File -FilePath $OutFile -Encoding utf8 }
      return $code
    }
    if ($OutFile) { & $Command 2>&1 | ForEach-Object { Get-NativeText $_ } | Out-File -FilePath $OutFile -Encoding utf8 }
    else { & $Command *> $null }
    return $LASTEXITCODE
  } finally {
    $ErrorActionPreference = $previous
  }
}

# The text of a caught error, never empty (some errors carry no message).
function Format-BackupError($ErrorRecord) {
  $message = $ErrorRecord.Exception.Message
  if (-not $message -or -not $message.Trim()) { $message = "$($ErrorRecord.Exception.GetType().Name) with no message" }
  $where = $ErrorRecord.InvocationInfo.ScriptLineNumber
  if ($where) { $message += " (line $where)" }
  return $message
}

# The first ORA- (or other Oracle) error line in a file, or ''.
function Get-OracleError([string]$Path) {
  if (-not $Path -or -not (Test-Path $Path)) { return '' }
  return ([regex]::Match("$(Get-Content $Path -Raw)", '(ORA|UDE|UDI|LRM)-\d+[^\r\n]*')).Value
}

function Get-FileSha256([string]$Path) {
  return (Get-FileHash -Algorithm SHA256 -Path $Path).Hash.ToLowerInvariant()
}

# SHA256SUMS.txt in the backup folder: "<hash>  <relative path>" per file (sha256sum format,
# so it can also be checked on Linux with `sha256sum -c`).
function Write-Checksums([string]$Folder) {
  $sums = Join-Path $Folder 'SHA256SUMS.txt'
  $lines = Get-ChildItem -Path $Folder -File -Recurse |
    Where-Object { $_.Name -ne 'SHA256SUMS.txt' } |
    Sort-Object FullName |
    ForEach-Object {
      $relative = $_.FullName.Substring($Folder.TrimEnd('\').Length + 1).Replace('\', '/')
      '{0}  {1}' -f (Get-FileSha256 $_.FullName), $relative
    }
  Set-Content -Path $sums -Value $lines -Encoding ASCII
  return $sums
}

# Re-hashes every file listed in SHA256SUMS.txt. Returns the list of problems (empty = intact).
function Test-Checksums([string]$Folder) {
  $sums = Join-Path $Folder 'SHA256SUMS.txt'
  if (-not (Test-Path $sums)) { return @("SHA256SUMS.txt is missing in $Folder") }
  $problems = @()
  foreach ($line in Get-Content $sums) {
    if (-not $line.Trim()) { continue }
    $hash, $relative = $line -split '  ', 2
    $file = Join-Path $Folder ($relative.Replace('/', '\'))
    if (-not (Test-Path $file)) { $problems += "missing: $relative"; continue }
    if ((Get-FileSha256 $file) -ne $hash) { $problems += "changed or damaged: $relative" }
  }
  return $problems
}

# Dumps and logs of interrupted runs, which no finished run ever moved out of the directory
# object's folder. Other tools may use that folder (DATA_PUMP_DIR), so only names these scripts
# write are matched, and only once older than a day (an export may still be running inside Oracle).
function Get-OrphanDumps([string]$DumpDir) {
  if (-not (Test-Path $DumpDir)) { return @() }
  return Get-ChildItem -Path $DumpDir -File |
    Where-Object { $_.Name -match '^(fieldops|verify|restore)-\d{8}-\d{4}\.(dmp|log|sql)$' -and $_.LastWriteTime -lt (Get-Date).AddDays(-1) }
}

# Only folders this script made (named yyyyMMdd-HHmm) are ever considered for deletion.
function Get-BackupFolders([string]$BackupDir) {
  if (-not (Test-Path $BackupDir)) { return @() }
  return Get-ChildItem -Path $BackupDir -Directory |
    Where-Object { $_.Name -match '^\d{8}-\d{4}$' } |
    Sort-Object Name -Descending
}

# Grandfather-father-son retention: the newest $Daily backups, the newest backup of each of
# the last $Weekly weeks and of each of the last $Monthly months. Returns the folders to delete.
# A backup without a valid checksum file (a failed run) is never what keeps a week or month.
function Select-ExpiredBackups([System.IO.DirectoryInfo[]]$Folders, [int]$Daily, [int]$Weekly, [int]$Monthly) {
  $keep = @{}
  $complete = $Folders | Where-Object { Test-Path (Join-Path $_.FullName 'SHA256SUMS.txt') }
  $complete | Select-Object -First $Daily | ForEach-Object { $keep[$_.Name] = $true }
  $culture = [System.Globalization.CultureInfo]::InvariantCulture
  $weeks = @{}; $months = @{}
  foreach ($f in $complete) {
    $date = [datetime]::ParseExact($f.Name.Substring(0, 8), 'yyyyMMdd', $culture)
    $week = '{0}-{1}' -f $date.Year, $culture.Calendar.GetWeekOfYear($date, 'FirstFourDayWeek', 'Monday')
    $month = $date.ToString('yyyy-MM')
    if (-not $weeks.ContainsKey($week) -and $weeks.Count -lt $Weekly) { $weeks[$week] = $true; $keep[$f.Name] = $true }
    if (-not $months.ContainsKey($month) -and $months.Count -lt $Monthly) { $months[$month] = $true; $keep[$f.Name] = $true }
  }
  # Incomplete folders older than a day are leftovers of failed runs.
  return $Folders | Where-Object { -not $keep.ContainsKey($_.Name) -and $_.LastWriteTime -lt (Get-Date).AddDays(-1) }
}

# The part of a backup that is the same for every database, after the dump is in
# $BackupDir\$Stamp: uploads, manifest, checksums, second copy, retention, disk check and events.
# Throws on any problem; the calling script logs it.
function Complete-Backup {
  param(
    [Parameter(Mandatory = $true)][string]$Stamp,
    [Parameter(Mandatory = $true)][datetime]$Started,
    # Extra manifest fields about the database.
    [System.Collections.IDictionary]$Details = @{},
    [Parameter(Mandatory = $true)][string]$BackupDir,
    [string]$AppRoot,
    [string]$OffsiteDir,
    [string]$LogFile,
    [int]$KeepDaily = 14,
    [int]$KeepWeekly = 8,
    [int]$KeepMonthly = 12
  )
  $log = $LogFile
  $target = Join-Path $BackupDir $Stamp

  # Photos and voice notes (face models and the map tile pack can be reinstalled, so they are left out).
  $uploads = Join-Path $AppRoot 'backend\storage\uploads'
  if (Test-Path $uploads) {
    Compress-Archive -Path (Join-Path $uploads '*') -DestinationPath (Join-Path $target 'uploads.zip') -CompressionLevel Optimal
  }

  $version = ''
  $packageJson = Join-Path $AppRoot 'backend\package.json'
  if (Test-Path $packageJson) { $version = (Get-Content $packageJson -Raw | ConvertFrom-Json).version }
  $manifest = [ordered]@{ backup = $stamp; appVersion = $version; consistentAt = $Started.ToUniversalTime().ToString('o') }
  foreach ($key in $Details.Keys) { $manifest[$key] = $Details[$key] }
  $manifest['host'] = $env:COMPUTERNAME
  $manifest['exportSeconds'] = [int]((Get-Date) - $Started).TotalSeconds
  $manifest | ConvertTo-Json | Set-Content -Path (Join-Path $target 'manifest.json') -Encoding UTF8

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

  $drive = (Get-Item $BackupDir).PSDrive
  if ($drive -and $drive.Free -lt 3 * $sizeMb * 1MB) {
    Write-BackupLog $log "WARNING: only $([math]::Round($drive.Free / 1GB, 1)) GB free on the backup disk."
    Write-BackupEvent "FieldOps backup disk is nearly full ($([math]::Round($drive.Free / 1GB, 1)) GB free)." 'Warning' 1002
  }

  Set-Content -Path (Join-Path $BackupDir 'last-success.txt') -Value "$stamp $sizeMb MB" -Encoding ASCII
  Write-BackupLog $log "Backup $stamp finished"
  Write-BackupEvent "FieldOps backup $stamp finished ($sizeMb MB)." 'Information' 1000
}

# Checks the second copy of one backup. Returns the list of problems (empty = intact).
function Test-SecondCopy([string]$OffsiteDir, [string]$Stamp) {
  $problems = @()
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
  return $problems
}

# Full path of a PostgreSQL tool (pg_dump, pg_restore, psql): from -PgBin, else the newest version
# installed under Program Files (pg_dump must not be older than the server), else PATH.
function Get-PgTool([string]$Name, [string]$PgBin) {
  if ($PgBin) {
    $tool = Join-Path $PgBin "$Name.exe"
    if (Test-Path $tool) { return $tool }
    throw "$tool not found. Pass -PgBin as the bin folder of PostgreSQL."
  }
  $installed = Get-ChildItem "$env:ProgramFiles\PostgreSQL" -Directory -ErrorAction SilentlyContinue |
    Where-Object { $_.Name -match '^\d+$' -and (Test-Path (Join-Path $_.FullName "bin\$Name.exe")) } |
    Sort-Object { [int]$_.Name } -Descending | Select-Object -First 1
  if ($installed) { return Join-Path $installed.FullName "bin\$Name.exe" }
  $command = Get-Command "$Name.exe" -ErrorAction SilentlyContinue | Select-Object -First 1
  if ($command) { return $command.Source }
  throw "$Name.exe not found. Install the PostgreSQL command line tools or pass -PgBin."
}

# The first error line of a PostgreSQL tool's output, or ''.
function Get-PostgresError([string]$Path) {
  if (-not $Path -or -not (Test-Path $Path)) { return '' }
  return ([regex]::Match("$(Get-Content $Path -Raw)", '(?m)^.*\b(error|FATAL|ERROR):[^\r\n]*')).Value
}

# Number of tables whose rows are in a pg_dump custom-format file.
function Get-DumpTableCount([string]$PgRestore, [string]$Dump, [string]$ListFile) {
  $code = Invoke-Native -OutFile $ListFile { & $PgRestore --list $Dump }
  if ($code -ne 0) { throw "pg_restore cannot list $Dump (exit code $code) $(Get-PostgresError $ListFile)" }
  return @(Get-Content $ListFile | Where-Object { $_ -match '^\d+; \d+ \d+ TABLE DATA ' }).Count
}
