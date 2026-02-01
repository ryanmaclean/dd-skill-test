#!/bin/bash
# Comprehensive Test Suite for All Python Scripts
# Tests every command with DD observability enabled

set -e

TEST_START=$(date +%s)
TOTAL_TESTS=0
PASSED_TESTS=0
FAILED_TESTS=0
TEST_RUN_ID="test-$(date +%s)-$$"

echo "========================================"
echo "Datadog Skill - Comprehensive Python Test"
echo "========================================"
echo "Test Run ID: $TEST_RUN_ID"
echo "Started: $(date)"
echo ""

# Activate venv if it exists
if [ -f ".venv/bin/activate" ]; then
    echo "[INFO] Activating virtual environment..."
    source .venv/bin/activate
fi

# Enable DD observability for testing
export DD_MONITORING_ENABLED=true
export DD_MONITORING_SERVICE="dd-skill-test-testing"
export DD_MONITORING_ENV="ci"

# Check prerequisites
echo "[CHECK] Prerequisites..."
if ! command -v python3 &> /dev/null; then
    echo "  [FAIL] python3 not found"
    exit 1
fi
echo "  [OK] python3 available"

if [ -z "$DD_API_KEY" ] || [ -z "$DD_APP_KEY" ]; then
    echo "  [WARN] DD_API_KEY or DD_APP_KEY not set - some tests will fail"
fi

# Check Python dependencies
if ! python3 -c "import requests" 2>/dev/null; then
    echo "  [FAIL] Python dependencies not installed"
    echo "  Run: pip3 install -r requirements.txt"
    exit 1
fi
echo "  [OK] Python dependencies installed"
echo ""

# Test function
test_command() {
    local test_name="$1"
    local command="$2"
    local expect_success="${3:-true}"

    TOTAL_TESTS=$((TOTAL_TESTS + 1))

    echo "[TEST $TOTAL_TESTS] $test_name"
    echo "  Command: $command"

    if eval "$command" > /tmp/test_output_$$.txt 2>&1; then
        if [ "$expect_success" = "true" ]; then
            echo "  [PASS] Command succeeded"
            PASSED_TESTS=$((PASSED_TESTS + 1))
        else
            echo "  [FAIL] Expected failure but succeeded"
            FAILED_TESTS=$((FAILED_TESTS + 1))
        fi
    else
        if [ "$expect_success" = "false" ]; then
            echo "  [PASS] Failed as expected"
            PASSED_TESTS=$((PASSED_TESTS + 1))
        else
            echo "  [FAIL] Command failed unexpectedly"
            cat /tmp/test_output_$$.txt | head -10
            FAILED_TESTS=$((FAILED_TESTS + 1))
        fi
    fi

    rm -f /tmp/test_output_$$.txt
    echo ""
}

echo "========================================"
echo "Testing CLI"
echo "========================================"
echo ""

# Test 1: CLI help
test_command "CLI help" "./dd --help"

# Test 2: CLI without args
test_command "CLI without args" "./dd" "false"

echo "========================================"
echo "Testing Context & Verification"
echo "========================================"
echo ""

# Test 3: Detect context
test_command "Detect context" "./dd context"

# Test 4: Detect context JSON
test_command "Detect context (JSON)" "./dd context --json"

# Test 5: Verify setup (will fail without API keys)
test_command "Verify setup" "./dd verify" "false"

echo "========================================"
echo "Testing Query Operations"
echo "========================================"
echo ""

# Test 6: Query APM help
test_command "Query APM help" "./dd apm --help"

# Test 7: Query APM (will fail without valid service)
test_command "Query APM" "./dd apm --service test-service --duration 1h --json" "false"

# Test 8: Search logs help
test_command "Search logs help" "./dd logs --help"

# Test 9: Query security help
test_command "Query security help" "./dd security --help"

# Test 10: Query watchdog help
test_command "Query watchdog help" "./dd watchdog --help"

# Test 11: Query metrics help
test_command "Query metrics help" "./dd metrics --help"

# Test 12: Query SLOs help
test_command "Query SLOs help" "./dd slos --help"

# Test 13: Query database help
test_command "Query database help" "./dd database --help"

# Test 14: Query catalog help
test_command "Query catalog help" "./dd catalog --help"

# Test 15: Analyze LLM help
test_command "Analyze LLM help" "./dd llm --help"

# Test 16: Analyze cost help
test_command "Analyze cost help" "./dd cost --help"

echo "========================================"
echo "Testing Smart Operations"
echo "========================================"
echo ""

# Test 17: Health check help
test_command "Health check help" "./dd health --help"

# Test 18: Deploy check help
test_command "Deploy check help" "./dd deploy --help"

# Test 19: Investigate help
test_command "Investigate help" "./dd investigate --help"

echo "========================================"
echo "Testing Automation Operations"
echo "========================================"
echo ""

# Test 20: Manage monitors help
test_command "Manage monitors help" "./dd monitors --help"

# Test 21: Create dashboard help
test_command "Create dashboard help" "./dd dashboards --help"

# Test 22: Manage incidents help
test_command "Manage incidents help" "./dd incidents --help"

# Test 23: Trigger workflow help
test_command "Trigger workflow help" "./dd workflows --help"

# Test 24: Manage synthetics help
test_command "Manage synthetics help" "./dd synthetics --help"

echo "========================================"
echo "Testing Python Script Imports"
echo "========================================"
echo ""

# Test all Python scripts can be imported
for script in python/*.py; do
    if [ "$script" = "python/dd.py" ]; then
        continue
    fi

    script_name=$(basename "$script")
    test_command "Import $script_name" "python3 -c 'import sys; sys.path.insert(0, \"python/lib\"); exec(open(\"$script\").read(), {\"__name__\": \"__test__\"})'" "true"
done

echo "========================================"
echo "Testing Base Libraries"
echo "========================================"
echo ""

# Test 25: Import base_script
test_command "Import base_script" "python3 -c 'import sys; sys.path.insert(0, \"python/lib\"); from base_script import BaseScript, QueryScript, AutomationScript'"

# Test 26: Import formatters
test_command "Import formatters" "python3 -c 'import sys; sys.path.insert(0, \"python/lib\"); from formatters import OutputFormatter, ConversationalFormatter'"

# Test 27: Import dd_observability
test_command "Import dd_observability" "python3 -c 'import sys; sys.path.insert(0, \"python/lib\"); from dd_observability import init_observability, finalize_observability'"

# Test 28: Import datadog_client
test_command "Import datadog_client" "python3 -c 'import sys; sys.path.insert(0, \"python/lib\"); from datadog_client import DatadogClient'"

# Test 29: Import context_detector
test_command "Import context_detector" "python3 -c 'import sys; sys.path.insert(0, \"python/lib\"); from context_detector import detect_context'"

echo "========================================"
echo "Testing DD Observability"
echo "========================================"
echo ""

# Test 30: Observability initialization
test_command "Observability init" "python3 -c 'import sys; sys.path.insert(0, \"python/lib\"); from dd_observability import init_observability, finalize_observability; obs = init_observability(\"test\"); obs.log_info(\"test\"); finalize_observability(0)'"

# Test 31: Observability span
test_command "Observability span" "python3 -c 'import sys; sys.path.insert(0, \"python/lib\"); from dd_observability import init_observability, finalize_observability; obs = init_observability(\"test\"); \
with obs.span(\"test_operation\"): \
    obs.log_info(\"inside span\"); \
finalize_observability(0)'"

# Test 32: Observability metrics
test_command "Observability metrics" "python3 -c 'import sys; sys.path.insert(0, \"python/lib\"); from dd_observability import init_observability, finalize_observability; obs = init_observability(\"test\"); \
obs.gauge(\"test.metric\", 42); \
obs.count(\"test.count\", 1); \
finalize_observability(0)'"

echo "========================================"
echo "Testing JSON Output Mode"
echo "========================================"
echo ""

# Test 33: Context JSON output
test_command "Context JSON" "./dd context --json | python3 -m json.tool > /dev/null"

echo "========================================"
echo "Testing Error Handling"
echo "========================================"
echo ""

# Test 34: Invalid command
test_command "Invalid command" "./dd invalid-command" "false"

# Test 35: Missing required argument
test_command "Missing service argument" "./dd apm" "false"

# Test 36: Invalid duration format
test_command "Invalid duration" "./dd apm --service test --duration invalid" "false"

echo "========================================"
echo "Testing Context Detection"
echo "========================================"
echo ""

# Test 37: Context detection methods
test_command "Context detection" "python3 -c 'import sys; sys.path.insert(0, \"python/lib\"); \
from context_detector import ContextDetector; \
detector = ContextDetector(\".\"); \
context = detector.detect(); \
print(f\"Service: {context.service_name}\")'"

echo "========================================"
echo "Testing Formatters"
echo "========================================"
echo ""

# Test 38: Output formatter
test_command "Output formatter" "python3 -c 'import sys; sys.path.insert(0, \"python/lib\"); \
from formatters import OutputFormatter; \
fmt = OutputFormatter(); \
print(fmt.format_count(42, \"endpoint\")); \
print(fmt.format_duration_ms(1500)); \
print(fmt.format_status(\"ok\"))'"

# Test 39: Conversational formatter
test_command "Conversational formatter" "python3 -c 'import sys; sys.path.insert(0, \"python/lib\"); \
from formatters import ConversationalFormatter; \
fmt = ConversationalFormatter(\"test-service\", \"test_op\"); \
print(fmt.format_header(\"ok\"))'"

echo "========================================"
echo "Testing Script Help Messages"
echo "========================================"
echo ""

# Test all scripts have help
SCRIPTS=(
    "apm"
    "logs"
    "security"
    "watchdog"
    "metrics"
    "slos"
    "database"
    "catalog"
    "llm"
    "cost"
    "monitors"
    "dashboards"
    "incidents"
    "workflows"
    "synthetics"
    "health"
    "deploy"
    "investigate"
    "verify"
)

for cmd in "${SCRIPTS[@]}"; do
    test_command "$cmd help message" "./dd $cmd --help"
done

# Calculate test duration
TEST_END=$(date +%s)
TEST_DURATION=$((TEST_END - TEST_START))

echo "========================================"
echo "Test Summary"
echo "========================================"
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
echo "========================================"
echo "Observability Data"
echo "========================================"
echo "Test execution data sent to Datadog:"
echo "  Service: dd-skill-test-testing"
echo "  Environment: ci"
echo "  Test Run ID: $TEST_RUN_ID"
echo ""
echo "View in Datadog:"
echo "  Logs: https://app.datadoghq.com/logs?query=service:dd-skill-test-testing%20test_run:$TEST_RUN_ID"
echo "  Metrics: https://app.datadoghq.com/metric/explorer?query=datadog.skill.*"
echo ""

# Exit with failure if any tests failed
if [ $FAILED_TESTS -gt 0 ]; then
    echo "[RESULT] FAILED - $FAILED_TESTS test(s) failed"
    exit 1
else
    echo "[RESULT] PASSED - All tests passed"
    exit 0
fi
