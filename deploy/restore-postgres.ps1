# Restores a FieldOps PostgreSQL backup (run by hand, as an administrator; see the administrator manual).
#
# Safe by default: the dump goes into an empty database you name (-TargetDatabase), so the live
# data is untouched until you switch the API over (DB_NAME in .env.production) or copy rows
# back. The postgres superuser creates it first:
#   CREATE DATABASE fieldops_restore OWNER fieldops_app ENCODING 'UTF8' TEMPLATE template0;
# Replacing a database that already has tables needs -ReplaceExisting, after stopping the API.
# The restore is one transaction: if anything fails, the target is left as it was.
#
#   .\restore-postgres.ps1 -Backup 20261213-0315 -TargetDatabase fieldops_restore
#   .\restore-postgres.ps1 -Backup 20261213-0315 -TargetDatabase fieldops_restore -RestoreUploads
param(
  [Parameter(Mandatory = $true)][string]$Backup,
  [Parameter(Mandatory = $true)][string]$TargetDatabase,
  [string]$BackupDir = 'D:\fieldops-backups',
  [string]$DbHost = 'localhost',
  [int]$DbPort = 5432,
  # The account that owns the target database; it will own every restored table.
  [string]$DbUser = 'fieldops_app',
  # For a scripted restore: the name of an environment variable holding the password.
  # Without it the saved backup password is used, or the script asks.
  [string]$PasswordEnv = '',
  [string]$PgBin = '',
  [string]$AppRoot = 'C:\fieldops',
  [switch]$ReplaceExisting,
  # With -ReplaceExisting, skip the typed confirmation (scripted drills only; never on the live database).
  [switch]$Force,
  [switch]$RestoreUploads
)
$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot 'backup-lib.ps1')

$folder = if (Test-Path $Backup) { Get-Item $Backup } else { Get-Item (Join-Path $BackupDir $Backup) }
$stamp = $folder.Name
$log = Join-Path $BackupDir 'restore.log'

Write-BackupLog $log "Restore of $stamp into $TargetDatabase on ${DbHost}:$DbPort requested by $env:USERNAME"
try {
  $problems = Test-Checksums $folder.FullName
  if ($problems) { throw "The backup is not intact, refusing to restore: $($problems -join '; ')" }
  Write-BackupLog $log 'Checksums match'

  $pgRestore = Get-PgTool 'pg_restore' $PgBin
  $psql = Get-PgTool 'psql' $PgBin
  if ($PasswordEnv) {
    $password = [Environment]::GetEnvironmentVariable($PasswordEnv)
    if (-not $password) { throw "Environment variable $PasswordEnv is empty." }
  } else {
    $password = Get-BackupSecret 'backup-db' 'FIELDOPS_DB_PASSWORD'
    if (-not $password) {
      $password = [System.Net.NetworkCredential]::new('', (Read-Host "Password for $DbUser" -AsSecureString)).Password
    }
  }
  $env:PGPASSWORD = $password
  $connection = @("--host=$DbHost", "--port=$DbPort", "--username=$DbUser", '--no-password', "--dbname=$TargetDatabase")

  $console = Join-Path $BackupDir "restore-$stamp-console.txt"
  $query = "select 'TABLES=' || count(*) from pg_tables where schemaname = 'public'"
  $exit = Invoke-Native -OutFile $console { & $psql @connection --no-psqlrc --tuples-only --no-align "--command=$query" }
  $found = [regex]::Match("$(Get-Content $console -Raw)", 'TABLES=(\d+)')
  if ($exit -ne 0 -or -not $found.Success) { throw "Cannot open $TargetDatabase (exit code $exit) $(Get-PostgresError $console). Create it first; see the top of this script." }
  $existing = [int]$found.Groups[1].Value

  $options = @('--no-owner', '--no-privileges', '--exit-on-error', '--single-transaction')
  if ($existing -gt 0) {
    if (-not $ReplaceExisting) { throw "$TargetDatabase already has $existing tables. Restore into an empty database, or stop the API and pass -ReplaceExisting." }
    if (-not $Force) {
      Write-Warning "Every FieldOps table in $TargetDatabase will be REPLACED with the backup of $stamp. Stop the API first."
      if ((Read-Host "Type the database name ($TargetDatabase) to continue") -ne $TargetDatabase) { throw 'Cancelled.' }
    }
    $options += '--clean', '--if-exists'
  }

  $dump = Join-Path $folder.FullName "fieldops-$stamp.dump"
  $exit = Invoke-Native -Show -OutFile $console { & $pgRestore @connection @options $dump }
  if ($exit -ne 0) { throw "pg_restore ended with exit code $exit $(Get-PostgresError $console). Nothing was changed. Full output: $console" }
  # The query planner has no statistics for freshly loaded tables until they are analysed.
  $exit = Invoke-Native -OutFile $console { & $psql @connection --no-psqlrc '--command=ANALYZE' }
  if ($exit -ne 0) { Write-BackupLog $log 'WARNING: ANALYZE failed; run it by hand, or the first queries may be slow.' }
  Write-BackupLog $log "Database restored into $TargetDatabase"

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
  Write-BackupEvent "FieldOps backup $stamp restored into $TargetDatabase by $env:USERNAME." 'Warning' 1020
} catch {
  $message = "Restore of $stamp into $TargetDatabase FAILED: $(Format-BackupError $_)"
  Write-BackupLog $log $message
  Write-BackupEvent $message 'Error' 1021
  exit 1
} finally {
  $env:PGPASSWORD = $null
}
