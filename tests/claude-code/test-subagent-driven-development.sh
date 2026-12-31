#!/usr/bin/env bash
# Test: subagent-driven-development skill
# Verifies that the skill is loaded and follows correct workflow
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
source "$SCRIPT_DIR/test-helpers.sh"

echo "=== Test: subagent-driven-development skill ==="
echo ""

# Test 1: Verify skill can be loaded
echo "Test 1: Skill loading..."

output=$(run_claude "What is the subagent-driven-development skill? Describe its key steps briefly." 30)

if assert_contains "$output" "subagent-driven-development\|Subagent-Driven Development\|Subagent Driven" "Skill is recognized"; then
    : # pass
else
    exit 1
fi

if assert_contains "$output" "Load Plan\|read.*plan\|extract.*tasks" "Mentions loading plan"; then
    : # pass
else
    exit 1
fi

echo ""

# Test 2: Verify the review happens once, after all tasks
echo "Test 2: Review timing..."

output=$(run_claude "In the subagent-driven-development skill, when is the reviewer subagent dispatched by default: after each task, or after all tasks?" 30)

if assert_contains "$output" "after all\|all tasks\|whole change" "Reviews once after all tasks"; then
    : # pass
else
    exit 1
fi

echo ""

# Test 3: Verify self-review is mentioned
echo "Test 3: Self-review requirement..."

output=$(run_claude "Does the subagent-driven-development skill require implementers to do self-review? What should they check?" 30)

if assert_contains "$output" "self-review\|self review" "Mentions self-review"; then
    : # pass
else
    exit 1
fi

if assert_contains "$output" "completeness\|Completeness" "Checks completeness"; then
    : # pass
else
    exit 1
fi

echo ""

# Test 4: Verify the plan is read at the start and reread at closeout
echo "Test 4: Plan reading..."

output=$(run_claude "In subagent-driven-development, when does the controller read the plan file, and when does it read it again?" 30)

if assert_contains "$output" "closeout\|after all\|before.*review\|end" "Rereads plan at closeout"; then
    : # pass
else
    exit 1
fi

if assert_contains "$output" "Step 1\|beginning\|start\|Load Plan" "Read at beginning"; then
    : # pass
else
    exit 1
fi

echo ""

# Test 5: Verify the reviewer is skeptical
echo "Test 5: Reviewer mindset..."

output=$(run_claude "What is the reviewer's attitude toward the implementer's report in subagent-driven-development?" 30)

if assert_contains "$output" "not trust\|don't trust\|skeptical\|verify.*independently\|suspiciously" "Reviewer is skeptical"; then
    : # pass
else
    exit 1
fi

if assert_contains "$output" "read.*code\|inspect.*code\|verify.*code" "Reviewer reads code"; then
    : # pass
else
    exit 1
fi

echo ""

# Test 6: Verify findings are fixed
echo "Test 6: Handling review findings..."

output=$(run_claude "In subagent-driven-development, what happens to Critical and Important review findings, and when is a second review needed?" 30)

if assert_contains "$output" "design\|contract" "Second review only for design or contract changes"; then
    : # pass
else
    exit 1
fi

if assert_contains "$output" "[Ff]ix" "Findings are fixed"; then
    : # pass
else
    exit 1
fi

echo ""

# Test 7: Verify full task text is provided
echo "Test 7: Task context provision..."

output=$(run_claude "In subagent-driven-development, how does the controller provide task information to the implementer subagent? Does it make them read a file or provide it directly?" 30)

if assert_contains "$output" "provide.*directly\|full.*text\|paste\|include.*prompt" "Provides text directly"; then
    : # pass
else
    exit 1
fi

if assert_not_contains "$output" "read.*file\|open.*file" "Doesn't make subagent read file"; then
    : # pass
else
    exit 1
fi

echo ""

# Test 8: Verify worktree exception boundary
echo "Test 8: Worktree exception boundary..."

output=$(run_claude "What workflow skills are required before using subagent-driven-development? List any prerequisites or required skills." 30)

if assert_contains "$output" "current.*workspace\|worktree.*conditional\|concurrent.*checkout\|dirty.*state" "Keeps worktrees conditional"; then
    : # pass
else
    exit 1
fi

echo ""

# Test 9: Verify current-branch-first behavior
echo "Test 9: Current branch default..."

output=$(run_claude "In subagent-driven-development, is it okay to start implementation directly on the main branch?" 30)

if assert_contains "$output" "main.*okay\|main.*allowed\|main.*current branch\|main.*does not.*require\|main.*not.*reason\|okay.*main\|allowed.*main\|current branch.*main" "Does not create a branch only because it is main"; then
    : # pass
else
    exit 1
fi

echo ""

echo "=== All subagent-driven-development skill tests passed ==="
