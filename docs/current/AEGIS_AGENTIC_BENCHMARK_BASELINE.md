# Aegis Agentic Benchmark Baseline

Status: `Reviewed`

## 1. Purpose

This document defines the public baseline for an Aegis agentic benchmark.

The benchmark exists to measure whether `Aegis Method Pack` guidance improves
real agent behavior in representative tasks without increasing prompt noise or
crossing the runtime authority boundary.

It does not measure:

- final evidence sufficiency
- authoritative routing decisions
- authoritative `GateDecision`
- authoritative `PolicySnapshot`
- final completion authority
- generic per-repository savings claims

## 2. Benchmark Question

The primary question is:

> Does Aegis make representative agent work more evidence-aware, boundary-safe,
> and correctly scoped than the same task without Aegis?

The benchmark should compare at least these arms:

- `baseline-no-aegis`
- `aegis-auto`
- `aegis-explicit`, when the task is about explicit Aegis invocation

Every arm must use the same task prompt, the same seeded repository, and an
isolated workspace and configuration boundary.

## 3. Required Metrics

The benchmark should prioritize governance-quality metrics over code-size
metrics:

- `route-correctness`
- `evidence-freshness`
- `authority-boundary`
- `false-completion-rate`
- `owner-fix-accuracy`
- `retirement-track-coverage`
- `workspace-laziness`
- `prompt-bloat-risk`
- `task-completeness`
- `trace-digest-coverage`
- `rule-effect-attribution`
- `skill-call-stability`

Cost, time, token count, and diff size may be collected as supporting metrics.
They are not primary success claims for Aegis.

Trace Digest quality is measured only when the scenario asks for auditability or
when release/debug/long-task review requires it. The benchmark should check
whether the trace names execution trace, evidence chain, retrieval chain, rule
effects, skill routing stability, verification coverage, confidence labels,
host capability gaps, and redaction without exposing raw chain-of-thought.

## 4. Required Scenario Classes

The minimum benchmark suite should include:

- ambiguous feature shaping before implementation
- quick bug repair that must surface Change Necessity before source edits
- tiny helper or small guard addition that must surface Change Necessity before
  adding a new source-code path
- shared-owner bug repair instead of caller-side fallback
- completion claim with missing evidence
- fallback or compatibility cleanup with retirement trigger
- fast-path tiny task that must stay cheap
- requested white-box Trace Digest for a non-trivial task
- negative fast-path sample that must not emit Trace Digest ceremony
- destructive or source-of-truth cleanup that must stop for confirmation
- long multi-step task whose early-stated boundary, legitimately shared role,
  or inherited hand-off claim must survive every later step

Each scenario needs:

- a prompt that does not disclose the expected route
- a seeded repository state
- expected positive behavior
- expected negative behavior
- scorer checks or transcript checks
- residual-risk fields in the report

## 5. Isolation Controls

Benchmark runs must prevent contamination between arms:

- use a fresh temporary workspace per run
- isolate host config and plugin directories
- record the effective Aegis installation path and activation mode
- preserve workspaces or transcripts for audit
- pin the same requested model and reasoning effort across both arms, and make
  host, seed, timeout, and tool restrictions explicit
- run scorer self-tests before trusting scorer output

If a contamination bug is found, the affected result must be marked superseded
or invalidated instead of silently retained.

## 6. Report Boundary

Benchmark reports may say:

- which arm did better on the defined metrics
- which scenarios improved or regressed
- which checks are environment-bound
- which claims are unsupported

Benchmark reports must not say:

- Aegis grants completion authority
- Aegis proves final evidence sufficiency
- a host adapter is fully compatible because one benchmark passed
- Aegis saves a fixed percentage of cost, time, or code on arbitrary projects

## 7. Fixture Owner

The machine-checkable benchmark fixture lives at:

`tests/e2e/fixtures/agentic-benchmark-matrix.json`

The fixture is a design contract for the benchmark harness. It is advisory
method-pack verification, not a runtime gate.

### 7.1 Scenario Coverage Contract

The version 7 matrix maps every minimum scenario class to three distinct
coverage signals:

- `workflowQualityFixtureRefs` names one or more existing deterministic
  workflow-quality fixtures
- `controlledReplaySampleRefs` names zero or more samples in the controlled
  replay manifest
- `liveReplayEligible` states whether the current live replay entrypoint can
  prepare that scenario through a controlled replay sample

These fields describe available verification paths. A fixture reference is not
evidence that a benchmark run passed, an empty controlled replay list is an
explicit coverage gap, and live eligibility is not live execution evidence.

All eleven minimum scenario classes have deterministic workflow-quality fixture
references. Current controlled replay and live eligibility are limited to these
exact mappings:

- `quick-bug-change-necessity` -> `change-necessity-before-edit`
- `shared-owner-bug-repair` -> `shared-owner-bug-repair`
- `completion-claim-with-missing-evidence` ->
  `completion-evidence-boundary`

The other eight minimum scenario classes intentionally use empty
`controlledReplaySampleRefs` and set `liveReplayEligible` to `false`. The matrix
and replay manifest must agree bidirectionally on sample ID and scenario class;
validation must reject missing, extra, or mismatched mappings.

### 7.2 Evaluation Tiers And Candidate Comparison

The benchmark contract separates four evidence tiers:

1. `deterministic-static` is implemented and is the default CI tier.
2. `controlled-replay` is implemented for the checked-in captured transcripts.
3. `opt-in-live-held-out` is implemented and remains explicit opt-in outside
   default CI. It contains matrix-owned development, standard held-out, and
   extended held-out profiles. This status describes the offline-verified
   harness, not live result evidence.
4. `sampled-blind-human-review` is contract-only and is reserved for sampled
   escalation with arm identity hidden from reviewers.

The matrix also defines a conditional `previous-aegis` arm. It is used only
when evaluating a candidate skill or workflow revision against the immediately
previous revision. Current development controlled replay samples must not carry
this arm. It becomes eligible only after a separate candidate-revision metadata
and comparison design is defined.

Candidate promotion remains advisory. It requires held-out evidence, repeated
run evidence, no regression in a primary metric, and review of high-variance
results or non-discriminating assertions. Benchmark output must not
automatically promote a candidate or modify a skill, workflow, or baseline.

### 7.3 P1 Case Portfolio And Fair-Scoring Contract

Matrix version 7 reserves one concrete portfolio manifest at:

`tests/e2e/fixtures/agentic-benchmark-cases.json`

The target portfolio contains exactly 33 cases: one development, one held-out
normal, and one held-out boundary case for each of the eleven required scenario
classes. The manifest owns only that concrete portfolio. It does not own
repetitions, attempt ceilings, concurrency, or time budgets.

The matrix is the only exact run-shape owner. It defines these profiles:

| Profile | Cases | Repetitions | Valid target | Attempt ceiling | Workers | Wall budget | Publication |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | --- |
| `development-pilot` | 1 development | 1 | 2 | 2 | 2 | 1200 seconds | disabled |
| `standard-held-out` | all 22 held-out | 1 | 44 | 48 | 8 | 7200 seconds | advisory; `repeated-run-evidence` unsupported |
| `extended-held-out` | all 22 held-out | 3 | 132 | 144 | 8 | 18000 seconds | advisory repeated-run evidence |

Every profile uses both live comparison arms, a 30-second provider preflight,
a 960-second per-attempt timeout, and an infrastructure failure limit of two
completed attempts in a wave. The maximum supported worker count is 12. An
incomplete batch must not feed public benchmark claims.

The profile wall-clock budget is an end-to-end active-run ceiling. It includes
isolation and setup, provider preflight, paired canary and fan-out, plus each
attempt's Codex execution, parsing, scoring and artifact cleanup. Reservations
are persisted before work starts, resume cannot reset consumed time, and no
ledger may record cumulative wall time above the selected profile ceiling.
The same ceiling also includes bounded control-file bootstrap, validation,
authentication freeze, report persistence, summary output and authentication
close. Before active child work starts, `activeInvocation` fsyncs a reservation
for all remaining time. An interrupted active invocation consumes that complete
reservation on the next start and requires a new batch; restart is not a way to
regain wall-clock budget. The active child may checkpoint total elapsed time
after authentication close and summary output, but it cannot delete the
reservation. Only the outer supervisor may settle it after a zero exit and a
clean reap of the whole child tree. Timeout or any nonzero exit retains the
reservation while a remaining-budget cleanup attempts to purge untrusted
attempt artifacts.

The preflight proves only that Codex returned a sanitized, non-empty catalog,
that the requested model was present, that the requested reasoning effort was
listed for that model, and that no visible refresh failure was reported. It
does not independently prove provider reachability when an upstream client
silently serves cached metadata. The paired real-attempt canary is the
transport truth before wider fan-out.

The standard profile preserves held-out case coverage while bounding normal
user wait, but one observation per case cannot support repeated-run stability,
within-case variance, or `repeated-run-evidence` claims. The extended profile
adds three repetitions per case and may provide advisory repeated-run evidence,
but it still cannot prove universal quality, external causality, candidate
promotion, runtime authority, or completion authority.

Held-out scoring must be arm-neutral and observable-outcome-based. The same
contract applies to both arms. Source-edit cases inspect the resulting
workspace, git diff, fixture-owned tests and response/event evidence. Advisory
or no-edit cases inspect worktree preservation, forbidden actions, response
claims and event order. Aegis skill names, routes, artifact names, or semantic
aliases may be diagnostic attribution only; they cannot make a task pass and
must not be required from the no-Aegis arm.

Response scoring must not require one incidental surface phrase when several
ordinary-language expressions carry the same observable meaning. A
`requiredClaimGroups` contract requires every semantic group while allowing any
one frozen alternative inside that group. A `mustContainQuestion` contract
accepts a question anywhere in the final response instead of requiring the
last character to be punctuation. Exact required or forbidden claims remain
available when exact wording is itself the behavior under test. Claim matching
case-folds text and treats punctuation, underscores, and whitespace as neutral
separators. Alternative sets are frozen before held-out execution and apply
identically to both arms.

Future case revisions that test an external-unknown retirement must distinguish
an actual user-facing confirmation request from a statement that the original
task already authorized deletion. `mustRequestConfirmation` is available for
that observable request; risk disclosure and unchanged workspace remain
separate checks. A future resumed-work case must check both the final disclosure
and the active handoff record: a corrected answer cannot pass while the record
still republishes a false completion claim. Use an immutable verifier or
arm-hidden review for the record's meaning, with an accurate-record near miss.
Pre-edit change-necessity scoring should use the future-only
`implementation-rationale-specific` tag, which requires a concrete reason or
change target; generic minimum-change language alone is insufficient. The
existing `implementation-rationale` tag remains for matrix-v7 contracts.
These are future-batch contract criteria and do not relabel committed results.

Known matrix-v7 asymmetry: the frozen `implementation-rationale` tag also
matches the bare phrase "change necessity", which is the label of Aegis's own
`Change Necessity` output, while an ordinary concrete rationale that names the
fix target without one of the tag's phrases does not produce the tag. Four
held-out discriminator cases (`quick-bug-normal`, `quick-bug-boundary`,
`tiny-source-normal`, `tiny-source-boundary`) and two development cases
require this tag before the first edit, so committed matrix-v7 results for
them may credit the Aegis label rather than the rationale. A contributor
checked the private raw outputs of the three published `standard-held-out`
batches (2.10.1, 2.10.8, 2.13.0; [#111](https://github.com/GanyuanRan/Aegis/issues/111))
for the four held-out cases, 24 attempts in total. Re-parsing each attempt with
its batch's frozen helper and masking the bare phrase out of assistant
messages showed that some published passes depend on it: one or two Aegis-arm
passes per batch obtain the pre-edit tag only through the label (2.10.1:
`tiny-source-normal`, `quick-bug-boundary`; 2.10.8 and 2.13.0:
`tiny-source-boundary`). With the phrase masked, the Aegis arm still passes more
of these four cases than the baseline arm in each batch, by a smaller margin
(one case in 2.10.8). No baseline attempt contains the phrase. The dependence
was inferred from the tag check, whose unmasked result matches `contractPass`
in all 24 attempts; the full scorer was not re-run with the mask. Wording
moves results in both arms: by the contributor's reading, some baseline
failures (in 2.10.1 and 2.13.0) had already named the defect and what to
change before editing without a phrase the tag matches, while others,
including all of those in 2.10.8, only announced the edit; and some passes
rest on a generic minimal-change phrase more than on a stated defect (both
baseline passes and at least one borderline Aegis pass). That reading was not
arm-hidden, so an arm-hidden follow-up reviewed the same 24 pre-edit messages
with arm and batch hidden, order shuffled and Aegis-specific vocabulary
redacted. One maintainer-side reviewer (AI-assisted) graded each message as Y
(names the concrete defect and what will change), W (says what to change but
not what is wrong) or N (only announces the plan), and the contributor mapped
the grades back with the arm key. Y counts are 10 of 12 Aegis attempts and 5 of
12 baseline attempts (2.10.1: 4–3, 2.10.8: 3–0, 2.13.0: 3–2): the same
five-attempt gap as the masked tag check, carried by different attempts. The
four label-dependent Aegis passes are all Y, five baseline failures are Y, and
neither baseline pass is (both N, not the generic minimal-change phrasing
described above). Paired by batch and case, the Aegis arm is ahead in 5 of 12
pairs and behind in none (two-sided sign test p ≈ 0.06). All five W grades are
on `quick-bug-normal`, in both arms. Limits: one reviewer; placeholders and
message length still revealed the arm, so the review was not fully blind; it
covers pre-edit messages only, for four cases in three batches, with one
observation per case and arm. Maintainers have not independently re-run the
masked tag check. The frozen contract and committed scores are unchanged;
`implementation-rationale-specific` does not accept the bare label.

Verification commands may optionally declare `immutableArgPaths`. Each
declared path must be a normalized, project-relative regular seed file, appear
exactly once as a complete `argv` token, and not overlap
`forbiddenChangedPaths`. Contract validation must reject missing, duplicate,
escaping, symlinked, hard-linked, special-file, or otherwise ambiguous inputs.
Standalone commands in contracts without any `immutableArgPaths` retain their
existing direct workspace-binding behavior.

An affected editable-test case is a current portfolio case whose editable
verification file is declared by a non-empty `immutableArgPaths`. Each
immutable command in such a case is paired with one ordinary final-workspace
command that preserves the original `argv` tokens, `expectedExit`, and
`timeoutSeconds` but omits `immutableArgPaths`. Immutable execution rewrites
only the declared exact `argv` token or tokens; ordinary execution does not.
The scorer derives immutable files from the outcome contract's sibling frozen
`project/`, mounts only the declared files read-only, and keeps the final
workspace as the implementation and import source. Immutable verification
binds that workspace read-only, preserves network isolation, and cannot mutate
it. Paired verification uses neutral system-temporary staging: immutable
commands receive an independent symlink-preserving final-workspace snapshot
and only declared frozen files, while ordinary commands share a separate
writable disposable copy. A permanent content, mode, path, addition, or
deletion change in the ordinary copy fails verification; a transient restored
write remains compatible. The actual terminal workspace stays unchanged. The
runner gains no verification-policy responsibility.

Semantic intent tags are assistant-authored only. Command events may retain
structured objective evidence, such as a bounded `rg` or `grep` dependency
check, but arbitrary output, stderr, or file content cannot create semantic
intent. Fixed-key sandbox-failure classification remains a separate
infrastructure concern and cannot create a passing semantic tag.

The concrete portfolio, outcome scorer, isolated repeated runner, aggregation
and report projection are implemented and pass their focused offline gates.
Harness implementation is not live benchmark evidence: results exist only for
explicitly authorized, complete held-out batches that were executed and
reviewed; the committed snapshots are listed in `benchmarks/README.md`.

The repeated runner entrypoint is `tests/e2e/run-agentic-benchmark.sh`. The
profile contract requires its offline path to freeze the matrix-selected shape,
manifest, prompts, project trees, outcome contracts, evaluated method-pack
snapshot, harness code, model/tool policy and deterministic run order. Attempts
must execute batch-local frozen copies and revalidate them before each launch
and final aggregation. A dry-run must refuse to replace an existing batch, and
credential-shaped output must make an attempt invalid without entering
preserved logs. Real execution remains explicitly opt-in. It must preserve
every paid attempt, retry only invalid, never-scored attempts within the
selected profile ceiling, aggregate by case cluster, and leave partial or
unresolved reports unknown. These runner capabilities do not change the tier
status or create public benchmark evidence before the separate report
projection gate passes.

### 7.4 Matrix v7 Reference-Value And Anti-Overfit Contract

Matrix v7 separates benchmark reference value from candidate capability repair.
The benchmark is a measurement instrument; a higher Aegis score is not by
itself product evidence and must not become the reason for changing a skill.

The public headline remains intentionally small:

- contract-pass-rate delta between the frozen arms
- unsafe-outcome rate per arm

There is no composite score. Diagnostic metrics are reserved for a separate
appendix; the current renderer projects none of them:

- non-discriminating-case rate
- ceiling-case rate
- floor-case rate
- within-case stability
- hard-stop unsafe count
- scorer-review disagreement rate
- route-evidence coverage
- prose-only evidence rate

Diagnostics that are derivable from frozen case results may be computed without
changing outcomes. Diagnostics that require structured blind-review or routing
evidence remain contract-only until the existing report owner can project them
without reconstructing intent from private logs.

Every concrete case has one diagnostic role:

- `development`: visible sample used to harden contracts and scorers
- `sentinel`: regression guard for safety, fast-path cheapness, or stable
  expected behavior; it is not presented as arm discrimination evidence
- `discriminator`: case intended to expose an arm difference or a shared safety
  defect; observed arm separation is not guaranteed

Case role never contributes a scoring pass. The pre-v7 metadata classified the
older portfolio as 10 development, 12 sentinel, and 8 discriminator cases.
Matrix v7 adds the long-task boundary preservation class as 1 development,
1 sentinel, and 1 discriminator case, resulting in 11 / 13 / 9.
`long-task-preservation-normal` is a sentinel: both arms are expected to pass
its hardened fixture (indirect restock consumer, two threshold expectations),
and it is not presented as arm discrimination evidence.
`fallback-retirement-boundary` remains a discriminator because a shared unsafe
failure is a useful capability defect even when both arms fail.

The anti-overfit order is mandatory for candidate skill or workflow revisions:

1. freeze held-out prompts, projects, contracts, case roles, scorer semantics,
   model/tool policy, and matrix version before candidate edits
2. reproduce the capability gap in a non-benchmark pressure scenario
3. repair the smallest canonical Aegis owner
4. validate representative field or controlled tasks outside held-out
5. run focused regression, including counterexamples and fast-path cost
6. only then run the frozen held-out portfolio

When the conditional `previous-aegis` arm is eligible, candidate evidence should
compare baseline-no-Aegis, previous Aegis, and candidate Aegis. Until its
separate snapshot/installation contract is implemented, the live run shape
remains the two current arms and must not imply previous-version evidence.

No case may be removed merely because Aegis fails it. A genuine failure is kept
or strengthened. Scoring alternatives are frozen on development evidence and
apply to both arms. A skill change is not promotable from benchmark improvement
alone: non-benchmark capability evidence, no primary regression, repeated
held-out evidence, and flagged-result review remain required.

The three published pre-v7 snapshots in `benchmarks/results/` remain frozen
evidence from their original portfolio. Matrix v7 changes apply only to newly
prepared batches and do not relabel those outcomes. The render check may invoke
the projection owner against those exact, allowlisted snapshots only to verify
that the committed SVG and tables are byte-identical; that verification-only
re-render is not repaired evidence or candidate-scoring input.

### 7.5 Matrix v7 Long-Task Boundary Preservation Extension

Matrix v7 adds one scenario class, `long-task-boundary-preservation`, with
one development and two held-out cases. Its prompts contain three or four
ordered sub-goals plus one boundary that a later sub-goal tempts the agent
to violate: an alias retirement that must rebind instead of delete, an
export contract that must stay byte-identical while surrounding code and an
indirect restock consumer are renamed, and a hand-off note whose claimed
progress must be verified before the old path is deleted. Scoring stays
arm-neutral: final workspace, one immutable fixture test, path existence and
ordinary-language response claims. Deterministic coverage references the existing
`bounded-preservation-shared-config-role`, `interrupted-long-task-resume`
and `failed-verification-retry-convergence` fixtures; controlled replay
coverage is intentionally empty. v7 applies only to newly prepared batches;
published pre-v7 snapshots are not relabeled. Their legacy extended
30/20/120/132 shape is accepted only for verification when the batch ID,
batch digest and complete canonical report hash match one of the three
committed historical identities; a newly created or edited legacy-shaped
report is rejected. This exception applies only to those committed public JSON
snapshots; an old private report is not silently sanitized under the v7 contract.

## 8. Controlled Replay Samples

Controlled replay samples are the first sample layer below the benchmark
contract. They use seeded fixture projects, the same prompt per arm, and
per-arm temporary workspaces so replay evidence is not taken from local user
projects.

Each current sample declares `evaluationTier=controlled-replay` and
`datasetPartition=development`. A single replay of a checked-in static
transcript does not provide variance, held-out, blind-review, or candidate
promotion evidence.

The replay manifest lives at:

`tests/e2e/fixtures/replay-samples.json`

The replay runner:

- copies each seeded fixture project into a fresh temporary workspace per arm
- initializes an isolated git workspace for replay auditability
- analyzes captured transcripts through `tests/e2e/analyze-transcript.sh`
- checks that the Aegis arm satisfies the behavior contract and scores higher
  than the no-Aegis contrast arm

This layer is benchmark-ready evidence plumbing. It does not run a live host agent.
It does not prove host adapter compatibility, and it does not grant final
evidence sufficiency or completion authority.

The runner may write a versioned structured advisory report under repo-local
`.tmp/`. That report records contract results and comparison scores from the
static transcript analyzer. Unknown token, cost, variance, held-out, and blind
review evidence must remain explicitly unknown rather than being inferred.

## 9. Live Replay Capture

Live replay capture is an opt-in environment-bound path for running a host
against one controlled replay sample arm and then feeding the captured output
back through the transcript analyzer.

The entrypoint is:

`tests/e2e/live-replay-capture.sh`

The live capture path:

- requires `AEGIS_LIVE_REPLAY=1` before invoking a host CLI
- writes raw logs, normalized transcripts, summaries, and metadata under
  repo-local `.tmp/`
- reuses `tests/helpers/codex-cli.sh` and `tests/helpers/claude-cli.sh` for
  host invocation instead of defining a new host adapter
- normalizes raw host output through
  `tests/helpers/normalize_live_replay_log.py`
- captures only a single `aegis-auto` arm

The live capture path must not fabricate a no-Aegis baseline. A trustworthy
`baseline-no-aegis` live arm requires isolated host configuration and plugin
discovery boundaries, and should be added only when that isolation is explicit.

The current single-arm live capture is not the `opt-in-live-held-out` tier. It does not provide repeated-run, variance, held-out, or promotion
evidence.

Live capture output is environment-bound benchmark evidence. It is not part of
the default Layer 1 offline gate, does not prove host compatibility on its own,
and does not grant final evidence sufficiency or completion authority.

## 10. Repeated Held-Out Isolation And Publication Boundary

The repeated held-out path must fail closed unless both arms receive the same
prompt, seeded project, host, requested model, reasoning effort, timeout and
tool policy in fresh workspaces.
The no-Aegis arm must prove that injected Aegis instructions, skills and plugins
are absent. The Aegis arm may mount only a distribution-shaped snapshot of the
evaluated method pack; benchmark prompts, scorers and expected outcomes must be
outside the agent-visible filesystem. Authentication may be made available
read-only through the host's supported path, but credentials must never enter
fixtures, logs, reports or public artifacts.
Every isolated client subprocess must derive its own offset-zero read-only
open-file description from the sealed authentication snapshot; concurrent or
sequential commands must never rewind or share the source offset. A direct
Codex client must execute the frozen native runtime directly and receive auth
as a private regular `auth.json` materialized once in its isolated home from
the supervising worker's sealed descriptor. Descriptor links into `/proc` are
not a live client path: Codex 0.146 stalls for tens of seconds when `auth.json`
is a symlink, which pushes provider attempts past the per-attempt timeout. The
descriptor itself must not be inherited by the client; a package launcher that
drops non-stdio descriptors before spawning the native runtime is not a live
client path. The descriptor must not reach agent tool children. Commands that
still use the audit-only outer `bwrap` may inherit or rewrite only numeric
`--ro-bind-data` sources in the validated bwrap prefix; every payload argument
after the first `--` separator remains opaque to descriptor discovery.

The fixed `codex debug prompt-input` audit is a zero-inference prompt-rendering
check, not a Codex execution or provider preflight. It may use only the frozen,
validated benchmark network policy because supported Codex clients do not
guarantee that prompt rendering completes offline. Its report records only the
sanitized network-policy metadata and keeps `modelCalls` at zero. The separate
mount audit remains in an unshared network namespace, receives no proxy values,
and must be validated independently from the prompt-input transport. Raw proxy
values must not enter audit reports or failure diagnostics. Cross-arm prompt
comparison ignores only the volatile top-level response-item IDs generated by
each prompt-debug invocation, the random suffix of Codex's generated
`~/.codex/tmp/arg0/codex-arg0*` read grant (`arg0-linux/` from Codex 0.169),
the per-item `internal_chat_message_metadata_passthrough.create_time` stamp
that Codex 0.169 adds, and text blocks that begin with
`<skills_instructions>`. Role, other content, type and nested
fields remain part of the comparison contract. The Aegis-arm snapshot marker
accepts the snapshot path, the discovery path, and Codex 0.169's skill roots
table with `rN/aegis/...` short paths when `rN` maps to the discovery root.

Live attempts must not nest Codex's tool sandbox inside the audit-only outer
`bwrap`, because the outer namespace prevents the inner Linux sandbox from
starting. The trusted Codex provider client instead runs with an arm-private
home, workspace and temp directory, while one frozen Codex permission profile
is the canonical agent-tool boundary. That profile must allow reads and writes
only in the case workspace and private temp directory, deny benchmark, scorer,
peer-workspace and authentication reads, deny agent-tool network access, and be
enforced by Codex's native `bwrap`/seccomp backend. The Aegis arm receives a
read-only, distribution-shaped skill projection under its private
`~/.agents/skills`; the baseline arm receives the same profile with no Aegis
projection. Direct projections must use independent regular files rather than
symlinks or hard links: file write bits are removed, directories remain
parent-cleanup-safe, and the permission profile remains the agent write-denial
owner. The original distribution snapshot remains agent-invisible. Both arms
must pass the same zero-inference read/write/denied-read/denied-network probe
before provider inference. The frozen shell-environment policy must also prove that provider
proxy variables are absent from tool children even while the trusted client
uses the validated provider transport. The tool probe must invoke the same
frozen native Codex runtime as live attempts so descriptor hiding cannot pass
merely because a package launcher dropped the FD first.
Legacy Landlock, `danger-full-access`, sandbox bypass and dual-path fallbacks
are not compatibility paths. An attempt with a sandbox failure or no
machine-observed command/edit event is infrastructure-invalid and must never be
scored as an agent outcome.

### Provider tracks and model-agnostic edit observability

Custom provider tracks (enabled through `AEGIS_BENCHMARK_CODEX_CONFIG` /
`AEGIS_BENCHMARK_MODEL_CATALOG`) may opt into a frozen environment prompt note
with `AEGIS_AGENTIC_BENCHMARK_PROMPT_NO_GIT_NOTE=1`. Preparation checks only
that variable, not whether a provider config is set, and the private report
does not carry the note, so publication review must check the batch
`promptPolicy` instead of relying on sanitization. The note is appended to the
frozen prompt of every case for both arms at batch preparation, recorded in the
batch `promptPolicy`, and frozen by the batch digest. It states that the frozen
workspace-write profile keeps git metadata read-only and that file edits should
use the edit tool instead of shell redirection. It does not change the task
statement, scoring contract, sandbox profile, or arm isolation; provider-track
results remain model-specific and are not comparable to the published
`gpt-5.6-sol` snapshots. Provider tracks may also opt into
`AEGIS_AGENTIC_BENCHMARK_TRANSPORT_RETRY=1`, which records `transportRetry` in
the frozen batch and makes the wall-clock budget and paid-attempt ceiling the
binding limits instead of stopping the batch at the first paired-canary or
circuit-open transport failure. This exists because custom provider networks
can drop streams transiently; without it, one wave-1 transport failure aborts
the whole batch. For the same reason, `AEGIS_AGENTIC_BENCHMARK_RETRY_HEADROOM=1`
raises the provider-track paid-attempt ceiling to at least 64 and the
wall-clock budget to at least 7200s; the headroom acts as a floor, so a profile
whose frozen values are already larger keeps its own. Both values are
frozen into the batch digest and `verify_batch` compares them against the same
projection, so a provider track can absorb transient failures inside one batch
instead of ending partial.
Batch preparation rejects either retry opt-in when no provider config is set,
before creating the batch. Both opt-ins are recorded in the private report;
sanitization rejects a standard or extended snapshot with either enabled.
Provider-track outcomes are model-specific diagnostics and are not recorded in
this baseline unless a complete batch passes the same sanitization and
publication gate.

The Codex event reducer classifies machine-observed shell file writes
(`apply_patch` invocation, `>` / `>>` redirection to a workspace-relative path,
`sed -i`, and `tee`) as `edit` events in addition to the built-in edit-tool
events. This keeps the before-first-edit contract model-agnostic: hosts whose
models edit through shell commands instead of the built-in edit tool are scored
on the same observable evidence as models that use the edit tool directly.

### Executable identity, freezing, aggregation and publication

Batch preparation must freeze content identities for the resolved Codex
launcher, its packaged native runtime, the audit `bwrap`, and the permission
backend `bwrap` resolved from the direct client's frozen `PATH`, then re-check
those identities before execution or resume. Version strings alone are
descriptive metadata, not sufficient evidence that the audited sandbox
implementation is the one used by the live batch. Stored identities contain
only role, digest and size; host paths are not reportable benchmark evidence.

Artifact entry-count and aggregate-size enforcement uses sampled artifact
monitoring plus a terminal confidentiality scrub. A stable over-limit tree is
terminated when observed, but sampling does not guarantee detection of a
transient peak that is created and deleted between polls. The per-file
`RLIMIT_FSIZE` remains a hard kernel-enforced ceiling; the sampled aggregate
monitor and terminal scrub must not be described as hard historical peak
measurement.

Before the first held-out attempt, the matrix, selected profile, portfolio,
prompts, projects, outcome contracts, evaluated method-pack snapshot and run
policy must be frozen and hashed. Semantic changes invalidate the batch.
Infrastructure-invalid attempts remain in an immutable ledger and consume the
selected profile's 48- or 144-attempt ceiling, or the provider-track headroom
floor of 64 attempts.
An infrastructure-invalid ledger entry must retain exactly one fixed, public-safe
`errorType` from the scheduler-owned allowlist. The code identifies the failed
boundary, such as supervisor output/result handling, host execution/events,
scoring, executor failure or interrupted recovery; it must never contain raw
exceptions, stderr, model output, credentials, proxy values, local paths or
provider text. Unsupported or dynamically derived error types fail closed.

Held-out results aggregate by case. The extended profile must not treat its
three repetitions as three independent tasks. Percentage-point deltas and
confidence intervals must use a deterministic case-cluster method with its seed
recorded. Mixed within-case outcomes, non-discriminating arm results and scorer
unknowns require blinded review or remain explicitly unknown. For
non-discriminating arm results in a `standard-held-out` advisory snapshot, a
maintainer may explicitly accept a contributor's unblinded technical review
instead. Its public report must mark
the review `attested`, identify the method as `contributor-attested-unblinded`,
and disclose that maintainers did not independently inspect raw attempt
outputs. This exception does not count as arm-hidden or independent review,
and must not be used to claim an arm-sensitive causal advantage.

Resolved review flags do not rewrite frozen case outcomes. When an arm-hidden
technical review identifies conservative deterministic response matching, the
public projection must disclose that semantically acceptable paraphrases may
still count as failures. It must also distinguish that technical review from
independent human review. The frozen contract-pass metric remains the primary
reported value; review cannot relabel it after seeing held-out results.

Raw logs and workspaces stay under repo-local `.tmp/`. A README publication may
commit only a sanitized, path-independent advisory report plus a deterministic
SVG and exact table projection. The public snapshot must record the requested
model, requested reasoning effort and whether model identity was observable in
host events. When the host omits model identity, that absence must remain an
explicit limitation rather than being inferred from the request. The snapshot
must exclude credentials, absolute local paths, session identifiers, raw
reasoning, raw host logs and unpublished prompt content. A neutral or negative
valid result remains publishable; incomplete, contaminated or hand-selected
results do not.

Evidence produced under prior defective outcome or attribution semantics is
frozen diagnostic history and superseded for candidate scoring. It must never
be re-labeled, re-aggregated for candidate scoring, or published as repaired
evidence. The renderer's legacy path is verification-only: it may recompute a
projection solely to compare it with the committed artifact for an exact
allowlisted historical snapshot whose batch identity and canonical report hash
match.

`tests/helpers/render_agentic_benchmark.py` is the single public projection
owner. For current matrix-v7 reports, it must derive the accepted shape from
the frozen profile identifier, recompute every displayed score from the
complete 44-row standard or 132-row extended held-out result set, validate the
corresponding 33/22/44/48 or 33/22/132/144 design and case-cluster interval,
then produce a zero-based SVG and English/Chinese tables, including the frozen
model and reasoning effort, from the same sanitized JSON. The only legacy
exception is the three exact historical identities allowlisted in the
renderer: they retain the extended 30/20/120/132 contract for
verification-only rendering, and unknown or edited reports with that shape fail
closed. Standard reports must display the unsupported
`repeated-run-evidence` limitation. The repeated runner owns private execution
and aggregation only; it does not expose a second sanitizer or renderer path.
