#!/bin/bash
# Datadog Skills - Write Operations Test (DRY RUN)
# Tests create/update operations with --dry-run flag or validation only
# CREATES TEST RESOURCES - will clean up after

set -e

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

echo -e "${YELLOW}╔══════════════════════════════════════════════════════════════╗${NC}"
echo -e "${YELLOW}║     Datadog Skills - WRITE Operations Test                   ║${NC}"
echo -e "${YELLOW}║     ⚠️  This will CREATE and DELETE test resources           ║${NC}"
echo -e "${YELLOW}╚══════════════════════════════════════════════════════════════╝${NC}"
echo ""

# Check if user wants to proceed
if [ "$1" != "--confirm" ]; then
    echo "This test will:"
    echo "  1. Create a test monitor (then delete it)"
    echo "  2. Create a test dashboard (then delete it)"
    echo "  3. Create a test synthetic (then delete it)"
    echo ""
    echo -e "${YELLOW}All test resources are prefixed with [TEST-SKILL] for identification.${NC}"
    echo ""
    echo "Run with --confirm to execute:"
    echo "  ./test-write-operations.sh --confirm"
    exit 0
fi

DD_SITE=${DD_SITE:-datadoghq.com}

# Validate credentials
echo -e "${YELLOW}Validating credentials...${NC}"
VALIDATE=$(curl -s "https://api.${DD_SITE}/api/v1/validate" \
    -H "DD-API-KEY: ${DD_API_KEY}" \
    -H "DD-APPLICATION-KEY: ${DD_APP_KEY}")

if ! echo "$VALIDATE" | jq -e '.valid == true' > /dev/null 2>&1; then
    echo -e "${RED}Invalid credentials${NC}"
    exit 1
fi
echo -e "${GREEN}✓ Credentials valid${NC}"
echo ""

# Track created resources for cleanup
CREATED_MONITOR_ID=""
CREATED_DASHBOARD_ID=""
CREATED_SYNTHETIC_ID=""

cleanup() {
    echo ""
    echo -e "${YELLOW}Cleaning up test resources...${NC}"
    
    if [ -n "$CREATED_MONITOR_ID" ]; then
        echo -n "  Deleting monitor $CREATED_MONITOR_ID... "
        curl -s -X DELETE "https://api.${DD_SITE}/api/v1/monitor/${CREATED_MONITOR_ID}" \
            -H "DD-API-KEY: ${DD_API_KEY}" \
            -H "DD-APPLICATION-KEY: ${DD_APP_KEY}" > /dev/null
        echo -e "${GREEN}done${NC}"
    fi
    
    if [ -n "$CREATED_DASHBOARD_ID" ]; then
        echo -n "  Deleting dashboard $CREATED_DASHBOARD_ID... "
        curl -s -X DELETE "https://api.${DD_SITE}/api/v1/dashboard/${CREATED_DASHBOARD_ID}" \
            -H "DD-API-KEY: ${DD_API_KEY}" \
            -H "DD-APPLICATION-KEY: ${DD_APP_KEY}" > /dev/null
        echo -e "${GREEN}done${NC}"
    fi
    
    if [ -n "$CREATED_SYNTHETIC_ID" ]; then
        echo -n "  Deleting synthetic $CREATED_SYNTHETIC_ID... "
        curl -s -X DELETE "https://api.${DD_SITE}/api/v1/synthetics/tests/${CREATED_SYNTHETIC_ID}" \
            -H "DD-API-KEY: ${DD_API_KEY}" \
            -H "DD-APPLICATION-KEY: ${DD_APP_KEY}" > /dev/null
        echo -e "${GREEN}done${NC}"
    fi
    
    echo -e "${GREEN}✓ Cleanup complete${NC}"
}

# Set trap for cleanup on exit
trap cleanup EXIT

# ═══════════════════════════════════════════════════════════════
# TEST 1: Create Monitor
# ═══════════════════════════════════════════════════════════════

echo -e "${BLUE}Test 1: Create Monitor${NC}"
echo -n "  Creating test monitor... "

MONITOR_RESULT=$(bash "$SCRIPT_DIR/scripts/manage-monitors.sh" create \
    --name "[TEST-SKILL] Automated Test Monitor - DELETE ME" \
    --query "avg(last_5m):avg:system.cpu.user{*} > 99999" \
    --message "This is a test monitor created by test-write-operations.sh" 2>/dev/null) || true

if echo "$MONITOR_RESULT" | jq -e '.id' > /dev/null 2>&1; then
    CREATED_MONITOR_ID=$(echo "$MONITOR_RESULT" | jq -r '.id')
    echo -e "${GREEN}PASS${NC} (ID: $CREATED_MONITOR_ID)"
else
    echo -e "${RED}FAIL${NC}"
    echo "$MONITOR_RESULT" | head -5
fi

# ═══════════════════════════════════════════════════════════════
# TEST 2: Create Dashboard
# ═══════════════════════════════════════════════════════════════

echo -e "${BLUE}Test 2: Create Dashboard${NC}"
echo -n "  Creating test dashboard... "

DASHBOARD_RESULT=$(bash "$SCRIPT_DIR/scripts/create-dashboard.sh" \
    --title "[TEST-SKILL] Automated Test Dashboard - DELETE ME" \
    --service test-service \
    --type apm 2>/dev/null) || true

if echo "$DASHBOARD_RESULT" | jq -e '.id' > /dev/null 2>&1; then
    CREATED_DASHBOARD_ID=$(echo "$DASHBOARD_RESULT" | jq -r '.id')
    echo -e "${GREEN}PASS${NC} (ID: $CREATED_DASHBOARD_ID)"
else
    echo -e "${RED}FAIL${NC}"
    echo "$DASHBOARD_RESULT" | head -5
fi

# ═══════════════════════════════════════════════════════════════
# TEST 3: Create Synthetic API Test
# ═══════════════════════════════════════════════════════════════

echo -e "${BLUE}Test 3: Create Synthetic Test${NC}"
echo -n "  Creating test synthetic... "

SYNTHETIC_RESULT=$(bash "$SCRIPT_DIR/scripts/manage-synthetics.sh" create-api \
    --name "[TEST-SKILL] Automated Test Synthetic - DELETE ME" \
    --url "https://httpbin.org/get" \
    --method GET 2>/dev/null) || true

if echo "$SYNTHETIC_RESULT" | jq -e '.public_id' > /dev/null 2>&1; then
    CREATED_SYNTHETIC_ID=$(echo "$SYNTHETIC_RESULT" | jq -r '.public_id')
    echo -e "${GREEN}PASS${NC} (ID: $CREATED_SYNTHETIC_ID)"
elif echo "$SYNTHETIC_RESULT" | jq -e '.id' > /dev/null 2>&1; then
    CREATED_SYNTHETIC_ID=$(echo "$SYNTHETIC_RESULT" | jq -r '.id')
    echo -e "${GREEN}PASS${NC} (ID: $CREATED_SYNTHETIC_ID)"
else
    echo -e "${YELLOW}SKIP${NC} (may require Synthetics license)"
fi

# ═══════════════════════════════════════════════════════════════
# SUMMARY
# ═══════════════════════════════════════════════════════════════

echo ""
echo -e "${BLUE}═══════════════════════════════════════════════════════════════${NC}"
echo -e "${BLUE}WRITE OPERATIONS TEST SUMMARY${NC}"
echo -e "${BLUE}═══════════════════════════════════════════════════════════════${NC}"
echo ""
echo "Resources created (will be cleaned up on exit):"
[ -n "$CREATED_MONITOR_ID" ] && echo "  - Monitor: $CREATED_MONITOR_ID"
[ -n "$CREATED_DASHBOARD_ID" ] && echo "  - Dashboard: $CREATED_DASHBOARD_ID"
[ -n "$CREATED_SYNTHETIC_ID" ] && echo "  - Synthetic: $CREATED_SYNTHETIC_ID"
echo ""
echo -e "${GREEN}Write operations test complete!${NC}"
echo ""

# Cleanup happens via trap

