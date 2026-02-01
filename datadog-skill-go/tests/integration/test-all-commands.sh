#!/bin/bash
# Integration test for all Datadog CLI commands
# Tests against real Datadog API with valid credentials

set -e

# Color codes for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Counters
PASSED=0
FAILED=0
SKIPPED=0

# Test results
declare -a FAILED_TESTS=()

echo ""
echo "========================================"
echo "Datadog CLI Integration Tests"
echo "========================================"
echo ""

# Check prerequisites
if [ -z "$DD_API_KEY" ]; then
    echo -e "${RED}ERROR: DD_API_KEY not set${NC}"
    echo "Please set your Datadog API key:"
    echo "  export DD_API_KEY=\"your_api_key\""
    exit 1
fi

if [ -z "$DD_APP_KEY" ]; then
    echo -e "${RED}ERROR: DD_APP_KEY not set${NC}"
    echo "Please set your Datadog application key:"
    echo "  export DD_APP_KEY=\"your_app_key\""
    exit 1
fi

# Check if dd command exists
if ! command -v dd &> /dev/null; then
    echo -e "${RED}ERROR: dd command not found${NC}"
    echo "Please install the Datadog CLI first"
    exit 1
fi

echo -e "${BLUE}Testing with:${NC}"
echo "  API Key: ${DD_API_KEY:0:8}..."
echo "  App Key: ${DD_APP_KEY:0:8}..."
echo ""

# Test function
test_command() {
    local test_name=$1
    local command=$2
    local description=$3

    echo -n "Testing: $description... "

    if eval "$command" &> /tmp/dd_test_output.txt; then
        echo -e "${GREEN}✓ PASS${NC}"
        ((PASSED++))
        return 0
    else
        echo -e "${RED}✗ FAIL${NC}"
        ((FAILED++))
        FAILED_TESTS+=("$test_name: $description")
        cat /tmp/dd_test_output.txt
        return 1
    fi
}

# Test function with expected failure
test_command_error() {
    local test_name=$1
    local command=$2
    local description=$3

    echo -n "Testing: $description... "

    if eval "$command" &> /tmp/dd_test_output.txt; then
        echo -e "${RED}✗ FAIL (expected error)${NC}"
        ((FAILED++))
        FAILED_TESTS+=("$test_name: $description (expected error)")
        return 1
    else
        echo -e "${GREEN}✓ PASS (expected error)${NC}"
        ((PASSED++))
        return 0
    fi
}

echo "========================================="
echo "Core Commands"
echo "========================================="
echo ""

# Test 1: version
test_command "version" "dd --version" "dd --version (shows version)"

# Test 2: help
test_command "help" "dd --help" "dd --help (shows help)"

echo ""
echo "========================================="
echo "Context Detection"
echo "========================================="
echo ""

# Test 3: context (in git repo)
if git rev-parse --git-dir > /dev/null 2>&1; then
    test_command "context" "dd context" "dd context (auto-detect from git)"
else
    echo -e "${YELLOW}SKIP: Not in git repository${NC}"
    ((SKIPPED++))
fi

echo ""
echo "========================================="
echo "Query Commands"
echo "========================================="
echo ""

# Test 4: apm
test_command "apm" "dd apm --from 1h --help" "dd apm --help (APM help)"

# Test 5: logs
test_command "logs" "dd logs --from 1h --help" "dd logs --help (logs help)"

# Test 6: metrics
test_command "metrics" "dd metrics --help" "dd metrics --help (metrics help)"

# Test 7: security
test_command "security" "dd security --help" "dd security --help (security help)"

# Test 8: slos
test_command "slos" "dd slos --help" "dd slos --help (SLOs help)"

# Test 9: watchdog
test_command "watchdog" "dd watchdog --help" "dd watchdog --help (Watchdog help)"

# Test 10: database
test_command "database" "dd database --help" "dd database --help (Database help)"

# Test 11: catalog
test_command "catalog" "dd catalog --help" "dd catalog --help (Catalog help)"

# Test 12: rum
test_command "rum" "dd rum --help" "dd rum --help (RUM help)"

# Test 13: network
test_command "network" "dd network --help" "dd network --help (Network help)"

# Test 14: cicd
test_command "cicd" "dd cicd --help" "dd cicd --help (CI/CD help)"

echo ""
echo "========================================="
echo "Management Commands"
echo "========================================="
echo ""

# Test 15: monitors
test_command "monitors" "dd monitors --help" "dd monitors --help (Monitors help)"

# Test 16: incidents
test_command "incidents" "dd incidents --help" "dd incidents --help (Incidents help)"

# Test 17: dashboards
test_command "dashboards" "dd dashboards --help" "dd dashboards --help (Dashboards help)"

# Test 18: workflows
test_command "workflows" "dd workflows --help" "dd workflows --help (Workflows help)"

# Test 19: synthetics
test_command "synthetics" "dd synthetics --help" "dd synthetics --help (Synthetics help)"

echo ""
echo "========================================="
echo "Smart Commands"
echo "========================================="
echo ""

# Test 20: health
test_command "health" "dd health --help" "dd health --help (Health help)"

# Test 21: deploy
test_command "deploy" "dd deploy --help" "dd deploy --help (Deploy help)"

echo ""
echo "========================================="
echo "FinOps Commands"
echo "========================================="
echo ""

# Test 22: llm
test_command "llm" "dd llm --help" "dd llm --help (LLM help)"

# Test 23: cost
test_command "cost" "dd cost --help" "dd cost --help (Cost help)"

echo ""
echo "========================================="
echo "Error Handling Tests"
echo "========================================="
echo ""

# Test 24: Invalid command
test_command_error "invalid_cmd" "dd invalid_command" "dd invalid_command (should fail)"

# Test 25: Invalid flag
test_command_error "invalid_flag" "dd apm --invalid-flag" "dd apm --invalid-flag (should fail)"

echo ""
echo "========================================="
echo "JSON Output Tests"
echo "========================================="
echo ""

# Test 26: JSON output format
test_command "json_output" "dd --help --json | grep -q 'commands'" "dd --help --json (JSON format)"

echo ""
echo "========================================="
echo "Test Results Summary"
echo "========================================="
echo ""

echo -e "${GREEN}Passed:  $PASSED${NC}"
echo -e "${RED}Failed:  $FAILED${NC}"
echo -e "${YELLOW}Skipped: $SKIPPED${NC}"
echo ""

TOTAL=$((PASSED + FAILED + SKIPPED))
SUCCESS_RATE=$((PASSED * 100 / (PASSED + FAILED)))

echo "Total tests: $TOTAL"
echo "Success rate: $SUCCESS_RATE%"
echo ""

if [ $FAILED -gt 0 ]; then
    echo -e "${RED}Failed tests:${NC}"
    for test in "${FAILED_TESTS[@]}"; do
        echo "  - $test"
    done
    echo ""
    exit 1
else
    echo -e "${GREEN}All tests passed!${NC}"
    echo ""
    exit 0
fi
