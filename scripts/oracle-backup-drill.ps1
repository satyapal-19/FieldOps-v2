# FieldOps Oracle backup and restore drill on a developer PC with Oracle XE (run in PowerShell):
#
#   powershell -ExecutionPolicy Bypass -File scripts\oracle-backup-drill.ps1
#   powershell -ExecutionPolicy Bypass -File scripts\oracle-backup-drill.ps1 -Cleanup   # remove everything it made
#
# No Oracle password is needed: setup uses "/ as sysdba", which works for Windows accounts in the
# ORA_DBA group (the account that installed Oracle XE is). The app schema's password is read
# from backend\.env.oracle (ORACLE_LOCAL_PASSWORD). Two drill accounts get random passwords
# that live only while this script runs.
#
# Steps: 1 setup (directory object, empty restore schema, drill import account)
#        2 deploy\backup-oracle.ps1 with a second copy in -OffsiteDir
#        3 deploy\verify-backup.ps1
#        4 deploy\restore-oracle.ps1 into FIELDOPS_RESTORE (live schema untouched)
#        5 row counts per table, source vs restored copy
#        6 the API started on the restored copy answers /health and /ready
# The report is written to <DrillDir>\drill-report.txt.
param(
  [string]$DrillDir = 'D:\fieldops-drill',
  [string]$Pdb = 'XEPDB1',
  [string]$Schema = 'FIELDOPS_TEST',
  [string]$RestoreSchema = 'FIELDOPS_RESTORE',
  [string]$DrillDba = 'FIELDOPS_DRILL_DBA',
  [int]$ApiPort = 3199,
  # Folder the Oracle directory object points to. Empty = the PDB's own DATA_PUMP_DIR folder,
  # which the database can always write (a folder elsewhere failed with ORA-29283 on XE 21c).
  [string]$DumpDir = '',
  [switch]$Cleanup
)
$ErrorActionPreference = 'Stop'
$root = Split-Path $PSScriptRoot -Parent
$deploy = Join-Path $root 'deploy'
$backend = Join-Path $root 'backend'
$connect = "localhost:1521/$Pdb"
$dumpDir = $DumpDir
$backupDir = Join-Path $DrillDir 'backups'
$offsiteDir = Join-Path $DrillDir 'offsite'
$report = Join-Path $DrillDir 'drill-report.txt'
$results = New-Object System.Collections.Generic.List[string]

function Step([string]$Text) { Write-Host ''; Write-Host "== $Text" -ForegroundColor Cyan }
function Note([string]$Text, [string]$Color = 'Gray') { Write-Host $Text -ForegroundColor $Color; $results.Add($Text) }

# Runs SQL as SYSDBA inside the PDB. Statements after "-- stop on error" abort the run on failure.
function Invoke-SysDba([string]$Sql) {
  $file = Join-Path $env:TEMP ("fieldops-drill-{0}.sql" -f [guid]::NewGuid().ToString('N'))
  try {
    @"
set feedback on heading off pagesize 0 linesize 200
alter session set container = $Pdb;
$Sql
exit
"@ | Out-File -Encoding ascii $file
    $out = & sqlplus -S -L '/ as sysdba' "@$file" 2>&1
    $code = $LASTEXITCODE
  } finally {
    Remove-Item $file -Force -ErrorAction SilentlyContinue
  }
  $out | ForEach-Object { Write-Host "   $_" }
  if ($code -ne 0) { throw "SQL*Plus as SYSDBA failed (exit code $code). Is this Windows account in the ORA_DBA group?" }
  return $out
}

function New-DrillPassword { 'Dr' + [guid]::NewGuid().ToString('N').Substring(0, 24) }

function Remove-DrillObjects {
  Invoke-SysDba @"
whenever sqlerror continue
drop user $RestoreSchema cascade;
drop user $DrillDba cascade;
drop directory fieldops_backup;
"@ | Out-Null
}

if (-not (Get-Command sqlplus -ErrorAction SilentlyContinue)) { throw 'sqlplus is not on PATH: is Oracle XE installed on this PC?' }
if (-not (Get-Command expdp -ErrorAction SilentlyContinue)) { throw 'expdp is not on PATH.' }

if ($Cleanup) {
  Step 'Removing the drill accounts, directory object and folders'
  Remove-DrillObjects
  Get-ChildItem (Join-Path $backend 'storage') -Directory -Filter 'uploads-restored-*' -ErrorAction SilentlyContinue | Remove-Item -Recurse -Force
  if (Test-Path $DrillDir) { Remove-Item $DrillDir -Recurse -Force }
  Write-Host 'Done. The FieldOps test schema itself was not touched.' -ForegroundColor Green
  exit 0
}

# The app schema password, from the git-ignored backend\.env.oracle.
$envFile = Join-Path $backend '.env.oracle'
$appPassword = $null
if (Test-Path $envFile) {
  $line = Get-Content $envFile | Where-Object { $_ -match '^ORACLE_LOCAL_PASSWORD=' } | Select-Object -First 1
  if ($line) { $appPassword = $line.Substring('ORACLE_LOCAL_PASSWORD='.Length).Trim().Trim('"') } # secret-scan: allow (reads the value from .env.oracle, holds none)
}
if (-not $appPassword) { throw "ORACLE_LOCAL_PASSWORD not found in $envFile" }
$restorePassword = New-DrillPassword
$dbaPassword = New-DrillPassword
$api = $null
$dbaCreated = $false

try {
  Step "1/6 Oracle state and drill setup ($Pdb)"
  Invoke-SysDba @"
select 'Oracle: ' || banner_full from v`$version where rownum = 1;
select 'PDB ' || name || ' is ' || open_mode from v`$pdbs where name = upper('$Pdb');
select 'App schema ' || username || ' is ' || account_status from dba_users where username = upper('$Schema');
select 'Tables in app schema: ' || count(*) from dba_tables where owner = upper('$Schema');
select 'DPDIR=' || directory_path from dba_directories where directory_name = 'DATA_PUMP_DIR';
"@ | Select-String '^\s*DPDIR=(.+)$' | ForEach-Object { $dataPumpDir = $_.Matches[0].Groups[1].Value.Trim() }
  if (-not $dumpDir) {
    if (-not $dataPumpDir) { throw 'Could not read the DATA_PUMP_DIR path; pass -DumpDir.' }
    $dumpDir = $dataPumpDir.TrimEnd('\')
  }
  Note "Dump folder (directory object FIELDOPS_BACKUP): $dumpDir"
  # Closing an earlier drill does not stop its export inside Oracle; let it finish first, or
  # its job tables end up in this backup.
  for ($i = 0; ; $i++) {
    $jobs = Invoke-SysDba "select 'DPJOBS=' || count(*) from dba_datapump_jobs where owner_name = upper('$Schema') and state in ('EXECUTING', 'DEFINING', 'COMPLETING');" | Select-String 'DPJOBS=(\d+)' | ForEach-Object { [int]$_.Matches[0].Groups[1].Value }
    if (-not $jobs) { break }
    if ($i -ge 40) { throw 'An earlier Data Pump export is still running after 10 minutes.' }
    Write-Host "Waiting for $jobs earlier export(s) still running inside Oracle..." -ForegroundColor Yellow
    Start-Sleep -Seconds 15
  }
  New-Item -ItemType Directory -Force $dumpDir, $backupDir, $offsiteDir | Out-Null
  Remove-DrillObjects
  Invoke-SysDba @"
whenever sqlerror exit failure
create directory fieldops_backup as '$dumpDir';
grant read, write on directory fieldops_backup to $Schema;
create user $RestoreSchema identified by "$restorePassword" default tablespace users quota unlimited on users;
grant create session, create table, create sequence, create view to $RestoreSchema;
create user $DrillDba identified by "$dbaPassword" default tablespace users quota unlimited on users;
grant dba to $DrillDba;
grant read, write on directory fieldops_backup to $DrillDba;
"@ | Out-Null
  $dbaCreated = $true
  Note 'Setup: directory object, empty restore schema and drill import account created' 'Green'

  $common = @('-BackupDir', $backupDir, '-DumpDir', $dumpDir, '-DirectoryObject', 'FIELDOPS_BACKUP', '-ConnectString', $connect)
  $env:FIELDOPS_DB_PASSWORD = $appPassword

  Step '2/6 Backup (deploy\backup-oracle.ps1, with a second copy)'
  Write-Host 'The export prints nothing for 2 to 5 minutes. That is normal: do not stop it.' -ForegroundColor Yellow
  & powershell -NoProfile -ExecutionPolicy Bypass -File (Join-Path $deploy 'backup-oracle.ps1') @common -Schema $Schema -AppRoot $root -OffsiteDir $offsiteDir
  if ($LASTEXITCODE -ne 0) { throw "backup-oracle.ps1 failed (exit code $LASTEXITCODE); see $backupDir\backup.log" }
  $stamp = (Get-ChildItem $backupDir -Directory | Where-Object Name -match '^\d{8}-\d{4}$' | Sort-Object Name -Descending | Select-Object -First 1).Name
  $size = [math]::Round(((Get-ChildItem (Join-Path $backupDir $stamp) -File -Recurse | Measure-Object Length -Sum).Sum / 1MB), 1)
  Note "Backup: $stamp written ($size MB), second copy in $offsiteDir" 'Green'

  Step '3/6 Verify (deploy\verify-backup.ps1)'
  & powershell -NoProfile -ExecutionPolicy Bypass -File (Join-Path $deploy 'verify-backup.ps1') @common -Schema $Schema -OffsiteDir $offsiteDir -Backup $stamp
  if ($LASTEXITCODE -ne 0) { throw "verify-backup.ps1 failed (exit code $LASTEXITCODE); see $backupDir\verify.log" }
  Note 'Verify: checksums, Oracle read-back of the dump and the second copy all good' 'Green'

  Step "4/6 Restore into $RestoreSchema (deploy\restore-oracle.ps1)"
  $env:FIELDOPS_DRILL_DBA_PASSWORD = $dbaPassword
  & powershell -NoProfile -ExecutionPolicy Bypass -File (Join-Path $deploy 'restore-oracle.ps1') @common -Backup $stamp -TargetSchema $RestoreSchema -DbaUser $DrillDba -DbaPasswordEnv 'FIELDOPS_DRILL_DBA_PASSWORD' -SourceSchema $Schema -AppRoot $root -RestoreUploads
  if ($LASTEXITCODE -ne 0) { throw "restore-oracle.ps1 failed (exit code $LASTEXITCODE); see $backupDir\restore.log" }
  Note "Restore: $stamp imported into $RestoreSchema" 'Green'

  Step '5/6 Row counts, source vs restored copy'
  $countJs = Join-Path $env:TEMP 'fieldops-drill-counts.js'
  @'
const o = require(process.env.DRILL_ORACLEDB);
// Data Pump's own job tables come and go; they are not FieldOps data.
const real = "table_name not like 'SYS_EXPORT_%' and table_name not like 'SYS_IMPORT_%'";
async function counts(user, password) {
  const c = await o.getConnection({ user, password, connectString: process.env.DRILL_CONNECT });
  const tables = (await c.execute('select table_name from user_tables where ' + real + ' order by 1')).rows.map((r) => r[0]);
  const out = {};
  for (const t of tables) out[t] = (await c.execute(`select count(*) from "${t}"`)).rows[0][0];
  out['(indexes)'] = (await c.execute('select count(*) from user_indexes where ' + real)).rows[0][0];
  out['(constraints)'] = (await c.execute("select count(*) from user_constraints where constraint_type in ('P','U','R','C') and " + real)).rows[0][0];
  await c.close();
  return out;
}
(async () => {
  const a = await counts(process.env.DRILL_SRC_USER, process.env.DRILL_SRC_PW);
  const b = await counts(process.env.DRILL_DST_USER, process.env.DRILL_DST_PW);
  let bad = 0, rows = 0;
  for (const k of new Set([...Object.keys(a), ...Object.keys(b)])) {
    const same = a[k] === b[k];
    if (!same) bad++;
    if (!k.startsWith('(')) rows += a[k] ?? 0;
    console.log(`${same ? 'same' : 'DIFF'}  ${k.padEnd(28)} ${String(a[k] ?? '-').padStart(7)} ${String(b[k] ?? '-').padStart(7)}`);
  }
  console.log(`RESULT ${bad} differences across ${Object.keys(a).length - 2} tables, ${rows} rows`);
  process.exit(bad ? 2 : 0);
})().catch((e) => { console.error(e.message); process.exit(1); });
'@ | Out-File -Encoding ascii $countJs
  $env:DRILL_ORACLEDB = Join-Path $backend 'node_modules\oracledb'
  $env:DRILL_CONNECT = $connect
  $env:DRILL_SRC_USER = $Schema; $env:DRILL_SRC_PW = $appPassword
  $env:DRILL_DST_USER = $RestoreSchema; $env:DRILL_DST_PW = $restorePassword
  $countOut = & node $countJs 2>&1
  $countCode = $LASTEXITCODE
  Remove-Item $countJs -Force -ErrorAction SilentlyContinue
  $countOut | ForEach-Object { Write-Host "   $_"; $results.Add("   $_") }
  if ($countCode -ne 0) { throw 'The restored copy does not match the source (see the DIFF lines above).' }
  Note 'Counts: every table, index and constraint matches' 'Green'

  Step '6/6 API on the restored copy'
  $main = Join-Path $backend 'dist\main.js'
  if (-not (Test-Path $main)) { throw 'backend\dist\main.js is missing: run npm run build in backend first.' }
  $env:NODE_ENV = 'test'; $env:PORT = "$ApiPort"; $env:JOBS_ENABLED = 'false'
  $env:DB_TYPE = 'oracle'; $env:DB_HOST = 'localhost'; $env:DB_PORT = '1521'; $env:DB_SERVICE_NAME = $Pdb
  $env:DB_USERNAME = $RestoreSchema.ToLower(); $env:DB_PASSWORD = $restorePassword
  $apiLog = Join-Path $DrillDir 'api-on-restore.log'
  $api = Start-Process node -ArgumentList 'dist/main.js' -WorkingDirectory $backend -PassThru -NoNewWindow -RedirectStandardOutput $apiLog -RedirectStandardError "$apiLog.err"
  $ready = $null
  for ($i = 0; $i -lt 60 -and -not $ready; $i++) {
    Start-Sleep -Seconds 2
    try { $ready = Invoke-RestMethod "http://127.0.0.1:$ApiPort/api/v1/ready" -TimeoutSec 5 } catch { }
    if ($api.HasExited) { throw "The API stopped while starting; see $apiLog.err" }
  }
  if (-not $ready) { throw "The API did not answer /api/v1/ready within 2 minutes; see $apiLog" }
  $health = Invoke-RestMethod "http://127.0.0.1:$ApiPort/api/v1/health" -TimeoutSec 5
  Note "API on $($RestoreSchema): /ready = $($ready | ConvertTo-Json -Compress -Depth 3)" 'Green'
  Note "API on $($RestoreSchema): /health = $($health | ConvertTo-Json -Compress -Depth 3)" 'Green'

  Write-Host ''
  Note "DRILL PASSED on $(Get-Date -Format 'yyyy-MM-dd HH:mm') (backup $stamp)." 'Green'
} catch {
  Write-Host ''
  Note "DRILL FAILED: $($_.Exception.Message)" 'Red'
  $failed = $true
} finally {
  if ($api -and -not $api.HasExited) { Stop-Process -Id $api.Id -Force }
  foreach ($v in 'FIELDOPS_DB_PASSWORD', 'FIELDOPS_DRILL_DBA_PASSWORD', 'DRILL_SRC_PW', 'DRILL_DST_PW', 'DB_PASSWORD') { Remove-Item "env:$v" -ErrorAction SilentlyContinue }
  if ($dbaCreated) {
    # It holds the DBA role (as a real restore account does), so it never outlives the run.
    try { Invoke-SysDba "drop user $DrillDba cascade;" | Out-Null }
    catch { Write-Warning "Could not remove $DrillDba; run this script with -Cleanup." }
  }
  if (Test-Path $DrillDir) {
    $header = "FieldOps Oracle backup drill, $(Get-Date -Format 'yyyy-MM-dd HH:mm'), $env:COMPUTERNAME, schema $Schema in $Pdb"
    Set-Content -Path $report -Value (@($header, '') + $results) -Encoding UTF8
    Write-Host "Report: $report"
  }
  Write-Host "Logs: $backupDir (backup.log, verify.log, restore.log). Remove everything with -Cleanup."
}
if ($failed) { exit 1 }
