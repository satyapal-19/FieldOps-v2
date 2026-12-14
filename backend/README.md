# FieldOps backend (NestJS)

REST API for FieldOps SMKMC: one NestJS modular monolith on PostgreSQL, with a
schema that also runs on Oracle so SMKC can move to Oracle 12c later. Apps never touch the database; everything
goes through `/api/v1`.

## Prerequisites (Windows or Linux)

- Node.js 20 LTS (18.18+ also works; see risk R1 about the SMKC server)
- Docker Desktop (for the local PostgreSQL), or a local PostgreSQL 16
- Java 17 only if you generate the Dart client

## First run

```bash
# 1. Local database (from the repo root), either:
copy .env.example .env                 # macOS/Linux: cp .env.example .env
docker compose up -d postgres          # a) Docker
#    or b) native PostgreSQL 16+: double-click scripts\setup-local-postgres.bat once

# 2. Backend settings (in backend/)
cd backend
copy env-templates\development.example .env.development   # macOS/Linux: cp
copy env-templates\test.example .env.test
#    use the same DB_USERNAME / DB_PASSWORD as the root .env

# 3. Install, migrate, run
npm install
npm run db:migrate:dev
npm run start:dev
```

- API: http://localhost:3000/api/v1
- Swagger UI: http://localhost:3000/api/docs
- Health: http://localhost:3000/api/v1/health · Ready: http://localhost:3000/api/v1/ready

Commit the generated `package-lock.json` after the first `npm install`.

## Tests

```bash
npm test                 # unit tests (policies, services, config, errors)
npm run db:migrate:test  # once, or after new migrations
npm run test:e2e         # API tests against the fieldops_test database
npm run lint
```

## Gate G0 check: the API starts in dev, test and prod

One command runs every check and writes `g0-check.log` at the repo root: double-click
`scripts\g0-check.bat` (or `powershell -ExecutionPolicy Bypass -File scripts\g0-check.ps1`).
Manual equivalent:

```bash
npm run build
npm run start:dev                 # development: Swagger on, pretty logs
npm run start:test                # test: port 3100
# production: real secrets, CORS origins, AUTH_TEST_LOGIN_ENABLED=false
copy env-templates\production.example .env.production   # fill in values (never commit)
npm run start:prod
curl http://localhost:3000/api/v1/health
```

Production refuses to start with a missing secret, empty `CORS_ORIGINS` or
`AUTH_TEST_LOGIN_ENABLED=true`, and prints every problem at once.

## Structure

```text
src/
  main.ts            bootstrap (loads .env.<NODE_ENV> first)
  app.setup.ts       one pipeline for server, tests and OpenAPI export
  shared/            config, clock, ids, errors, logging, database helpers
  health/            /health and /ready
  modules/<feature>/ controller -> service -> policy (pure) -> repository
  database/          entity and migration registries + migrations
  openapi/           OpenAPI export script
test/                e2e tests
```

`modules/wards` is the **reference module**: copy its layout for every new feature.
Rules go in `*.policy.ts` as pure functions with table-driven tests; only repositories run SQL.

## Database rules (Oracle 12c portability)

- Schema changes only through migrations in `src/database/migrations/` (registered in `index.ts`).
- Use the helpers in `shared/database/column-types.ts`: no JSONB, arrays, PostGIS, triggers,
  stored procedures or `TIMESTAMPTZ`; booleans are 0/1; UUIDs are `VARCHAR(36)` generated in Node.
- Table and column names are 30 characters or fewer (the naming strategy enforces this).
- All times are UTC (the process runs with `TZ=UTC`); IST is applied only for dates and display.
- Check portability: `docker compose --profile oracle up -d oracle`, then run the migrations with
  `DB_TYPE=oracle` settings.

## Errors and logs

- Services throw `AppError(ErrorCode.X, ...)`. Every error leaves the API as
  `application/problem+json` with `code`, `title`, `status` and `requestId`.
- Clients send `X-Request-Id`; the same ID appears in every log line and error body.

## Sign-in codes by SMS (Twilio, interim)

Until SMKC's own SMS gateway is approved, codes can go through Twilio Verify. Twilio writes the
message, makes the code and checks it.

1. In the Twilio console create a Verify service with SMS on and 6-digit codes.
2. Run `scripts\set-twilio-env.ps1` (repo root). It asks for the values and saves them in
   `.env.development` (`-EnvFile` for another file): `OTP_SENDER=twilio_verify`, `TWILIO_ACCOUNT_SID`
   and `TWILIO_AUTH_TOKEN` (an API key's SID and secret also work) and `TWILIO_VERIFY_SERVICE_SID`.
   It removes `OTP_FIXED_CODE`: the API refuses to start with both.
3. Restart the API. A trial account only sends to numbers verified in the Twilio console.

When SMKC's gateway is ready, set `OTP_SENDER=sms_http` and `SMS_GATEWAY_URL`; no code changes.

## Offline map tiles

`GET /api/v1/tiles/manifest` and `GET /api/v1/tiles/{z}/{x}/{y}.png` serve the folder set by
`TILE_DIR` (`storage/tiles` in development and production; left unset in test, because the e2e tests
expect no pack). The folder is git-ignored, so copy it to the server or build it there:

```bash
python -m venv .venv
.venv/Scripts/pip install osmium pillow
curl -LO https://download.geofabrik.de/asia/india/western-zone-latest.osm.pbf
.venv/Scripts/python scripts/build-tile-pack.py --pbf western-zone-latest.osm.pbf --out backend/storage/tiles
```

Run this from the repo root; it takes about 8 minutes and makes 28,046 tiles (zoom 12 to 18, 36 MB) for the
SMKMC area plus a margin. To change the area, pass `--bbox W S E N`. Never bulk-download tiles from
openstreetmap.org. Restart the API after the first install so `TILE_DIR` is read. The web app reads
`NEXT_PUBLIC_TILE_URL` at build time; the phone asks the manifest, uses the pack when one is installed, and saves
the area overview plus its wards (about 5 MB) for use without a network. Tile requests skip the
per-minute request limit.

## OpenAPI and generated clients

```bash
npm run openapi:export        # writes ../openapi/openapi.json (database must be reachable)
cd .. && npm run api:clients  # regenerates the web (TypeScript) and mobile (Dart) clients
```
