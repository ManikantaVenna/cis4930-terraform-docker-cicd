#!/usr/bin/env bash

set -euo pipefail

test_client="${TEST_CLIENT_CONTAINER:-test-client}"
web_url="${WEB_URL:-http://web}"
expected_page_text="Infrastructure deployed successfully"
expected_health_text='"status":"healthy"'
max_attempts=15

if ! docker inspect "$test_client" >/dev/null 2>&1; then
  echo "ERROR: required test container '$test_client' does not exist." >&2
  exit 1
fi

fetch_from_test_client() {
  local url="$1"
  local attempt

  for ((attempt = 1; attempt <= max_attempts; attempt++)); do
    if docker exec "$test_client" wget -qO- "$url" 2>/dev/null; then
      return 0
    fi
    sleep 1
  done

  echo "ERROR: '$url' was not reachable from '$test_client' after $max_attempts attempts." >&2
  return 1
}

page_response="$(fetch_from_test_client "$web_url/")"
if [[ "$page_response" != *"$expected_page_text"* ]]; then
  echo "ERROR: web page did not contain '$expected_page_text'." >&2
  exit 1
fi
echo "PASS: test-client reached web by container name and received the expected page."

health_response="$(fetch_from_test_client "$web_url/health")"
if [[ "$health_response" != *"$expected_health_text"* ]]; then
  echo "ERROR: health endpoint did not report healthy status." >&2
  exit 1
fi
echo "PASS: custom /health endpoint reported healthy status."

