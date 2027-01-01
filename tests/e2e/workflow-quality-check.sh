#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/../.." && pwd)"
cd "$REPO_ROOT"
source "$REPO_ROOT/tests/helpers/check-lib.sh"
load_verification_owner_text

failures=0

assert_contains_all() {
    local file="$1"
    local label="$2"
    shift 2

    local pattern
    for pattern in "$@"; do
        if ! grep -qE "$pattern" "$file"; then
            fail "$label"
            return
        fi
    done
    pass "$label"
}

assert_section_contains_all() {
    local file="$1"
    local start_line="$2"
    local end_line="$3"
    local label="$4"
    shift 4

    local section pattern
    if ! grep -Fxq "$start_line" "$file" || ! grep -Fxq "$end_line" "$file"; then
        fail "$label (section boundary missing)"
        return
    fi
    section="$(awk -v start="$start_line" -v end="$end_line" '
        $0 == start { capture = 1; next }
        capture && $0 == end { exit }
        capture { print }
    ' "$file")"
    for pattern in "$@"; do
        if ! grep -qE "$pattern" <<<"$section"; then
            fail "$label"
            return
        fi
    done
    pass "$label"
}

assert_before() {
    local file="$1"
    local first_pattern="$2"
    local second_pattern="$3"
    local label="$4"
    local first_line second_line

    first_line="$(grep -nE "$first_pattern" "$file" | head -n 1 | cut -d: -f1 || true)"
    second_line="$(grep -nE "$second_pattern" "$file" | head -n 1 | cut -d: -f1 || true)"
    if [[ -n "$first_line" && -n "$second_line" && "$first_line" -lt "$second_line" ]]; then
        pass "$label"
    else
        fail "$label"
    fi
}

assert_section_before() {
    local file="$1"
    local start_line="$2"
    local end_line="$3"
    local first_pattern="$4"
    local second_pattern="$5"
    local label="$6"
    local section first_line second_line

    section="$(awk -v start="$start_line" -v end="$end_line" '
        $0 == start { capture = 1; next }
        capture && $0 == end { exit }
        capture { print }
    ' "$file")"
    first_line="$(grep -nE "$first_pattern" <<<"$section" | head -n 1 | cut -d: -f1 || true)"
    second_line="$(grep -nE "$second_pattern" <<<"$section" | head -n 1 | cut -d: -f1 || true)"
    if [[ -n "$first_line" && -n "$second_line" && "$first_line" -lt "$second_line" ]]; then
        pass "$label"
    else
        fail "$label"
    fi
}

echo "=== Workflow Quality Check ==="

baseline="docs/current/AEGIS_WORKFLOW_QUALITY_BASELINE.md"
current_index="docs/current/README.md"
complexity_baseline="docs/current/AEGIS_COMPLEXITY_GOVERNANCE_BASELINE.md"
process_doc="docs/current/AEGIS_PROCESS_BASELINE.md"
trigger_doc="docs/current/AEGIS_TRIGGER_HEALTH_BASELINE.md"
tdd_mode_doc="docs/current/AEGIS_TDD_MODE.md"
fast_track_en="docs/current/AEGIS_FAST_TRACK_PLAYBOOK.md"
fast_track_zh="docs/current/AEGIS_FAST_TRACK_PLAYBOOK_ZH.md"
readme_en="README.md"
readme_zh="README.zh-CN.md"
matrix="tests/e2e/fixtures/workflow-quality-matrix.json"

if [[ -f "$baseline" ]]; then
    pass "workflow quality baseline exists"
else
    fail "workflow quality baseline exists"
fi

if [[ -f "$matrix" ]]; then
    pass "workflow quality matrix exists"
else
    fail "workflow quality matrix exists"
fi

assert_contains "$current_index" "AEGIS_WORKFLOW_QUALITY_BASELINE.md" \
    "current docs index lists workflow quality baseline"
assert_contains "$current_index" "AEGIS_COMPLEXITY_GOVERNANCE_BASELINE.md" \
    "current docs index lists complexity governance baseline"
assert_contains "$current_index" "AEGIS_TDD_MODE.md" \
    "current docs index lists TDD mode baseline"
assert_contains "$current_index" "AEGIS_FAST_TRACK_PLAYBOOK.md" \
    "current docs index lists English fast-track playbook"
assert_contains "$current_index" "AEGIS_FAST_TRACK_PLAYBOOK_ZH.md" \
    "current docs index lists Chinese fast-track playbook"
if [[ -f "$complexity_baseline" ]]; then
    pass "complexity governance baseline exists"
else
    fail "complexity governance baseline exists"
fi
if [[ -f "$tdd_mode_doc" ]]; then
    pass "TDD mode baseline exists"
else
    fail "TDD mode baseline exists"
fi
if [[ -f "$fast_track_en" ]]; then
    pass "English fast-track playbook exists"
else
    fail "English fast-track playbook exists"
fi
if [[ -f "$fast_track_zh" ]]; then
    pass "Chinese fast-track playbook exists"
else
    fail "Chinese fast-track playbook exists"
fi
assert_contains "$process_doc" "Workflow Quality" \
    "process baseline references workflow quality"
assert_contains "$process_doc" "TDD Mode" \
    "process baseline references TDD mode"
assert_contains "$process_doc" "Complexity Delta" \
    "process baseline defines completion-time complexity delta"
assert_contains "docs/current/AEGIS_COMPLEXITY_GOVERNANCE_BASELINE.md" 'Plan-Time Complexity Check' \
    "canonical owner defines plan-time complexity check"
assert_contains "docs/current/AEGIS_COMPLEXITY_GOVERNANCE_BASELINE.md" 'Pre-Edit Complexity Check' \
    "canonical owner defines pre-edit complexity check"
assert_contains "docs/current/AEGIS_COMPLEXITY_GOVERNANCE_BASELINE.md" 'Complexity Governance Suggestion' \
    "canonical owner defines post-change complexity governance suggestion"
assert_contains "$process_doc" "AEGIS_COMPLEXITY_GOVERNANCE_BASELINE" \
    "process baseline points to complexity governance baseline"
assert_contains "$trigger_doc" "workflow-quality" \
    "trigger health references workflow-quality samples"
assert_contains "$readme_en" "Workflow Quality" \
    "English README mentions workflow quality"
assert_contains "$readme_zh" "Workflow Quality" \
    "Chinese README mentions workflow quality"
assert_contains "$readme_zh" "AEGIS_COMPLEXITY_GOVERNANCE_BASELINE" \
    "Chinese README mentions complexity governance baseline"
assert_contains "$readme_en" "AEGIS_FAST_TRACK_PLAYBOOK.md" \
    "English README links English fast-track playbook"
assert_contains "$readme_zh" "AEGIS_FAST_TRACK_PLAYBOOK_ZH.md" \
    "Chinese README links Chinese fast-track playbook"
assert_contains "$fast_track_en" "Grill me" \
    "English fast-track playbook documents grilling trigger"
assert_contains "$fast_track_zh" "审问我" \
    "Chinese fast-track playbook documents grilling trigger"
assert_contains "$fast_track_en" "TDD defaults to" \
    "English fast-track playbook documents default TDD mode"
assert_contains "$fast_track_zh" "TDD 默认" \
    "Chinese fast-track playbook documents default TDD mode"
assert_contains "$fast_track_en" "Quick Install: Give Your Agent One Prompt" \
    "English fast-track playbook puts quick install first"
assert_contains "$fast_track_zh" "极简安装：把一段话交给 Agent" \
    "Chinese fast-track playbook puts quick install first"
assert_contains "$fast_track_en" '"workspaceSupport": "available"' \
    "English fast-track playbook defines complete-install workspace evidence"
assert_contains "$fast_track_zh" '"configStatus": "configured"' \
    "Chinese fast-track playbook defines complete-install config evidence"
assert_contains "$fast_track_en" "copy-only or skills-only install" \
    "English fast-track playbook distinguishes discovery from complete install"
assert_contains "$fast_track_zh" "只复制 skills" \
    "Chinese fast-track playbook distinguishes discovery from complete install"
assert_contains "$fast_track_en" "Lightweight By Design" \
    "English fast-track playbook leads with lightweight progressive depth"
assert_contains "$fast_track_zh" "轻量，但把力量集中在高风险处" \
    "Chinese fast-track playbook leads with lightweight progressive depth"
assert_contains "$fast_track_en" "Typical Standalone Skill Pack" \
    "English fast-track playbook explains category-level differentiation"
assert_contains "$fast_track_zh" "典型独立 Skill Pack" \
    "Chinese fast-track playbook explains category-level differentiation"
assert_contains "$fast_track_en" "Five Engineering Moats" \
    "English fast-track playbook highlights engineering moats"
assert_contains "$fast_track_zh" "五道工程护城河" \
    "Chinese fast-track playbook highlights engineering moats"
assert_contains "$fast_track_en" "L1 Symptom" \
    "English fast-track playbook documents seven-layer diagnosis"
assert_contains "$fast_track_zh" "L7 规格缺口" \
    "Chinese fast-track playbook documents seven-layer diagnosis"
assert_contains "$fast_track_en" "Change Necessity" \
    "English fast-track playbook documents pre-edit change necessity"
assert_contains "$fast_track_zh" "Complexity Delta" \
    "Chinese fast-track playbook documents post-change complexity closure"
assert_contains "$fast_track_en" "Aegis Project Workspace" \
    "English fast-track playbook explains project workspace"
assert_contains "$fast_track_zh" "Aegis 项目工作区" \
    "Chinese fast-track playbook explains project workspace"
assert_contains "$fast_track_en" "ResumeStateHint" \
    "English fast-track playbook explains resumable long-task state"
assert_contains "$fast_track_zh" "docs/aegis/" \
    "Chinese fast-track playbook names the workspace root"
assert_contains "$readme_en" "lightweight operating model" \
    "English README previews lightweight Aegis positioning"
assert_contains "$readme_zh" "为什么轻量" \
    "Chinese README previews lightweight Aegis positioning"

for dimension in \
    "Trigger Accuracy" \
    "Fast-Path Cheapness" \
    "Output Compactness" \
    "User-Language Output" \
    "Evidence Freshness" \
    "Artifact Stability" \
    "Workspace Laziness" \
    "Authority Boundary" \
    "Three-Stage Complexity Governance" \
    "Completion-Time Complexity Delta" \
    "TDD Route Mode" \
    "Micro-Slice Artifact Budget" \
    "Strong-Opinion Review Lenses" \
    "Baseline Role Alignment" \
    "Aegis Invocation Visibility" \
    "Semantic Slots and Natural Surface"; do
    assert_contains "$baseline" "$dimension" "baseline defines $dimension"
done

assert_contains "$tdd_mode_doc" 'tdd_mode = "auto"' \
    "TDD mode doc defines auto config"
assert_contains "$tdd_mode_doc" 'tdd_mode = "off"' \
    "TDD mode doc defines off config"
assert_contains "$tdd_mode_doc" "default mode is|default.*off|Default \`off\`" \
    "TDD mode doc states default off mode"
assert_contains "$tdd_mode_doc" "strict.*light.*skipped|strict.*skipped.*light|strict.*\`light\`.*skipped" \
    "TDD mode doc defines strict light skipped route"
assert_contains "$tdd_mode_doc" "TDD Route: strict|strict TDD|test-first|RED / GREEN / REFACTOR" \
    "TDD mode doc documents explicit query markers"
assert_contains "$tdd_mode_doc" "verification-before-completion" \
    "TDD mode doc preserves completion verification"
assert_contains "$tdd_mode_doc" "Decision: skipped" \
    "TDD mode doc records off mode without automatic strict routing"
assert_contains "$tdd_mode_doc" "diagnostic reproduction" \
    "TDD mode doc distinguishes diagnostic reproduction from strict RED"
assert_contains "$tdd_mode_doc" "strict RED test" \
    "TDD mode doc reserves production-edit gating for strict RED"
assert_contains "$tdd_mode_doc" "AEGIS_TDD_MODE" \
    "TDD mode doc names environment override"
assert_contains "$tdd_mode_doc" 'aegis-doctor\.py tdd-mode off' \
    "TDD mode doc documents doctor off command"
assert_contains "$tdd_mode_doc" 'aegis-doctor\.py tdd-mode auto' \
    "TDD mode doc documents doctor auto command"

assert_contains "docs/current/AEGIS_COMPLEXITY_GOVERNANCE_BASELINE.md" 'Plan-Time Complexity Check' \
    "canonical owner includes plan-time complexity check"
assert_contains "docs/current/AEGIS_MINIMALITY_REFERENCE.md" 'Existence Check' \
    "canonical owner includes pre-addition existence check"
assert_contains "$process_doc" "Pre-Addition Minimality" \
    "process baseline defines pre-addition minimality"
assert_contains "$process_doc" "AEGIS_MINIMALITY_REFERENCE" \
    "process baseline points to minimality reference"
assert_contains "$baseline" "TDD Route" \
    "workflow quality baseline includes TDD route"
assert_contains "$baseline" "default.*off|off.*default" \
    "workflow quality baseline defines default off TDD mode"
assert_contains "docs/current/AEGIS_TDD_MODE.md" 'auto.*strict.*light.*skipped|strict.*light.*skipped' \
    "canonical owner includes auto TDD routing"
assert_contains "docs/current/AEGIS_TDD_MODE.md" 'off.*verification-before-completion|verification-before-completion.*off' \
    "canonical owner keeps completion verification on when TDD mode is off"
assert_contains "docs/current/AEGIS_COMPLEXITY_GOVERNANCE_BASELINE.md" 'Pre-Edit Complexity Check' \
    "canonical owner includes pre-edit complexity check"
assert_contains "docs/current/AEGIS_COMPLEXITY_GOVERNANCE_BASELINE.md" 'Pre-Edit Owner-Fit Decision' \
    "canonical owner includes pre-edit owner-fit decision"
assert_contains "docs/current/AEGIS_COMPLEXITY_GOVERNANCE_BASELINE.md" 'Complexity Governance Suggestion' \
    "canonical owner includes complexity governance suggestion"
assert_contains "docs/current/AEGIS_WORKFLOW_QUALITY_BASELINE.md" 'Complexity Governance' \
    "canonical owner points to complexity governance baseline"
assert_contains "docs/current/AEGIS_WORKFLOW_GUIDE.md" "Final Output Ordering" \
    "English workflow guide frames final output as ordering"
assert_contains "docs/current/AEGIS_WORKFLOW_GUIDE.md" "ordering principle, not a mandatory top-level template" \
    "English workflow guide does not make facts-inferences-conclusions a rigid template"
assert_contains "docs/current/AEGIS_WORKFLOW_GUIDE_ZH.md" "最终输出排序" \
    "Chinese workflow guide frames final output as ordering"
assert_contains "docs/current/AEGIS_WORKFLOW_GUIDE_ZH.md" "信息排序原则，不是强制顶层模板" \
    "Chinese workflow guide does not make facts-inferences-conclusions a rigid template"
assert_contains "docs/current/AEGIS_WORKFLOW_QUALITY_BASELINE.md" 'Facts.*Inferences.*Conclusions is an information-ordering principle' \
    "quality baseline frames facts-inferences-conclusions as ordering principle"
assert_contains "docs/current/AEGIS_WORKFLOW_QUALITY_BASELINE.md" 'Semantic Slots, not rigid English headings' \
    "quality baseline does not make facts-inferences-conclusions a rigid template"
assert_section_contains_all "docs/current/AEGIS_PROCESS_BASELINE.md" \
    '## 3. Execution Cycle' '## 4. Baseline Roles and Alignment' \
    "process execution delegates communication criteria to the quality baseline" \
    'AEGIS_WORKFLOW_QUALITY_BASELINE\.md'
assert_contains "skills/requesting-code-review/SKILL.md" 'findings-first' \
    "review skill preserves its workflow-owned final output structure"
assert_contains "docs/current/AEGIS_WORKFLOW_QUALITY_BASELINE.md" 'Required content is a set of Semantic Slots' \
    "canonical owner treats required output content as attention anchors"
assert_contains "docs/current/AEGIS_WORKFLOW_QUALITY_BASELINE.md" 'Skills own operational decisions and output contracts' \
    "canonical owner preserves active workflow output ownership"
assert_contains "skills/verification-before-completion/expanded-closeout.md" 'Retirement Closure' \
    "canonical owner includes retirement closure"
assert_contains "skills/anti-entropy-governance/SKILL.md" 'Anti-Entropy Declaration' \
    "canonical owner includes anti-entropy declaration"
assert_contains "skills/anti-entropy-governance/SKILL.md" 'Data Destruction Guard' \
    "canonical owner includes data destruction guard"
assert_contains "skills/systematic-debugging/SKILL.md" 'Layer Stop Card' \
    "canonical owner includes layer stop card"
assert_contains "skills/systematic-debugging/advanced-debugging-governance.md" 'User Intervention Point' \
    "canonical owner exposes user intervention point"
assert_contains "skills/brainstorming/SKILL.md" 'Product Risk Lens' \
    "canonical owner includes product risk lens"
assert_contains "skills/writing-plans/SKILL.md" 'Plan Pressure Test' \
    "canonical owner includes plan pressure test"
assert_contains "skills/brainstorming/SKILL.md" 'Architecture Integrity Lens' \
    "canonical owner includes architecture integrity lens"
assert_contains "skills/writing-plans/SKILL.md" 'Planless Slice Lane' \
    "canonical owner includes planless slice lane"
assert_contains "$baseline" "Slice Card" \
    "workflow quality baseline includes slice card"
assert_contains "skills/writing-plans/SKILL.md" 'without a parent' \
    "process baseline supports direct bounded planless slices without a parent"
assert_contains "skills/writing-plans/SKILL.md" 'none — direct bounded request' \
    "canonical owner defines the no-parent slice card anchor"
assert_contains "$matrix" '"id": "no-parent-planless-continuation"' \
    "workflow quality matrix covers no-parent planless continuation"
assert_contains "$matrix" '"id": "low-complexity-no-parent-handoff-durable"' \
    "workflow quality matrix covers the durable no-parent handoff branch"
assert_contains "skills/writing-plans/SKILL.md" 'Do not save a new plan' \
    "canonical owner defines artifact budget"
assert_contains "skills/requesting-code-review/SKILL.md" 'Findings First' \
    "canonical owner includes findings-first review lens"
assert_contains "skills/verification-before-completion/expanded-closeout.md" 'Readiness Summary' \
    "canonical owner includes readiness summary"
assert_contains "skills/writing-plans/SKILL.md" 'Execution Readiness View' \
    "canonical owner includes execution readiness view"
assert_contains "skills/long-task-continuation/SKILL.md" 'gate-passed.*completion-granted.*authoritatively-safe|completion-granted.*gate-passed.*authoritatively-safe' \
    "canonical owner forbids authoritative execution readiness language"
assert_contains "docs/current/AEGIS_RUNTIME_READY_BOUNDARY.md" "Execution Readiness View" \
    "runtime-ready boundary defines execution readiness view"
assert_contains "docs/current/AEGIS_ARTIFACT_SCHEMA_BASELINE.md" "not a new JSON.*artifact type|not a new.*artifact type" \
    "artifact schema baseline keeps execution readiness view out of schema artifacts"
assert_not_contains "docs/current/AEGIS_ARTIFACT_SCHEMA_BASELINE.md" "ExecutionContractDraft" \
    "artifact schema baseline does not add an execution contract artifact"
assert_contains "skills/recording-architecture-decisions/SKILL.md" 'Retro / Memory Filter' \
    "canonical owner includes retro memory filter"
assert_contains "skills/brainstorming/expanded-design-guidance.md" 'review lens, not persona' \
    "canonical owner keeps role personas out of strong-opinion lenses"
assert_contains "$baseline" "Baseline Role Alignment" \
    "workflow quality baseline includes baseline role alignment"
assert_contains "skills/verification-before-completion/expanded-closeout.md" 'Baseline Alignment' \
    "canonical owner includes baseline alignment compact output"
assert_contains "docs/current/AEGIS_PROCESS_BASELINE.md" 'Product / Requirement Baseline' \
    "canonical owner names product requirement baseline role"
assert_contains "docs/current/AEGIS_PROCESS_BASELINE.md" 'Architecture / Runtime Boundary Baseline' \
    "canonical owner names architecture runtime boundary baseline role"
assert_contains "docs/current/AEGIS_PROCESS_BASELINE.md" 'Design Defect' \
    "canonical owner includes design defect term"
assert_contains "docs/current/AEGIS_PROCESS_BASELINE.md" 'Implementation Drift' \
    "canonical owner includes implementation drift term"
assert_contains "docs/current/AEGIS_PROCESS_BASELINE.md" 'scope: requirements | architecture | both' \
    "canonical owner includes defect drift scope taxonomy"
assert_contains "$baseline" "Aegis Invocation Visibility" \
    "workflow quality baseline includes Aegis invocation visibility"
assert_contains "docs/current/AEGIS_WORKFLOW_QUALITY_BASELINE.md" 'Non-trivial loaded-skill work.*first substantive stage.*closeout' \
    "canonical owner defines non-omittable Aegis visibility"
assert_contains "$baseline" "Aegis Reason Note" \
    "workflow quality baseline defines natural Aegis reason note"
assert_contains "$baseline" "Aegis Visibility" \
    "workflow quality baseline defines owner-workflow Aegis visibility slot"
assert_contains "docs/current/AEGIS_WORKFLOW_QUALITY_BASELINE.md" 'Aegis Reason Note.*natural Aegis Visibility sentence explaining its contribution' \
    "canonical owner explains why Aegis is shaping the task"
assert_contains "docs/current/AEGIS_WORKFLOW_QUALITY_BASELINE.md" 'first substantive stage includes' \
    "canonical owner requires entry visibility at first substantive stage"
assert_contains "$baseline" "Aegis Impact and Safety Receipt" \
    "workflow quality baseline defines unified impact and safety receipt"
assert_contains_all "$verification_owner_text" \
    'verification owner keeps impact and safety receipt fields' \
    'Key judgment' 'Avoided misfix' 'Boundary held' 'Baseline alignment' 'Complexity control'
assert_contains "$baseline" "single completion closeout" \
    "workflow quality baseline keeps verification as the completion closeout aggregator"
assert_contains_all "skills/verification-before-completion/expanded-closeout.md" \
    'expanded verification owner keeps adjacent completion structures' \
    'Readiness Summary' 'Trace Digest' 'Goal Closure' 'ADR Backfill Check'
assert_contains "$verification_owner_text" 'must not replace it or become a competing final report owner' \
    "canonical owner prevents adjacent structures from replacing the receipt"
assert_contains "$verification_owner_text" 'Aggregation is output conformance, not a routing trigger' \
    "canonical owner keeps receipt owner contract out of the hot path"
assert_contains "docs/current/AEGIS_WORKFLOW_QUALITY_BASELINE.md" 'does not erase required safety semantics' \
    "canonical owner forbids dropping receipt safety fields for concision"
assert_contains "$verification_owner_text" 'If entry visibility was omitted, recover and name the decision/evidence gap' \
    "canonical owner treats after-the-fact explanation as recovery only"
assert_contains "skills/verification-before-completion/expanded-closeout.md" 'explicit audit/debug/release/long-task review or user request' \
    "canonical owner reserves structured trace for audit or requested cases"
assert_contains "$baseline" "Trace Digest" \
    "workflow quality baseline defines on-demand trace digest"
assert_contains_all "skills/verification-before-completion/expanded-closeout.md" \
    'trace owner covers execution, evidence, retrieval and rule effects' \
    'execution and evidence chain' 'retrieval chain' 'rules and effects'
assert_contains_all "skills/verification-before-completion/expanded-closeout.md" \
    'trace owner distinguishes source confidence' \
    'measured' 'observed' 'inferred' 'declared' 'unknown'
assert_contains "$baseline" "Trace Capability Matrix" \
    "workflow quality baseline defines host trace capability matrix"
assert_contains "skills/verification-before-completion/expanded-closeout.md" 'redaction' \
    "canonical owner requires trace redaction"
assert_contains "$baseline" "do not expose.*chain-of-thought|raw internal reasoning" \
    "workflow quality baseline forbids raw chain-of-thought exposure"
assert_contains "$verification_owner_text" 'Aggregation is output conformance, not a routing trigger' \
    "canonical owner defines trace overhead budget"
assert_not_contains "$baseline" "Invocation: <skill-name> \| fast-path \| none" \
    "workflow quality baseline avoids invocation tuple as default user-facing shape"
assert_not_contains "$baseline" "Aegis Usage Trace: used skills, stage handoffs" \
    "workflow quality baseline avoids stiff default usage trace"
assert_contains "docs/current/AEGIS_WORKFLOW_QUALITY_BASELINE.md" 'Trace and receipts remain advisory' \
    "canonical owner keeps invocation visibility advisory"
assert_contains "docs/current/AEGIS_PROCESS_BASELINE.md" 'brainstorming.*first-principles-review' \
    "owner preserves strong-opinion review lenses"
assert_contains "skills/brainstorming/SKILL.md" 'Architecture Integrity Lens' \
    "owner preserves architecture integrity lens"
assert_contains "docs/current/AEGIS_PROCESS_BASELINE.md" 'parent-owned micro-slice reuses its plan/spec' \
    "owner preserves micro-slice artifact budget"
assert_contains "$process_doc" "Baseline Role Alignment" \
    "process baseline defines baseline role alignment"
assert_contains "docs/current/AEGIS_PROCESS_BASELINE.md" 'Preserve published behavior/contracts by default, not every internal old path' \
    "process baseline narrows backward compatibility to external behavior"
assert_contains "skills/anti-entropy-governance/SKILL.md" 'persistent-state' \
    "canonical owner defines persistent-state confirmation-first boundary"
if [[ -f "skills/anti-entropy-governance/SKILL.md" ]]; then
    pass "anti-entropy governance skill exists"
else
    fail "anti-entropy governance skill exists"
fi
assert_contains "$process_doc" "Product / Requirement Baseline" \
    "process baseline names product requirement baseline role"
assert_contains "$process_doc" "Architecture / Runtime Boundary Baseline" \
    "process baseline names architecture runtime boundary baseline role"
assert_contains "$process_doc" "Design Defect" \
    "process baseline defines design defect"
assert_contains "$process_doc" "Implementation Drift" \
    "process baseline defines implementation drift"
assert_contains "$process_doc" "scope: requirements | architecture | both" \
    "process baseline defines defect drift scope taxonomy"
assert_contains_all "docs/current/AEGIS_PROCESS_BASELINE.md" \
    'process baseline preserves architecture defect compatibility alias' \
    'Architecture Defect' 'architecture-scoped Design Defect'
assert_contains_all "docs/current/AEGIS_PROCESS_BASELINE.md" \
    'process baseline preserves architecture drift compatibility alias' \
    'Architecture Drift' 'architecture-scoped Design Defect and Implementation Drift'
assert_contains "$complexity_baseline" "Complexity Budget" \
    "complexity baseline defines complexity budget"
assert_contains "$complexity_baseline" "Complexity Closure" \
    "complexity baseline defines complexity closure"
assert_contains "$complexity_baseline" "Pre-Edit Owner-Fit Decision" \
    "complexity baseline defines pre-edit owner-fit decision"
assert_contains "$complexity_baseline" "soft pressure signal" \
    "complexity baseline treats 800 line files as soft pressure"
assert_contains "$complexity_baseline" "1200\\+ line maintained artifact|largest[[:space:]]+5-10%" \
    "complexity baseline defines strong pressure signal"
assert_contains "$complexity_baseline" "new-responsibility" \
    "complexity baseline blocks default in-place new responsibility"
assert_contains "$complexity_baseline" "Completion-Time Complexity Repair Decision" \
    "complexity baseline defines completion-time repair decision"
assert_contains "$complexity_baseline" "govern-now.*follow-up-required.*not-complete|follow-up-required.*not-complete" \
    "complexity baseline defines completion-time repair outcomes"
assert_contains "$complexity_baseline" "Major Complexity Alert" \
    "complexity baseline defines major complexity alert"
assert_contains "$complexity_baseline" "Files newly crossing 800 lines" \
    "complexity baseline defines file threshold complexity signal"
assert_contains "$complexity_baseline" "Largest touched function/block" \
    "complexity baseline defines block-level complexity signal"
assert_contains "$complexity_baseline" "maintained test source file" \
    "complexity baseline governs maintained test source files"
assert_contains "$complexity_baseline" "Retired branches/fallbacks/adapters" \
    "complexity baseline ties complexity delta to retirement"

assert_contains_all "$process_doc" \
    "first material conclusions preserve evidence and contract boundaries" \
    'first material conclusion' 'bounded search miss' 'approved requirements' \
    'no new report or per-claim form'
assert_contains_all "skills/using-aegis/SKILL.md" \
    "portable entry grounds first conclusions before user challenge" \
    'first material conclusion' 'search miss alone' 'approved requirements' \
    'do not wait for user challenge'
assert_contains_all "$verification_owner_text" \
    "verification attributes first claims without treating search misses as absence" \
    'first material claim' 'executed tests' 'documentation or inference' \
    'Search misses prove no absence' 'approved requirements'
assert_contains_all "skills/requesting-code-review/code-reviewer.md" \
    "review applies evidence boundaries and structural assessment" \
    'when first stated' 'search miss alone' 'not line reduction alone' \
    'Unchanged' 'complexity-governance.md'
for complexity_owner in "$complexity_baseline" \
    "skills/using-aegis/references/complexity-governance.md"; do
    assert_contains_all "$complexity_owner" \
        "$complexity_owner rejects count manipulation and supports authorized repairs" \
        'Joining statements' 'useful explanation' 'supporting evidence' \
        'unknown' 'cohesive' 'unchanged statement totals' \
        'verification' 'boundary' 'required behavior' 'numeric growth allowance'
done
assert_contains "docs/current/AEGIS_PROCESS_BASELINE.md" 'For the first baseline, use the dual-role bootstrap from brainstorming' \
    "process baseline distinguishes bootstrap baselines from flat repo inventory"
assert_contains "skills/using-aegis/SKILL.md" 'Aegis Reason Note' \
    "owner preserves natural Aegis reason note"
assert_contains "docs/current/AEGIS_WORKFLOW_QUALITY_BASELINE.md" 'Non-trivial loaded-skill work.*first substantive stage.*closeout' \
    "process baseline protects loaded-skill visibility from compression"
assert_contains "skills/verification-before-completion/expanded-closeout.md" 'explicit audit/debug/release/long-task review or user request' \
    "process baseline reserves structured trace for audit or requested cases"

for skill in \
    "using-aegis" \
    "goal-framing" \
    "brainstorming" \
    "writing-plans" \
    "systematic-debugging" \
    "requesting-code-review" \
    "verification-before-completion" \
    "recording-architecture-decisions" \
    "long-task-continuation"; do
    assert_contains "$baseline" "skills/$skill/SKILL.md" "quality owner map points to $skill operational contract"
done

assert_contains "skills/using-aegis/SKILL.md" "Route: fast-path" \
    "using-aegis exposes compact route contract"
assert_contains "skills/using-aegis/SKILL.md" "Aegis Reason Note" \
    "using-aegis exposes natural Aegis reason note"
assert_contains "skills/using-aegis/SKILL.md" "why Aegis is shaping" \
    "using-aegis explains why Aegis is shaping the next step"
assert_contains "skills/using-aegis/SKILL.md" "first substantive.*user-visible stage|user-visible stage.*first substantive" \
    "using-aegis requires entry visibility before substantive work"
assert_contains "skills/using-aegis/SKILL.md" "do not wait.*user.*ask|user.*ask.*where Aegis was used" \
    "using-aegis forbids delayed visibility readback"
assert_contains "skills/using-aegis/SKILL.md" "structured trace.*audit.*debug.*release.*long-task review.*asked|audit.*debug.*release.*long-task review.*asked.*structured trace" \
    "using-aegis reserves structured trace for audit or requested cases"
assert_contains "skills/using-aegis/SKILL.md" "Trace Digest" \
    "using-aegis knows the on-demand trace digest surface"
assert_contains "skills/using-aegis/SKILL.md" "trace.*does not.*route|route.*not.*trace" \
    "using-aegis keeps trace from participating in routing"
assert_not_contains "skills/using-aegis/SKILL.md" "Invocation: <skill-name> \| fast-path \| none" \
    "using-aegis avoids invocation tuple as default user-facing shape"
assert_not_contains "skills/using-aegis/SKILL.md" "Stage handoff" \
    "using-aegis avoids stiff stage handoff wording"
assert_contains "skills/using-aegis/SKILL.md" "ArchitectureReviewRequired" \
    "using-aegis marks architecture review required signal"
assert_contains_all "skills/using-aegis/SKILL.md" \
    "using-aegis preserves authority fast path and passive context semantics" \
    "authority index and relevant" "README/ADR/rule/baseline sections" \
    "bounded index-first scan" 'CONTEXT-MAP\.md' 'CONTEXT\.md' \
    "passively use relevant" "recursively read all linked docs"
assert_contains "skills/using-aegis/SKILL.md" "literal/explanatory uses do not" \
    "using-aegis excludes explanatory grilling mentions"

for skill_file in \
    "skills/goal-framing/SKILL.md" \
    "skills/brainstorming/SKILL.md" \
    "skills/writing-plans/SKILL.md" \
    "skills/systematic-debugging/SKILL.md" \
    "skills/test-driven-development/SKILL.md" \
    "skills/first-principles-review/SKILL.md" \
    "skills/executing-plans/SKILL.md" \
    "skills/long-task-continuation/SKILL.md" \
    "skills/requesting-code-review/SKILL.md" \
    "skills/recording-architecture-decisions/SKILL.md" \
    "skills/anti-entropy-governance/SKILL.md" \
    "skills/verification-before-completion/SKILL.md"; do
    assert_contains "$skill_file" "Aegis Visibility" \
        "$skill_file exposes owner-workflow Aegis visibility"
done

assert_contains "skills/goal-framing/SKILL.md" "TaskIntentDraft" \
    "goal-framing exposes task intent goal frame"
assert_contains "skills/brainstorming/SKILL.md" "Compact output contract" \
    "brainstorming exposes compact output contract"
brainstorming_expanded="skills/brainstorming/expanded-design-guidance.md"
assert_contains_all "skills/brainstorming/SKILL.md" \
    "brainstorming selects a branch before loading its procedure" \
    'Choose the route before reading references' \
    'Only after entry, read `grilling-mode-reference.md`' \
    'soft-intent confirmation, or literal phrase explanations'
assert_not_contains "skills/brainstorming/SKILL.md" \
    '^### Pace|^## Checklist|^## The Process|^## After the Design|^## Key Principles|^Challenge Result$' \
    "brainstorming retires duplicate flows and keeps interview procedure conditional"
assert_contains_all "skills/brainstorming/grilling-mode-reference.md" \
    "selected interview procedure preserves pacing, exit and approval boundaries" \
    'Do not load this file unless Grilling Mode is already active' \
    'exactly one decision question' 'at most three independent decision questions' \
    'End when the user says to stop' 'Challenge Result' \
    'design/spec still needs the required approval'
assert_contains_all "skills/brainstorming/SKILL.md" \
    "conditional design slots do not force template loading or empty reports" \
    'not a mandatory stack of named cards' 'mentioning a lens does not activate its template' \
    'Do not repeat satisfied checks' 'never the whole file'
assert_contains_all "skills/brainstorming/SKILL.md" \
    "brainstorming routes conditional design detail explicitly" \
    "expanded-design-guidance\.md" "Design Probe" "Software Scenario Profiles" \
    "Documentation And Workspace Bootstrap"
assert_not_contains "skills/brainstorming/SKILL.md" \
    '[Cc]ompletely' \
    "brainstorming does not load every expanded section for one conditional trigger"
assert_contains_all "skills/brainstorming/SKILL.md" \
    "brainstorming maps evidence triggers to exact expanded headings" \
    '## Design Probe' '## Software Scenario Profiles' \
    '## Documentation And Workspace Bootstrap' '## Spec Self-Review'
assert_contains_all "$brainstorming_expanded" \
    "brainstorming expanded reference contains every mapped exact heading" \
    '^## Design Probe$' '^## Software Scenario Profiles$' \
    '^## Documentation And Workspace Bootstrap$' '^## Spec Self-Review$'
assert_not_contains "skills/brainstorming/SKILL.md" \
    '^## BASELINE-GOVERNANCE\.md Template|^## Initial Baseline Snapshot Template' \
    "brainstorming keeps bootstrap templates out of the default instruction surface"
assert_contains_all "$brainstorming_expanded" \
    "expanded brainstorming guidance preserves conditional detail without owning routing" \
    "does not own routing" "Design Probe" "Software Scenario Profiles" \
    "BASELINE-GOVERNANCE\.md Template" "Initial Baseline Snapshot Template"
assert_contains "skills/brainstorming/SKILL.md" "## Grilling Mode" \
    "brainstorming provides an explicit grilling mode"
assert_contains "skills/brainstorming/SKILL.md" "overrides the normal brainstorming execution" \
    "grilling mode overrides the normal brainstorming checklist"
assert_contains "skills/brainstorming/SKILL.md" 'Default Design Path, compact output contract, and documentation or planning' \
    "grilling mode suspends conflicting normal-flow artifacts"
assert_contains "skills/brainstorming/grilling-mode-reference.md" "exactly one decision question" \
    "grilling mode asks one decision question per turn"
assert_contains "skills/brainstorming/SKILL.md" "### Grilling Entry Signals" \
    "grilling mode distinguishes direct and soft entry signals"
assert_contains "skills/brainstorming/SKILL.md" "Grill or normal brainstorming" \
    "soft grilling intent asks the user to confirm the mode"
assert_contains "skills/brainstorming/grilling-mode-reference.md" "at most three independent decision questions" \
    "fast grilling mode batches only independent questions"
assert_contains "skills/brainstorming/grilling-mode-reference.md" "◆ Grilling Session" \
    "grilling mode has a one-time opening card"
assert_contains "skills/brainstorming/SKILL.md" "PR, diff, or current-code review" \
    "grilling mode routes implementation review to code review"
assert_contains "skills/brainstorming/grilling-mode-reference.md" "does not grant completion authority" \
    "grilling mode preserves the completion authority boundary"
assert_contains "skills/using-aegis/SKILL.md" "grill me.*brainstorming|brainstorming.*grill me" \
    "using-aegis routes explicit grilling requests without a new skill"
assert_contains "skills/using-aegis/SKILL.md" "grill this plan.*审问我.*盘问我.*拷问我" \
    "using-aegis retains direct grilling aliases"
assert_contains "skills/brainstorming/SKILL.md" "Product Risk Lens" \
    "brainstorming includes product risk lens"
assert_contains "skills/brainstorming/SKILL.md" "Plan-Time Complexity Check" \
    "brainstorming includes plan-time complexity check"
assert_contains "skills/brainstorming/SKILL.md" "Existence Check" \
    "brainstorming includes pre-addition existence check"
assert_contains "$brainstorming_expanded" "AEGIS_MINIMALITY_REFERENCE" \
    "brainstorming points to minimality reference"
assert_contains "$brainstorming_expanded" "Complexity Budget" \
    "brainstorming includes complexity budget"
assert_contains "skills/brainstorming/SKILL.md" "Architecture Integrity Lens" \
    "brainstorming includes architecture integrity lens"
assert_contains "skills/brainstorming/SKILL.md" "Prior-Art & Reuse Lens" \
    "brainstorming includes prior-art reuse lens"
assert_contains "$brainstorming_expanded" "Adapt with reason|Reject with reason" \
    "prior-art lens binds adapt and reject decisions to project constraints"
assert_contains "skills/brainstorming/SKILL.md" "Baseline Role Alignment" \
    "brainstorming includes baseline role alignment"
assert_contains "skills/brainstorming/SKILL.md" "Requirement Ready Check" \
    "brainstorming includes requirement ready check"
assert_contains "skills/brainstorming/SKILL.md" "## Route Fixtures" \
    "brainstorming keeps route fixture calibration"
assert_contains "skills/brainstorming/SKILL.md" "## Role And Authority Contract" \
    "brainstorming keeps the agent-owned and user-owned contract"
assert_contains "skills/brainstorming/SKILL.md" "attach a recommended option" \
    "brainstorming attaches recommendations to user questions"
assert_contains "skills/brainstorming/grilling-mode-reference.md" "Challenge Result" \
    "brainstorming keeps structured challenge results"
assert_contains "skills/brainstorming/SKILL.md" "Design Complete is method readiness" \
    "brainstorming keeps the completion authority boundary in handoff"
assert_contains "$brainstorming_expanded" "needs-acceptance-criteria" \
    "brainstorming surfaces missing acceptance criteria"
assert_contains "$brainstorming_expanded" "Product / Requirement Baseline" \
    "brainstorming template names product requirement baseline role"
assert_contains "$brainstorming_expanded" "Architecture / Runtime Boundary Baseline" \
    "brainstorming template names architecture runtime boundary baseline role"
assert_contains "$brainstorming_expanded" "initial dual-baseline snapshot|dual baselines" \
    "brainstorming template frames the first baseline as dual-baseline bootstrap"
assert_contains "$brainstorming_expanded" "Non-negotiables" \
    "brainstorming template requires non-negotiables in the initial baseline"
assert_contains "$brainstorming_expanded" "Product Non-goals" \
    "brainstorming template requires product non-goals in the initial baseline"
assert_contains "$brainstorming_expanded" "Architecture Non-negotiables" \
    "brainstorming template requires architecture non-negotiables in the initial baseline"
assert_contains "$brainstorming_expanded" "Design Defect" \
    "brainstorming template includes design defect"
assert_contains "$brainstorming_expanded" "Implementation Drift" \
    "brainstorming template includes implementation drift"
assert_contains "$brainstorming_expanded" "scope: requirements | architecture | both" \
    "brainstorming template includes defect drift scope taxonomy"
assert_contains "$brainstorming_expanded" "Better file boundary" \
    "brainstorming checks better file boundary"
assert_contains "$brainstorming_expanded" "review lens, not persona|not a persona" \
    "brainstorming keeps product lens out of persona roleplay"
assert_contains "$brainstorming_expanded" "does not override baseline evidence" \
    "brainstorming product lens cannot override baseline evidence"
assert_not_contains "skills/brainstorming/SKILL.md" "visual companion|Visual Companion|web browser|local URL" \
    "brainstorming does not offer retired browser visual companion"
writing_plans_expanded="skills/writing-plans/expanded-planning-guidance.md"
assert_contains "skills/writing-plans/SKILL.md" "Do not load references merely to announce a route or describe a Planless slice" \
    "planning does not expand references just for route selection"
assert_contains "skills/writing-plans/SKILL.md" "Compact output contract" \
    "writing-plans exposes compact output contract"
assert_contains_all "skills/writing-plans/SKILL.md" \
    "writing-plans routes conditional planning detail explicitly" \
    "expanded-planning-guidance\.md" "baseline.*readiness|readiness.*baseline" \
    "new surface|new owner" "complexity" "workspace" "handoff"
assert_not_contains "skills/writing-plans/SKILL.md" \
    '[Cc]ompletely' \
    "writing-plans does not load every expanded section for one conditional trigger"
assert_contains_all "skills/writing-plans/SKILL.md" \
    "writing-plans maps conditional triggers to exact expanded headings" \
    '## Workspace Save Detail' '## Baseline And Requirement Detail' \
    '## New-Surface And Architecture Detail' '## Complexity Detail' \
    '## Execution Readiness Detail' '## Execution Route Detail'
assert_contains_all "$writing_plans_expanded" \
    "writing-plans expanded reference contains every mapped exact heading" \
    '^## Workspace Save Detail$' '^## Baseline And Requirement Detail$' \
    '^## New-Surface And Architecture Detail$' '^## Complexity Detail$' \
    '^## Execution Readiness Detail$' '^## Execution Route Detail$' \
    '^## Expanded Plan Review$'
assert_contains "skills/writing-plans/SKILL.md" \
    "conditional.*silent|silence.*conditional|do not emit.*conditional" \
    "writing-plans keeps untriggered governance structures out of default output"
assert_not_contains "skills/writing-plans/SKILL.md" \
    '^BaselineUsageDraft:|^Requirement Ready Check:|^Existence Check:|^Execution Readiness View:|^Complexity Budget:|^Plan-Time Complexity Check:|^Execution Route:' \
    "writing-plans keeps conditional schemas out of the default instruction surface"
assert_contains_all "$writing_plans_expanded" \
    "expanded planning guidance preserves conditional detail without owning routing" \
    "does not own routing" "BaselineUsageDraft:" "Requirement Ready Check:" \
    "Existence Check:" "Execution Readiness View:" "Complexity Budget:" \
    "Plan-Time Complexity Check:" "Execution Route:"
assert_contains "skills/writing-plans/SKILL.md" "Plan Pressure Test" \
    "writing-plans includes plan pressure test"
assert_contains "skills/writing-plans/SKILL.md" "Existence Check" \
    "writing-plans includes pre-addition existence check"
assert_contains "skills/writing-plans/SKILL.md" "AEGIS_MINIMALITY_REFERENCE" \
    "writing-plans points to minimality reference"
assert_contains "skills/writing-plans/SKILL.md" "Plan-Time Complexity Check" \
    "writing-plans includes plan-time complexity check"
assert_contains "skills/writing-plans/SKILL.md" "Complexity Budget" \
    "writing-plans includes complexity budget"
assert_contains "skills/writing-plans/SKILL.md" "owner / contract / retirement" \
    "writing-plans pressure-tests owner contract retirement risk"
assert_contains "skills/writing-plans/SKILL.md" "Architecture Integrity Lens" \
    "writing-plans includes architecture integrity lens"
assert_contains "skills/writing-plans/SKILL.md" "Requirement Ready Check" \
    "writing-plans includes requirement ready check before task decomposition"
assert_contains "skills/writing-plans/SKILL.md" "do not create implementation tasks" \
    "writing-plans blocks implementation tasks when requirements are not ready"
assert_contains "skills/writing-plans/SKILL.md" "Change Necessity" \
    "writing-plans surfaces change necessity before code-edit tasks"
assert_contains_all "skills/writing-plans/SKILL.md" \
    "writing-plans preserves ripple triage and downstream verification" \
    "Ripple Signal Triage" "affected downstream consumers" "expanded verification"
assert_contains_all "skills/writing-plans/SKILL.md" \
    "writing-plans preserves the complete ripple alignment stop set" \
    "retaining two owners" "fallback" "adapter" "compatibility branch" \
    "returns to design.*explicit prior alignment|explicit prior alignment.*returns to design"
assert_contains "skills/writing-plans/SKILL.md" \
    "[Uu]nknown risk.*requirements.*debugging.*plan review|[Rr]isk.*unknown.*requirements.*debugging.*plan review" \
    "writing-plans returns unknown auto-TDD risk before task decomposition"
assert_contains "skills/writing-plans/SKILL.md" "Planless Slice Lane" \
    "writing-plans includes planless slice lane"
assert_contains "skills/writing-plans/SKILL.md" "Slice Card" \
    "writing-plans includes slice card"
assert_contains_all "skills/writing-plans/SKILL.md" \
    "writing-plans scopes its announcement to the selected route" \
    '^\*\*Announce at start:\*\* on the plan-writing route' \
    'Lane`, announce the lane instead and do not claim a plan is being created'
assert_not_contains "skills/writing-plans/SKILL.md" \
    '^\*\*Announce at start:\*\* "I.m using the writing-plans skill to create the implementation plan\."$' \
    "writing-plans retires the unconditional plan-creation announcement"
assert_contains_all "skills/writing-plans/SKILL.md" \
    "writing-plans detailed exception supports the no-parent branch" \
    '^- a parent spec or parent plan already defines the workstream, and the current$' \
    '^  request is executing or refining one bounded task from that parent$' \
    '^- the change is mechanical or bounded and needs no parent document' \
    '^Do not save a new plan\. Emit a compact `Slice Card`:$' \
    '^On the no-parent branch, `Parent plan/spec:` is `none — direct bounded request`\.$'
assert_contains_all "skills/writing-plans/SKILL.md" \
    "writing-plans keeps both eligibility entries under shared guards" \
    '^Use `Planless Slice Lane` before writing or saving a plan when one of these$' \
    '^entry conditions holds:$' '^  no-parent branch under `# Execute`\)$' \
    '^and both of these are true:$' '^  verification boundary appears$'
assert_section_before "skills/writing-plans/SKILL.md" \
    'Use `Planless Slice Lane` before writing or saving a plan when one of these' \
    'The lane preserves long-task continuity without turning execution bookkeeping' \
    '^- a parent spec or parent plan already defines the workstream' \
    '^and both of these are true:$' \
    "writing-plans places the parent-owned entry before shared guards"
assert_section_before "skills/writing-plans/SKILL.md" \
    'Use `Planless Slice Lane` before writing or saving a plan when one of these' \
    'The lane preserves long-task continuity without turning execution bookkeeping' \
    '^- the change is mechanical or bounded and needs no parent document' \
    '^and both of these are true:$' \
    "writing-plans places the no-parent entry before shared guards"
assert_contains "skills/writing-plans/SKILL.md" "Execution Readiness View" \
    "writing-plans renders execution readiness view for handoff"
assert_contains "skills/writing-plans/SKILL.md" "Intent Lock.*Scope Fence.*Baseline Lock|Baseline Lock.*Scope Fence.*Intent Lock" \
    "writing-plans execution readiness view locks intent scope and baseline"
assert_contains "skills/writing-plans/SKILL.md" "not.*GateDecision.*PolicySnapshot.*completion authority|GateDecision.*PolicySnapshot.*completion authority" \
    "writing-plans keeps execution readiness advisory"
assert_contains "skills/writing-plans/SKILL.md" "do not save a new plan|Do not save a new plan" \
    "writing-plans prevents micro-slice plan files"
assert_contains "skills/writing-plans/SKILL.md" "new owner.*contract.*schema.*public API|public API.*schema.*contract.*owner" \
    "writing-plans lists escalation triggers for durable plans"
assert_contains "skills/first-principles-review/SKILL.md" "Architecture Integrity Lens" \
    "first-principles review owns architecture integrity lens"
assert_contains "skills/first-principles-review/SKILL.md" "Higher-level simplification" \
    "first-principles review checks higher-level simplification"
assert_contains "skills/first-principles-review/SKILL.md" "Bounded preservation reminder" \
    "first-principles review uses bounded preservation only when direction risk warrants it"
assert_contains "skills/first-principles-review/SKILL.md" "existing object, behavior, responsibility, contract, or relationship" \
    "first-principles review triggers on general semantic and relationship-loss risk"
assert_contains "skills/first-principles-review/SKILL.md" "explicit anchors / upstream-downstream refs and disposition" \
    "first-principles review gives known anchors and references an explicit disposition"
assert_contains "skills/first-principles-review/SKILL.md" "Which invalid authority retires" \
    "first-principles review retires responsibility without deleting a legitimate capability"
assert_contains "skills/first-principles-review/SKILL.md" "universal artifact or an exhaustive behavior inventory" \
    "first-principles review keeps bounded preservation lightweight and advisory"
assert_contains "skills/systematic-debugging/SKILL.md" "existing semantics, responsibility" \
    "systematic debugging triggers bounded preservation from general semantic and relationship-loss risk"
assert_contains "skills/systematic-debugging/SKILL.md" "contract, or relationship" \
    "systematic debugging covers contract and relationship risk"
assert_not_contains "skills/systematic-debugging/SKILL.md" "When a repair changes identity, selector" \
    "systematic debugging retires the selector-specific trigger definition"
assert_contains "skills/systematic-debugging/SKILL.md" "behavior to preserve, highest-risk" \
    "systematic debugging exposes the strongest preservation falsifier and unknown boundary"
assert_contains "skills/systematic-debugging/SKILL.md" "known explicit anchor or" \
    "systematic debugging conserves known explicit anchors through an explainable disposition"
assert_contains "skills/systematic-debugging/SKILL.md" "disposition: preserve, rebind" \
    "systematic debugging names preserve and canonical rebind dispositions"
assert_contains "skills/systematic-debugging/SKILL.md" "retire with reason, or reject because of conflict" \
    "systematic debugging names retirement and conflict dispositions"
assert_contains "skills/systematic-debugging/SKILL.md" "Leave unresolved relationships unknown" \
    "systematic debugging keeps unresolved relationships unknown"
assert_contains "skills/systematic-debugging/SKILL.md" "retire invalid responsibility" \
    "systematic debugging retires invalid responsibility without deleting a valid carrier"
assert_contains "skills/systematic-debugging/SKILL.md" "bounded reminder is not a behavior matrix" \
    "systematic debugging keeps preservation checking lightweight and bounded"
assert_contains "skills/systematic-debugging/SKILL.md" "It adds no artifact" \
    "bounded preservation does not escalate method-pack execution ceremony"
assert_contains "skills/systematic-debugging/SKILL.md" "existing TDD route owner and" \
    "bounded preservation preserves the existing TDD route owner and configured mode"
assert_contains "docs/current/AEGIS_ARTIFACT_SCHEMA_BASELINE.md" "Reference Semantics" \
    "artifact schema owns bounded reference semantics without a new artifact"
assert_contains "docs/current/AEGIS_ARTIFACT_SCHEMA_BASELINE.md" "this section adds no artifact type or" \
    "bounded reference semantics adds no artifact or required field"
assert_contains "docs/current/AEGIS_ARTIFACT_SCHEMA_BASELINE.md" "reference is preserved, rebound to the" \
    "artifact references have an explainable disposition"
assert_contains "docs/current/AEGIS_ARTIFACT_SCHEMA_BASELINE.md" "canonical owner, retired with reason, or rejected" \
    "artifact references name canonical rebind, retirement, and rejection dispositions"
assert_contains "docs/current/AEGIS_ARTIFACT_SCHEMA_BASELINE.md" "missingRefs.*unknowns.*uncovered-scope" \
    "artifact schema reuses existing missing and unknown slots"
assert_contains "$verification_owner_text" "unresolved references in uncovered scope" \
    "completion verification lowers claims when explicit references remain unresolved"
assert_contains "$verification_owner_text" "lower confidence, and do not re-infer" \
    "completion verification prevents inferred references from closing a claim"
assert_contains "skills/anti-entropy-governance/SKILL.md" "Retirement is responsibility-scoped before it is carrier-scoped" \
    "anti-entropy classifies invalid responsibility before deleting its carrier"
assert_contains "skills/anti-entropy-governance/SKILL.md" "delete-first.*carrier once no legitimate responsibility remains" \
    "anti-entropy preserves delete-first after legitimate carrier roles are excluded"
assert_contains "skills/anti-entropy-governance/SKILL.md" "this is not a compatibility exception" \
    "a separately evidenced valid role is not mislabeled as compatibility debt"
assert_contains "skills/test-driven-development/SKILL.md" "Pre-Edit Complexity Check" \
    "test-driven-development includes pre-edit complexity check"
assert_contains "skills/test-driven-development/SKILL.md" "Pre-Edit Owner-Fit Decision" \
    "test-driven-development includes pre-edit owner-fit decision"
assert_contains "skills/test-driven-development/SKILL.md" "Complexity Budget" \
    "test-driven-development includes complexity budget"
assert_contains "skills/test-driven-development/SKILL.md" "TDD Mode" \
    "test-driven-development includes TDD mode"
assert_contains "skills/test-driven-development/SKILL.md" "TDD Route" \
    "test-driven-development includes TDD route"
assert_contains "skills/test-driven-development/SKILL.md" "Change Necessity" \
    "test-driven-development checks change necessity before strict code edits"
assert_contains "skills/test-driven-development/SKILL.md" "strict.*light.*skipped|strict.*skipped.*light" \
    "test-driven-development defines strict light skipped route"
assert_contains "skills/test-driven-development/SKILL.md" "verification-before-completion" \
    "test-driven-development keeps completion verification independent of TDD mode"
assert_contains "skills/test-driven-development/SKILL.md" "pause for plan update" \
    "test-driven-development can pause for plan update when complexity risk appears"
assert_contains "skills/using-aegis/SKILL.md" "off=no auto route/load" \
    "using-aegis keeps off mode out of automatic TDD routing and loading"
assert_contains "skills/systematic-debugging/SKILL.md" "TDD Mode: off" \
    "systematic debugging names the off-mode boundary"
assert_contains "skills/systematic-debugging/SKILL.md" "do not require a failing test" \
    "systematic debugging does not force a test-first cycle when off"
assert_contains "skills/writing-plans/SKILL.md" "Strict RED / GREEN steps belong only" \
    "writing plans makes strict TDD steps explicit-route only"
assert_contains "skills/writing-plans/SKILL.md" "TDD Route Guard" \
    "writing plans record route authority before task decomposition"
assert_contains "skills/executing-plans/SKILL.md" "TDD Route Guard" \
    "executing plans verify route authority before task execution"
assert_contains_all "skills/executing-plans/SKILL.md" \
    "executing plans keeps strict step markers behind explicit authority" \
    "Decision: strict" "Write failing test" "Verify RED" "GREEN" "REFACTOR"
assert_contains_all "skills/subagent-driven-development/SKILL.md" \
    "subagents validate and consume the parent route before edits" \
    "Validate and consume the parent TDD decision" "auto.*decision to its selecting owner before source edits"
assert_contains "skills/writing-skills/SKILL.md" "loading.*test-driven-development" \
    "writing skills does not force-load the TDD skill"
assert_contains "docs/current/AEGIS_WORKFLOW_QUALITY_BASELINE.md" 'Skill authoring / ad-hoc delegation' \
    "canonical owner governs skill authoring and ad-hoc delegation"
assert_contains "skills/writing-skills/SKILL.md" 'existing skill.*current|current version' \
    "skill authoring baseline distinguishes existing-skill behavior from no-skill ablation"
assert_contains "docs/current/AEGIS_WORKFLOW_QUALITY_BASELINE.md" 'Byte/line reduction alone proves neither preserved capability' \
    "skill slimming keeps capability ahead of size"
assert_contains "skills/writing-skills/SKILL.md" "existing skill.*current version|current version.*existing skill" \
    "writing skills preserves a current-version behavior baseline"
assert_contains "skills/writing-skills/SKILL.md" "positive.*negative.*pressure|positive.*pressure.*negative" \
    "writing skills preserves representative post-change behavior validation"
assert_contains "skills/writing-skills/SKILL.md" "needs-verification" \
    "writing skills stops short of deployment claims without behavior evidence"
assert_contains "skills/writing-skills/SKILL.md" "direct reference|conditional reference" \
    "writing skills keeps conditional reference triggers explicit"
assert_not_contains "skills/writing-skills/SKILL.md" "TodoWrite|push to your fork|50-100x|200k\+|persuasion-principles|your human partner|~/.claude" \
    "writing skills removes host-specific and persuasion-heavy choreography"
assert_contains "skills/dispatching-parallel-agents/SKILL.md" "2\+|two or more" \
    "parallel dispatch uses a consistent two-task threshold"
assert_contains "skills/dispatching-parallel-agents/SKILL.md" "written plan.*executing-plans" \
    "parallel dispatch routes written plans to their owner"
assert_contains "skills/dispatching-parallel-agents/SKILL.md" "context inheritance|inheritance mode" \
    "parallel dispatch chooses bounded host context deliberately"
assert_contains "skills/dispatching-parallel-agents/SKILL.md" "coordinator.*Git" \
    "parallel dispatch keeps Git lifecycle with the coordinator"
assert_contains "skills/dispatching-parallel-agents/SKILL.md" "completion authority" \
    "parallel dispatch keeps child results advisory"
assert_not_contains "skills/dispatching-parallel-agents/SKILL.md" "Task\(|never inherit|3\+ test files|Real Example from Session|2025-10-03" \
    "parallel dispatch removes stale APIs, absolutes, and dated anecdotes"
assert_contains "skills/systematic-debugging/SKILL.md" "Quick bug lane" \
    "systematic debugging defines quick bug lane"
assert_contains "skills/systematic-debugging/SKILL.md" "Pre-Edit Complexity Check" \
    "systematic debugging includes pre-edit complexity check"
assert_contains "skills/systematic-debugging/SKILL.md" "Pre-Edit Owner-Fit Decision" \
    "systematic debugging includes pre-edit owner-fit decision"
assert_contains "skills/systematic-debugging/SKILL.md" "Minimality Check" \
    "systematic debugging includes minimality check"
assert_contains "skills/systematic-debugging/SKILL.md" "Change Necessity" \
    "systematic debugging checks change necessity before repair code"
assert_contains "skills/systematic-debugging/SKILL.md" "Quick bug lane.*Change Necessity.*before source edits" \
    "systematic debugging quick bug lane requires change necessity before source edits"
assert_contains "skills/systematic-debugging/SKILL.md" "explicit decision token" \
    "systematic debugging quick bug lane requires explicit code-change decision"
assert_contains "skills/systematic-debugging/SKILL.md" "Decision: code-change" \
    "systematic debugging quick bug lane names code-change decision token"
assert_section_contains_all "skills/systematic-debugging/SKILL.md" \
    '## Quick bug lane' '## Diagnose before repair' \
    "debugging quick lane requires a pre-edit explicit decision" \
    'Change Necessity before source edits' 'explicit decision token' 'Decision: code-change'
assert_contains "skills/systematic-debugging/SKILL.md" "AEGIS_MINIMALITY_REFERENCE" \
    "systematic debugging points to minimality reference"
assert_contains "skills/systematic-debugging/SKILL.md" "Layer Stop Card" \
    "systematic debugging main names the layer-stop escalation trigger"
assert_contains_all "skills/systematic-debugging/SKILL.md" \
    "systematic debugging main directly triggers advanced escalation guidance" \
    "advanced-debugging-governance.md" "before another fix"
assert_contains "skills/systematic-debugging/SKILL.md" "repair-added patch-shape" \
    "systematic debugging directly routes added hard signals"
assert_contains "skills/systematic-debugging/SKILL.md" "wrong-owner/downstream repair" \
    "systematic debugging directly routes H3/H9 wrong-owner repairs"
assert_contains "skills/systematic-debugging/SKILL.md" "multi-site/one-regression" \
    "systematic debugging directly routes multi-site evidence gaps"
assert_contains "skills/systematic-debugging/SKILL.md" "uninspected same-symptom fix" \
    "systematic debugging directly routes repeated-fix history"
assert_contains "skills/systematic-debugging/SKILL.md" "missing compound" \
    "systematic debugging begins the compound closure trigger"
assert_contains "skills/systematic-debugging/SKILL.md" "topology-specific member/anti-disguise proof" \
    "systematic debugging directly routes topology-specific compound closure gaps"
assert_contains "skills/systematic-debugging/SKILL.md" "unclear/disputed stop" \
    "systematic debugging directly routes unclear stop layers"
assert_contains "skills/systematic-debugging/SKILL.md" "outside-repo authority.*unmigrated" \
    "systematic debugging directly routes external authority and contract stops"
assert_contains "skills/systematic-debugging/SKILL.md" "published-contract break" \
    "systematic debugging completes the published-contract stop trigger"
assert_contains "skills/systematic-debugging/SKILL.md" "undefined spec.*missing permission/info" \
    "systematic debugging directly routes specification and permission stops"
assert_contains "skills/systematic-debugging/advanced-debugging-governance.md" "Current Stop Layer" \
    "advanced debugging reference owns the detailed layer stop card"
assert_contains "skills/systematic-debugging/advanced-debugging-governance.md" "User Intervention Point" \
    "advanced debugging reference owns the intervention field"
assert_contains "skills/systematic-debugging/advanced-debugging-governance.md" "Falsifier:" \
    "advanced debugging reference owns the layer-stop falsifier field"
assert_not_contains "skills/systematic-debugging/SKILL.md" "Current Stop Layer:" \
    "systematic debugging main does not duplicate the detailed layer stop card"
assert_contains_all "skills/systematic-debugging/SKILL.md" \
    "systematic debugging main directly triggers the causal proof contract" \
    "root-cause-claim-contract.md" "before claiming a root cause"
assert_contains "skills/systematic-debugging/root-cause-claim-contract.md" "Falsifier Checked" \
    "root-cause contract owns falsifier proof"
assert_contains "skills/systematic-debugging/root-cause-claim-contract.md" "Pre-Claim Gate Pass" \
    "root-cause contract owns the pre-claim output"
assert_contains "skills/systematic-debugging/root-cause-claim-contract.md" "Causal Topology Gate" \
    "root-cause contract owns causal topology proof"
assert_not_contains "skills/systematic-debugging/advanced-debugging-governance.md" "Pre-Claim Gate Pass:" \
    "advanced debugging reference does not duplicate the causal proof output"
assert_contains "skills/systematic-debugging/advanced-debugging-governance.md" "H1:.*conditional" \
    "advanced debugging reference owns expanded hard-signal governance"
long_task_expanded="skills/long-task-continuation/durable-work-guidance.md"
assert_contains_all "skills/long-task-continuation/SKILL.md" \
    "long-task continuation routes durable work detail explicitly" \
    "durable-work-guidance\.md" "new durable work record" "helper-backed" \
    "retry|attempt" "completion.*bundle|bundle.*completion"
assert_not_contains "skills/long-task-continuation/SKILL.md" \
    '[Cc]ompletely' \
    "long-task continuation does not load every durable section for one lifecycle trigger"
assert_contains_all "skills/long-task-continuation/SKILL.md" \
    "long-task continuation maps lifecycle triggers to exact expanded headings" \
    '## Required Artifact Layout' '## Create A Durable Work Record' \
    '## Update A Slice' '## Retry Convergence Detail' \
    '## Pause, Handoff, And Completion Bundle'
assert_contains_all "$long_task_expanded" \
    "long-task expanded reference contains every mapped exact heading" \
    '^## Required Artifact Layout$' '^## Create A Durable Work Record$' \
    '^## Update A Slice$' '^## Retry Convergence Detail$' \
    '^## Pause, Handoff, And Completion Bundle$' '^## Expanded State Fields$'
assert_not_contains "skills/long-task-continuation/SKILL.md" \
    '^\| Artifact \| File \| When \||^[[:space:]]+python <aegis-workspace-helper> (init|new-work|add-|bundle|check)' \
    "long-task continuation keeps artifact tables and helper commands out of the default instruction surface"
assert_contains_all "$long_task_expanded" \
    "durable work guidance preserves conditional detail without owning routing" \
    "does not own routing" "Required Artifact Layout" \
    "<aegis-workspace-helper> new-work" "<aegis-workspace-helper> add-checkpoint" \
    "<aegis-workspace-helper> add-attempt" "<aegis-workspace-helper> add-evidence" \
    "<aegis-workspace-helper> add-drift-check" "<aegis-workspace-helper> bundle"
assert_contains "skills/long-task-continuation/SKILL.md" "Planless Slice Lane" \
    "long-task continuation includes planless slice lane"
assert_contains "skills/long-task-continuation/SKILL.md" "Slice Card" \
    "long-task continuation includes slice card"
assert_contains "skills/long-task-continuation/SKILL.md" "parent plan" \
    "long-task continuation reuses parent plan for micro-slices"
assert_section_contains_all "skills/long-task-continuation/SKILL.md" \
    'Planless Slice Lane:' \
    'When durable architecture decisions are in scope, these work records are the' \
    "long-task continuation supports direct bounded no-parent slices" \
    "no-parent" "none — direct bounded request" "direct bounded request" "inline checkpoint"
assert_section_contains_all "skills/writing-plans/SKILL.md" '## Planless Slice Lane' \
    '## Plan And Task Quality' \
    'planning owner preserves parent scope and acceptance in the planless lane' \
    'bounded task from that parent' 'parent scope or acceptance mismatch' 'parent plan/spec'
assert_section_contains_all "docs/current/AEGIS_PROCESS_BASELINE.md" '### Workspace and Task Continuity' \
    '## 4. Baseline Roles and Alignment' \
    'process baseline keeps one durable-record selector' \
    'Long-task continuation needs a durable work' 'medium/high work' 'actual cross-session execution' 'required handoff' 'required resumable state' 'or subagent use alone do not force files'
assert_section_contains_all "skills/long-task-continuation/SKILL.md" '## When To Use' \
    '## Required Artifacts' \
    'continuation owner distinguishes inline low work from durable medium work' \
    'inline checkpoint' 'medium/high work' 'actually crosses' 'handoff' 'resumable state'
assert_not_contains "$process_doc" 'Low-complexity tasks \(no `work/`' \
    "process baseline does not make low-complexity work records impossible"
assert_not_contains "$process_doc" \
    'Task Work Record is created only for medium/high|Low-complexity tasks skip `work/`' \
    "process baseline retires competing durable-record selectors"
assert_section_contains_all "skills/writing-plans/SKILL.md" '## Planless Slice Lane' \
    '## Plan And Task Quality' \
    'planning owner escalates parent scope or acceptance mismatch' \
    'parent scope or acceptance mismatch' 'parent plan/spec'
assert_section_contains_all "skills/long-task-continuation/SKILL.md" \
    '## When To Use' '## Required Artifacts' \
    "long-task continuation has one durable-record selection rule" \
    "within this continuation workflow" "medium/high work, or" "work of any complexity" \
    "actually crosses" "needs handoff" "resumable state" "possible-compaction" \
    "do not force" "durable records for low-complexity work by themselves"
assert_section_contains_all "skills/long-task-continuation/SKILL.md" \
    '## Per-Slice Protocol' '## Resume Protocol' \
    "long-task continuation updates helper sidecars only for an existing work record" \
    "active helper-backed work record exists"
assert_section_contains_all "skills/long-task-continuation/SKILL.md" \
    'Planless Slice Lane:' \
    'When durable architecture decisions are in scope, these work records are the' \
    "planless parent slices escalate on parent scope or acceptance mismatch" \
    "mismatch" "parent scope or acceptance"
assert_not_contains "skills/long-task-continuation/SKILL.md" \
    'For medium\+ complexity tasks only\. Low-complexity tasks skip work/' \
    "long-task continuation retires the absolute low-complexity skip rule"
assert_contains "skills/long-task-continuation/SKILL.md" "do not create.*plan.*spec|Do not create.*plan.*spec" \
    "long-task continuation prevents per-slice plan/spec files"
assert_contains "skills/long-task-continuation/SKILL.md" "Execution Readiness View" \
    "long-task continuation reads execution readiness view when present"
assert_contains "skills/long-task-continuation/SKILL.md" "intent lock.*scope fence.*baseline lock|baseline lock.*scope fence.*intent lock" \
    "long-task continuation compares resume state against readiness locks"
verification_skill="skills/verification-before-completion/SKILL.md"
verification_expanded="skills/verification-before-completion/expanded-closeout.md"
assert_contains "$verification_owner_text" "Required Evidence Slots" \
    "verification skill defines required evidence semantic slots"
assert_contains "$verification_expanded" "^# Expanded Closeout Detail" \
    "verification package includes the direct expanded closeout owner"
assert_not_contains "$verification_skill" "Command / Check|Exit Status" \
    "verification skill does not require legacy fixed English evidence fields"
assert_contains "$verification_owner_text" "L0 fast-path|L0 Fast-Path" \
    "verification skill defines tiny fast-path closeout"
assert_contains "$verification_owner_text" "L1 default|L1 Default" \
    "verification skill defines default non-trivial receipt closeout"
assert_contains "$verification_owner_text" "L2 expanded|L2 Expanded" \
    "verification skill defines triggered expanded closeout"
assert_contains "$verification_owner_text" "do not output parallel final reports|one completion surface" \
    "verification skill prevents parallel closeout contracts"
assert_contains "$verification_owner_text" "Readiness Summary" \
    "verification main routes readiness detail directly"
assert_contains "$verification_expanded" "Readiness does not authorize" \
    "expanded closeout owns readiness authorization detail"
assert_contains "$verification_owner_text" "Execution Readiness View" \
    "verification skill accounts for execution readiness view"
assert_contains "$verification_owner_text" "input, not verification evidence" \
    "verification skill does not treat execution readiness as evidence"
assert_contains "$verification_owner_text" "Natural wording is valid" \
    "verification skill summarizes natural Aegis closeout"
assert_contains "$verification_owner_text" "Semantic Slots" \
    "verification skill preserves required semantic slots"
assert_contains "$verification_owner_text" "Natural Surface" \
    "verification skill allows natural user-facing expression"
assert_contains "$verification_owner_text" "Governance Receipt" \
    "verification skill defines governance receipt closeout"
assert_contains "$verification_owner_text" "Aegis Impact and Safety Receipt" \
    "verification skill defines unified impact and safety receipt"
assert_contains "$verification_owner_text" "single completion closeout" \
    "verification skill owns the single completion closeout aggregator"
assert_contains "$verification_owner_text" "must not replace the receipt|competing final report owner" \
    "verification skill prevents adjacent structures from replacing the receipt"
assert_contains "$verification_expanded" "no card here is a second final owner" \
    "expanded closeout does not create a competing final owner"
assert_not_contains "$verification_skill" "<aegis-workspace-helper>" \
    "verification main keeps conditional workspace helper commands out of the default payload"
assert_contains_all "$verification_expanded" \
    "expanded closeout owns conditional workspace helper commands" \
    "<aegis-workspace-helper> bundle" "<aegis-workspace-helper> check" \
    "structure, not evidence sufficiency"
assert_contains "$verification_owner_text" \
    "docs/aegis/.*changed.*work record exists.*Workspace Integrity|work record exists.*docs/aegis/.*Workspace Integrity" \
    "verification main preserves both workspace-integrity route conditions"
assert_contains "$verification_expanded" "work record exists" \
    "expanded workspace owner accepts an existing work record"
assert_contains "$verification_owner_text" "broad assent.*not scoped permission" \
    "verification keeps destructive authorization wording explicit"
assert_contains "$verification_owner_text" \
    "After fresh verification.*local commit|local task commit follows fresh verification" \
    "verification keeps verify-before-commit ordering explicit"
assert_contains_all "$verification_owner_text" \
    "verification ties completion to fresh evidence and authorized acceptance scope" \
    "run a fresh falsifying" "current authorized" "request; stale plans cannot override it" \
    "object, requested actions" "conditions, deliverables and usable delivery" "A slice cannot close the whole task"
assert_contains "$verification_owner_text" "Key judgment" \
    "verification skill reports key judgment in the unified receipt"
assert_contains "$verification_owner_text" "Avoided misfix" \
    "verification skill reports avoided misfix in the unified receipt"
assert_contains "$verification_owner_text" "Baseline alignment" \
    "verification skill reports baseline safety in the unified receipt"
assert_contains "$verification_owner_text" "Complexity control" \
    "verification skill reports complexity safety in the unified receipt"
assert_contains "$verification_owner_text" "Baseline alignment.*aligned/Design Defect/Implementation Drift/missing-authority/needs-clarification/not triggered" \
    "verification skill preserves canonical baseline-alignment semantics"
assert_contains "$verification_owner_text" "Complexity control.*completion-time delta/closure" \
    "verification skill preserves completion-time complexity semantics"
assert_contains "$verification_owner_text" "Next most valuable verification" \
    "verification skill reports next highest-value verification in the unified receipt"
assert_contains_all "$verification_owner_text" \
    "verification skill folds evidence slots into the compact receipt" \
    "Evidence strength" "Uncovered risk"
assert_contains "$verification_owner_text" "Key judgment.*owner/root cause/requirement/completion boundary" \
    "verification skill preserves key-judgment semantics"
assert_contains "$verification_owner_text" "Avoided misfix.*fallback/duplicate/test accommodation/scope growth" \
    "verification skill preserves avoided-misfix semantics"
assert_contains "$verification_owner_text" "Boundary held.*contract/owner/baseline/non-goal/data/runtime boundary" \
    "verification skill preserves held-boundary semantics"
assert_contains "$verification_owner_text" "Evidence strength.*fresh.*result.*scope.*confidence" \
    "verification skill preserves evidence-strength semantics"
assert_contains "$verification_owner_text" "Uncovered risk.*remaining gaps/residual risk" \
    "verification skill preserves uncovered-risk semantics"
assert_contains "$verification_owner_text" "Next most valuable verification.*highest-value next check" \
    "verification skill preserves next-verification semantics"
assert_contains "$verification_owner_text" "Aegis path.*optional, not judgment/evidence" \
    "verification skill keeps the optional path subordinate to judgment and evidence"
assert_contains "$verification_owner_text" "Natural wording.*semantic slot|semantic slot.*Natural wording" \
    "verification skill treats natural expression as valid when semantic slots are present"
assert_contains "$verification_owner_text" "one natural.*sentence|one evidence sentence" \
    "verification skill still allows tiny low-risk one-sentence fallback"
assert_contains "$verification_owner_text" "used-skills list" \
    "verification skill rejects used-skills list as visibility substitute"
assert_contains "$verification_owner_text" "held one narrow boundary steady|Boundary held" \
    "verification skill frames Aegis visibility as boundary discipline"
assert_contains "$verification_owner_text" "Aegis Contribution Note" \
    "verification skill avoids self-credit heading by default"
assert_contains "$verification_owner_text" "do not list actions not taken" \
    "verification receipt keeps unexecuted options silent"
assert_contains "$verification_owner_text" "Do not explain obvious trade-offs" \
    "verification receipt skips obvious trade-off explanations"
assert_contains "$verification_expanded" "explicit audit/debug/release/long-task review or user request" \
    "expanded closeout reserves structured trace for requested cases"
assert_contains "$verification_owner_text" "Trace Digest" \
    "verification main routes trace digest directly"
assert_contains "$verification_owner_text" "high-risk.*explicit user request for expanded closeout" \
    "verification main preserves generic high-risk and explicit expanded routing"
assert_contains "$verification_expanded" "measured.*observed.*inferred" \
    "verification skill labels trace confidence source"
assert_contains "$verification_expanded" "declared.*unknown" \
    "verification skill completes trace confidence vocabulary"
assert_contains "$verification_expanded" "redaction" \
    "verification skill requires trace redaction"
assert_not_contains "$verification_skill" "Used skills" \
    "verification skill avoids stiff used-skills card by default"
assert_not_contains "$verification_skill" "Stage handoffs" \
    "verification skill avoids stiff stage-handoffs card by default"
assert_contains "$verification_owner_text" "grants no.*GateDecision.*PolicySnapshot" \
    "verification skill keeps Aegis contribution advisory"
assert_not_contains "$verification_skill" "grants authoritative.*(GateDecision|PolicySnapshot|completion authority)" \
    "verification skill cannot reverse the advisory authority boundary"
assert_contains "$verification_expanded" "grants no authoritative.*GateDecision.*PolicySnapshot.*evidence sufficiency.*completion authority" \
    "verification expanded reference preserves the package authority boundary"
assert_not_contains "$verification_skill" "(is|becomes|provides|emits|returns|grants) (an )?authoritative.*(GateDecision|PolicySnapshot|evidence sufficiency|completion authority)" \
    "verification main rejects affirmative authoritative ownership"
assert_not_contains "$verification_expanded" "(is|becomes|provides|emits|returns|grants) (an )?authoritative.*(GateDecision|PolicySnapshot|evidence sufficiency|completion authority)" \
    "verification expanded reference rejects affirmative authoritative ownership"
assert_contains "$verification_expanded" "Readiness does not authorize commit, tag" \
    "verification readiness does not authorize publishing actions"
assert_contains "$verification_owner_text" "Output and Prompt Hygiene" \
    "verification skill defines user-language output rule"
assert_contains "$verification_owner_text" "section labels, field labels, and explanatory prose" \
    "verification skill localizes user-facing completion cards"
assert_contains "$verification_owner_text" "avoid.*(bilingual labels|mixed-language explanations)" \
    "verification skill avoids bilingual/mixed-language receipt labels by default"
assert_contains "$verification_expanded" "Architecture Alignment" \
    "verification skill preserves architecture alignment as a compatibility alias"
assert_contains "$verification_expanded" "Architecture Alignment.*compatibility alias|architecture-scoped compatibility alias" \
    "verification skill does not make architecture alignment a second default card"
assert_contains "$verification_owner_text" "Baseline/ADR" \
    "verification skill preserves baseline alignment trigger"
assert_contains "$verification_owner_text" "Requirement accepted" \
    "verification skill distinguishes task or slice completion from requirement acceptance"
assert_contains "$verification_owner_text" "not accepted requirement satisfaction" \
    "verification skill prevents overstating task or slice completion as requirement acceptance"
assert_contains "$verification_expanded" "Product / Requirement Baseline" \
    "verification skill names product requirement baseline role"
assert_contains "$verification_expanded" "Architecture / Runtime Boundary Baseline" \
    "verification skill names architecture runtime boundary baseline role"
assert_contains "$verification_expanded" "Design Defect" \
    "verification skill includes design defect result"
assert_contains "$verification_expanded" "Implementation Drift" \
    "verification skill includes implementation drift result"
assert_contains "$verification_expanded" "scope: requirements \| architecture \| both" \
    "verification skill includes defect drift scope taxonomy"
assert_contains "$verification_expanded" "ADR Backfill Check" \
    "verification skill preserves ADR backfill as triggered detail"
assert_contains "$verification_expanded" "recording-architecture-decisions" \
    "verification skill routes ADR lifecycle closure to the dedicated skill when needed"
assert_contains "$verification_expanded" "Complexity Delta" \
    "verification skill preserves complexity delta trigger"
assert_contains "$verification_owner_text" "material complexity pressure.*Expanded Complexity Detail" \
    "verification main directly routes material complexity detail"
assert_contains "$verification_owner_text" "Maintained source/test cannot skip as tiny; tiny low-risk text edits without complexity growth may skip" \
    "verification skill keeps complexity skipping narrow"
assert_contains "$verification_expanded" "Complexity Closure" \
    "verification skill preserves complexity closure trigger"
assert_contains "$verification_expanded" "Completion-Time Complexity Repair Decision" \
    "verification skill references completion-time complexity repair decision"
assert_contains "$verification_expanded" "Complexity Governance Suggestion" \
    "verification skill references complexity governance suggestion"
assert_contains "$verification_expanded" "Major Complexity Alert" \
    "verification skill references major complexity alert"
assert_contains "$verification_owner_text" "using-aegis/references/complexity-governance.md" \
    "verification skill points to shared complexity reference"
assert_contains "$verification_owner_text" "AEGIS_COMPLEXITY_GOVERNANCE_BASELINE" \
    "verification skill points to complexity baseline owner"
assert_not_contains "$verification_skill" "Files newly crossing 800 lines|Largest touched function/block" \
    "verification skill does not inline the full complexity expanded card"
assert_contains "$verification_owner_text" "Governance/Retirement" \
    "verification main routes retirement detail directly"
assert_contains "$verification_expanded" "Anti-Entropy Declaration" \
    "verification skill preserves anti-entropy declaration as triggered detail"
assert_contains "$verification_expanded" "Data Destruction Guard" \
    "verification skill preserves data destruction guard as triggered detail"
assert_contains "$verification_expanded" "anti-entropy-governance" \
    "verification skill delegates anti-entropy decision surface"
assert_contains_all "$verification_expanded" \
    "verification skill takes the confirmation definition from its single owner" \
    "Confirmation First" "anti-entropy-governance/SKILL.md" "alone defines"
assert_not_contains "$verification_expanded" "Broad assent|is not scoped confirmation" \
    "verification skill keeps no second confirmation definition"
assert_contains_all "skills/anti-entropy-governance/SKILL.md" \
    "anti-entropy skill asks directly, requests a backup note and freezes only the target scope" \
    "request a backup, rollback or" "Stating that confirmation is required is not asking" \
    "within that scope" "a confirmation given for a different scope"
assert_contains "$verification_expanded" "Until it is met, only read-only analysis" \
    "verification skill keeps destructive work read-only until confirmation"
assert_contains "$verification_owner_text" "never claim complete" \
    "verification skill blocks completion after unconfirmed persistent-state deletion"
assert_contains "$verification_expanded" "retention reason" \
    "verification skill requires retention reason"
assert_contains "$verification_expanded" "retirement trigger" \
    "verification skill requires retirement trigger"
assert_contains "docs/current/AEGIS_PROCESS_BASELINE.md" "Requirement Ready Check" \
    "process baseline defines requirement ready check"
assert_contains_all "$verification_owner_text" \
    'verification owner distinguishes task completion from accepted requirements' \
    'Task/slice completion' 'not accepted requirement satisfaction' 'Requirement accepted.*needs baseline criteria or authorized risk acceptance'
assert_contains "skills/anti-entropy-governance/SKILL.md" "confirmation-first" \
    "anti-entropy skill defines confirmation-first path"
assert_contains "skills/anti-entropy-governance/SKILL.md" "Data Destruction Guard" \
    "anti-entropy skill defines data destruction guard"
assert_contains "skills/anti-entropy-governance/SKILL.md" "generic agreement" \
    "anti-entropy skill rejects generic agreement as confirmation"
assert_not_contains "skills/using-aegis/SKILL.md" "anti-entropy" \
    "anti-entropy skill stays out of the global hot path"
assert_contains "skills/anti-entropy-governance/SKILL.md" "Load automatically when the task touches" \
    "anti-entropy skill auto-triggers on entropy surfaces while gating destructive execution"
assert_contains "skills/long-task-continuation/SKILL.md" "Minimal Reporting Shape" \
    "long-task continuation keeps minimal reporting shape"
assert_contains "skills/executing-plans/SKILL.md" "Pre-Edit Complexity Check" \
    "executing-plans re-checks complexity before source edits"
assert_contains "skills/executing-plans/SKILL.md" "Pre-Edit Owner-Fit Decision" \
    "executing-plans re-checks owner fit before source edits"
assert_contains "skills/executing-plans/SKILL.md" "Complexity Budget" \
    "executing-plans re-checks complexity budget before source edits"
assert_contains "skills/executing-plans/SKILL.md" "Execution Readiness View" \
    "executing-plans reads execution readiness view before implementation"
assert_contains "skills/brainstorming/SKILL.md" "ADR signals" \
    "brainstorming marks ADR signals without creating accepted memory"
assert_contains "skills/brainstorming/SKILL.md" "unexecuted ideas" \
    "brainstorming does not create accepted architecture memory from unexecuted ideas"
assert_contains "skills/writing-plans/SKILL.md" "ADR signal preservation" \
    "writing-plans preserves ADR signals for completion"
assert_contains "skills/writing-plans/SKILL.md" "baseline-sync questions for completion" \
    "writing-plans preserves baseline-sync questions"
assert_contains "skills/long-task-continuation/SKILL.md" "preferred ADR Auto Backfill source" \
    "long-task continuation records are preferred ADR source"
assert_contains "skills/long-task-continuation/SKILL.md" "proof bundle.*ADR signals" \
    "long-task completion passes proof bundle and ADR signals forward"
assert_contains "skills/requesting-code-review/SKILL.md" "missing ADR Auto Backfill or baseline sync" \
    "requesting code review checks missing ADR or baseline sync"
assert_contains "skills/requesting-code-review/SKILL.md" "recording-architecture-decisions" \
    "requesting code review references dedicated ADR lifecycle skill"
assert_contains "skills/requesting-code-review/SKILL.md" "independent code review" \
    "requesting code review is framed as independent review"
assert_contains "skills/requesting-code-review/SKILL.md" "Findings First|Findings-first" \
    "requesting code review uses findings-first lens"
assert_contains "skills/requesting-code-review/SKILL.md" "bugs first, risk first, tests first" \
    "requesting code review prioritizes bugs risks and tests"
assert_contains "skills/requesting-code-review/SKILL.md" "[Rr]eview readiness is not merge approval" \
    "requesting code review preserves merge authority boundary"
assert_contains "skills/requesting-code-review/SKILL.md" "baseline / current authority" \
    "requesting code review checks baseline and current authority refs"
assert_contains "skills/requesting-code-review/SKILL.md" "legacy phrase mapping" \
    "requesting code review maps legacy defect drift phrases to shared vocabulary"
assert_contains "skills/requesting-code-review/SKILL.md" "requirements/product alignment" \
    "requesting code review checks requirements product alignment"
assert_contains "skills/requesting-code-review/SKILL.md" "Design Defect / Implementation Drift" \
    "requesting code review uses aligned defect drift terminology"
assert_contains "skills/requesting-code-review/code-reviewer.md" "Baseline / Current Authority" \
    "code reviewer template includes baseline/current authority section"
assert_contains "skills/requesting-code-review/code-reviewer.md" "Findings First|Findings-first" \
    "code reviewer template leads with findings"
assert_section_before "skills/requesting-code-review/code-reviewer.md" \
    '## Example Output' '__end_of_example_output__' '^### Issues$' '^### Strengths$' \
    "code reviewer example places issues before strengths"
assert_contains "skills/requesting-code-review/code-reviewer.md" "bugs first, risk first, tests first" \
    "code reviewer template prioritizes bugs risks and tests"
assert_contains "skills/requesting-code-review/code-reviewer.md" "ownership map, contract inventory, and dependency direction" \
    "code reviewer template checks baseline ownership contracts and dependencies"
assert_contains "skills/requesting-code-review/code-reviewer.md" "highest appropriate owner/contract layer" \
    "code reviewer checks highest appropriate owner or contract layer"
assert_contains "skills/requesting-code-review/code-reviewer.md" "caller-side fallback" \
    "code reviewer flags caller-side fallback masking contract fixes"
assert_contains "skills/requesting-code-review/code-reviewer.md" "legacy phrasing appears" \
    "code reviewer template maps legacy defect drift phrasing"
assert_contains "skills/requesting-code-review/code-reviewer.md" "requirements/product alignment" \
    "code reviewer template checks requirements product alignment"
assert_contains "skills/requesting-code-review/code-reviewer.md" "Design Defect / Implementation Drift" \
    "code reviewer template uses aligned defect drift terminology"
if [[ -e "agents/code-reviewer.md" ]]; then
    fail "retired root code reviewer agent stays deleted"
else
    pass "retired root code reviewer agent stays deleted"
fi
assert_not_contains "skills/requesting-code-review/SKILL.md" "aegis:code-reviewer" \
    "requesting code review no longer depends on retired named agent type"
assert_contains "skills/requesting-code-review/SKILL.md" "requesting-code-review/code-reviewer.md" \
    "requesting code review uses canonical reviewer template"
assert_contains_all "skills/subagent-driven-development/SKILL.md" \
    "subagent-driven work gets one review of the whole change from the canonical template" \
    "one review after all" "requesting-code-review/code-reviewer.md" "not to trust implementer reports" \
    "working-tree"
assert_contains_all "skills/subagent-driven-development/SKILL.md" \
    "subagent-driven coordination waits without polling" \
    "longest timeout the host accepts" "Do not poll"

assert_contains "skills/recording-architecture-decisions/SKILL.md" "name: recording-architecture-decisions" \
    "recording architecture decisions skill exists"
assert_contains "skills/recording-architecture-decisions/SKILL.md" "architecture decision record|durable architecture decision|decision log" \
    "recording architecture decisions skill has ADR discovery terms"
assert_contains "skills/recording-architecture-decisions/SKILL.md" "ADR-CREATION-GATE.md" \
    "recording architecture decisions skill reads ADR creation gate"
assert_contains "skills/recording-architecture-decisions/SKILL.md" "AEGIS_ADR_AUTO_BACKFILL.md" \
    "recording architecture decisions skill reads ADR auto backfill baseline"
assert_contains "skills/recording-architecture-decisions/SKILL.md" "Baseline Sync" \
    "recording architecture decisions skill defines baseline sync closure"
assert_contains "skills/recording-architecture-decisions/SKILL.md" "Retro / Memory Filter" \
    "recording architecture decisions skill defines retro memory filter"
assert_contains "skills/recording-architecture-decisions/SKILL.md" "executed durable decisions" \
    "recording architecture decisions records executed durable decisions only"
assert_contains "skills/recording-architecture-decisions/SKILL.md" "unexecuted ideas" \
    "recording architecture decisions rejects unexecuted ideas as accepted memory"
assert_contains "skills/recording-architecture-decisions/SKILL.md" "create.*amend.*supersede.*skip" \
    "recording architecture decisions skill covers ADR lifecycle actions"
assert_contains "skills/recording-architecture-decisions/SKILL.md" "existing baseline remains valid|baseline remains valid" \
    "recording architecture decisions skill requires unchanged-baseline reason"
assert_contains "skills/recording-architecture-decisions/SKILL.md" "not completion authority" \
    "recording architecture decisions skill preserves authority boundary"

assert_not_contains "skills/using-aegis/SKILL.md" "Required evidence slots|Governance Receipt" \
    "using-aegis does not absorb verification output contract"
assert_not_contains "skills/using-aegis/SKILL.md" "Design Spec.*Design Spec.*Design Spec" \
    "using-aegis hot path avoids repeated design-spec ceremony"
assert_contains "skills/using-aegis/SKILL.md" "owner workflow.*Change Necessity" \
    "using-aegis delegates change necessity to owner workflows"
assert_contains "skills/using-aegis/SKILL.md" "Bug, failure, regression, or unexpected behavior routes to.*systematic-debugging" \
    "using-aegis routes bug fast path to systematic-debugging"
assert_contains "skills/using-aegis/SKILL.md" 'Bug, failure, regression, or unexpected behavior routes to.*systematic-debugging' \
    "canonical owner keeps bug repairs out of using-aegis-only fast path"
assert_contains "docs/current/AEGIS_WORKFLOW_QUALITY_BASELINE.md" "Change Necessity Before Source Edits" \
    "workflow quality baseline defines change necessity before source edits"
assert_contains "skills/systematic-debugging/SKILL.md" 'behavior-triggered, not prompt-triggered' \
    "canonical owner treats addition checks as behavior-triggered"
assert_contains "skills/writing-plans/SKILL.md" 'naturally why no-change/docs/config is insufficient' \
    "canonical owner requires natural code necessity readback"
assert_contains "skills/systematic-debugging/SKILL.md" 'any new source-code path' \
    "canonical owner applies change necessity to any new source-code path"
assert_contains "skills/writing-plans/SKILL.md" 'tiny helper, guard, branch, fallback, adapter, or owner is not' \
    "canonical owner rejects tiny-helper or small-guard exemptions"
assert_contains "docs/current/AEGIS_AGENTIC_BENCHMARK_BASELINE.md" "Trace Digest" \
    "agentic benchmark baseline covers trace digest quality"
assert_contains "docs/current/AEGIS_AGENTIC_BENCHMARK_BASELINE.md" "skill-call-stability|trace-digest-coverage|rule-effect-attribution" \
    "agentic benchmark baseline includes trace and rule-effect metrics"
assert_contains "skills/systematic-debugging/SKILL.md" "behavior-triggered.*not prompt-triggered" \
    "systematic debugging makes change necessity behavior-triggered"
assert_contains "skills/systematic-debugging/SKILL.md" "any new source-code path" \
    "systematic debugging applies change necessity to any new source-code path"
assert_contains "skills/systematic-debugging/SKILL.md" "Existence Check" \
    "systematic debugging checks requested fallback additions before editing"
assert_contains "skills/writing-plans/SKILL.md" "behavior-triggered.*not prompt-triggered" \
    "writing plans makes change necessity behavior-triggered"
assert_contains "skills/writing-plans/SKILL.md" "any new source-code path" \
    "writing plans applies change necessity to any new source-code path"
assert_contains "skills/test-driven-development/SKILL.md" "behavior-triggered.*not prompt-triggered" \
    "TDD makes change necessity behavior-triggered"
assert_contains "skills/test-driven-development/SKILL.md" "any new source-code path" \
    "TDD applies change necessity to any new source-code path"
assert_contains "skills/executing-plans/SKILL.md" "Change Necessity" \
    "executing plans carries change necessity during plan execution"
assert_contains "skills/executing-plans/SKILL.md" "any new source-code path" \
    "executing plans applies change necessity to any new source-code path"
assert_contains "skills/executing-plans/SKILL.md" "verification-driven unplanned edit" \
    "executing plans reads retained direction before unplanned edits"
assert_contains "skills/executing-plans/SKILL.md" "systematic-debugging.*before editing" \
    "executing plans keeps direction judgment in systematic debugging"
assert_contains "skills/executing-plans/SKILL.md" "root stays on the normal plan path" \
    "executing plans preserves the independent-root quick path"
assert_contains "docs/current/AEGIS_WORKFLOW_QUALITY_BASELINE.md" 'Retained patch-shape state reuses checkpoints, not new schema fields' \
    "workflow quality reuses existing checkpoint artifacts"
assert_contains "skills/systematic-debugging/SKILL.md" 'renamed carrier is not a new direction' \
    "workflow quality compares repair direction semantically"

assert_contains "skills/using-aegis/SKILL.md" "TaskStartSnapshot" \
    "Aegis router requires task-start Git evidence before writes"
assert_contains "skills/writing-plans/SKILL.md" "Reuse the current branch/workspace by default" \
    "writing plans defaults to the current workspace"
assert_contains "skills/writing-plans/SKILL.md" "one scoped commit only after the whole Task" \
    "writing plans use coherent task commits"
assert_not_contains "skills/writing-plans/SKILL.md" "dedicated worktree|Frequent commits" \
    "writing plans retire inherited worktree and micro-commit defaults"
assert_contains_all "skills/writing-plans/SKILL.md" \
    "writing plans auto-select execution route without transferring routine decisions" "agent owns the execution-route decision" \
    "independent tasks alone are not a reason" "falls back to inline execution" "dirty workspace alone does not select either route" \
    "User confirmation required" "proceed immediately"
assert_not_contains "skills/writing-plans/SKILL.md" "offer execution choice|Two execution options|Which approach\?" \
    "writing plans retire the mandatory user execution-choice prompt"
assert_contains "skills/executing-plans/SKILL.md" "TaskStartSnapshot" \
    "plan execution captures task-start Git evidence"
assert_contains "skills/executing-plans/SKILL.md" "coordinator is the Git mutation owner" \
    "plan execution has one Git mutation owner"
assert_contains_all "skills/executing-plans/SKILL.md" \
    "plan execution stays inline unless subagents are requested or needed" \
    "Execute inline by default" "spans sessions stays inline" "one part alone would overflow your context" \
    "keep it" "not reasons by themselves" "Same-task agents" "share one workspace" \
    "remains the only Git mutation owner"
assert_contains_all "skills/executing-plans/SKILL.md" \
    "plan closeout checks every requirement in the plan and its referenced documents" \
    "reread the plan and every document it refers to" "inspect the tests" \
    "report it as unverified" "own Verification and acceptance checks" "Commit closeout fixes"
assert_contains_all "skills/executing-plans/SKILL.md" \
    "inline plan execution names when a review is needed" \
    "requesting-code-review" "alters an existing public contract" "security boundary, or migrates data" "review before it runs"
assert_contains_all "skills/subagent-driven-development/SKILL.md" \
    "early review covers changed contracts and irreversible data steps" \
    "creates or changes a public contract or security boundary" "data you cannot restore" "prepare the step, stop and report"
assert_contains_all "skills/subagent-driven-development/implementer-prompt.md" \
    "implementer never runs an irreversible data step before its review" \
    "migrate or destroy data that cannot be restored" "not run it"
assert_contains_all "skills/executing-plans/SKILL.md" \
    "plan execution separates branch history from worktree checkout" \
    "Reuse the current branch unless" "independent history" "worktree still requires"
assert_not_contains "skills/executing-plans/SKILL.md" "REQUIRED.*using-git-worktrees|Never start implementation on main/master" \
    "plan execution does not force isolation from branch name or ceremony"
assert_contains "skills/using-git-worktrees/SKILL.md" "Step 0: Environment Detection" \
    "worktree workflow detects environment before mutation"
assert_contains "skills/using-git-worktrees/SKILL.md" "concurrent checkout|dirty state prevents a safe checkout" \
    "worktree creation requires a real checkout conflict"
assert_contains "skills/using-git-worktrees/SKILL.md" 'Never edit or commit `\.gitignore` solely' \
    "worktree creation cannot add a task-unrelated ignore commit"
assert_contains "skills/using-git-worktrees/SKILL.md" 'Do not infer `npm install`' \
    "worktree setup follows project authority instead of blind install"
assert_contains_all "skills/using-git-worktrees/SKILL.md" \
    "worktree placement reads project authority and convention" \
    'AGENTS\.md' 'CLAUDE\.md' "current authority" "worktree convention"
assert_contains_all "skills/using-git-worktrees/SKILL.md" \
    "managed worktree requires trusted host binding evidence" \
    "managed.*non-managed.*unknown" "trusted host/session context" \
    "default command.*cwd" "intended Git worktree root" "intended.*HEAD"
assert_contains_all "skills/using-git-worktrees/SKILL.md" \
    "unknown host capability cannot enable shell fallback" \
    "non-managed.*requires positive evidence" "unknown.*classification fails" "^closed;" \
    "missing tool" "absent metadata" "generic-fallback evidence"
assert_contains_all "skills/using-git-worktrees/SKILL.md" \
    "managed detached HEAD is accepted only with trusted host evidence" \
    "unexplained detached HEAD" "trusted host binding evidence" \
    "managed worktree" "start detached" "not create a branch merely"
assert_contains_all "skills/using-git-worktrees/SKILL.md" \
    "managed binding uses resolved path identity" \
    "host-appropriate semantics" "not raw path" \
    "cwd.*equal.*root or be inside" "resolve to the intended worktree root"
assert_contains_all "skills/using-git-worktrees/SKILL.md" \
    "managed worktree path fails closed without shell fallback" \
    "native Worktree/Handoff" "fail closed|stop before shell worktree creation" \
    "Do not silently fall" "back on.*git worktree add"
assert_contains_all "skills/using-git-worktrees/SKILL.md" \
    "generic Git fallback remains bounded to non-managed host surfaces" \
    "Generic Git fallback" "positively" "non-managed" \
    "command-level.*workdir" "never proves managed task binding"
assert_contains_all "skills/using-aegis/references/codex-tools.md" \
    "Codex mapping distinguishes managed chats from shell worktrees" \
    "Codex Desktop Managed Worktrees" "external Git worktree does not rebind" \
    "Worktree.*Handoff" "follow the live tool schema" "fail closed"
assert_contains_all "skills/using-git-worktrees/SKILL.md" \
    'worktree owner enforces managed-host binding postcondition' \
    'task/chat-bound' 'managed workspace semantics' 'trusted task workspace' 'default command.*cwd' 'command-level.*workdir' 'proves only part of that'
assert_contains_all "docs/adr/ADR-0003-current-branch-first-git-lifecycle.md" \
    "ADR amendment records host-bound worktree policy" \
    "2026-08-27 修订" "联合后置条件" "fail closed" \
    "non-managed.*宿主兼容例外"
assert_before "skills/using-git-worktrees/SKILL.md" 'AGENTS\.md' \
    '^## Step 2: Safe Placement' \
    "worktree authority read happens before placement"
assert_not_contains "skills/using-git-worktrees/SKILL.md" "Add appropriate line to .gitignore|Auto-detect and run appropriate setup" \
    "worktree workflow retires inherited setup mutations"
assert_contains "skills/finishing-a-development-branch/SKILL.md" "Step 1: Environment and Ownership Detection" \
    "branch finishing detects ownership and environment first"
assert_contains "skills/finishing-a-development-branch/SKILL.md" "without an implicit pull" \
    "local merge does not hide a remote update"
assert_contains "skills/finishing-a-development-branch/SKILL.md" "remove/unregister the worktree first" \
    "cleanup removes checkout before branch"
assert_contains "skills/finishing-a-development-branch/SKILL.md" "never remove the current working directory" \
    "cleanup runs outside the target worktree"
assert_contains_all "skills/finishing-a-development-branch/SKILL.md" \
    "cleanup supports non-ancestor merge evidence" \
    "squash/rebase" "patch" "equivalence" "not an ancestor-only test"
assert_not_contains "skills/finishing-a-development-branch/SKILL.md" "^git pull$|^git worktree prune$" \
    "branch finishing omits unsafe implicit pull and global prune commands"
assert_contains "skills/subagent-driven-development/SKILL.md" "Same-task agents share the current workspace" \
    "same-task subagents do not multiply worktrees"
assert_contains "skills/subagent-driven-development/SKILL.md" "coordinator is the only default Git mutation owner" \
    "subagent workflow centralizes Git mutations"
assert_not_contains "skills/subagent-driven-development/SKILL.md" "Start implementation on main/master|REQUIRED: Set up isolated workspace" \
    "subagent workflow retires inherited main and worktree bans"
assert_contains "skills/subagent-driven-development/implementer-prompt.md" "Do not stage, commit" \
    "implementer leaves Git mutation to coordinator"
assert_contains "skills/subagent-driven-development/implementer-prompt.md" "the specific.*question or blocker|candidate options you considered" \
    "implementer escalation hands back question evidence and options"
assert_not_contains "skills/subagent-driven-development/implementer-prompt.md" "Commit your work" \
    "implementer no longer commits before independent review"
assert_contains "skills/requesting-code-review/code-reviewer.md" 'For `working-tree`' \
    "canonical reviewer supports working-tree diffs"
assert_contains "$verification_owner_text" "TaskStartSnapshot" \
    "completion compares against task-start Git state"
assert_contains_all "$verification_owner_text" \
    "completion receipt distinguishes task and repository cleanliness" \
    "Task clean" "Repository clean" "Task-clean never implies repo-clean"
assert_contains_all "$verification_owner_text" \
    "completion keeps every integration and handoff stop signal explicit" \
    "commit, push, PR, merge, tag, publish, release, or handoff" \
    "retained old logic lacks a retention reason and retirement trigger"
assert_contains_all "docs/current/AEGIS_WORKFLOW_QUALITY_BASELINE.md" \
    'workflow quality preserves capability-first two-tier context budgets' \
    'warning target' 'hard ceiling' 'Route-bundle budgets' 'Capability gates pass before size gates' 'Preserve positive/negative routing' 'stop signals'
assert_contains_all "docs/current/AEGIS_WORKFLOW_QUALITY_BASELINE.md" \
    'progressive disclosure optimizes useful steering before size' \
    'Optimize useful steering first' 'duplicated explanations' 'repeated examples' 'Byte/line reduction alone proves neither preserved capability' 'positive/negative routing' 'stop signals'
assert_contains_all "skills/writing-plans/SKILL.md" \
    'planning owner separates default semantics from conditional expansion' \
    'Compact output contract' 'natural plan content' 'silent unless' 'Ripple Signal Triage'
assert_contains_all "skills/writing-plans/SKILL.md" \
    'planning owner keeps ordinary readiness natural and expanded readiness conditional' \
    'ordinary medium/high handoff' 'Intent Lock.*Scope Fence.*Baseline Lock' 'expanded.*Execution Readiness View.*only' 'auditable handoff triggers'
if tr '\n' ' ' < "skills/writing-plans/SKILL.md" | grep -qE 'Execution Readiness View[^.]*medium/high'; then
    fail "writing-plans baseline does not trigger expanded readiness from generic medium/high sizing"
else
    pass "writing-plans baseline does not trigger expanded readiness from generic medium/high sizing"
fi
assert_contains_all "skills/using-aegis/references/codex-tools.md" \
    "Codex mapping points to current Git lifecycle entry steps" \
    "using-git-worktrees.*Step 0" "finishing-a-development-branch.*Step 1"
assert_contains "skills/using-aegis/references/codex-tools.md" "only default Git mutation owner" \
    "Codex mapping keeps spawned agents out of Git lifecycle mutation"

assert_contains_all "$process_doc" \
    "process outcome principles preserve intent and bounded complete delivery" \
    "object, scope, requested actions, conditions" "deliverables" \
    "Project ambition never overrides" "never label partial or failed work complete"
assert_contains_all "$process_doc" \
    "task fidelity preserves authorized transformations with bounded review" \
    "Task Fidelity Framework" "Goal fidelity" "Semantic fidelity" \
    "Evidence and uncertainty fidelity" "Authority and responsibility alignment" \
    "Execution and delivery truthfulness" "Effective, behavior-preserving repair" \
    "Bidirectional review" "Cross-stage tracing" "Paired counterexamples" \
    "not proof of root cause" "no exhaustive lineage" "compulsory reports"
assert_contains_all "skills/using-aegis/SKILL.md" \
    "portable entry carries fidelity without a new workflow" \
    "omissions and unsupported additions" "Authorized summaries" \
    "existing checkpoints" "no extra approval" "exhaustive trace"
assert_contains_all "skills/using-aegis/SKILL.md" \
    "entry projects outcome principles without universal goal framing" \
    "requested object, scope, actions, conditions, and deliverables" \
    "business constraints" "partial work is not complete" "universal goal-framing route"
assert_contains_all "skills/writing-plans/SKILL.md" \
    "planning carries requested outcomes through final delivery" \
    "requested user outcomes" "final delivery step" "unmet needs and dependencies"
assert_contains_all "skills/systematic-debugging/SKILL.md" \
    "debugging verifies the correct object and a neighboring case" \
    "failed outcome on the correct object" "through final delivery" "relevant neighboring case"
assert_contains_all "$verification_owner_text" \
    "verification reconciles every deliverable before claiming completion" \
    "object, requested actions" "conditions, deliverables and usable delivery" \
    "Report remaining work and cause explicitly"
assert_contains_all "skills/long-task-continuation/SKILL.md" \
    "continuation preserves outstanding intent through later instructions" \
    "replacement" "Preserve outstanding deliverables" "user's delivered result"

# Navigation proof is separate from the operational predicates above. Check
# actual destinations so shortening a baseline cannot strand a named owner.
if "${PYTHON_CMD[@]}" - <<'PY'
import re
from pathlib import Path

root = Path.cwd()
brainstorming = root / "skills/brainstorming"
main = (brainstorming / "SKILL.md").read_text(encoding="utf-8")
conditional = main.split("## Conditional Detailed Guidance", 1)[1].split(
    "## Design Ready And Design Complete", 1
)[0]
expanded = (brainstorming / "expanded-design-guidance.md").read_text(encoding="utf-8")
for heading in re.findall(r"`(#{2,3} [^`]+)`", conditional):
    assert heading in expanded.splitlines(), f"missing conditional design section: {heading}"

planning = root / "skills/writing-plans"
main = (planning / "SKILL.md").read_text(encoding="utf-8")
conditional = main.split("## Conditional Detailed Guidance", 1)[1].split(
    "## Plan And Task Quality", 1
)[0]
expanded = (planning / "expanded-planning-guidance.md").read_text(encoding="utf-8")
for heading in re.findall(r"`(## [^`]+)`", conditional):
    assert heading in expanded.splitlines(), f"missing conditional planning section: {heading}"

quality = root / "docs/current/AEGIS_WORKFLOW_QUALITY_BASELINE.md"
text = quality.read_text(encoding="utf-8")
owner_rows = text.split("| Workflow |", 1)[1].split("\n\n", 1)[0]
for row in owner_rows.splitlines():
    current_skill = None
    for ref in re.findall(r"`([^`]+\.md)`", row):
        if ref.startswith("skills/"):
            target = root / ref
            current_skill = target.parent
        else:
            assert current_skill, f"reference has no workflow owner: {ref}"
            target = current_skill / ref
        assert target.is_file(), f"missing workflow owner/reference: {target}"

for doc in (quality, root / "docs/current/AEGIS_PROCESS_BASELINE.md"):
    for ref in re.findall(r"\]\(([^)]+\.md(?:#[^)]+)?)\)", doc.read_text(encoding="utf-8")):
        path, _, fragment = ref.partition("#")
        target = doc.parent / path
        assert target.is_file(), f"missing baseline owner: {ref}"
        if fragment:
            headings = re.findall(r"^#+ (.+)$", target.read_text(encoding="utf-8"), re.M)
            anchors = {re.sub(r"[^\w -]", "", heading.lower()).replace(" ", "-") for heading in headings}
            assert fragment in anchors, f"missing baseline section: {ref}"
PY
then
    pass "baseline read maps resolve to existing operational owners and sections"
else
    fail "baseline read maps resolve to existing operational owners and sections"
fi

"${PYTHON_CMD[@]}" tests/helpers/validate_workflow_quality_matrix.py "$matrix"
if (( failures > 0 )); then
    echo ""
    echo "Workflow quality check failed with $failures issue(s)."
    exit 1
fi

echo ""
echo "Workflow quality check passed."
