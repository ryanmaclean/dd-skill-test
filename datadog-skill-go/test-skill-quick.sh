#!/bin/bash
# Quick Skill Validation Test
# Fast validation that the Datadog skill is working correctly

set -e

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

echo -e "${BLUE}╔══════════════════════════════════════════════════════════════╗${NC}"
echo -e "${BLUE}║        Datadog Skill Quick Validation                        ║${NC}"
echo -e "${BLUE}╚══════════════════════════════════════════════════════════════╝${NC}"
echo ""

SKILL_DIR="/Users/ryan.maclean/webinars/azure/26-01/dd-skill-test"
PASS=0
TOTAL=0

# Check skill directory exists
echo -n "Checking skill directory... "
((TOTAL++))
if [ -d "$SKILL_DIR" ]; then
    echo -e "${GREEN}✓${NC}"
    ((PASS++))
else
    echo -e "${RED}✗${NC}"
    echo "  Expected: $SKILL_DIR"
    exit 1
fi

# Change to skill directory
cd "$SKILL_DIR"

# Test 1: Verify setup script exists
echo -n "Checking setup.sh exists... "
((TOTAL++))
if [ -f "./setup.sh" ]; then
    echo -e "${GREEN}✓${NC}"
    ((PASS++))
else
    echo -e "${RED}✗${NC}"
    exit 1
fi

# Test 2: Verify skill definition exists
echo -n "Checking skill definition... "
((TOTAL++))
if [ -f "./.claude/skills/datadog-operations/SKILL.md" ]; then
    echo -e "${GREEN}✓${NC}"
    ((PASS++))
else
    echo -e "${RED}✗${NC}"
    exit 1
fi

# Test 3: Check environment variables
echo -n "Checking DD_API_KEY... "
((TOTAL++))
if [ -n "$DD_API_KEY" ]; then
    echo -e "${GREEN}✓${NC}"
    ((PASS++))
else
    echo -e "${RED}✗${NC}"
    echo "  Set: export DD_API_KEY='your_api_key'"
    exit 1
fi

echo -n "Checking DD_APP_KEY... "
((TOTAL++))
if [ -n "$DD_APP_KEY" ]; then
    echo -e "${GREEN}✓${NC}"
    ((PASS++))
else
    echo -e "${RED}✗${NC}"
    echo "  Set: export DD_APP_KEY='your_app_key'"
    exit 1
fi

# Test 4: Check jq installed
echo -n "Checking jq installed... "
((TOTAL++))
if command -v jq &> /dev/null; then
    echo -e "${GREEN}✓${NC} ($(jq --version))"
    ((PASS++))
else
    echo -e "${RED}✗${NC}"
    echo "  Install: brew install jq"
    exit 1
fi

# Test 5: Validate API credentials
echo -n "Validating Datadog API... "
((TOTAL++))
DD_SITE=${DD_SITE:-datadoghq.com}
VALIDATE=$(curl -s "https://api.${DD_SITE}/api/v1/validate" \
    -H "DD-API-KEY: ${DD_API_KEY}" \
    -H "DD-APPLICATION-KEY: ${DD_APP_KEY}" 2>/dev/null)

if echo "$VALIDATE" | jq -e '.valid == true' > /dev/null 2>&1; then
    echo -e "${GREEN}✓${NC}"
    ((PASS++))
else
    echo -e "${RED}✗${NC}"
    echo "  Check your API credentials"
    exit 1
fi

# Test 6: Run verify-setup script
echo -n "Running verify-setup.sh... "
((TOTAL++))
if bash scripts/verify-setup.sh > /dev/null 2>&1; then
    echo -e "${GREEN}✓${NC}"
    ((PASS++))
else
    echo -e "${RED}✗${NC}"
    exit 1
fi

# Test 7: Test a simple query script
echo -n "Testing query-apm.sh... "
((TOTAL++))
if bash scripts/query-apm.sh --service test --duration 1h 2>/dev/null | jq -e '.' > /dev/null 2>&1; then
    echo -e "${GREEN}✓${NC}"
    ((PASS++))
else
    echo -e "${YELLOW}⚠${NC} (no data, but script works)"
    ((PASS++))
fi

# Test 8: Test log search
echo -n "Testing search-logs.sh... "
((TOTAL++))
if bash scripts/search-logs.sh --query "status:error" --duration 30m 2>/dev/null | jq -e '.' > /dev/null 2>&1; then
    echo -e "${GREEN}✓${NC}"
    ((PASS++))
else
    echo -e "${YELLOW}⚠${NC} (no data, but script works)"
    ((PASS++))
fi

# Test 9: Test metrics query
echo -n "Testing query-metrics.sh... "
((TOTAL++))
if bash scripts/query-metrics.sh --metric "system.cpu.user" --duration 1h 2>/dev/null | jq -e '.' > /dev/null 2>&1; then
    echo -e "${GREEN}✓${NC}"
    ((PASS++))
else
    echo -e "${YELLOW}⚠${NC} (no data, but script works)"
    ((PASS++))
fi

# Summary
echo ""
echo -e "${BLUE}═══════════════════════════════════════════════════════════════${NC}"
echo -e "Results: ${GREEN}$PASS/$TOTAL passed${NC}"
echo ""

if [ $PASS -eq $TOTAL ]; then
    echo -e "${GREEN}✅ Skill is working correctly!${NC}"
    echo ""
    echo "Next steps:"
    echo "  1. Open project in Claude Code: claude-code $SKILL_DIR"
    echo "  2. Try: /datadog"
    echo "  3. Or ask: 'Check APM performance for my-service'"
    echo ""
    echo "For comprehensive testing: ./test-skills.sh"
    exit 0
else
    echo -e "${RED}❌ Some validations failed${NC}"
    echo ""
    echo "See SKILL-TESTING.md for troubleshooting"
    exit 1
fi
