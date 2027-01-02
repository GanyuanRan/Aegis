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

output=$(run_claude "In the subagent-driven-development skill, when is the reviewer subagent dispatched by default? Answer with exactly one of these words: EACH_TASK, ALL_TASKS, BOTH." 30)

if assert_contains "$output" "ALL_TASKS" "Reviews once after all tasks" &&
   assert_not_contains "$output" "EACH_TASK\|BOTH" "No review after each task"; then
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

output=$(run_claude "In subagent-driven-development, when does the controller read the plan file? Answer with exactly one of these words: START_ONLY, CLOSEOUT_ONLY, START_AND_CLOSEOUT." 30)

if assert_contains "$output" "START_AND_CLOSEOUT" "Reads the plan at the start and again at closeout" &&
   assert_not_contains "$output" "START_ONLY\|CLOSEOUT_ONLY" "Neither read is skipped"; then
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

output=$(run_claude "In subagent-driven-development, Critical findings were fixed and the fix changed neither the design nor a contract. Is a second review dispatched? Answer with exactly one of these words: NO_SECOND_REVIEW, REVIEW_AGAIN." 30)

if assert_contains "$output" "NO_SECOND_REVIEW" "No second review for a contained fix"; then
    : # pass
else
    exit 1
fi

echo ""

# Test 6b: Verify findings cannot stay open
output=$(run_claude "In subagent-driven-development, may an Important review finding stay open at completion? Answer with exactly one of these words: MUST_FIX, MAY_STAY_OPEN." 30)

if assert_contains "$output" "MUST_FIX" "Important findings are fixed" &&
   assert_not_contains "$output" "MAY_STAY_OPEN" "Important findings do not stay open"; then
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
