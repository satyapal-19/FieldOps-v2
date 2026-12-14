# Sets up FieldOps backups on the server (run once, as Administrator, in PowerShell):
#
#   .\install-backup-tasks.ps1 -SaveSecrets -OffsiteDir \\nas\fieldops-backups
#   .\install-backup-tasks.ps1 -Database oracle -SaveSecrets -OffsiteDir \\nas\fieldops-backups
#
#   - saves the database password (and, optionally, a passphrase that encrypts the second copy)
#     with Windows DPAPI for this machine in C:\fieldops\secrets, readable only by SYSTEM and
#     Administrators;
#   - creates the backup folders and limits them to SYSTEM and Administrators;
#   - registers the event log source FieldOps-Backup;
#   - schedules "FieldOps backup" every night at -BackupTime and "FieldOps backup check"
#     every Sunday at -VerifyTime, both running as SYSTEM.
# PostgreSQL needs nothing else. For Oracle, a DBA must create the directory object once (the
# script prints the SQL).
# For a network share as -OffsiteDir, give the server's computer account (DOMAIN\SERVER$)
# write access to it, because the tasks run as SYSTEM.
#Requires -RunAsAdministrator
param(
  [ValidateSet('postgres', 'oracle')][string]$Database = 'postgres',
  [string]$BackupDir = 'D:\fieldops-backups',
  # PostgreSQL: where the database is. -PgBin is only needed if PostgreSQL is not in Program Files.
  [string]$DbHost = 'localhost',
  [int]$DbPort = 5432,
  [string]$DbName = 'fieldops',
  [string]$DbUser = 'fieldops_app',
  [string]$PgBin = '',
  # Oracle: the Data Pump folder, its directory object, and the schema.
  [string]$DumpDir = 'D:\fieldops-backups\dumps',
  [string]$DirectoryObject = 'FIELDOPS_BACKUP',
  [string]$Schema = 'FIELDOPS_APP',
  [string]$ConnectString = 'localhost:1521/FIELDOPS',
  [string]$AppRoot = 'C:\fieldops',
  [string]$OffsiteDir = '',
  # After the app's own nightly jobs (roll-up 01:30, purge 02:30 IST).
  [string]$BackupTime = '03:15',
  [string]$VerifyTime = '05:00',
  [switch]$SaveSecrets
)
$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot 'backup-lib.ps1')

function Set-AdminOnlyAcl([string]$Path) {
  # Remove inherited rights; only SYSTEM and Administrators keep full control.
  $code = Invoke-Native { icacls $Path /inheritance:r /grant:r '*S-1-5-18:(OI)(CI)F' '*S-1-5-32-544:(OI)(CI)F' }
  if ($code -ne 0) { throw "icacls failed on $Path (exit code $code)" }
}

$oracle = $Database -eq 'oracle'
if (-not $oracle) { Get-PgTool 'pg_dump' $PgBin | Out-Null; Get-PgTool 'pg_restore' $PgBin | Out-Null }  # stop now if they are missing

$folders = @($BackupDir, $script:SecretsDir)
if ($oracle) { $folders += $DumpDir }
foreach ($dir in $folders) {
  New-Item -ItemType Directory -Force $dir | Out-Null
}
Set-AdminOnlyAcl $BackupDir
Set-AdminOnlyAcl $script:SecretsDir
# The Oracle service account must write dumps into the directory object's folder.
$oracleService = if ($oracle) { Get-CimInstance Win32_Service -Filter "Name LIKE 'OracleService%'" | Select-Object -First 1 }
if ($oracleService -and $oracleService.StartName -and $oracleService.StartName -ne 'LocalSystem') {
  Invoke-Native { icacls $DumpDir /grant "$($oracleService.StartName):(OI)(CI)M" } | Out-Null
}

if ($SaveSecrets) {
  Save-BackupSecret 'backup-db' (Read-Host "Password of the database account $(if ($oracle) { $Schema } else { $DbUser })" -AsSecureString)
  $archive = Read-Host 'Passphrase to encrypt the second copy with 7-Zip (Enter to skip)' -AsSecureString
  if ($archive.Length -gt 0) {
    Save-BackupSecret 'backup-archive' $archive
    Write-Warning 'Write the archive passphrase down and keep it in a safe place away from the server: without it the encrypted copies cannot be opened.'
  }
  Write-Output "Secrets saved in $($script:SecretsDir)"
}

if (-not [System.Diagnostics.EventLog]::SourceExists($script:EventSource)) {
  New-EventLog -LogName Application -Source $script:EventSource
}

$common = "-BackupDir `"$BackupDir`""
if ($OffsiteDir) { $common += " -OffsiteDir `"$OffsiteDir`"" }
if ($oracle) {
  $common += " -DumpDir `"$DumpDir`" -DirectoryObject $DirectoryObject -Schema $Schema -ConnectString `"$ConnectString`""
  $backupArgs = $common
} else {
  if ($PgBin) { $common += " -PgBin `"$($PgBin.TrimEnd('\'))`"" }
  # The check reads the dump only, so it needs no connection.
  $backupArgs = "$common -DbHost $DbHost -DbPort $DbPort -DbName $DbName -DbUser $DbUser"
}
$principal = New-ScheduledTaskPrincipal -UserId 'SYSTEM' -LogonType ServiceAccount -RunLevel Highest
$settings = New-ScheduledTaskSettingsSet -StartWhenAvailable -DontStopIfGoingOnBatteries -AllowStartIfOnBatteries `
  -ExecutionTimeLimit (New-TimeSpan -Hours 4) -RestartCount 2 -RestartInterval (New-TimeSpan -Minutes 30) -MultipleInstances IgnoreNew

$backupAction = New-ScheduledTaskAction -Execute 'powershell.exe' -WorkingDirectory $PSScriptRoot `
  -Argument "-NoProfile -ExecutionPolicy Bypass -File `"$PSScriptRoot\backup-$Database.ps1`" $backupArgs -AppRoot `"$AppRoot`""
Register-ScheduledTask -TaskName 'FieldOps backup' -Action $backupAction -Principal $principal -Settings $settings -Force `
  -Trigger (New-ScheduledTaskTrigger -Daily -At $BackupTime) -Description 'Nightly FieldOps database and uploads backup' | Out-Null

$verifyAction = New-ScheduledTaskAction -Execute 'powershell.exe' -WorkingDirectory $PSScriptRoot `
  -Argument "-NoProfile -ExecutionPolicy Bypass -File `"$PSScriptRoot\verify-$Database.ps1`" $common"
Register-ScheduledTask -TaskName 'FieldOps backup check' -Action $verifyAction -Principal $principal -Settings $settings -Force `
  -Trigger (New-ScheduledTaskTrigger -Weekly -DaysOfWeek Sunday -At $VerifyTime) -Description 'Weekly check that the newest FieldOps backup is intact and restorable' | Out-Null

Write-Output "Scheduled 'FieldOps backup' daily at $BackupTime and 'FieldOps backup check' on Sundays at $VerifyTime (as SYSTEM)."
if (-not $OffsiteDir) { Write-Warning 'No -OffsiteDir: backups stay on this server only. Add a second disk or network share.' }
if ($oracle) {
  Write-Output ''
  Write-Output 'A DBA runs this once in SQL*Plus (as SYSTEM):'
  Write-Output "  CREATE OR REPLACE DIRECTORY $DirectoryObject AS '$DumpDir';"
  Write-Output "  GRANT READ, WRITE ON DIRECTORY $DirectoryObject TO $Schema;"
}
Write-Output ''
Write-Output "Test now:  Start-ScheduledTask 'FieldOps backup'   then read $BackupDir\backup.log"
