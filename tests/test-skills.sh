#!/bin/bash
# Datadog Skills Test Harness
# Tests all skills safely - READ-ONLY operations only
# No monitors, dashboards, or incidents are created/modified

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PASS_COUNT=0
FAIL_COUNT=0
SKIP_COUNT=0

# Results array
declare -a RESULTS

echo -e "${BLUE}╔══════════════════════════════════════════════════════════════╗${NC}"
echo -e "${BLUE}║           Datadog Skills Test Harness                        ║${NC}"
echo -e "${BLUE}║           Safe Read-Only Testing                             ║${NC}"
echo -e "${BLUE}╚══════════════════════════════════════════════════════════════╝${NC}"
echo ""

# Check prerequisites
echo -e "${YELLOW}Checking prerequisites...${NC}"

check_prereq() {
    local name=$1
    local check=$2
    if eval "$check" > /dev/null 2>&1; then
        echo -e "  ${GREEN}✓${NC} $name"
        return 0
    else
        echo -e "  ${RED}✗${NC} $name"
        return 1
    fi
}

PREREQS_OK=true
check_prereq "jq installed" "command -v jq" || PREREQS_OK=false
check_prereq "curl installed" "command -v curl" || PREREQS_OK=false
check_prereq "DD_API_KEY set" "[ -n \"$DD_API_KEY\" ]" || PREREQS_OK=false
check_prereq "DD_APP_KEY set" "[ -n \"$DD_APP_KEY\" ]" || PREREQS_OK=false

if [ "$PREREQS_OK" = false ]; then
    echo ""
    echo -e "${RED}Prerequisites not met. Please fix the issues above.${NC}"
    echo ""
    echo "Setup instructions:"
    echo ""
    echo "Install jq (choose one method):"
    echo "  brew install jq                    # Homebrew"
    echo "  sudo port install jq               # MacPorts"
    echo "  # Or direct binary download:"
    echo "  mkdir -p ~/bin"
    echo "  # Apple Silicon (M1/M2/M3/M4):"
    echo "  curl -L -o ~/bin/jq https://github.com/jqlang/jq/releases/download/jq-1.7.1/jq-macos-arm64"
    echo "  # Intel Mac:"
    echo "  curl -L -o ~/bin/jq https://github.com/jqlang/jq/releases/download/jq-1.7.1/jq-macos-amd64"
    echo "  chmod +x ~/bin/jq"
    echo "  export PATH=\"\$HOME/bin:\$PATH\"    # Add to ~/.zshrc"
    echo ""
    echo "Set environment variables:"
    echo "  export DD_API_KEY='your_api_key'"
    echo "  export DD_APP_KEY='your_app_key'"
    echo "  export DD_SITE='datadoghq.com'"
    exit 1
fi

# Validate API keys work
echo ""
echo -e "${YELLOW}Validating Datadog API credentials...${NC}"
DD_SITE=${DD_SITE:-datadoghq.com}

VALIDATE=$(curl -s "https://api.${DD_SITE}/api/v1/validate" \
    -H "DD-API-KEY: ${DD_API_KEY}" \
    -H "DD-APPLICATION-KEY: ${DD_APP_KEY}" 2>/dev/null)

if echo "$VALIDATE" | jq -e '.valid == true' > /dev/null 2>&1; then
    echo -e "  ${GREEN}✓${NC} API credentials valid"
else
    echo -e "  ${RED}✗${NC} API credentials invalid"
    echo "$VALIDATE" | jq . 2>/dev/null || echo "$VALIDATE"
    exit 1
fi

echo ""
echo -e "${BLUE}═══════════════════════════════════════════════════════════════${NC}"
echo -e "${BLUE}Running READ-ONLY tests (no data will be modified)${NC}"
echo -e "${BLUE}═══════════════════════════════════════════════════════════════${NC}"
echo ""

# Test function
run_test() {
    local name=$1
    local script=$2
    local args=$3
    local expect_json=${4:-true}
    
    echo -n "Testing $name... "
    
    if [ ! -f "$SCRIPT_DIR/$script" ]; then
        echo -e "${YELLOW}SKIP${NC} (script not found)"
        ((SKIP_COUNT++))
        RESULTS+=("SKIP: $name - script not found")
        return
    fi
    
    # Capture both stdout and stderr
    FULL_OUTPUT=$(bash "$SCRIPT_DIR/$script" $args 2>&1) || true
    OUTPUT=$(bash "$SCRIPT_DIR/$script" $args 2>/dev/null) || true
    
    if [ -z "$OUTPUT" ]; then
        # Check if stderr has API permission error
        if echo "$FULL_OUTPUT" | grep -q "APP_KEY_NOT_ALLOWED\|not enabled on this application key"; then
            echo -e "${YELLOW}SKIP${NC} (requires additional app key permissions)"
            ((SKIP_COUNT++))
            RESULTS+=("SKIP: $name - requires app key permissions")
            return
        fi
        echo -e "${RED}FAIL${NC} (no output)"
        ((FAIL_COUNT++))
        RESULTS+=("FAIL: $name - no output")
        return
    fi
    
    if [ "$expect_json" = true ]; then
        if echo "$OUTPUT" | jq -e '.' > /dev/null 2>&1; then
            # Valid JSON - check status
            STATUS=$(echo "$OUTPUT" | jq -r '.status // "unknown"' 2>/dev/null)
            # Check for API permission errors (skip these as they're config issues, not script issues)
            if echo "$OUTPUT" | jq -e '.errors[]? | select(.code == "APP_KEY_NOT_ALLOWED")' > /dev/null 2>&1; then
                echo -e "${YELLOW}SKIP${NC} (requires additional permissions)"
                ((SKIP_COUNT++))
                RESULTS+=("SKIP: $name - requires permissions")
            else
                echo -e "${GREEN}PASS${NC} (status: $STATUS)"
                ((PASS_COUNT++))
                RESULTS+=("PASS: $name")
            fi
        else
            echo -e "${RED}FAIL${NC} (invalid JSON)"
            ((FAIL_COUNT++))
            RESULTS+=("FAIL: $name - invalid JSON")
        fi
    else
        echo -e "${GREEN}PASS${NC}"
        ((PASS_COUNT++))
        RESULTS+=("PASS: $name")
    fi
}

# ═══════════════════════════════════════════════════════════════
# READ-ONLY TESTS - Safe to run, no modifications
# ═══════════════════════════════════════════════════════════════

echo -e "${YELLOW}▸ Investigation Scripts (read-only)${NC}"
run_test "verify-setup" "scripts/verify-setup.sh" ""
run_test "query-service-catalog" "scripts/query-service-catalog.sh" "list"
run_test "query-slos" "scripts/query-slos.sh" ""
run_test "query-security-signals" "scripts/query-security-signals.sh" "--duration 1h"
run_test "query-watchdog" "scripts/query-watchdog.sh" "--duration 1h"
run_test "search-logs" "scripts/search-logs.sh" "--query '*' --duration 1h"
run_test "query-apm" "scripts/query-apm.sh" "--service dd-git-hooks --duration 1h"
run_test "query-metrics" "scripts/query-metrics.sh" "--metric system.cpu.user --duration 1h"
run_test "analyze-usage-cost" "scripts/analyze-usage-cost.sh" "--duration 7d --product all"

echo ""
echo -e "${YELLOW}▸ List Operations (read-only)${NC}"
run_test "manage-monitors list" "scripts/manage-monitors.sh" "list"
run_test "manage-synthetics list" "scripts/manage-synthetics.sh" "list"
run_test "manage-incidents list" "scripts/manage-incidents.sh" "list"
run_test "trigger-workflow list" "scripts/trigger-workflow.sh" "list"

echo ""
echo -e "${YELLOW}▸ Help Text Validation${NC}"
for script in query-apm.sh search-logs.sh query-metrics.sh create-dashboard.sh manage-monitors.sh; do
    if [ -f "$SCRIPT_DIR/scripts/$script" ]; then
        HELP_OUTPUT=$(bash "$SCRIPT_DIR/scripts/$script" --help 2>&1) || true
        if [ -n "$HELP_OUTPUT" ]; then
            echo -e "  ${GREEN}✓${NC} $script --help works"
        else
            echo -e "  ${RED}✗${NC} $script --help failed"
        fi
    fi
done

# ═══════════════════════════════════════════════════════════════
# SUMMARY
# ═══════════════════════════════════════════════════════════════

echo ""
echo -e "${BLUE}═══════════════════════════════════════════════════════════════${NC}"
echo -e "${BLUE}TEST SUMMARY${NC}"
echo -e "${BLUE}═══════════════════════════════════════════════════════════════${NC}"
echo ""
echo -e "  ${GREEN}Passed:${NC}  $PASS_COUNT"
echo -e "  ${RED}Failed:${NC}  $FAIL_COUNT"
echo -e "  ${YELLOW}Skipped:${NC} $SKIP_COUNT"
echo ""

if [ $FAIL_COUNT -eq 0 ]; then
    echo -e "${GREEN}╔══════════════════════════════════════════════════════════════╗${NC}"
    echo -e "${GREEN}║                    ALL TESTS PASSED! ✓                       ║${NC}"
    echo -e "${GREEN}╚══════════════════════════════════════════════════════════════╝${NC}"
    exit 0
else
    echo -e "${RED}Some tests failed. Review the output above.${NC}"
    echo ""
    echo "Failed tests:"
    for result in "${RESULTS[@]}"; do
        if [[ "$result" == FAIL* ]]; then
            echo "  - $result"
        fi
    done
    exit 1
fi

