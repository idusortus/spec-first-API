# E-commerce API Postman & Newman

This folder contains a complete Postman collection and environments for the E-commerce API, plus guidance for running automated tests with Newman.

## Files
- `ecommerce-api.postman_collection.json` — The collection with folders for Authentication, Products, Cart, Orders, Customers. Includes tests and variable capture.
- `ecommerce-api-local.postman_environment.json` — Local environment variables (default baseUrl, tokens, ids).
- `ecommerce-api-dev.postman_environment.json` — Dev environment variables.
- `reports/` — Folder where Newman reports are written by the run script.

## Variables
Collection and environment variables used:
- `baseUrl` — API base (e.g., http://localhost:3000/v1)
- `apiKey` — Optional API key; added as `X-API-Key` header automatically if present.
- `accessToken` — General bearer token; default header uses this when role-specific tokens not set.
- `customerAccessToken` — Captured by "Login as Customer".
- `adminAccessToken` — Captured by "Login as Admin".
- `refreshToken` — Captured from login; used by refresh.
- `productId`, `orderId`, `cartItemId` — Captured/used by tests.

Additionally, per-request you can set `authRole` (request variable) to `customer` or `admin` to force which token is used when sending the Authorization header.

## Using in Postman (manual)
1. Import `ecommerce-api.postman_collection.json`.
2. Import one environment (local or dev) and select it.
3. Run Authentication → Login as Customer or Login as Admin to populate tokens.
4. Run other folders. The Authorization header is injected automatically.
5. Check the "Negative Tests" folder for error-path assertions.

## Run with Newman (CLI)
Prerequisites:
- Node.js 18+
- Newman installed globally:

```bash
npm install -g newman newman-reporter-htmlextra
```

Quick run (local env, CLI/JSON/JUnit reporters):

```bash
bash scripts/run-newman.sh -e local -r "cli,json,junit"
```

HTML report too (requires htmlextra):

```bash
bash scripts/run-newman.sh -e local -r "cli,json,junit,htmlextra"
```

Run against dev env:

```bash
bash scripts/run-newman.sh -e dev --bail
```

Provide a custom environment file:

```bash
bash scripts/run-newman.sh -e framework/examples/postman/custom.env.json
```

Data-driven tests (optional):

```bash
bash scripts/run-newman.sh -e local -d data/orders.csv -i 3
```

Outputs:
- JSON: `framework/examples/postman/reports/newman-<timestamp>.json`
- JUnit XML: `framework/examples/postman/reports/newman-<timestamp>.xml`
- HTML (optional): `framework/examples/postman/reports/newman-<timestamp>.html`

Exit codes:
- 0: all tests passed
- non-zero: failures occurred (good for CI pipelines)

## Troubleshooting
- 401/403 responses on admin routes: run "Login as Admin" to refresh `adminAccessToken`.
- 401 on customer routes: run "Login as Customer"; confirm `customerAccessToken` set.
- baseUrl incorrect: edit the chosen environment file.
- Missing newman: install with `npm install -g newman`.
- htmlextra not found: install `newman-reporter-htmlextra` or remove it from `-r`.
- ECONNREFUSED for all requests: your API likely isn't running at `baseUrl`. The run script now performs a quick connectivity precheck and will stop early with guidance. Start the API, adjust `baseUrl`, or re-run with `--skip-precheck`.

## CI integration
- Use the script in CI jobs to generate machine-readable results (JSON/JUnit). Fail the job on non-zero exit.
- Artifacts: upload the contents of `framework/examples/postman/reports`.
