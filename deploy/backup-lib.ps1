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
