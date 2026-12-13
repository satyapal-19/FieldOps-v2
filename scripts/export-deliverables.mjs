// Generates the mechanical SMKC deliverables from the real project, so they never drift by hand:
//   06 schema (PostgreSQL, Oracle), 08 ER diagram source, 10 dependency list, 15 licence list.
// Run from the repository root after the test database is migrated:
//   node scripts/export-deliverables.mjs
// Needs PG_DUMP (path to pg_dump) and ORACLE_PASSWORD for the local fieldops_test schema; a part
// whose tool or password is missing is skipped with a message.
import { execFileSync } from 'node:child_process';
import { existsSync, mkdirSync, readFileSync, writeFileSync } from 'node:fs';
import { createRequire } from 'node:module';
import { homedir } from 'node:os';
import { join, resolve } from 'node:path';

const root = resolve(import.meta.dirname, '..');
const dbOut = join(root, 'database', 'exports');
const docsOut = join(root, 'docs', 'deliverables');
mkdirSync(dbOut, { recursive: true });
mkdirSync(docsOut, { recursive: true });

const require = createRequire(join(root, 'backend', 'package.json'));
const csvCell = (v) => `"${String(v ?? '').replaceAll('"', '""')}"`;
const csv = (rows) => rows.map((r) => r.map(csvCell).join(',')).join('\r\n') + '\r\n';

function loadTestEnv() {
  const env = {};
  for (const line of readFileSync(join(root, 'backend', '.env.test'), 'utf8').split(/\r?\n/)) {
    const m = line.match(/^([A-Z_]+)=(.*)$/);
    if (m) env[m[1]] = m[2];
  }
  return env;
}

// ---------------------------------------------------------------- 06 + 08: PostgreSQL
async function postgres() {
  const env = loadTestEnv();
  const pgEnv = { ...process.env, PGPASSWORD: env.DB_PASSWORD };
  const base = ['-h', env.DB_HOST, '-p', env.DB_PORT, '-U', env.DB_USERNAME, '--no-owner', '--no-privileges', env.DB_NAME];
  if (process.env.PG_DUMP && existsSync(process.env.PG_DUMP)) {
    writeFileSync(join(dbOut, 'postgres-schema.sql'), execFileSync(process.env.PG_DUMP, ['--schema-only', ...base], { env: pgEnv, maxBuffer: 1 << 28 }));
    console.log('postgres-schema.sql');
    if (process.env.DUMP_SAMPLE === '1') {
      writeFileSync(join(dbOut, 'sample-data-postgres.sql'), execFileSync(process.env.PG_DUMP, ['--data-only', '--inserts', '--exclude-table=migrations', ...base], { env: pgEnv, maxBuffer: 1 << 28 }));
      console.log('sample-data-postgres.sql');
    }
  } else {
    console.log('PG_DUMP not set: skipped the PostgreSQL schema file');
  }

  const { Client } = require('pg');
  const c = new Client({ host: env.DB_HOST, port: Number(env.DB_PORT), user: env.DB_USERNAME, password: env.DB_PASSWORD, database: env.DB_NAME });
  await c.connect();
  const columns = (await c.query(`select table_name t, column_name c, data_type d, is_nullable n, ordinal_position o from information_schema.columns where table_schema='public' order by 1,5`)).rows;
  const pks = (await c.query(`select tc.table_name t, kcu.column_name c from information_schema.table_constraints tc join information_schema.key_column_usage kcu using (constraint_name, table_schema) where tc.constraint_type='PRIMARY KEY' and tc.table_schema='public'`)).rows;
  const fks = (await c.query(`select tc.table_name t, kcu.column_name c, ccu.table_name r from information_schema.table_constraints tc join information_schema.key_column_usage kcu using (constraint_name, table_schema) join information_schema.constraint_column_usage ccu using (constraint_name, table_schema) where tc.constraint_type='FOREIGN KEY' and tc.table_schema='public'`)).rows;
  await c.end();

  const tables = [...new Set(columns.map((x) => x.t))].filter((t) => t !== 'migrations');
  const isPk = new Set(pks.map((p) => `${p.t}.${p.c}`));
  const fkOf = new Map(fks.map((f) => [`${f.t}.${f.c}`, f.r]));
  const type = (d) => d.replace(/ /g, '_').replace('character_varying', 'varchar').replace('timestamp_without_time_zone', 'timestamp');
  let mermaid = 'erDiagram\n';
  for (const t of tables) {
    mermaid += `  ${t} {\n`;
    for (const col of columns.filter((x) => x.t === t)) {
      const key = isPk.has(`${t}.${col.c}`) ? ' PK' : fkOf.has(`${t}.${col.c}`) ? ' FK' : '';
      mermaid += `    ${type(col.d)} ${col.c}${key}\n`;
    }
    mermaid += '  }\n';
  }
  for (const f of fks) mermaid += `  ${f.r} ||--o{ ${f.t} : "${f.c}"\n`;
  writeFileSync(join(dbOut, 'er-diagram.mmd'), mermaid);
  writeFileSync(join(dbOut, 'er-model.json'), JSON.stringify({ tables, columns, pks, fks }, null, 1));
  console.log(`er-diagram.mmd (${tables.length} tables, ${fks.length} foreign keys)`);
}

// ---------------------------------------------------------------- 06: Oracle
async function oracle() {
  if (!process.env.ORACLE_PASSWORD) return console.log('ORACLE_PASSWORD not set: skipped the Oracle schema file');
  const oracledb = require('oracledb');
  oracledb.fetchAsString = [oracledb.CLOB];
  const c = await oracledb.getConnection({ user: 'fieldops_test', password: process.env.ORACLE_PASSWORD, connectString: 'localhost:1521/XEPDB1' });
  await c.execute(`begin
    dbms_metadata.set_transform_param(dbms_metadata.session_transform, 'SEGMENT_ATTRIBUTES', false);
    dbms_metadata.set_transform_param(dbms_metadata.session_transform, 'STORAGE', false);
    dbms_metadata.set_transform_param(dbms_metadata.session_transform, 'TABLESPACE', false);
    dbms_metadata.set_transform_param(dbms_metadata.session_transform, 'SQLTERMINATOR', true);
    dbms_metadata.set_transform_param(dbms_metadata.session_transform, 'REF_CONSTRAINTS', false);
    dbms_metadata.set_remap_param(dbms_metadata.session_transform, 'REMAP_SCHEMA', 'FIELDOPS_TEST', 'FIELDOPS_APP');
  end;`).catch(() => undefined);
  await c.execute(`begin dbms_metadata.set_transform_param(dbms_metadata.session_transform, 'SEGMENT_ATTRIBUTES', false); dbms_metadata.set_transform_param(dbms_metadata.session_transform, 'STORAGE', false); dbms_metadata.set_transform_param(dbms_metadata.session_transform, 'SQLTERMINATOR', true); dbms_metadata.set_transform_param(dbms_metadata.session_transform, 'REF_CONSTRAINTS', false); end;`);
  const fetchAll = async (type, names) => {
    let out = '';
    for (const name of names) {
      const r = await c.execute(`select dbms_metadata.get_ddl(:t, :n) from dual`, { t: type, n: name });
      out += `${String(r.rows[0][0]).trim()}\n\n`;
    }
    return out;
  };
  const tables = (await c.execute(`select table_name from user_tables where table_name <> 'migrations' order by 1`)).rows.map((r) => r[0]);
  const indexes = (await c.execute(`select index_name from user_indexes where index_type <> 'LOB' and index_name not in (select constraint_name from user_constraints where constraint_type in ('P','U')) order by 1`)).rows.map((r) => r[0]);
  const refs = (await c.execute(`select constraint_name from user_constraints where constraint_type = 'R' order by 1`)).rows.map((r) => r[0]);
  let sql = '-- FieldOps schema for Oracle, exported from the migrations as run on XE 21c.\n-- The migrations are the source of truth; run them with `npm run migration:run` where you can.\n\n';
  sql += await fetchAll('TABLE', tables);
  sql += await fetchAll('INDEX', indexes);
  sql += await fetchAll('REF_CONSTRAINT', refs);
  await c.close();
  writeFileSync(join(dbOut, 'oracle-schema.sql'), sql.replaceAll('"FIELDOPS_TEST".', ''));
  console.log(`oracle-schema.sql (${tables.length} tables, ${indexes.length} indexes, ${refs.length} foreign keys)`);
}

// ---------------------------------------------------------------- 10 + 15: dependencies, licences
function licenseOf(pkg) {
  const l = pkg.license ?? pkg.licenses;
  if (!l) return 'See package';
  if (typeof l === 'string') return l;
  if (Array.isArray(l)) return l.map((x) => x.type ?? x).join(' OR ');
  return l.type ?? 'See package';
}

function npmRows(project, dir) {
  const lock = JSON.parse(readFileSync(join(dir, 'package-lock.json'), 'utf8'));
  const direct = lock.packages[''];
  const rows = [];
  for (const [path, info] of Object.entries(lock.packages)) {
    if (!path || info.dev || info.devOptional) continue;
    const name = path.split('node_modules/').pop();
    let license = info.license;
    const manifest = join(dir, path, 'package.json');
    if (!license && existsSync(manifest)) license = licenseOf(JSON.parse(readFileSync(manifest, 'utf8')));
    rows.push([project, name, info.version, direct.dependencies?.[name] ? 'direct' : 'transitive', typeof license === 'string' ? license : licenseOf({ license }), 'npm']);
  }
  return rows;
}

function dartLicense(name, version) {
  const hosted = join(process.env.LOCALAPPDATA ?? join(homedir(), 'AppData', 'Local'), 'Pub', 'Cache', 'hosted', 'pub.dev', `${name}-${version}`);
  const file = ['LICENSE', 'LICENSE.md', 'LICENSE.txt'].map((f) => join(hosted, f)).find(existsSync);
  if (!file) return 'See package';
  const text = readFileSync(file, 'utf8').slice(0, 2500);
  if (/Apache License/i.test(text)) return 'Apache-2.0';
  if (/MIT License|Permission is hereby granted, free of charge/i.test(text)) return 'MIT';
  if (/Redistribution and use in source and binary forms/i.test(text)) return /Neither the name/i.test(text) ? 'BSD-3-Clause' : 'BSD-2-Clause';
  if (/Mozilla Public License/i.test(text)) return 'MPL-2.0';
  if (/GNU (Lesser )?General Public/i.test(text)) return 'GPL family (review)';
  return 'See package';
}

function dartRows() {
  const dir = join(root, 'mobile', 'fieldops_mobile');
  const lock = readFileSync(join(dir, 'pubspec.lock'), 'utf8');
  const rows = [];
  let name;
  let dep;
  let version;
  for (const line of lock.split(/\r?\n/)) {
    const pkg = line.match(/^ {2}([a-zA-Z0-9_]+):$/);
    if (pkg) name = pkg[1];
    const d = line.match(/^ {4}dependency: "?([^"]+)"?$/);
    if (d) dep = d[1];
    const v = line.match(/^ {4}version: "(.+)"$/);
    if (v && name) {
      version = v[1];
      if (!dep.includes('dev')) {
        rows.push(['mobile', name, version, dep.startsWith('direct') ? 'direct' : 'transitive', dartLicense(name, version), 'pub']);
      }
      name = undefined;
    }
  }
  return rows;
}

function dependencies() {
  const rows = [
    ...npmRows('backend', join(root, 'backend')),
    ...npmRows('web', join(root, 'web', 'fieldops-next')),
    ...dartRows(),
  ].sort((a, b) => `${a[0]}${a[1]}`.localeCompare(`${b[0]}${b[1]}`));
  writeFileSync(join(docsOut, 'Deliverable_10_15_Dependencies_and_Licences.csv'), csv([['Project', 'Package', 'Version', 'Use', 'Licence', 'Source'], ...rows]));
  const count = new Map();
  for (const r of rows) count.set(r[4], (count.get(r[4]) ?? 0) + 1);
  const summary = [...count.entries()].sort((a, b) => b[1] - a[1]);
  writeFileSync(join(docsOut, 'licence-summary.json'), JSON.stringify(Object.fromEntries(summary), null, 1));
  console.log(`dependency list: ${rows.length} packages`);
  console.log(summary.map(([k, v]) => `${k}: ${v}`).join('; '));
}

await postgres();
await oracle();
dependencies();
