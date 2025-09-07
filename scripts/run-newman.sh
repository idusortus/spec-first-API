#!/usr/bin/env bash
set -euo pipefail

# Run the E-commerce Postman collection with Newman and generate reports.
# Usage:
#   scripts/run-newman.sh [-e local|dev|/path/to/env.json] [-r "cli,json,junit,htmlextra"] \
#                         [-o output/dir] [-i iterations] [-d data.json] [--bail]
#   scripts/run-newman.sh -h

usage() {
  cat <<'USAGE'
Run the E-commerce Postman collection with Newman and generate reports.

Options:
  -e, --env <local|dev|path>  Environment to use (default: local). Accepts 'local', 'dev', or a path to a Postman environment JSON.
  -r, --reporters <list>      Comma-separated reporters (default: cli,json,junit). Add 'htmlextra' if installed.
  -o, --output-dir <dir>      Output directory for reports (default: framework/examples/postman/reports).
  -i, --iterations <n>        Iteration count (default: 1).
  -d, --data <file>           Data file (JSON/CSV) for data-driven runs.
  -c, --collection <file>     Override collection path.
      --bail                  Stop on first failure.
  --skip-precheck            Skip connectivity precheck to baseUrl.
  -h, --help                  Show this help.

Examples:
  scripts/run-newman.sh -e local -r "cli,json,junit,htmlextra"
  scripts/run-newman.sh -e dev -o reports/newman --bail
  scripts/run-newman.sh -e framework/examples/postman/custom.env.json -i 3 -d data/orders.csv
USAGE
}

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd -P)"
COLLECTION="${ROOT_DIR}/framework/examples/postman/ecommerce-api.postman_collection.json"
ENV_CHOICE="local"
REPORTERS="cli,json,junit"
OUTPUT_DIR="${ROOT_DIR}/framework/examples/postman/reports"
ITERATIONS=1
DATA_FILE=""
BAIL=""
TIMESTAMP="$(date +%Y%m%d-%H%M%S)"
SKIP_PRECHECK=0

# Parse arguments
while [[ $# -gt 0 ]]; do
  case "$1" in
    -e|--env) ENV_CHOICE="$2"; shift 2;;
    -r|--reporters) REPORTERS="$2"; shift 2;;
    -o|--out|--output-dir) OUTPUT_DIR="$2"; shift 2;;
    -i|--iterations) ITERATIONS="$2"; shift 2;;
    -d|--data) DATA_FILE="$2"; shift 2;;
    -c|--collection) COLLECTION="$2"; shift 2;;
  --bail) BAIL="--bail"; shift;;
  --skip-precheck) SKIP_PRECHECK=1; shift;;
    -h|--help) usage; exit 0;;
    *) echo "Unknown argument: $1"; usage; exit 1;;
  esac
done

# Resolve environment file
ENV_FILE=""
case "$ENV_CHOICE" in
  local)
    ENV_FILE="${ROOT_DIR}/framework/examples/postman/ecommerce-api-local.postman_environment.json";;
  dev)
    ENV_FILE="${ROOT_DIR}/framework/examples/postman/ecommerce-api-dev.postman_environment.json";;
  *)
    ENV_FILE="$ENV_CHOICE";;
esac

if [[ ! -f "$ENV_FILE" ]]; then
  echo "Environment file not found: $ENV_FILE" >&2
  exit 1
fi

if [[ ! -f "$COLLECTION" ]]; then
  echo "Collection file not found: $COLLECTION" >&2
  exit 1
fi

mkdir -p "$OUTPUT_DIR"

# Check for newman
if ! command -v newman >/dev/null 2>&1; then
  echo "Newman is not installed. Install with: npm install -g newman newman-reporter-htmlextra" >&2
  exit 127
fi

# Helper: extract baseUrl value from the provided environment JSON (best-effort, no jq required)
get_base_url_from_env() {
  awk '
    /"key"\s*:\s*"baseUrl"/ { f=1; next }
    f && /"value"\s*:/ { if (match($0, /"value"\s*:\s*"([^"]+)"/, a)) { print a[1]; exit } }
  ' "$ENV_FILE"
}

# Preflight connectivity check to avoid long failing runs when API is down
if [[ "$SKIP_PRECHECK" -eq 0 ]]; then
  if command -v curl >/dev/null 2>&1; then
    BASE_URL=$(get_base_url_from_env)
    if [[ -z "$BASE_URL" ]]; then
      # fallback to collection-level default if present
      BASE_URL="$(awk '/\"key\"\s*:\s*\"baseUrl\"/ { f=1; next } f && /\"value\"\s*:/ { if (match($0, /\"value\"\s*:\s*\"([^\"]+)\"/, a)) { print a[1]; exit } }' "$COLLECTION")"
    fi
    if [[ -n "$BASE_URL" ]]; then
      # Trim trailing slashes
      BASE_URL=${BASE_URL%/}
      echo "Precheck: probing $BASE_URL ..."
      set +e
      curl -sS --max-time 3 -o /dev/null -w "%{http_code}" "$BASE_URL" >/tmp/newman_precheck_code 2>/tmp/newman_precheck_err
      CURL_EXIT=$?
      set -e
      if [[ $CURL_EXIT -ne 0 ]]; then
        echo "Connectivity precheck failed (curl exit $CURL_EXIT). Is the API running at $BASE_URL?" >&2
        echo "Tip: start your API, update baseUrl in the environment, or re-run with --skip-precheck to bypass." >&2
        exit 1
      fi
    fi
  else
    echo "Warning: curl not found. Skipping connectivity precheck." >&2
  fi
fi

# Build reporter export args based on selected reporters
EXPORT_ARGS=()
IFS=',' read -ra REPS <<<"$REPORTERS"
for rep in "${REPS[@]}"; do
  case "$rep" in
    json)
      EXPORT_ARGS+=("--reporter-json-export" "${OUTPUT_DIR}/newman-${TIMESTAMP}.json");;
    junit)
      EXPORT_ARGS+=("--reporter-junit-export" "${OUTPUT_DIR}/newman-${TIMESTAMP}.xml");;
    htmlextra)
      # Check if htmlextra reporter is installed; if not, drop it gracefully
      if command -v node >/dev/null 2>&1 && node -e "require.resolve('newman-reporter-htmlextra')" >/dev/null 2>&1; then
        EXPORT_ARGS+=("--reporter-htmlextra-export" "${OUTPUT_DIR}/newman-${TIMESTAMP}.html")
      else
        echo "Warning: newman-reporter-htmlextra not found. Removing 'htmlextra' from reporters." >&2
        # Remove from reporter list string
        REPORTERS=$(echo "$REPORTERS" | sed 's/,\?htmlextra\|htmlextra,\?//g' | sed 's/,,/,/g' | sed 's/^,\|,$//g')
      fi
      ;;
  esac
done

# Compose command
CMD=(newman run "$COLLECTION" -e "$ENV_FILE" -r "$REPORTERS" --iteration-count "$ITERATIONS" $BAIL)

if [[ -n "$DATA_FILE" ]]; then
  CMD+=( -d "$DATA_FILE" )
fi

CMD+=("${EXPORT_ARGS[@]}")

echo "Running: ${CMD[*]}"
"${CMD[@]}"

echo
echo "Reports written to: $OUTPUT_DIR"
ls -1 "$OUTPUT_DIR" | sed 's/^/ - /'
