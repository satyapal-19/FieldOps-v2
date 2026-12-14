# FieldOps PostgreSQL backup and restore drill on a developer PC (run in PowerShell):
#
#   powershell -ExecutionPolicy Bypass -File scripts\postgres-backup-drill.ps1
#   powershell -ExecutionPolicy Bypass -File scripts\postgres-backup-drill.ps1 -Cleanup   # remove everything it made
#
# The source database (backend\.env.development) is only read. The restore goes into a throwaway
# PostgreSQL server that this script creates in <DrillDir> and stops at the end, so no superuser
# password is needed and nothing on the real server changes. Run "npm run build" in backend first.
#
# Steps: 1 throwaway server with an empty restore database
#        2 deploy\backup-postgres.ps1 with a second copy in -OffsiteDir
#        3 deploy\verify-postgres.ps1, also on a damaged copy, which it must refuse
#        4 deploy\restore-postgres.ps1; a second restore must be refused, then replaces the first
#        5 rows per table (count and content), indexes and constraints, source vs restored copy
#        6 the API in PRODUCTION mode on the restored copy answers /ready
# The report is written to <DrillDir>\drill-report.txt.
param(
  [string]$DrillDir = 'D:\fieldops-drill-postgres',
  [string]$EnvFile = '',
  [int]$ServerPort = 5499,
  [int]$ApiPort = 3199,
  [string]$PgBin = '',
  [switch]$Cleanup
)
$ErrorActionPreference = 'Stop'
$root = Split-Path $PSScriptRoot -Parent
$deploy = Join-Path $root 'deploy'
$backend = Join-Path $root 'backend'
. (Join-Path $deploy 'backup-lib.ps1')
$dataDir = Join-Path $DrillDir 'server'
$backupDir = Join-Path $DrillDir 'backups'
$offsiteDir = Join-Path $DrillDir 'offsite'
$report = Join-Path $DrillDir 'drill-report.txt'
$results = New-Object System.Collections.Generic.List[string]
$target = 'fieldops_restore'
$role = 'fieldops_app'

function Step([string]$Text) { Write-Host ''; Write-Host "== $Text" -ForegroundColor Cyan }
function Note([string]$Text, [string]$Color = 'Gray') { Write-Host $Text -ForegroundColor $Color; $results.Add($Text) }
function New-DrillPassword { 'Dr' + [guid]::NewGuid().ToString('N') + [guid]::NewGuid().ToString('N').Substring(0, 8) }
function Invoke-Script([string]$Name, [string[]]$Arguments) {
  & powershell -NoProfile -ExecutionPolicy Bypass -File (Join-Path $deploy $Name) @Arguments | ForEach-Object { Write-Host "   $_" }
  return $LASTEXITCODE
}
function Stop-DrillServer {
  if (Test-Path (Join-Path $dataDir 'postmaster.pid')) {
    Invoke-Native { & (Get-PgTool 'pg_ctl' $PgBin) stop -D $dataDir -m fast -w } | Out-Null
  }
}

if ($Cleanup) {
  Stop-DrillServer
  if (Test-Path $DrillDir) {
    # Only a folder this script made is ever deleted.
    if (-not (Test-Path (Join-Path $DrillDir 'fieldops-drill.marker'))) { throw "$DrillDir was not made by this drill; not deleting it." }
    Remove-Item $DrillDir -Recurse -Force
  }
  Write-Host 'Done. The source database was never changed.' -ForegroundColor Green
  exit 0
}

if (-not $EnvFile) { $EnvFile = Join-Path $backend '.env.development' }
$vars = @{}
foreach ($line in Get-Content $EnvFile) {
  if ($line -match '^\s*([A-Z0-9_]+)\s*=\s*(.*)$') { $vars[$Matches[1]] = $Matches[2].Trim().Trim('"') }
}
if ($vars['DB_TYPE'] -ne 'postgres') { throw "$EnvFile does not point to PostgreSQL." }
$sourcePort = if ($vars['DB_PORT']) { $vars['DB_PORT'] } else { '5432' }
$main = Join-Path $backend 'dist\main.js'
if (-not (Test-Path $main)) { throw 'backend\dist\main.js is missing: run npm run build in backend first.' }

$superPassword = New-DrillPassword
$rolePassword = New-DrillPassword
$api = $null
$failed = $false
$secretNames = 'PGPASSWORD', 'FIELDOPS_DB_PASSWORD', 'FIELDOPS_DRILL_PASSWORD', 'DRILL_SRC_PW', 'DRILL_DST_PW', 'DB_PASSWORD', 'JWT_ACCESS_SECRET', 'JWT_REFRESH_SECRET'

try {
  if ((Test-Path $DrillDir) -and -not (Test-Path (Join-Path $DrillDir 'fieldops-drill.marker'))) { throw "$DrillDir exists and was not made by this drill; pass another -DrillDir." }
  New-Item -ItemType Directory -Force $DrillDir, $backupDir, $offsiteDir | Out-Null
  Set-Content (Join-Path $DrillDir 'fieldops-drill.marker') 'Made by scripts/postgres-backup-drill.ps1'

  Step "1/6 Throwaway PostgreSQL server on port $ServerPort"
  Stop-DrillServer
  if (Test-Path $dataDir) { Remove-Item $dataDir -Recurse -Force }
  $psql = Get-PgTool 'psql' $PgBin
  $pwFile = Join-Path $DrillDir 'init-password.txt'
  Set-Content $pwFile $superPassword -Encoding ASCII
  try {
    $code = Invoke-Native -OutFile (Join-Path $DrillDir 'initdb.txt') {
      & (Get-PgTool 'initdb' $PgBin) -D $dataDir -U postgres --auth=scram-sha-256 "--pwfile=$pwFile" --encoding=UTF8 --locale=C
    }
  } finally { Remove-Item $pwFile -Force }
  if ($code -ne 0) { throw "initdb failed; see $DrillDir\initdb.txt" }
  Add-Content (Join-Path $dataDir 'postgresql.conf') "port = $ServerPort`nlisten_addresses = 'localhost'" -Encoding ASCII
  # Started on its own (not through a pipe), or PowerShell would wait for the server to end.
  $start = Start-Process (Get-PgTool 'pg_ctl' $PgBin) -ArgumentList "start -w -D `"$dataDir`" -l `"$DrillDir\server.log`"" -NoNewWindow -PassThru
  $null = $start.Handle
  if (-not $start.WaitForExit(60000) -or $start.ExitCode -ne 0) { throw "The throwaway server did not start; see $DrillDir\server.log" }
  $env:PGPASSWORD = $superPassword
  $setup = Join-Path $DrillDir 'setup-console.txt'
  foreach ($sql in "CREATE ROLE $role LOGIN PASSWORD '$rolePassword'", "CREATE DATABASE $target OWNER $role ENCODING 'UTF8' TEMPLATE template0") {
    $code = Invoke-Native -OutFile $setup { & $psql --host=localhost --port=$ServerPort --username=postgres --dbname=postgres --no-psqlrc "--command=$sql" }
    if ($code -ne 0) { throw "Setup failed: $(Get-PostgresError $setup)" }
  }
  $env:PGPASSWORD = $null
  Note "Setup: empty database $target on a throwaway server" 'Green'

  Step "2/6 Backup of $($vars['DB_NAME']) (deploy\backup-postgres.ps1, with a second copy)"
  $tools = @(); if ($PgBin) { $tools = @('-PgBin', $PgBin) }
  $env:FIELDOPS_DB_PASSWORD = $vars['DB_PASSWORD']
  $clock = [System.Diagnostics.Stopwatch]::StartNew()
  $code = Invoke-Script 'backup-postgres.ps1' (@('-BackupDir', $backupDir, '-DbHost', $vars['DB_HOST'], '-DbPort', $sourcePort, '-DbName', $vars['DB_NAME'], '-DbUser', $vars['DB_USERNAME'], '-AppRoot', $root, '-OffsiteDir', $offsiteDir) + $tools)
  if ($code -ne 0) { throw "backup-postgres.ps1 failed (exit code $code); see $backupDir\backup.log" }
  $stamp = (Get-BackupFolders $backupDir | Select-Object -First 1).Name
  Note "Backup: $stamp written in $([int]$clock.Elapsed.TotalSeconds) s, second copy in $offsiteDir" 'Green'

  Step '3/6 Verify (deploy\verify-postgres.ps1)'
  $code = Invoke-Script 'verify-postgres.ps1' (@('-BackupDir', $backupDir, '-OffsiteDir', $offsiteDir, '-Backup', $stamp) + $tools)
  if ($code -ne 0) { throw "verify-postgres.ps1 failed (exit code $code); see $backupDir\verify.log" }
  Note 'Verify: checksums, full read-back of the dump and the second copy all good' 'Green'
  # A backup with one changed byte must be refused.
  $damagedDir = Join-Path $DrillDir 'damaged'
  if (Test-Path $damagedDir) { Remove-Item $damagedDir -Recurse -Force }
  New-Item -ItemType Directory $damagedDir | Out-Null
  Copy-Item (Join-Path $backupDir $stamp) $damagedDir -Recurse
  $file = [System.IO.File]::Open((Join-Path $damagedDir "$stamp\fieldops-$stamp.dump"), 'Open', 'ReadWrite')
  try { $at = [long]($file.Length / 2); $file.Position = $at; $byte = $file.ReadByte(); $file.Position = $at; $file.WriteByte($byte -bxor 255) } finally { $file.Close() }
  $code = Invoke-Script 'verify-postgres.ps1' (@('-BackupDir', $damagedDir, '-Backup', $stamp) + $tools)
  if ($code -eq 0) { throw 'verify-postgres.ps1 accepted a damaged dump.' }
  Note 'Verify: a dump with one changed byte is refused' 'Green'

  Step "4/6 Restore into $target (deploy\restore-postgres.ps1)"
  $env:FIELDOPS_DRILL_PASSWORD = $rolePassword
  $restore = @('-Backup', $stamp, '-TargetDatabase', $target, '-BackupDir', $backupDir, '-DbHost', 'localhost', '-DbPort', "$ServerPort", '-DbUser', $role, '-PasswordEnv', 'FIELDOPS_DRILL_PASSWORD') + $tools
  $clock.Restart()
  $code = Invoke-Script 'restore-postgres.ps1' $restore
  if ($code -ne 0) { throw "restore-postgres.ps1 failed (exit code $code); see $backupDir\restore.log" }
  Note "Restore: $stamp loaded in $([int]$clock.Elapsed.TotalSeconds) s" 'Green'
  $code = Invoke-Script 'restore-postgres.ps1' $restore
  if ($code -eq 0) { throw 'A restore over existing tables was not refused.' }
  Note 'Restore: refused over existing tables without -ReplaceExisting' 'Green'
  $code = Invoke-Script 'restore-postgres.ps1' ($restore + '-ReplaceExisting', '-Force')
  if ($code -ne 0) { throw "Replacing existing tables failed (exit code $code); see $backupDir\restore.log" }
  Note 'Restore: -ReplaceExisting replaced every table' 'Green'

  Step '5/6 Source vs restored copy'
  $compareJs = Join-Path $DrillDir 'compare.js'
  @'
const { Client } = require(process.env.DRILL_PG);
async function read(prefix) {
  const e = (k) => process.env[`DRILL_${prefix}_${k}`];
  const c = new Client({ host: e('HOST'), port: +e('PORT'), user: e('USER'), password: e('PW'), database: e('DB') });
  await c.connect();
  const out = {};
  const tables = (await c.query("select tablename from pg_tables where schemaname = 'public' order by 1")).rows.map((r) => r.tablename);
  for (const t of tables) {
    // Order-independent fingerprint of every column of every row.
    const r = (await c.query(`select count(*)::text n, coalesce(sum(hashtextextended(t::text, 0)), 0)::text h from "${t}" t`)).rows[0];
    out[t] = `${r.n} rows ${r.h}`;
  }
  const one = async (sql) => (await c.query(sql)).rows[0].n;
  out['(indexes)'] = await one("select count(*)::text n from pg_indexes where schemaname = 'public'");
  out['(constraints)'] = await one("select count(*)::text n from pg_constraint where connamespace = 'public'::regnamespace");
  await c.end();
  return out;
}
(async () => {
  const [a, b] = [await read('SRC'), await read('DST')];
  let bad = 0, rows = 0, empty = 0;
  for (const k of new Set([...Object.keys(a), ...Object.keys(b)])) {
    const same = a[k] === b[k];
    if (!same) bad++;
    const n = k.startsWith('(') ? a[k] : (a[k] ?? '-').split(' ')[0];
    if (!k.startsWith('(')) { rows += Number(n) || 0; if (n === '0') empty++; }
    console.log(`${same ? 'same' : 'DIFF'}  ${k.padEnd(28)} ${String(n).padStart(7)}`);
  }
  console.log(`RESULT ${bad} differences across ${Object.keys(a).length - 2} tables (${empty} empty), ${rows} rows`);
  process.exit(bad ? 2 : 0);
})().catch((e) => { console.error(e.message); process.exit(1); });
'@ | Out-File -Encoding ascii $compareJs
  $env:DRILL_PG = Join-Path $backend 'node_modules\pg'
  $env:DRILL_SRC_HOST = $vars['DB_HOST']; $env:DRILL_SRC_PORT = $sourcePort; $env:DRILL_SRC_USER = $vars['DB_USERNAME']; $env:DRILL_SRC_PW = $vars['DB_PASSWORD']; $env:DRILL_SRC_DB = $vars['DB_NAME']
  $env:DRILL_DST_HOST = 'localhost'; $env:DRILL_DST_PORT = "$ServerPort"; $env:DRILL_DST_USER = $role; $env:DRILL_DST_PW = $rolePassword; $env:DRILL_DST_DB = $target
  $compareOut = Join-Path $DrillDir 'compare.txt'
  $code = Invoke-Native -OutFile $compareOut { & node $compareJs }
  Get-Content $compareOut | ForEach-Object { Note "   $_" }
  if ($code -ne 0) { throw 'The restored copy differs from the source (DIFF lines above). If the app was writing to the source during the drill, stop it and run again.' }
  Note 'Compare: every row, index and constraint matches' 'Green'

  Step '6/6 API in production mode on the restored copy'
  # Real environment variables win over a .env.production file on this PC.
  $settings = @{
    NODE_ENV = 'production'; PORT = "$ApiPort"; JOBS_ENABLED = 'false'; LOG_LEVEL = 'warn'
    CORS_ORIGINS = 'https://drill.example'; OTP_SENDER = 'disabled'; AUTH_TEST_LOGIN_ENABLED = 'false'; SWAGGER_ENABLED = 'false'
    DB_TYPE = 'postgres'; DB_HOST = 'localhost'; DB_PORT = "$ServerPort"; DB_NAME = $target; DB_USERNAME = $role; DB_PASSWORD = $rolePassword; DB_SSL = 'false'
    JWT_ACCESS_SECRET = (New-DrillPassword); JWT_REFRESH_SECRET = (New-DrillPassword)
  }
  foreach ($name in $settings.Keys) { Set-Item "env:$name" $settings[$name] }
  $apiLog = Join-Path $DrillDir 'api-on-restore.log'
  $api = Start-Process node -ArgumentList 'dist/main.js' -WorkingDirectory $backend -PassThru -NoNewWindow -RedirectStandardOutput $apiLog -RedirectStandardError "$apiLog.err"
  $ready = $null
  for ($i = 0; $i -lt 60 -and -not $ready; $i++) {
    Start-Sleep -Seconds 2
    if ($api.HasExited) { throw "The API stopped while starting; see $apiLog.err" }
    try { $ready = Invoke-RestMethod "http://127.0.0.1:$ApiPort/api/v1/ready" -TimeoutSec 5 } catch { }
  }
  if (-not $ready) { throw "The API did not answer /api/v1/ready within 2 minutes; see $apiLog" }
  Note "API (production mode): /ready = $($ready | ConvertTo-Json -Compress -Depth 3)" 'Green'

  Write-Host ''
  Note "DRILL PASSED on $(Get-Date -Format 'yyyy-MM-dd HH:mm') (backup $stamp)." 'Green'
} catch {
  Write-Host ''
  Note "DRILL FAILED: $(Format-BackupError $_)" 'Red'
  $failed = $true
} finally {
  if ($api -and -not $api.HasExited) { Stop-Process -Id $api.Id -Force }
  foreach ($v in $secretNames) { Remove-Item "env:$v" -ErrorAction SilentlyContinue }
  Stop-DrillServer
  if (Test-Path $DrillDir) {
    $header = "FieldOps PostgreSQL backup drill, $(Get-Date -Format 'yyyy-MM-dd HH:mm'), $env:COMPUTERNAME, database $($vars['DB_NAME'])"
    Set-Content -Path $report -Value (@($header, '') + $results) -Encoding UTF8
    Write-Host "Report: $report"
  }
  Write-Host "Logs: $backupDir (backup.log, verify.log, restore.log). The backups hold real data: remove everything with -Cleanup."
}
if ($failed) { exit 1 }
