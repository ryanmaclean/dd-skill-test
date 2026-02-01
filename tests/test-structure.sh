#!/bin/bash
# Test script structure and imports without requiring API keys

set -e

TOTAL_TESTS=0
PASSED_TESTS=0
FAILED_TESTS=0

echo "========================================"
echo "Datadog Skill - Structure Test"
echo "========================================"
echo "Testing without API dependencies"
echo ""

test_check() {
    local test_name="$1"
    local check="$2"

    TOTAL_TESTS=$((TOTAL_TESTS + 1))
    echo -n "[TEST $TOTAL_TESTS] $test_name ... "

    if eval "$check" > /dev/null 2>&1; then
        echo "PASS"
        PASSED_TESTS=$((PASSED_TESTS + 1))
    else
        echo "FAIL"
        FAILED_TESTS=$((FAILED_TESTS + 1))
    fi
}

echo "=== File Structure ==="
test_check "dd CLI wrapper exists" "[ -f ./dd ]"
test_check "dd CLI is executable" "[ -x ./dd ]"
test_check "Python CLI exists" "[ -f python/dd.py ]"
test_check "requirements.txt exists" "[ -f requirements.txt ]"

echo ""
echo "=== Core Libraries ==="
test_check "base_script.py exists" "[ -f python/lib/base_script.py ]"
test_check "formatters.py exists" "[ -f python/lib/formatters.py ]"
test_check "dd_observability.py exists" "[ -f python/lib/dd_observability.py ]"
test_check "datadog_client.py exists" "[ -f python/lib/datadog_client.py ]"
test_check "context_detector.py exists" "[ -f python/lib/context_detector.py ]"
test_check "health_analyzer.py exists" "[ -f python/lib/health_analyzer.py ]"

echo ""
echo "=== Query Scripts ==="
test_check "query_apm.py exists" "[ -f python/query_apm.py ]"
test_check "search_logs.py exists" "[ -f python/search_logs.py ]"
test_check "query_security_signals.py exists" "[ -f python/query_security_signals.py ]"
test_check "query_watchdog.py exists" "[ -f python/query_watchdog.py ]"
test_check "query_metrics.py exists" "[ -f python/query_metrics.py ]"
test_check "query_slos.py exists" "[ -f python/query_slos.py ]"
test_check "query_database.py exists" "[ -f python/query_database.py ]"
test_check "query_service_catalog.py exists" "[ -f python/query_service_catalog.py ]"
test_check "analyze_llm.py exists" "[ -f python/analyze_llm.py ]"
test_check "analyze_usage_cost.py exists" "[ -f python/analyze_usage_cost.py ]"
test_check "calculate_error_budget.py exists" "[ -f python/calculate_error_budget.py ]"

echo ""
echo "=== Automation Scripts ==="
test_check "manage_monitors.py exists" "[ -f python/manage_monitors.py ]"
test_check "create_dashboard.py exists" "[ -f python/create_dashboard.py ]"
test_check "manage_incidents.py exists" "[ -f python/manage_incidents.py ]"
test_check "trigger_workflow.py exists" "[ -f python/trigger_workflow.py ]"
test_check "manage_synthetics.py exists" "[ -f python/manage_synthetics.py ]"

echo ""
echo "=== Smart Operations ==="
test_check "smart_health.py exists" "[ -f python/smart_health.py ]"
test_check "deploy_check.py exists" "[ -f python/deploy_check.py ]"
test_check "detect_context.py exists" "[ -f python/detect_context.py ]"
test_check "investigate_service.py exists" "[ -f python/investigate_service.py ]"
test_check "verify_setup.py exists" "[ -f python/verify_setup.py ]"

echo ""
echo "=== Python Syntax ==="
for script in python/*.py; do
    script_name=$(basename "$script")
    test_check "$script_name syntax" "python3 -m py_compile $script"
done

for lib in python/lib/*.py; do
    lib_name=$(basename "$lib")
    test_check "lib/$lib_name syntax" "python3 -m py_compile $lib"
done

echo ""
echo "=== Executable Permissions ==="
for script in python/*.py; do
    script_name=$(basename "$script")
    test_check "$script_name has shebang" "head -1 $script | grep -q '^#!/usr/bin/env python3'"
done

echo ""
echo "=== CLI Help Messages ==="
test_check "CLI shows help" "./dd --help | grep -q 'Query Operations'"
test_check "CLI lists commands" "./dd --help | grep -q 'apm'"

echo ""
echo "=== Script Count ==="
QUERY_COUNT=$(ls -1 python/query_*.py python/search_*.py python/analyze_*.py python/calculate_*.py 2>/dev/null | wc -l | tr -d ' ')
AUTOMATION_COUNT=$(ls -1 python/manage_*.py python/create_*.py python/trigger_*.py 2>/dev/null | wc -l | tr -d ' ')
SMART_COUNT=$(ls -1 python/smart_*.py python/deploy_*.py python/detect_*.py python/investigate_*.py python/verify_*.py 2>/dev/null | wc -l | tr -d ' ')

echo "Query scripts: $QUERY_COUNT"
echo "Automation scripts: $AUTOMATION_COUNT"
echo "Smart scripts: $SMART_COUNT"
echo "Total: $((QUERY_COUNT + AUTOMATION_COUNT + SMART_COUNT))"

echo ""
echo "=== Line Counts ==="
echo "Base libraries:"
wc -l python/lib/*.py | tail -1 | awk '{print "  " $1 " total lines"}'

echo "Python scripts:"
wc -l python/*.py 2>/dev/null | tail -1 | awk '{print "  " $1 " total lines"}'

echo "dd CLI wrapper:"
wc -l dd | awk '{print "  " $1 " lines"}'

echo ""
echo "========================================"
echo "Summary"
echo "========================================"
echo "Total Tests: $TOTAL_TESTS"
echo "Passed: $PASSED_TESTS"
echo "Failed: $FAILED_TESTS"

if [ $TOTAL_TESTS -gt 0 ]; then
    SUCCESS_RATE=$((PASSED_TESTS * 100 / TOTAL_TESTS))
    echo "Success Rate: ${SUCCESS_RATE}%"
fi

if [ $FAILED_TESTS -eq 0 ]; then
    echo ""
    echo "✅ All structure tests passed!"
    echo ""
    echo "Next steps:"
    echo "  1. Install dependencies: pip3 install -r requirements.txt"
    echo "  2. Set API keys: export DD_API_KEY=... DD_APP_KEY=..."
    echo "  3. Test commands: ./dd context"
    exit 0
else
    echo ""
    echo "❌ Some tests failed"
    exit 1
fi
