#!/usr/bin/env bash
# One Cypress process per spec. A failure or a runner crash in one spec
# does not skip the specs that follow. The script exits with the last
# non-zero code so CI still reports the run as failed.

set -u

browser="chrome"
config="cypress.config.js"
exit_code=0

shopt -s nullglob
specs=(Cypress/e2e/*.cy.js)
if [ "${#specs[@]}" -eq 0 ]; then
  echo "No specs found in Cypress/e2e"
  exit 1
fi

mkdir -p Cypress/reports
export CYPRESS_KEEP_SELECTED_PRODUCTS=1
rm -f Cypress/reports/selected-products.json

for spec in "${specs[@]}"; do
  echo "▶️ Starting ${spec}"
  set +e
  npx cypress run \
    --browser "$browser" \
    --config-file "$config" \
    --spec "$spec" \
    "$@"
  code=$?
  set -e
  if [ "$code" -ne 0 ]; then
    echo "⚠️ ${spec} finished with exit code ${code}. The next spec will still run."
    exit_code=$code
  else
    echo "✅ ${spec} finished."
  fi
done

echo "📊 Specs finished. Overall exit code: ${exit_code}"
exit "$exit_code"
