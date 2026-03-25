#!/bin/bash
# Security Review Skill — AI-BOS
# Usage: /skill security-review [path]

PATH_TO_SCAN="${1:-backend}"

echo "Running Security Review for AI-BOS..."
echo "Target: $PATH_TO_SCAN"
echo ""

# Check for hardcoded secrets
echo "Checking for hardcoded secrets..."
grep -r -n "sk-\|t\.\|Bearer \|password\s*=\s*['\"]" \
  --include="*.py" "$PATH_TO_SCAN" | \
  grep -v "\.pyc" | \
  grep -v "getenv\|environ\|settings\.\|test_\|\.example\|#" | \
  head -20

# Check for dangerous functions
echo ""
echo "Checking for dangerous functions..."
grep -r -n "eval(\|exec(\|os\.system(\|subprocess.*shell=True" \
  --include="*.py" "$PATH_TO_SCAN" | head -10

# Check for SQL injection risks
echo ""
echo "Checking for SQL injection risks..."
grep -r -n "execute.*%s\|execute.*f\"\|execute.*\.format" \
  --include="*.py" "$PATH_TO_SCAN" | head -10

# Check for path traversal
echo ""
echo "Checking for path traversal risks..."
grep -r -n "open(.*\+\|with open.*f\"\|Path.*user_input\|Path.*request\." \
  --include="*.py" "$PATH_TO_SCAN" | head -10

# Check for SSRF risks
echo ""
echo "Checking for SSRF risks..."
grep -r -n "session\.get\|aiohttp.*get\|httpx.*get\|requests\.get" \
  --include="*.py" "$PATH_TO_SCAN" | \
  grep -v "ALLOWED_DOMAINS\|whitelist\|config\.\|settings\." | head -10

# Check for financial data in logs
echo ""
echo "Checking for financial data in logs..."
grep -r -n "logger.*account\|logger.*balance\|logger.*amount\|logger.*token\|logger.*password" \
  --include="*.py" "$PATH_TO_SCAN" | \
  grep -v "\*\*\*\|-4\]\|masked\|test_" | head -10

# Check for prompt injection risks
echo ""
echo "Checking for prompt injection risks in LangGraph agents..."
grep -r -n "f\".*{.*message\|f\".*{.*user_input\|f\".*{.*user_data" \
  --include="*.py" "$PATH_TO_SCAN/app/agents" 2>/dev/null | head -10

# Run bandit if available
echo ""
echo "Running bandit static analysis..."
if command -v bandit &> /dev/null; then
  bandit -r "$PATH_TO_SCAN" -ll 2>/dev/null | tail -20
else
  echo "bandit not installed — install with: pip install bandit"
fi

# Run pip-audit if available
echo ""
echo "Checking for vulnerable dependencies..."
if command -v pip-audit &> /dev/null; then
  pip-audit 2>/dev/null | tail -10
else
  echo "pip-audit not installed — install with: pip install pip-audit"
fi

echo ""
echo "Security scan complete"
echo "For comprehensive analysis, also run the security-reviewer agent."
