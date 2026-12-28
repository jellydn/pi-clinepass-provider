#!/usr/bin/env bash
# E2E smoke tests for pi-clinepass-provider
# Tests real API calls against Cline's /api/v1/chat/completions endpoint.
#
# Usage:
#   CLINE_API_KEY=your_key bash tests/e2e/smoke.sh
#
# Requires: pi (coding agent) installed and this provider accessible.

set -euo pipefail

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

PASS=0
FAIL=0

# ─── Config ──────────────────────────────────────────────────────────────────

PROVIDER_PATH="$(cd "$(dirname "$0")/../.." && pwd)"
TIMEOUT="${TIMEOUT:-45}"
API_BASE="${CLINE_API_BASE:-https://api.cline.bot}"

if [ -z "${CLINE_API_KEY:-}" ]; then
  echo -e "${RED}ERROR: CLINE_API_KEY not set${NC}"
  echo "Usage: CLINE_API_KEY=your_key bash tests/e2e/smoke.sh"
  exit 1
fi

if ! command -v pi &>/dev/null; then
  echo -e "${RED}ERROR: pi not found on PATH${NC}"
  echo "Install: npm install -g @earendil-works/pi-coding-agent"
  exit 1
fi

echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "  ClinePass Provider — E2E Smoke Tests"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""

# ─── Helpers ─────────────────────────────────────────────────────────────────

run_test() {
  local name="$1"
  local model="$2"
  local prompt="$3"
  local expected="$4"

  echo -n "  $name ... "

  # Run pi with the model and capture output
  output=$(timeout "$TIMEOUT" pi --no-extensions \
    -e "$PROVIDER_PATH" \
    --model "clinepass/$model" \
    --no-tools \
    -p "$prompt" 2>&1) || true

  # Check if output contains expected string (case-insensitive)
  if echo "$output" | grep -qi "$expected"; then
    echo -e "${GREEN}PASS${NC}"
    ((PASS++)) || true
  else
    echo -e "${RED}FAIL${NC}"
    echo "    Expected output to contain: $expected"
    echo "    Got: $(echo "$output" | head -3)"
    ((FAIL++)) || true
  fi
}

# ─── API Auth Check ──────────────────────────────────────────────────────────

echo -e "${YELLOW}1. API Authentication${NC}"
echo -n "  Auth check ... "
# Stream the probe: the gateway answers non-streaming requests with HTTP 500
# ("empty response content") even for valid keys; streaming returns 200 or 401.
status=$(curl -sN --max-time "$TIMEOUT" -o /dev/null -w "%{http_code}" \
  -X POST "$API_BASE/api/v1/chat/completions" \
  -H "Authorization: Bearer $CLINE_API_KEY" \
  -H "Content-Type: application/json" \
  -d '{"model":"cline-pass/deepseek-v4.1-flash-1214","messages":[{"role":"user","content":"hi"}],"max_tokens":16,"stream":true}' 2>&1) || true

if [ "$status" -ge 200 ] && [ "$status" -lt 300 ]; then
  echo -e "${GREEN}PASS${NC}"
  ((PASS++)) || true
else
  echo -e "${RED}FAIL${NC}"
  echo "    API key is invalid or API is unreachable (HTTP $status)"
  ((FAIL++)) || true
fi

echo ""

# ─── Model Smoke Tests ──────────────────────────────────────────────────────

echo -e "${YELLOW}2. Model Smoke Tests${NC}"

# Test with the cheapest/fastest model first
run_test "DeepSeek V4.1 Flash 1017 (simple math)" \
  "cline-pass/deepseek-v4.1-flash-1017" \
  "What is 2+3? Answer with just the number." \
  "5"

run_test "DeepSeek V4.1 Flash 1214 (knowledge)" \
  "cline-pass/deepseek-v4.1-flash-1214" \
  "What is the capital of Japan? One word." \
  "tokyo"

run_test "MiniMax M3.1 Flash (simple math)" \
  "cline-pass/minimax-m3.1-flash" \
  "What is 6+2? Answer with just the number." \
  "8"

run_test "GLM-5.3-Flash (simple math)" \
  "cline-pass/glm-5.3-flash" \
  "What is 4+5? Answer with just the number." \
  "9"

run_test "DeepSeek V4.1 Flash 1214 (simple math)" \
  "cline-pass/deepseek-v4.1-flash-1214" \
  "What is 7+6? Answer with just the number." \
  "13"

echo ""

# ─── Image Smoke Tests ───────────────────────────────────────────────────────

echo -e "${YELLOW}3. Image Smoke Tests (pi $(pi --version))${NC}"

# The fixture has three red squares, two blue circles, and one green triangle.
# The prompt gives no counts: a text-only answer cannot establish image support.
for model in \
  cline-pass/glm-5.3-flash \
  cline-pass/kimi-k3 \
  cline-pass/kimi-k3.1-pro \
  cline-pass/deepseek-v4.1-flash-1017 \
  cline-pass/deepseek-v4.1-flash-1214 \
  cline-pass/minimax-m3.1-flash \
  cline-pass/qwen3.8-max; do
  echo -n "  clinepass/$model (image counts) ... "
  image_status=0
  output=$(timeout "$TIMEOUT" pi --no-extensions \
    -e "$PROVIDER_PATH" \
    --model "clinepass/$model" \
    --no-tools --no-session \
    "@$PROVIDER_PATH/tests/e2e/shapes.png" \
    -p "Count the red squares, blue circles, and green triangles in the attached image. Reply only in this format: red=N blue=N green=N") || image_status=$?

  # Require a successful process AND the visual answer. Reject omissions even
  # if some other part of the output happens to contain the expected counts.
  if [ "$image_status" -eq 0 ] \
    && ! echo "$output" | grep -qi "image omitted" \
    && echo "$output" | grep -Eq '^red=3 blue=2 green=1[[:space:]]*$'; then
    echo -e "${GREEN}PASS${NC} (red=3 blue=2 green=1)"
    ((PASS++)) || true
  else
    echo -e "${RED}FAIL${NC} (exit $image_status)"
    echo "    Expected visual answer: red=3 blue=2 green=1"
    echo "    Got: $(echo "$output" | head -3)"
    ((FAIL++)) || true
  fi
done

echo ""

# ─── Error Handling ──────────────────────────────────────────────────────────

echo -e "${YELLOW}4. Error Handling${NC}"

echo -n "  Invalid API key ... "
output=$(CLINE_API_KEY="invalid_key_12345" \
  timeout "$TIMEOUT" pi --no-extensions \
  -e "$PROVIDER_PATH" \
  --model "clinepass/cline-pass/deepseek-v4.1-flash-1214" \
  --no-tools \
  -p "test" 2>&1) || true

if echo "$output" | grep -qi "401\|403\|unauthorized\|invalid.*key\|authentication"; then
  echo -e "${GREEN}PASS${NC}"
  ((PASS++)) || true
else
  echo -e "${RED}FAIL${NC}"
  echo "    Expected error for invalid key"
  echo "    Got: $(echo "$output" | head -3)"
  ((FAIL++)) || true
fi

echo -n "  Invalid model ID ... "
output=$(timeout "$TIMEOUT" pi --no-extensions \
  -e "$PROVIDER_PATH" \
  --model "clinepass/cline-pass/nonexistent-model-xyz" \
  --no-tools \
  -p "test" 2>&1) || true

if echo "$output" | grep -qi "error\|not found\|invalid.*model\|does not exist"; then
  echo -e "${GREEN}PASS${NC}"
  ((PASS++)) || true
else
  echo -e "${RED}FAIL${NC}"
  echo "    Expected error for invalid model"
  echo "    Got: $(echo "$output" | head -3)"
  ((FAIL++)) || true
fi

echo ""

# ─── Summary ─────────────────────────────────────────────────────────────────

echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo -e "  ${GREEN}PASS${NC}: $PASS  ${RED}FAIL${NC}: $FAIL"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"

if [ "$FAIL" -gt 0 ]; then
  exit 1
fi
