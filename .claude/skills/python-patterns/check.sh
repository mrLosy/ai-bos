#!/bin/bash
# Python Patterns Skill — AI-BOS
# Usage: /skill python-patterns [check|fix]

COMMAND="${1:-check}"
SRC_DIR="${2:-backend}"

case "$COMMAND" in
  check)
    echo "Checking Python patterns in $SRC_DIR..."

    echo ""
    echo "Type hints coverage..."
    grep -r "def " --include="*.py" "$SRC_DIR" | grep -v "->" | grep -v "__init__" | wc -l
    echo "functions without return type hints (should be 0)"

    echo ""
    echo "Print statements (should be 0 in production code)..."
    grep -rn "print(" --include="*.py" "$SRC_DIR" | grep -v "^#" | grep -v "test_" | head -10

    echo ""
    echo "Async functions count..."
    grep -r "async def" --include="*.py" "$SRC_DIR" | wc -l

    echo ""
    echo "Bare except clauses (should be 0)..."
    grep -rn "except:" --include="*.py" "$SRC_DIR" | head -5

    echo ""
    echo "Hardcoded secrets check..."
    grep -rn "= ['\"]sk-\|= ['\"]t\.\|= ['\"]Bearer " --include="*.py" "$SRC_DIR" | \
      grep -v "getenv\|environ\|settings\|test" | head -10

    echo ""
    echo "Running ruff check..."
    if command -v ruff &> /dev/null; then
      ruff check "$SRC_DIR" tests/ 2>/dev/null || true
    else
      echo "ruff not installed, skipping"
    fi

    echo ""
    echo "Running mypy..."
    if command -v mypy &> /dev/null; then
      mypy "$SRC_DIR" 2>/dev/null | tail -5 || true
    else
      echo "mypy not installed, skipping"
    fi
    ;;

  fix)
    echo "Auto-fixing Python patterns in $SRC_DIR..."

    if command -v ruff &> /dev/null; then
      echo "Running ruff format..."
      ruff format "$SRC_DIR" tests/ 2>/dev/null || true

      echo "Running ruff check --fix..."
      ruff check --fix "$SRC_DIR" tests/ 2>/dev/null || true
    else
      echo "ruff not installed"
      echo "Install: pip install ruff"
    fi

    echo "Auto-fix complete"
    ;;

  *)
    echo "Usage: /skill python-patterns [check|fix] [src_dir]"
    echo ""
    echo "Commands:"
    echo "  check  — Check code for pattern compliance"
    echo "  fix    — Auto-fix code formatting with ruff"
    echo ""
    echo "Examples:"
    echo "  /skill python-patterns check backend/"
    echo "  /skill python-patterns fix"
    ;;
esac
