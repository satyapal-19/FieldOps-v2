#!/usr/bin/env node
/**
 * Fails when a key, password or env file is about to live in the repository (SMKC section 6:
 * no database passwords or API keys in source). Runs in CI and locally, needs only Node and git:
 *
 *   node scripts/secret-scan.mjs              every tracked and new (not ignored) file
 *   node scripts/secret-scan.mjs a.txt b.txt  only these files
 *
 * It reports file and line but never the value, so its own log stays clean. A line that must stay
 * can carry the comment "secret-scan: allow" with a reason beside it.
 */
import { execFileSync } from 'node:child_process';
import { existsSync, readFileSync, statSync } from 'node:fs';

/** Files that hold secrets by their nature, whatever is inside. */
const FORBIDDEN_FILE =
  /(^|\/)(\.env(\.(?!example$)[^/]+)?|key\.properties|google-services\.json|GoogleService-Info\.plist|[^/]+\.(pem|key|p12|pfx|jks|keystore))$/;

/** Skipped: binary formats, lock files, generated clients. */
const SKIPPED_FILE =
  /(\.(png|jpe?g|gif|ico|webp|pdf|docx|xlsx|pptx|zip|gz|onnx|ttf|woff2?|mp3|m4a|lock)$|package-lock\.json$|\/generated\/|packages\/fieldops_api\/)/;

/** Test code uses throwaway values; the patterns that look for real key formats still apply. */
const TEST_FILE = /(\.spec\.ts$|\.e2e-spec\.ts$|^backend\/test\/|_test\.dart$|^\.github\/workflows\/)/;

/** Formats that are a real key wherever they appear. */
const KEY_PATTERNS = [
  ['private key', /-----BEGIN (?:[A-Z]+ )*PRIVATE KEY-----/],
  ['AWS access key', /\bAKIA[0-9A-Z]{16}\b/],
  ['Google API key', /\bAIza[0-9A-Za-z_-]{35}\b/],
  ['GitHub token', /\b(?:ghp|gho|ghs|ghu)_[A-Za-z0-9]{36}\b|\bgithub_pat_[A-Za-z0-9_]{40,}\b/],
  ['Slack token', /\bxox[abprs]-[A-Za-z0-9-]{10,}\b/],
  ['Supabase token', /\bsbp_[a-f0-9]{40}\b/],
];

const SECRET_NAME = String.raw`\b[\w-]*(?:password|passwd|secret|api[_-]?key|private[_-]?key|auth[_-]?token)[\w-]*["']?\s*[:=]\s*`;

/** Config formats, where a value needs no quotes (in code an unquoted value is a variable). */
const CONFIG_FILE = /(\.(ya?ml|properties|ini|toml|conf|config|sh|bat|cmd)|(^|\/)\.env[^/]*)$/i;
const UNQUOTED_ASSIGNMENT = new RegExp(SECRET_NAME + String.raw`([^\s"'` + '`' + String.raw`,;)]{8,})`, 'i');

/** A password or key written straight into code or config. */
const ASSIGNMENT_PATTERNS = [
  [
    'password or key in an assignment',
    new RegExp(SECRET_NAME + String.raw`["'` + '`' + String.raw`]([^"'` + '`' + String.raw`\s]{8,})["'` + '`' + ']', 'i'),
  ],
  ['password in a connection string', /\b(?:postgres(?:ql)?|mysql|oracle|mongodb):\/\/[^\s:/@]+:([^\s:/@]{3,})@/i],
  ['signed token', /\beyJ[A-Za-z0-9_-]{10,}\.eyJ[A-Za-z0-9_-]{10,}\.[A-Za-z0-9_-]{10,}/],
];

/** The captured value is a placeholder, a reference or code, not a secret. */
const NOT_A_SECRET =
  /^(?:<.*|\$.*|%.*|\{.*|\[.*|\(.*|process\.|config\.|env\.|this\.|settings\.|dto\.|options\.|c\.get|Joi\.|String\.|Buffer\.|await\b|new\b|null|undefined|true|false|string|number|boolean)|change[-_]?me|changeme|replace|example|your[-_]|placeholder|sample|redacted|xxxx|\*\*\*|^[A-Z][A-Z0-9_]*$/;

function candidateFiles() {
  const args = process.argv.slice(2);
  if (args.length > 0) return args.map((f) => f.replaceAll('\\', '/'));
  const out = execFileSync('git', ['ls-files', '-z', '--cached', '--others', '--exclude-standard'], {
    encoding: 'utf8',
    maxBuffer: 64 * 1024 * 1024,
  });
  return out.split('\0').filter(Boolean);
}

export function findingsIn(file, text) {
  const findings = [];
  const lines = text.split(/\r?\n/);
  lines.forEach((line, index) => {
    if (line.includes('secret-scan: allow')) return;
    for (const [what, pattern] of KEY_PATTERNS) {
      if (pattern.test(line)) findings.push({ file, line: index + 1, what });
    }
    if (TEST_FILE.test(file) || /\.example$/.test(file)) return;
    const patterns = CONFIG_FILE.test(file)
      ? [...ASSIGNMENT_PATTERNS, ['password or key in config', UNQUOTED_ASSIGNMENT]]
      : ASSIGNMENT_PATTERNS;
    for (const [what, pattern] of patterns) {
      const match = pattern.exec(line);
      if (match && !(match[1] && NOT_A_SECRET.test(match[1]))) {
        findings.push({ file, line: index + 1, what });
      }
    }
  });
  return findings;
}

const findings = [];
let scanned = 0;
for (const file of candidateFiles()) {
  if (FORBIDDEN_FILE.test(file)) {
    findings.push({ file, line: 0, what: 'this kind of file must not be in the repository' });
    continue;
  }
  if (SKIPPED_FILE.test(file) || !existsSync(file) || statSync(file).size > 2_000_000) continue;
  const bytes = readFileSync(file);
  if (bytes.includes(0)) continue; // binary
  scanned += 1;
  findings.push(...findingsIn(file, bytes.toString('utf8')));
}

for (const f of findings) {
  console.error(`${f.file}${f.line ? `:${f.line}` : ''}  ${f.what}`);
}
if (findings.length > 0) {
  console.error(`\n${findings.length} possible secret(s) in ${scanned} files scanned.`);
  console.error('Move the value to an env file, or mark a false alarm with "secret-scan: allow".');
  process.exit(1);
}
console.log(`No secrets found in ${scanned} files.`);
