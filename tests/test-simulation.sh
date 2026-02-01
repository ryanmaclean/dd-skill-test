#!/bin/bash
set -e

# Simulation Testing Framework for Datadog Skill
# Tests scripts against mock API with various failure scenarios

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
MOCK_LIB="$SCRIPT_DIR/scripts/lib/mock-datadog-api.sh"

# Load mock API functions
source "$MOCK_LIB"

# Test configuration
TEST_START=$(date +%s)
TOTAL_TESTS=0
PASSED_TESTS=0
FAILED_TESTS=0

# Test results
declare -a TEST_RESULTS

echo "==========================================="
echo "Datadog Skill - Simulation Testing"
echo "==========================================="
echo "Started: $(date)"
echo ""

# Test scenarios to run
SCENARIOS=("normal" "high_latency" "errors" "rate_limit")

# Function to run test with mock API
run_simulation_test() {
    local test_name="$1"
    local scenario="$2"
    local script_cmd="$3"
    local expect_success="${4:-true}"

    TOTAL_TESTS=$((TOTAL_TESTS + 1))

    echo "[TEST $TOTAL_TESTS] $test_name (Scenario: $scenario)"
    echo "  Command: $script_cmd"

    # Configure to use mock API
    export MOCK_SCENARIO="$scenario"
    export DD_SITE="localhost:9999"
    export DD_API_KEY="mock-api-key"
    export DD_APP_KEY="mock-app-key"
    export DD_MONITORING_ENABLED=false  # Disable monitoring for simulation tests

    local start_time=$(date +%s)
    local status="passed"

    # Run test
    if eval "$script_cmd" > /tmp/sim_test_output_$$.txt 2>&1; then
        if [ "$expect_success" = "true" ]; then
            echo "  [PASS] Command succeeded as expected"
            PASSED_TESTS=$((PASSED_TESTS + 1))
            status="passed"
        else
            echo "  [FAIL] Expected failure but succeeded"
            cat /tmp/sim_test_output_$$.txt | head -5
            FAILED_TESTS=$((FAILED_TESTS + 1))
            status="failed"
        fi
    else
        local exit_code=$?
        if [ "$expect_success" = "false" ]; then
            echo "  [PASS] Failed as expected (exit code: $exit_code)"
            PASSED_TESTS=$((PASSED_TESTS + 1))
            status="passed"
        else
            echo "  [FAIL] Command failed unexpectedly (exit code: $exit_code)"
            cat /tmp/sim_test_output_$$.txt | head -10
            FAILED_TESTS=$((FAILED_TESTS + 1))
            status="failed"
        fi
    fi

    local end_time=$(date +%s)
    local duration=$((end_time - start_time))

    echo "  Duration: ${duration}s"
    echo ""

    TEST_RESULTS+=("$status|$scenario|$test_name|${duration}s")

    rm -f /tmp/sim_test_output_$$.txt
}

# Check if mock server is needed
if ! mock_server_status >/dev/null 2>&1; then
    echo "[INFO] Starting mock Datadog API server..."
    start_mock_server
    sleep 3

    if ! mock_server_status >/dev/null 2>&1; then
        echo "[ERROR] Failed to start mock server"
        exit 1
    fi
fi

echo "==========================================="
echo "Running Simulation Tests"
echo "==========================================="
echo ""

# Scenario 1: Normal operation
echo "--- Scenario: Normal Operation ---"
run_simulation_test "Query APM (normal)" "normal" \
    "bash scripts/query-apm.sh --service test-service --duration 1h" "true"

run_simulation_test "Search logs (normal)" "normal" \
    "bash scripts/search-logs.sh --query 'status:error' --duration 1h" "true"

run_simulation_test "Query security signals (normal)" "normal" \
    "bash scripts/query-security-signals.sh --duration 24h" "true"

run_simulation_test "Query metrics (normal)" "normal" \
    "bash scripts/query-metrics.sh --metric 'system.cpu.user' --duration 1h" "true"

# Scenario 2: High latency
echo "--- Scenario: High Latency ---"
run_simulation_test "Query APM (slow API)" "high_latency" \
    "timeout 10 bash scripts/query-apm.sh --service test-service --duration 1h" "false"

run_simulation_test "Search logs (slow API)" "high_latency" \
    "timeout 10 bash scripts/search-logs.sh --query 'status:error' --duration 1h" "false"

# Scenario 3: API errors
echo "--- Scenario: API Errors ---"
run_simulation_test "Query APM (API error)" "errors" \
    "bash scripts/query-apm.sh --service test-service --duration 1h" "false"

run_simulation_test "Search logs (API error)" "errors" \
    "bash scripts/search-logs.sh --query 'status:error' --duration 1h" "false"

run_simulation_test "Query security signals (API error)" "errors" \
    "bash scripts/query-security-signals.sh --duration 24h" "false"

# Scenario 4: Rate limiting
echo "--- Scenario: Rate Limiting ---"
run_simulation_test "Query APM (rate limited)" "rate_limit" \
    "bash scripts/query-apm.sh --service test-service --duration 1h" "false"

run_simulation_test "Search logs (rate limited)" "rate_limit" \
    "bash scripts/search-logs.sh --query 'status:error' --duration 1h" "false"

# Calculate test duration
TEST_END=$(date +%s)
TEST_DURATION=$((TEST_END - TEST_START))

echo "==========================================="
echo "Simulation Test Summary"
echo "==========================================="
echo "Total Tests: $TOTAL_TESTS"
echo "Passed: $PASSED_TESTS"
echo "Failed: $FAILED_TESTS"
echo "Duration: ${TEST_DURATION}s"
echo ""

# Calculate success rate
if [ $TOTAL_TESTS -gt 0 ]; then
    SUCCESS_RATE=$((PASSED_TESTS * 100 / TOTAL_TESTS))
    echo "Success Rate: ${SUCCESS_RATE}%"
fi

echo ""
echo "==========================================="
echo "Detailed Results"
echo "==========================================="
for result in "${TEST_RESULTS[@]}"; do
    IFS='|' read -r status scenario test_name duration <<< "$result"
    printf "%-10s %-20s %-50s %s\n" "[$status]" "$scenario" "$test_name" "$duration"
done

echo ""
echo "==========================================="
echo "Mock Server"
echo "==========================================="
mock_server_status

echo ""
echo "To stop mock server:"
echo "  source scripts/lib/mock-datadog-api.sh && stop_mock_server"
echo ""

# Exit with failure if any tests failed
if [ $FAILED_TESTS -gt 0 ]; then
    echo "[RESULT] FAILED - $FAILED_TESTS test(s) failed"
    exit 1
else
    echo "[RESULT] PASSED - All simulation tests passed"
    exit 0
fi
