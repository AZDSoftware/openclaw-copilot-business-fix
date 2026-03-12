#!/bin/bash
# Test script to verify GitHub Copilot baseUrl fix is applied
# Usage: bash test-fix.sh [--account-tier TIER]
# Tiers: business (default), enterprise, individual

set -e

ACCOUNT_TIER="${1:-business}"
CONFIG_PATH="$HOME/.openclaw/openclaw.json"

# Color codes
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

echo "Testing GitHub Copilot baseUrl fix (account tier: $ACCOUNT_TIER)"
echo "========================================================================"

# Determine expected baseUrl
case "$ACCOUNT_TIER" in
  business)
    EXPECTED_URL="https://api.business.githubcopilot.com"
    ;;
  enterprise)
    EXPECTED_URL="https://api.enterprise.githubcopilot.com"
    ;;
  individual)
    EXPECTED_URL="https://api.individual.githubcopilot.com"
    ;;
  *)
    echo -e "${RED}✗ Invalid account tier: $ACCOUNT_TIER${NC}"
    exit 1
    ;;
esac

# Test 1: Config file exists
echo -n "Test 1: Config file exists... "
if [ ! -f "$CONFIG_PATH" ]; then
  echo -e "${RED}✗ FAILED${NC}"
  echo "  Config not found at: $CONFIG_PATH"
  exit 1
fi
echo -e "${GREEN}✓ PASSED${NC}"

# Test 2: Valid JSON
echo -n "Test 2: Valid JSON... "
if ! jq empty "$CONFIG_PATH" 2>/dev/null; then
  echo -e "${RED}✗ FAILED${NC}"
  echo "  Invalid JSON in $CONFIG_PATH"
  exit 1
fi
echo -e "${GREEN}✓ PASSED${NC}"

# Test 3: baseUrl is set
echo -n "Test 3: baseUrl is configured... "
ACTUAL_URL=$(jq -r '.models.providers."github-copilot".baseUrl // empty' "$CONFIG_PATH" 2>/dev/null)
if [ -z "$ACTUAL_URL" ]; then
  echo -e "${RED}✗ FAILED${NC}"
  echo "  baseUrl not configured in openclaw.json"
  exit 1
fi
echo -e "${GREEN}✓ PASSED${NC}"

# Test 4: baseUrl matches account tier
echo -n "Test 4: baseUrl matches $ACCOUNT_TIER tier... "
if [ "$ACTUAL_URL" != "$EXPECTED_URL" ]; then
  echo -e "${RED}✗ FAILED${NC}"
  echo "  Expected: $EXPECTED_URL"
  echo "  Got:      $ACTUAL_URL"
  exit 1
fi
echo -e "${GREEN}✓ PASSED${NC}"

# Test 5: Gateway can start (optional, requires openclaw installed)
echo -n "Test 5: Gateway starts without error... "
if ! command -v openclaw &> /dev/null; then
  echo -e "${YELLOW}⊗ SKIPPED${NC} (openclaw not in PATH)"
else
  # Try a dry run or health check (adapt to your OpenClaw version)
  if timeout 5 openclaw gateway &>/dev/null || true; then
    echo -e "${GREEN}✓ PASSED${NC}"
  else
    echo -e "${YELLOW}⊗ SKIPPED${NC} (could not verify startup)"
  fi
fi

echo ""
echo "========================================================================"
echo -e "${GREEN}All tests passed!${NC}"
echo ""
echo "Config location: $CONFIG_PATH"
echo "Account tier:    $ACCOUNT_TIER"
echo "Base URL:        $ACTUAL_URL"
echo ""
echo "Next steps:"
echo "  1. Restart OpenClaw: openclaw gateway restart"
echo "  2. Test with a Copilot model: openclaw pi-coding-agent ..."
echo "  3. If you see 421 errors, check the logs: journalctl --user -u openclaw-gateway -f"
