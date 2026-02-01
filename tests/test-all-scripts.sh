#!/bin/bash
set -e

# Enable monitoring for test execution
export DD_MONITORING_ENABLED=true
export DD_MONITORING_SERVICE="dd-skill-test-testing"
export DD_MONITORING_ENV="ci"

# Comprehensive Script Testing with Datadog Observability
# Tests all scripts and logs results to Datadog

TEST_SERVICE="dd-skill-test-testing"
TEST_ENV="ci"
TEST_START=$(date +%s)
TEST_RUN_ID="test-$(date +%s)-$$"

echo "==================================="
echo "Datadog Skill - Comprehensive Test"
echo "==================================="
echo "Test Run ID: $TEST_RUN_ID"
echo "Service: $TEST_SERVICE"
echo "Environment: $TEST_ENV"
echo "Started: $(date)"
echo ""

# Check dependencies
echo "[CHECK] Verifying dependencies..."
MISSING_DEPS=()

for cmd in curl jq; do
  if ! command -v $cmd &> /dev/null; then
    echo "  [FAIL] Missing required command: $cmd"
    MISSING_DEPS+=("$cmd")
  else
    echo "  [OK] $cmd available"
  fi
done

if command -v bc &> /dev/null; then
  echo "  [OK] bc available"
else
  echo "  [WARN] bc not available (8 scripts will fail)"
fi

if [ ${#MISSING_DEPS[@]} -gt 0 ]; then
  echo ""
  echo "[ERROR] Missing required dependencies: ${MISSING_DEPS[*]}"
  exit 1
fi

echo ""

# Check environment
echo "[CHECK] Verifying environment..."
if [ -z "$DD_API_KEY" ]; then
  echo "  [FAIL] DD_API_KEY not set"
  exit 1
else
  echo "  [OK] DD_API_KEY set"
fi

if [ -z "$DD_APP_KEY" ]; then
  echo "  [FAIL] DD_APP_KEY not set"
  exit 1
else
  echo "  [OK] DD_APP_KEY set"
fi

DD_SITE=${DD_SITE:-datadoghq.com}
echo "  [OK] DD_SITE: $DD_SITE"
echo ""

# Function to send test log to Datadog
send_test_log() {
  local status="$1"
  local script="$2"
  local message="$3"
  local duration_ms="$4"

  LOG_PAYLOAD=$(cat <<EOFLOG
{
  "ddsource": "dd-skill-test-test",
  "ddtags": "env:${TEST_ENV},service:${TEST_SERVICE},test_run:${TEST_RUN_ID}",
  "hostname": "$(hostname)",
  "service": "${TEST_SERVICE}",
  "message": "${message}",
  "status": "${status}",
  "script": "${script}",
  "duration_ms": ${duration_ms},
  "timestamp": $(date +%s)000
}
EOFLOG
)

  curl -s -X POST "https://http-intake.logs.${DD_SITE}/api/v2/logs" \
    -H "DD-API-KEY: ${DD_API_KEY}" \
    -H "Content-Type: application/json" \
    -d "[${LOG_PAYLOAD}]" > /dev/null || true
}

# Function to send custom metric
send_test_metric() {
  local metric_name="$1"
  local value="$2"
  local tags="$3"

  METRIC_PAYLOAD=$(cat <<EOFMETRIC
{
  "series": [{
    "metric": "datadog.skill.test.${metric_name}",
    "points": [[$(date +%s), ${value}]],
    "type": "gauge",
    "tags": ["env:${TEST_ENV}", "service:${TEST_SERVICE}", "test_run:${TEST_RUN_ID}", ${tags}]
  }]
}
EOFMETRIC
)

  curl -s -X POST "https://api.${DD_SITE}/api/v2/series" \
    -H "DD-API-KEY: ${DD_API_KEY}" \
    -H "Content-Type: application/json" \
    -d "${METRIC_PAYLOAD}" > /dev/null || true
}

# Test counters
TOTAL_TESTS=0
PASSED_TESTS=0
FAILED_TESTS=0
SKIPPED_TESTS=0

# Array to store results
declare -a TEST_RESULTS

# Function to get current time in milliseconds (portable)
get_time_ms() {
  # Check if we're on macOS or Linux by testing date output
  local test_output=$(date +%s%3N 2>/dev/null)

  # If output contains 'N', it's BSD date (macOS) - use seconds * 1000
  if [[ "$test_output" == *"N"* ]]; then
    echo $(($(date +%s) * 1000))
  else
    # GNU date (Linux) - use milliseconds directly
    echo "$test_output"
  fi
}

# Function to test a script
test_script() {
  local script="$1"
  local test_name="$2"
  local test_cmd="$3"
  local expect_success="${4:-true}"

  TOTAL_TESTS=$((TOTAL_TESTS + 1))

  echo "[TEST $TOTAL_TESTS] $test_name"
  echo "  Script: $script"
  echo "  Command: $test_cmd"

  local start_time=$(get_time_ms)
  local status="passed"
  local output=""

  # Run test
  if eval "$test_cmd" > /tmp/test_output_$$.txt 2>&1; then
    if [ "$expect_success" = "true" ]; then
      echo "  [PASS] Command succeeded"
      PASSED_TESTS=$((PASSED_TESTS + 1))
      status="passed"
    else
      echo "  [FAIL] Expected failure but succeeded"
      FAILED_TESTS=$((FAILED_TESTS + 1))
      status="failed"
    fi
  else
    if [ "$expect_success" = "false" ]; then
      echo "  [PASS] Expected failure occurred"
      PASSED_TESTS=$((PASSED_TESTS + 1))
      status="passed"
    else
      echo "  [FAIL] Command failed"
      cat /tmp/test_output_$$.txt | head -10
      FAILED_TESTS=$((FAILED_TESTS + 1))
      status="failed"
    fi
  fi

  local end_time=$(get_time_ms)
  local duration=$((end_time - start_time))

  echo "  Duration: ${duration}ms"
  echo ""

  # Log to Datadog
  send_test_log "$status" "$script" "$test_name" "$duration"
  send_test_metric "execution_time" "$duration" "\"script:${script}\",\"status:${status}\""

  TEST_RESULTS+=("$status|$script|$test_name|${duration}ms")

  rm -f /tmp/test_output_$$.txt
}

echo "==================================="
echo "Testing Scripts"
echo "==================================="
echo ""

# Test 1: verify-setup.sh
test_script "verify-setup.sh" "Verify setup" "bash scripts/verify-setup.sh" "false"

# Test 2: query-apm.sh - help
test_script "query-apm.sh" "Help flag" "bash scripts/query-apm.sh --help" "true"

# Test 3: query-apm.sh - with service
test_script "query-apm.sh" "Query APM for github-actions service" "bash scripts/query-apm.sh --service github-actions --duration 1h" "true"

# Test 4: query-security-signals.sh
test_script "query-security-signals.sh" "Query security signals" "bash scripts/query-security-signals.sh --duration 24h --service github-actions" "true"

# Test 5: search-logs.sh
test_script "search-logs.sh" "Search error logs" "bash scripts/search-logs.sh --query 'status:error' --duration 1h" "true"

# Test 6: query-watchdog.sh
test_script "query-watchdog.sh" "Query Watchdog anomalies" "bash scripts/query-watchdog.sh --duration 24h --service github-actions" "true"

# Test 7: query-metrics.sh
test_script "query-metrics.sh" "Query metrics" "bash scripts/query-metrics.sh --metric 'system.cpu.user' --duration 1h" "true"

# Test 8: analyze-usage-cost.sh
test_script "analyze-usage-cost.sh" "Analyze usage costs" "bash scripts/analyze-usage-cost.sh --duration 7d --product all" "true"

# Test 9: query-slos.sh
test_script "query-slos.sh" "Query SLOs" "bash scripts/query-slos.sh" "true"

# Test 10: manage-monitors.sh - list
test_script "manage-monitors.sh" "List monitors" "bash scripts/manage-monitors.sh list" "true"

# Test 11: trigger-workflow.sh - list
test_script "trigger-workflow.sh" "List workflows" "bash scripts/trigger-workflow.sh list" "true"

# Test 12: manage-incidents.sh - list
test_script "manage-incidents.sh" "List incidents" "bash scripts/manage-incidents.sh list" "true"

# Test 13: query-service-catalog.sh
test_script "query-service-catalog.sh" "List services" "bash scripts/query-service-catalog.sh list" "true"

# Test 14: manage-synthetics.sh
test_script "manage-synthetics.sh" "List synthetic tests" "bash scripts/manage-synthetics.sh list" "true"

# Test 15: query-database.sh
test_script "query-database.sh" "Query database" "bash scripts/query-database.sh --host postgres-prod --duration 1h" "true"

# Test 16: query-rum.sh
test_script "query-rum.sh" "Query RUM" "bash scripts/query-rum.sh --application test-app --duration 1h" "true"

# Test 17: analyze-llm.sh (might fail - bc dependency)
if command -v bc &> /dev/null; then
  test_script "analyze-llm.sh" "Analyze LLM" "bash scripts/analyze-llm.sh --service vibecode-webgui --duration 24h" "true"
else
  echo "[SKIP] analyze-llm.sh (bc not available)"
  SKIPPED_TESTS=$((SKIPPED_TESTS + 1))
  TOTAL_TESTS=$((TOTAL_TESTS + 1))
fi

# Test 18: calculate-error-budget.sh
if command -v bc &> /dev/null; then
  test_script "calculate-error-budget.sh" "Calculate error budget" "bash scripts/calculate-error-budget.sh --service github-actions" "true"
else
  echo "[SKIP] calculate-error-budget.sh (bc not available)"
  SKIPPED_TESTS=$((SKIPPED_TESTS + 1))
  TOTAL_TESTS=$((TOTAL_TESTS + 1))
fi

# Test 19: investigate-service.sh
if command -v bc &> /dev/null; then
  test_script "investigate-service.sh" "Investigate service" "bash scripts/investigate-service.sh --service github-actions --duration 1h" "true"
else
  echo "[SKIP] investigate-service.sh (bc not available)"
  SKIPPED_TESTS=$((SKIPPED_TESTS + 1))
  TOTAL_TESTS=$((TOTAL_TESTS + 1))
fi

# Calculate test duration
TEST_END=$(date +%s)
TEST_DURATION=$((TEST_END - TEST_START))

echo "==================================="
echo "Test Summary"
echo "==================================="
echo "Total Tests: $TOTAL_TESTS"
echo "Passed: $PASSED_TESTS"
echo "Failed: $FAILED_TESTS"
echo "Skipped: $SKIPPED_TESTS"
echo "Duration: ${TEST_DURATION}s"
echo ""

# Send summary metrics
send_test_metric "total" "$TOTAL_TESTS" ""
send_test_metric "passed" "$PASSED_TESTS" ""
send_test_metric "failed" "$FAILED_TESTS" ""
send_test_metric "skipped" "$SKIPPED_TESTS" ""
send_test_metric "duration" "$TEST_DURATION" ""

# Calculate success rate
if [ $TOTAL_TESTS -gt 0 ]; then
  SUCCESS_RATE=$((PASSED_TESTS * 100 / TOTAL_TESTS))
  send_test_metric "success_rate" "$SUCCESS_RATE" ""
  echo "Success Rate: ${SUCCESS_RATE}%"
fi

echo ""
echo "==================================="
echo "Detailed Results"
echo "==================================="
for result in "${TEST_RESULTS[@]}"; do
  IFS='|' read -r status script test_name duration <<< "$result"
  printf "%-10s %-30s %-50s %s\n" "[$status]" "$script" "$test_name" "$duration"
done

echo ""
echo "==================================="
echo "Datadog Observability"
echo "==================================="
echo "Test logs and metrics sent to Datadog:"
echo "  Service: $TEST_SERVICE"
echo "  Environment: $TEST_ENV"
echo "  Test Run ID: $TEST_RUN_ID"
echo ""
echo "View in Datadog:"
echo "  Logs: https://app.${DD_SITE}/logs?query=service:${TEST_SERVICE}%20test_run:${TEST_RUN_ID}"
echo "  Metrics: https://app.${DD_SITE}/metric/explorer?query=datadog.skill.test.*"
echo ""

# Exit with failure if any tests failed
if [ $FAILED_TESTS -gt 0 ]; then
  echo "[RESULT] FAILED - $FAILED_TESTS test(s) failed"
  exit 1
else
  echo "[RESULT] PASSED - All tests passed"
  exit 0
fi
