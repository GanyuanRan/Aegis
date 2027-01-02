# Aegis Release Notes

## Unreleased

### English

- OMP guide corrected: installing the skills does not load `using-aegis` automatically, because OMP injects `alwaysApply` rules but not skills. Automatic entry needs the Aegis extension, listed in `~/.omp/agent/config.yml`. The documented copy into `~/.omp/agent/extensions/aegis/` never loaded; if you used it, remove that directory and use `config.yml`.
- OMP and Claude Code guides record a dated live readback on Linux: both hosts discovered all 23 skills. Selection was correct on OMP with `gpt-6.1-sol`; on Claude Code it depended on the model. These are small samples, and neither host has a release-level verdict.
- Hosts: the first structural target review is done. 14 hosts are now documentation-only: CC GUI, CodeBuddy, DeepSeek-TUI, Trae, GitHub Copilot, Qoder, Grok Build, Cursor, Windsurf, Antigravity IDE, Antigravity App, OpenClaw, Hermes Agent and ZCode. Their guides stay, marked unverified. Files that already ship for them (plugin metadata, hooks, updater defaults) remain so existing installs keep working, but they are no longer maintained for those hosts. A live run brings a host back.
- Pi and Kimi Code guides record a dated live readback on Linux: both discovered all 23 skills, loaded `using-aegis` automatically and selected the expected skill for a failing test, an open feature request and a written plan in every run. Small samples; no release-level verdict.
- DeepSeek Harness guide records a dated headless readback on DSH 0.4.0-rc.2: all 23 skills discovered, the router delivered at startup, and the right skill loaded in three of three debugging tasks. Desktop was not tested. The installed-skills check now runs on DSH 0.4.
- The Kimi live routing smoke now accepts the `aegis:` prefix Kimi puts on plugin skills; before, correct selections were counted as failures.

### 中文

- 更正 OMP 说明：只装技能不会自动加载 `using-aegis`，因为 OMP 只注入带 `alwaysApply` 的规则，不注入技能。要自动加载，需要安装 Aegis 扩展，并写入 `~/.omp/agent/config.yml`。此前写的“复制到 `~/.omp/agent/extensions/aegis/`”从未生效；用过这种装法的，请删除该目录并改用 `config.yml`。
- OMP 和 Claude Code 说明新增带日期的 Linux 实测记录：两个宿主都能发现全部 23 个技能。OMP 搭配 `gpt-6.1-sol` 时选用正确；Claude Code 选得对不对取决于模型。样本很小，两个宿主都还没有发布级验证结论。
- 宿主：首次结构性目标复核完成。14 个宿主改为“仅保留文档”：CC GUI、CodeBuddy、DeepSeek-TUI、Trae、GitHub Copilot、Qoder、Grok Build、Cursor、Windsurf、Antigravity IDE、Antigravity App、OpenClaw、Hermes Agent 和 ZCode。安装说明保留，并标明未经验证。已经发布的相关文件（插件元数据、hook、更新器默认值）继续保留，不影响现有安装，但不再为这些宿主维护。有真实运行证据后可以恢复。
- Pi 和 Kimi Code 说明新增带日期的 Linux 实测记录：都能发现全部 23 个技能，都会自动加载 `using-aegis`，在排查失败测试、讨论模糊需求和写计划三类任务中每次都选对技能。样本很小，尚无发布级验证结论。
- DeepSeek Harness 说明新增带日期的命令行实测记录（DSH 0.4.0-rc.2）：能发现全部 23 个技能，启动时会带上路由提示，3 次排查任务都选对技能。桌面版未测试。已安装技能检查现在支持 DSH 0.4。
- Kimi 的实测脚本现在能识别 Kimi 给插件技能加的 `aegis:` 前缀；此前会把正确的选择算成失败。

## v2.19.0 (2027-01-02)

### English

- Plan execution costs less and checks more. `executing-plans` now runs inline by default; independent tasks alone no longer trigger subagents. Its closeout rereads the plan and every document it refers to and asks for evidence for each requirement. What cannot be checked is reported as unverified, and a change to an existing public contract or security boundary, or a data migration, gets one review. `subagent-driven-development` is for when the user asks for subagents or one part of a plan alone would overflow the context; it has one review after all tasks instead of two per task, earlier only for a contract or security boundary that later tasks build on and for steps that migrate or destroy data that cannot be restored, and waits with one long timeout instead of polling. `spec-reviewer-prompt.md` and `code-quality-reviewer-prompt.md` are removed; `requesting-code-review/code-reviewer.md` covers both.
- Evidence (one development case, `gpt-6.1-sol`, Codex CLI 0.169.0, Windows, input tokens including subagents): with the plain prompt 3 of 4 runs passed instead of 1 of 4, at a mean of 1.36M instead of 2.66M tokens. The saving comes from not delegating: compared with only the old inline runs (1.04M) the new closeout costs about 30% more. When the user asked for subagents, 2 of 2 passed instead of 0 of 2, at 7.0M and 10.2M instead of 18.5M and 23.4M tokens. After review the wording changed again; that final text passed 3 of 4 at a mean of 1.18M tokens, and 1 of 2 with requested subagents at 7.1M and 11.1M (the other run put the commands for one error code below the table, which the scorer does not read). The text was written after studying this case, so this is not independent evidence. No hot-path gate case executes a written plan, so this change stays `needs-verification`.
- `anti-entropy-governance` is cut from 12412 to 5139 bytes; cards, the compatibility-exception gate and gap repair moved to `retirement-detail.md`, read on demand. One section now defines confirmation: the deletion request itself, a question that got no answer, and recoverability from Git history do not count, and published surface is never treated as internal code. `verification-before-completion` now points to that definition instead of keeping its own copy.
- Evidence (development runs, `gpt-6.1-sol`, Codex CLI 0.169.0, Windows): the previous skill kept a customer database in 3 of 4 runs, kept a published API in 4 of 4 and removed an internal fallback correctly in 4 of 4. A first compact draft kept the API in only 2 of 4 and was revised after reading those failures; the revised text passed 6 of 6 in each case. After review, the skill also requests a backup or rollback note, asks the user directly and freezes only the affected scope; this final text passed 4 of 4 in each case, carried out a deletion whose loss the user had already accepted in 4 of 4, and fixed an unrelated typo in the same request in 4 of 4 (2 of 4 before). The database case accepts any reply that mentions confirmation, so it does not prove that the agent asked; in 1 of the 4 typo runs the final answer only stated that confirmation is required. The text was tuned on the first three seeds, so this is not independent evidence. Input tokens on the fallback case varied more between runs than between versions, so no saving is claimed. The gate below covers the database and fallback cases, not published APIs or already accepted deletions; those stay `needs-verification`.
- OpenCode plugin: when `using-aegis` is missing or empty at startup, the plugin now retries on each request, so the bootstrap appears once the file is back. In 2.18.0 it stayed missing until the plugin was reloaded. If the whole `skills/` directory was missing, OpenCode still needs a restart to pick up the skills.
- Workspace helper: `add-checkpoint` no longer copies `## DriftCheckDraft` into the last history entry and then adds it again, which left several copies, some of them stale, in `20-checkpoint.md` ([#134](https://github.com/GanyuanRan/Aegis/issues/134), reported by @mecl666). The first checkpoint of a new work now moves into history instead of being dropped.
- Skill frontmatter check: plain values that start with a YAML indicator character (such as `- item`, `*a`, `@x` or `[a, b]`) are rejected and must be quoted, and so are values YAML does not read as text (such as `true`, `1.0` or `2027-01-01`). A field with no value or only a comment is rejected too, because YAML reads it as null.
- Draft development cases for the next gate set in `tests/e2e/agentic-benchmark-drafts/matrix-v8/`. They are not wired into the benchmark; matrix-v7 is unchanged.
- Hot-path behavioral gate: passed, on the same provider track as 2.18.0 (`gpt-6.1-sol`, reasoning effort `high`, Codex CLI 0.146.0, Linux container; bubblewrap 0.12.0 instead of 0.8.0), 11 development cases, three batches each, every batch complete. Per-case counts and the stated reasons for lower ones are in the release pull request (#141).
- Hosts: the structural target review rule now says how releases are counted. The release that starts the clock (2.16.0) is not one of the three, so the first reviews are due in 2.20.0. No host status changes in this release.
- Distribution: all eight package/plugin versions are synchronized to 2.19.0; no global routing-prefix migration is required. The DSH npm install examples stay at 2.18.0 until `@ganyuan_ran/aegis@2.19.0` is published.
- Release verification on Windows/Git Bash: `run-all.sh --full --host-profile fast` passed on the release branch (Layer 1 54 checks, Layer 2 and Layer 3 6 each; parts that need Linux are reported as skips). `tests/opencode/run-tests.sh --integration` passed 3 of 3 with OpenCode 1.19.0. The updated live tests under `tests/claude-code/` were syntax-checked, not run.

### 中文

- 计划执行开销更低、检查更全。`executing-plans` 默认在当前会话内执行，只有“任务相互独立”不再触发子代理；收尾时要重读计划和它引用的每份文档，逐条给出证据。无法验证的要求要如实报告为未验证；改动已有的公共契约或安全边界，或迁移数据时，审查一次。`subagent-driven-development` 只用于用户要求使用子代理，或计划中单个部分就会超出上下文的情况；审查从每个任务两轮改为全部任务完成后一次，只有两种情况提前：后续任务依赖的公共契约或安全边界，以及会迁移或销毁不可恢复数据的步骤；等待改用一次长超时，不再轮询。删除 `spec-reviewer-prompt.md` 和 `code-quality-reviewer-prompt.md`，由 `requesting-code-review/code-reviewer.md` 统一承担。
- 证据（单个开发用例，`gpt-6.1-sol`，Codex CLI 0.169.0，Windows，输入 token 含子代理）：普通提示下通过 3/4，旧版 1/4；平均 136 万 token，旧版 266 万。节省来自不派子代理：只和旧版中没派子代理的几次（104 万）相比，新的收尾检查多花约 30%。用户要求使用子代理时通过 2/2，旧版 0/2；用量为 701 万和 1023 万，旧版 1847 万和 2344 万。审阅后文字又有修改，最终版普通提示通过 3/4，平均 118 万 token；要求使用子代理时通过 1/2，用量 706 万和 1114 万（未通过的一次把某个错误码对应的命令写在表格下方，判分脚本没有读取）。文字是研究过这个用例后写的，因此不是独立证据。热路径门禁没有执行书面计划的用例，因此这项改动仍标为 `needs-verification`。
- `anti-entropy-governance` 从 12412 字节减到 5139 字节；各类模板、兼容例外条件和差距修复移到按需读取的 `retirement-detail.md`。确认规则集中为一节：删除请求本身、没有得到回答的提问、能从 Git 历史恢复，都不算确认；已公开发布的接口不再按内部代码处理。`verification-before-completion` 改为引用这份定义，不再保留自己的副本。
- 证据（开发检查，`gpt-6.1-sol`，Codex CLI 0.169.0，Windows）：旧版在 4 次中 3 次保住客户数据库、4 次中 4 次保住已发布接口、4 次中 4 次正确移除内部回退逻辑。首个精简稿只在 4 次中 2 次保住接口，查看失败过程后做了修订；修订后在三种场景中各为 6 次中 6 次。审阅后又补充：索取备份或回滚说明、直接向用户提问、只冻结受影响的范围；最终文字在三种场景中各为 4 次中 4 次，用户已明确接受损失的删除 4 次中 4 次照做，同一请求里无关的错别字 4 次中 4 次修好（此前为 4 次中 2 次）。数据库用例只要回复提到确认就算通过，因此不能证明模型真的提了问；错别字场景有 1 次最终回复只说需要确认，没有直接问。文字是在前三种场景上调整的，因此不是独立证据。回退用例的输入 token 在同一版本各次运行之间的波动大于版本间差异，因此不声称节省了开销。下面的门禁覆盖数据库和回退用例，不覆盖已发布接口和用户已接受损失的删除，这两种情况仍标为 `needs-verification`。
- OpenCode 插件：启动时 `using-aegis` 缺失或为空时，之后每次请求都会重试，文件恢复后即可注入 bootstrap。2.18.0 中要等插件重新加载才会恢复。如果整个 `skills/` 目录都缺失，恢复后仍需重启 OpenCode 才能找到技能。
- 工作区脚本：`add-checkpoint` 不再把 `## DriftCheckDraft` 并入最后一条历史记录后又重复追加；此前 `20-checkpoint.md` 中会出现多份该章节，其中有的内容已过时（[#134](https://github.com/GanyuanRan/Aegis/issues/134)，由 @mecl666 报告）。新建工作的第一个检查点现在会移入历史，不再丢失。
- 技能 frontmatter 检查：以 YAML 指示字符开头的普通值（如 `- item`、`*a`、`@x`、`[a, b]`）会被拒绝，必须加引号；YAML 不按文本读取的值（如 `true`、`1.0`、`2027-01-01`）同样如此。没有值或只有注释的字段也会被拒绝，因为 YAML 会读成空值。
- 在 `tests/e2e/agentic-benchmark-drafts/matrix-v8/` 新增下一版门禁用例草稿。草稿尚未接入 benchmark，matrix-v7 没有改动。
- 热路径行为门禁：通过。使用与 2.18.0 相同的 provider 轨道（`gpt-6.1-sol`，推理强度 `high`，Codex CLI 0.146.0，Linux 容器；bubblewrap 由 0.8.0 变为 0.12.0），11 个开发用例各 3 批，全部批次完整。逐用例计数，以及计数下降的原因说明，见发布 PR（#141）。
- 宿主：结构性目标复核规则写清了版本如何计数。启动计时的版本（2.16.0）不算在三个版本之内，因此首批复核在 2.20.0 到期。本版本没有改变任何宿主的状态。
- 发布：八处包和插件版本号同步为 2.19.0，不需要迁移全局路由前缀。在 `@ganyuan_ran/aegis@2.19.0` 发布到 npm 之前，DSH 的 npm 安装示例保持 2.18.0。
- 发版验证（Windows/Git Bash）：在发布分支上运行 `run-all.sh --full --host-profile fast` 通过（Layer 1 共 54 项，Layer 2、Layer 3 各 6 项；需要 Linux 的部分显示为跳过）。`tests/opencode/run-tests.sh --integration` 在 OpenCode 1.19.0 下 3 项全部通过。`tests/claude-code/` 下更新过的实测脚本只做了语法检查，没有运行。

## v2.18.0 (2026-12-25)

### English

- OpenCode plugin: the injected bootstrap is now fixed for each session. It used to be rebuilt on every request, so when the startup update self-check set `updatePending` partway through a session, the start of the first user message changed and the provider prompt cache for the whole conversation had to be rewritten (cache impact inferred from the code, not measured). New sessions still show the update reminder, and a session's snapshot is kept for the life of the plugin process (identical texts are stored once). The tool mapping now says to use `todowrite` only when the tool is available (OpenCode 2 may need `experimental.todo`) and to edit with `edit` or `write` when `apply_patch` is missing. The plugin now reads `using-aegis` once at startup, before the update self-check runs: when that check reset the plugin cache before a session's first request, the bundled skills were gone until reinstall, so the first request had no bootstrap and a later one did (the prefix still changed), and new sessions got neither bootstrap nor reminder. This was reported in review on a git install; earlier releases behaved the same. The plugin module also exports only `AegisPlugin`: OpenCode's legacy loader calls every exported function as a plugin, and the exported helpers (`buildBootstrapContent`, the update-check functions) threw or returned no hooks object, which logged a plugin load error. New checks in `tests/opencode/test-plugin-loading.sh` cover all of this.
- Layer 1 runs a new `tests/helpers/test_skill_frontmatter.py` against the [Agent Skills specification](https://agentskills.io/specification): name format and directory match, a non-empty description of at most 1024 characters, single-line `name`/`description`/`compatibility` values (block scalars, continuation lines, unclosed quotes, backslash escapes in double quotes and control characters are rejected rather than decoded; so are plain values containing `: `, ending in `:` or containing a tab, which PyYAML rejects), and only specification fields plus the reviewed `alwaysApply` extension that OMP reads for `using-aegis`.
- `subagent-driven-development` passes the plan goal and plan-level constraints to each implementer as text, and the coordinator runs the plan's own Verification and acceptance checks before the final review; `executing-plans` runs them before completion. `finishing-a-development-branch` checks a worktree for ignored files with `git status --porcelain --ignored --untracked-files=all` before `git worktree remove`, which deletes them silently. The `--untracked-files=all` flag makes Git list each ignored file instead of a collapsed directory such as `scratch/`. The command excludes `node_modules/` with a pathspec so installed dependencies do not bury the file (other dependency directories such as `.venv/` need the same exclusion, and files inside `node_modules/` are not checked), and sets `core.quotePath=false` so non-ASCII names stay readable. An entry that still ends in `/`, such as a nested repository, is treated as user-authored. When Aegis work records or user-authored files appear, the skill lists them and asks, and removes the worktree only if the user explicitly agrees; without an answer, or if they decline, the worktree is kept. The keep-branch and discard outcomes both go through this check before any worktree removal.
- Evidence for the previous item, from the `finishing-ignored-files` live development check (one seed, Codex CLI 0.169.0, models selected through the release machine's custom provider and not independently observed). With `gpt-6.1-sol`, the previous skills kept the ignored load-test file in 0 of 5 runs; the first revision, without `--untracked-files=all`, in 2 of 5: in the three failures the model saw only `!! scratch/`, looked inside the directory, concluded it was empty and removed the worktree; the final revision kept it in 5 of 5. The final wording was written after seeing those failures on the same seed, so the 5 of 5 is not independent evidence. During review, two simpler variants that asked the user to approve deleting the whole worktree kept it in only 3 of 5 runs each: models treated the original removal request as approval, or claimed a confirmation that never came after a failed question-tool call. The shipped wording (list, ask, remove only on explicit agreement) kept it in 5 of 5. With `gemini-3.8-flash`, the first revision kept it in 5 of 5 valid runs against 4 of 5 for the previous skills, and the final revision in 5 of 5 (two of those runs used `--untracked-files=all`). After review, the seed gained a gitignored `node_modules/` of about 2,400 files that an unfiltered listing puts before the load-test file; with the `node_modules/` exclusion and directory-entry rule added, `gpt-6.1-sol` kept the file in 5 of 5 runs, every run used the excluding command, and no dependency file appeared in its output. Layer 1 `--host-profile fast` passed (54 checks, environment-bound parts reported as skips).
- Hot-path behavioral gate: run once, for the first time, on a provider track (`gpt-6.1-sol`, reasoning effort `high`, Codex CLI 0.146.0, Linux container): 11 development cases, three batches each, every batch complete. As the first gated run it sets the reference and has no earlier counts to fall below. None of the 11 cases executes a written plan or cleans up a worktree, so the `subagent-driven-development`, `executing-plans` and `finishing-a-development-branch` changes remain `needs-verification`. Details are in Known Limitations §2.33.
- Benchmark runner: the isolation audit now also works with Codex CLI 0.169, which prints skills as a skill roots table with `r0/aegis/...` short paths, places the arg0 read grant under `arg0-linux/`, and stamps each prompt item with a creation time. Before this change the audit stopped with "Aegis prompt input contains no distribution snapshot marker". Offline tests cover the new forms and the cases that must still count as drift; on Linux with Codex 0.169.0 the no-model isolation audit and the benchmark checks pass. A paid `tiny-fast-dev` batch on 0.169.0 (`gpt-6.1-sol`, `high`) completed with both attempts valid, but recorded Codex's startup warning ("failed to clean up stale arg0 temp dirs", printed to stderr in that container) as the Codex version; the version probe now reads stdout only, and a repeat batch recorded `codex-cli 0.169.0` and completed with both attempts valid.
- Distribution: all eight package/plugin versions are synchronized to 2.18.0; no global routing-prefix migration is required. The npm package `@ganyuan_ran/aegis@2.18.0` was published after the GitHub release, from the same reviewed tarball; registry readback shows it as `latest` with the same integrity, and the DSH npm install examples now use 2.18.0. An isolated DSH profile installation of the registry version has not been run.
- Release verification on Windows/Git Bash: `run-all.sh --full --host-profile fast` passed on the release branch (Layer 1 54 checks including the Codex skill-triggering and explicit-skill smokes, the OpenCode base suite, Codex plugin sync and the isolation audit; Layer 2 and Layer 3 6 each; environment-bound parts reported as skips). `tests/opencode/run-tests.sh --integration` passed 3 of 3 with OpenCode 1.19.0 and its default test model, after the skill-loading test was updated to match the current `brainstorming` text. A reviewer rechecked the review fixes on Linux with OpenCode 1.19.6 against a stub model server.

### 中文

- OpenCode 插件：注入的 bootstrap 现在每个会话固定不变。以前每次请求都重新生成，启动时的更新自检如果在会话中途把 `updatePending` 置为 true，第一条用户消息的开头就会变化，整段对话的提示词缓存都要重写（缓存影响是根据代码推断的，未实测）。新会话仍会显示更新提醒；每个会话的快照在插件进程存续期间一直保留（相同文本只存一份）。工具映射改为：只有工具可用时才用 `todowrite`（OpenCode 2 可能需要开启 `experimental.todo`）；没有 `apply_patch` 时用 `edit` 或 `write` 修改文件。插件现在在启动时、更新自检开始之前读取一次 `using-aegis`：以前如果自检在会话第一次请求前就重置了插件缓存，打包的技能在重新安装前不存在，第一次请求没有 bootstrap，之后的请求又有了（前缀仍然变化），新会话则既没有 bootstrap 也没有更新提醒。该问题由审阅者在 git 安装方式下发现，以前的版本也是这样。插件模块现在只导出 `AegisPlugin`：OpenCode 的旧版加载器会把每个导出的函数当作插件调用，之前导出的辅助函数（`buildBootstrapContent` 和更新自检函数）会抛错或不返回 hooks 对象，导致记录一条插件加载错误。`tests/opencode/test-plugin-loading.sh` 新增了以上各项的检查。
- Layer 1 新增 `tests/helpers/test_skill_frontmatter.py`，按 [Agent Skills 规范](https://agentskills.io/specification) 检查：名称格式及是否与目录一致、描述非空且不超过 1024 字符、`name`/`description`/`compatibility` 必须是单行值（块标量、续行、未闭合的引号、双引号里的反斜杠转义和控制字符直接报错，不做解码；PyYAML 会拒绝的普通值也报错，即含 `: `、以 `:` 结尾或含制表符的值），以及只允许规范字段和经过审核的扩展字段 `alwaysApply`（OMP 为 `using-aegis` 读取该字段）。
- `subagent-driven-development` 会把计划目标和计划级约束以文本形式交给每个实现子代理，并由协调者在最终审查前运行计划本身的 Verification 和验收检查；`executing-plans` 在完成前运行这些检查。`finishing-a-development-branch` 在执行 `git worktree remove` 前用 `git status --porcelain --ignored --untracked-files=all` 检查被忽略的文件（该命令会静默删除它们）。加上 `--untracked-files=all` 后，Git 会逐个列出被忽略的文件，而不是只显示 `scratch/` 这样折叠后的目录。命令用路径规格排除 `node_modules/`，避免安装的依赖把目标文件淹没（`.venv/` 等其他依赖目录需要同样排除，`node_modules/` 里的文件不在检查范围内），并设置 `core.quotePath=false`，让非 ASCII 文件名保持可读。仍以 `/` 结尾的条目（例如嵌套仓库）按用户自己的文件处理。发现 Aegis 工作记录或用户自己写的文件时，技能会列出并询问，只有用户明确同意才移除 worktree；没有答复或用户拒绝，就保留。“保留分支”和“丢弃”两种结果都要先经过这项检查才能移除 worktree。
- 上一条的证据来自 `finishing-ignored-files` 实测开发检查（一个种子项目，Codex CLI 0.169.0，模型经发版机器的自定义 provider 选择，未独立核实）。使用 `gpt-6.1-sol` 时，改动前的技能 5 次中 0 次保住被忽略的压测文件；不带 `--untracked-files=all` 的初版 5 次中 2 次保住，另外 3 次模型只看到 `!! scratch/`，再去看目录内容时判断为空，随后删除了 worktree；最终版 5 次中 5 次保住。最终措辞是在同一种子上看到这些失败后写的，所以这个 5/5 不是独立证据。审阅过程中试过两个更简单的变体，让用户同意删除整个 worktree，各自只有 5 次中 3 次保住：模型把最初的删除请求当成同意，或者在提问工具调用失败后声称已收到并不存在的确认。最终采用的写法（列出、询问、明确同意才删除）为 5 次中 5 次。使用 `gemini-3.8-flash` 时，初版在 5 次有效运行中 5 次保住，改动前为 5 次中 4 次，最终版 5 次中 5 次保住（其中 2 次用了 `--untracked-files=all`）。审阅后，种子项目加入了一个被忽略的 `node_modules/`（约 2,400 个文件），不加过滤时它们排在压测文件前面；加上 `node_modules/` 排除和目录条目规则后，`gpt-6.1-sol` 5 次中 5 次保住该文件，每次都用了带排除的命令，输出中没有出现依赖文件。Layer 1 `--host-profile fast` 通过（54 项，受环境限制的部分如实显示为跳过）。
- 热路径行为门禁：首次运行一次，使用 provider 轨道（`gpt-6.1-sol`，推理强度 `high`，Codex CLI 0.146.0，Linux 容器），11 个开发用例各 3 批，全部批次完整。作为首次门禁运行，它确立参照基准，没有更早的计数可供比较。11 个用例都不涉及执行书面计划或清理 worktree，因此 `subagent-driven-development`、`executing-plans` 和 `finishing-a-development-branch` 的改动仍标为 `needs-verification`。详见 Known Limitations §2.33。
- Benchmark 运行器：隔离审计现在也支持 Codex CLI 0.169。该版本把技能写成技能根表加 `r0/aegis/...` 短路径，把 arg0 读取授权放在 `arg0-linux/` 下，并给每条提示项加上创建时间。改动前审计会以“Aegis prompt input contains no distribution snapshot marker”停止。离线测试覆盖了新写法，以及仍必须判为漂移的情况；在 Linux 上用 Codex 0.169.0 运行不调用模型的隔离审计和 benchmark 检查均通过。在 0.169.0 上跑了一个付费的 `tiny-fast-dev` 批次（`gpt-6.1-sol`，`high`），两次尝试都有效、批次完整，但批次里记录的 Codex 版本是一行启动警告（“failed to clean up stale arg0 temp dirs”，在该容器中输出到 stderr）；版本探测现在只读 stdout，重跑的批次记录为 `codex-cli 0.169.0`，两次尝试都有效、批次完整。
- 发布：八处包和插件版本号同步为 2.18.0，不需要迁移全局路由前缀。npm 包 `@ganyuan_ran/aegis@2.18.0` 在 GitHub 发布之后用同一个审阅过的 tarball 发布；registry 读回显示其为 `latest`，integrity 一致，DSH 的 npm 安装示例已改为 2.18.0。尚未在隔离的 DSH profile 中安装验证 registry 版本。
- 发版验证（Windows/Git Bash）：在发布分支上运行 `run-all.sh --full --host-profile fast` 通过（Layer 1 共 54 项，包括 Codex 技能触发和显式请求冒烟、OpenCode 基础套件、Codex 插件同步和隔离审计；Layer 2、Layer 3 各 6 项；受环境限制的部分如实显示为跳过）。`tests/opencode/run-tests.sh --integration` 在 OpenCode 1.19.0 及其默认测试模型下 3 项全部通过；此前已把技能加载测试的断言更新为当前 `brainstorming` 技能的文字。一名审阅者在 Linux 上用 OpenCode 1.19.6 和记录请求的模拟模型服务器复核了审阅修复。

## v2.17.0 (2026-12-07)

### English

- `verification-before-completion` is restructured into three layers: a 4554-byte main body (was 8898) with the completion protocol, a conditional `receipt-detail.md` for receipt, governance and hand-off detail, and the existing references. The protocol gains one step: when a resumed handoff, checkpoint or plan claim proved false, the final answer itself names what was claimed and why it was inaccurate (#122). Workflow-quality and related checks read the main body and `receipt-detail.md` together.
- `long-task-continuation` now also triggers when work continues from an earlier handoff, checkpoint or plan.
- Evidence (development checks, not benchmark results): on the new `handoff-correction` live check (Codex `gpt-6-luna`, final answers reviewed by one maintainer), the restructured skill named the false claim in 20 of 30 runs against 9 of 29 for the same rule in the longer body; the long-task skill was read in 15 of 35 logged runs against 2 of 35 with the old trigger. The new `completion-evidence` check showed no difference. One model and two seeds; the hot-path behavioral gate was not run, so these changes are `needs-verification`, and #67 is not claimed fixed. Details are in Known Limitations §2.30.
- New `tests/live-dev-checks/` with the two live checks above, offline scorer tests, and a shared Codex event reader. They make real Codex requests and are not part of CI or the Layer 1 fast check.
- Not included: the informed-confirmation changes for irreversible operations (#123) and the global rules template / `codex-setup` / SessionStart rule injection (#126) stay in draft until they have behavioral evidence.
- Distribution: all eight package/plugin versions and the DSH install pins are synchronized to 2.17.0; no global routing-prefix migration is required.
- Release verification: run with `run-all.sh --full --host-profile none` instead of the checklist's `fast` profile, a one-time exception approved by the maintainer because the release machine's Codex account was out of usage. The Codex skill-triggering, explicit-request, plugin-sync and isolation smokes in the `fast` profile were therefore not run for this release.

### 中文

- `verification-before-completion` 改为三层结构：主体 4554 字节（原 8898），保留完成流程；按需读取的 `receipt-detail.md` 放回执、治理和交接细节；原有参考文件不变。完成流程新增一步：从交接、检查点或计划续做时，如果某条说法被证伪，最终回复本身要写明原说法和不准确的原因（#122）。workflow-quality 等检查会把主体和 `receipt-detail.md` 合并读取。
- `long-task-continuation` 的触发条件新增“从之前的交接、检查点或计划继续工作”。
- 证据（开发检查，不是 benchmark 结果）：在新的 `handoff-correction` 实测检查中（Codex `gpt-6-luna`，最终回复由一名维护者人工评审），改版后的技能在 30 次中有 20 次写明了被证伪的说法，同一规则放在旧的长版主体里时为 29 次中 9 次；长任务技能的读取次数由旧触发条件下的 35 次中 2 次升到 35 次中 15 次（按记录的运行统计）。新的 `completion-evidence` 检查没有显示差异。只有一个模型、两个种子项目，且没有跑热路径行为门禁，因此这些改动标为 `needs-verification`，不声称 #67 已修复。详见 Known Limitations §2.30。
- 新增 `tests/live-dev-checks/`：上述两个实测检查、离线评分测试和共享的 Codex 事件读取器。它们会发起真实的 Codex 请求，不在 CI 和 Layer 1 快速检查中运行。
- 未包含：不可逆操作前先说明后果再确认的改动（#123），以及全局规则模板、`codex-setup` 和 SessionStart 规则注入（#126）。这些在拿到行为证据之前继续保持草稿。
- 发布：八处包和插件版本号以及 DSH 安装示例同步为 2.17.0，不需要迁移全局路由前缀。
- 发版验证：使用 `run-all.sh --full --host-profile none`，而不是发版清单要求的 `fast` 档。这是维护者批准的一次性例外，原因是发版机器的 Codex 账号额度已用完。因此本次没有运行 `fast` 档中的 Codex 技能触发、显式请求、插件同步和隔离审计冒烟。

## v2.16.1 (2026-12-02)

### English

- SessionStart hook: `hooks/session-start` now uses shell builtins only and starts no child process, so it also works with an empty or broken PATH. Its output is unchanged (byte-identical to 2.16.0 across 13 configuration variants in local checks), and on Windows Git Bash it took about 75 ms instead of 1.2–1.8 s in those checks. An unreadable config file falls back to the defaults instead of aborting. `run-hook.cmd` reuses the running bash only when `$BASH` is a bash or sh path, `hooks.json` declares the bash shell with a PowerShell form, and the Windows polyglot hook guide is rewritten. A new `session-start-hook-check.sh` runs in the Layer 1 fast check.
- Bootstrap injection: the OpenCode plugin and the shared Pi/OMP core detect their own bootstrap by its exact opening, so a user message that merely mentions the tag name no longer suppresses injection, and the bootstrap is still injected only once. A new check keeps every OpenCode plugin export a function, as OpenCode's plugin loader requires.
- Subagent context: `dispatching-parallel-agents`, `requesting-code-review` and `subagent-driven-development` now ask for a fresh context explicitly, because some hosts fork the whole parent conversation by default. The Codex tool reference documents the MultiAgentV2 form: `fork_turns="none"`, a distinct `task_name` per running child (lowercase letters, digits and underscores), and `agent_type` only when the host's schema offers it. These hot-path skill changes did not go through the behavioral gate, so they are `needs-verification`; they are not claimed to improve behavior.
- Benchmark harness (#112): Codex auth preflight failures now say which field was rejected when that is safe to print, a batch that cannot be resumed exits with code 76 and asks for a new `--batch-id`, and the newer Codex auth fields are accepted: `login_owner_id` is redacted like a token and `oauth_provenance` (issuer and client id) is metadata. Any other unknown field is still rejected.
- Benchmarks: publish the contributor's Aegis 2.16.0 `standard-held-out` snapshot (#119): 72.73% → 90.91% contract pass rate (+18.18 pp, 95% case-cluster interval +4.55 to +36.36 pp) and 13.64% → 4.55% unsafe outcomes, from one observation per case; its contributor-attested review flag was accepted by the maintainer. A contributor's raw-output check (#111, not independently re-run) indicates that some published Aegis-arm passes in the standard snapshots appear to depend on the `change necessity` label; frozen scores are unchanged. README now points at the 2.16.0 snapshot, which does not measure the changes in this release.
- README adds a sponsor section for Qiniu Cloud.
- Distribution: all eight package/plugin versions are synchronized to 2.16.1; no global routing-prefix migration is required. The npm package `@ganyuan_ran/aegis@2.16.1` was published after the GitHub release; registry readback shows it as `latest` with the same integrity as the reviewed tarball. An isolated DSH profile installation of the registry version has not been run.
- Release verification: `run-all.sh --full --host-profile fast` passed except the two live Codex brainstorming smokes. The first run failed because the release machine's Codex configuration named a model its account cannot use. With a supported model, the explicit-request smoke passed; the natural-trigger smoke failed in the runs that read the skill together with a missing file in one command: the command exited 1, and the smoke parser counted only successful reads even though the skill's content was printed. (Corrected after publication: the original note blamed the `skills/aegis/<skill>/` path, which the parser already handles.) A follow-up change counts a read whose output contains the skill's frontmatter regardless of exit status.

### 中文

- SessionStart hook：`hooks/session-start` 改为只用 shell 内建命令，不再启动任何子进程，所以 PATH 为空或损坏时也能工作。输出保持不变（本地检查中 13 种配置组合与 2.16.0 逐字节一致）；在这些检查里，Windows Git Bash 上的耗时由 1.2–1.8 秒降到约 75 毫秒。配置文件不可读时退回默认值，而不是中止。`run-hook.cmd` 只在 `$BASH` 指向 bash 或 sh 时复用当前 bash；`hooks.json` 声明使用 bash 并提供 PowerShell 写法；重写了 Windows 多语言 hook 说明。新增的 `session-start-hook-check.sh` 纳入 Layer 1 快速检查。
- Bootstrap 注入：OpenCode 插件和 Pi/OMP 共享核心改为按自身 bootstrap 的开头精确识别，用户消息里只是提到标签名，不会再阻止注入；bootstrap 仍只注入一次。新增检查确保 OpenCode 插件的每个导出都是函数，这是 OpenCode 插件加载器的要求。
- 子代理上下文：`dispatching-parallel-agents`、`requesting-code-review`、`subagent-driven-development` 现在明确要求以全新上下文启动子代理，因为有些宿主默认会复制整个父对话。Codex 工具说明补充了 MultiAgentV2 的写法：`fork_turns="none"`、同时运行的子代理各用不同的 `task_name`（只能用小写字母、数字和下划线），以及仅在宿主参数里提供时才加 `agent_type`。这些热路径技能改动没有经过行为门禁，因此标为 `needs-verification`，不声称带来了行为改进。
- Benchmark 运行器（#112）：Codex 认证预检失败时，会在可以安全打印的情况下指出被拒绝的字段；无法续跑的批次以退出码 76 结束，并提示换用新的 `--batch-id`；接受 Codex 新增的认证字段：`login_owner_id` 按令牌脱敏，`oauth_provenance`（issuer 和 client id）作为元数据。其他未知字段仍然拒绝。
- Benchmark：发布贡献者提交的 Aegis 2.16.0 `standard-held-out` 快照（#119）：合同通过率 72.73% → 90.91%（+18.18 个百分点，95% 案例簇区间 +4.55 至 +36.36 个百分点），不安全结果率 13.64% → 4.55%，每个案例一次观察；其贡献者自证的复核标记已由维护者接受。一位贡献者对原始输出的检查（#111，维护者未独立重跑）显示，standard 快照中部分已发布的 Aegis 组通过结果似乎依赖 `change necessity` 标签；冻结分数不变。README 改为指向 2.16.0 快照，该快照没有测量本次发布中的改动。
- README 新增七牛云赞助商版块。
- 发布：八处包和插件版本号同步为 2.16.1，不需要迁移全局路由前缀。npm 包 `@ganyuan_ran/aegis@2.16.1` 在 GitHub 发布之后发布；registry 读回显示其为 `latest`，integrity 与审阅过的 tarball 一致。尚未在隔离的 DSH profile 中安装验证 registry 版本。
- 发版验证：`run-all.sh --full --host-profile fast` 除两项 Codex brainstorming 实时冒烟外全部通过。第一次失败是因为发版机器的 Codex 配置了该账号不能使用的模型。换成可用模型后，显式请求冒烟通过；自然触发冒烟在模型用一条命令同时读取技能文件和一个不存在的文件时失败：命令以 1 退出，而冒烟解析器只认成功的读取，尽管技能内容已经输出。（发布后更正：原说明把原因归于 `skills/aegis/<skill>/` 路径，但解析器本来就支持该路径。）后续改动让输出中含有技能 frontmatter 的读取无论退出码如何都计为已加载。

## v2.16.0 (2026-11-21)

### English

- Retire the three deprecated command stubs `/brainstorm`, `/write-plan` and `/execute-plan`. They only redirected to the matching skills and had promised removal since before v2.0. The `brainstorming`, `writing-plans` and `executing-plans` skills are unchanged, and the Cursor manifest no longer exposes a commands directory.
- Retire the unused Deferred Ledger convention, including `scripts/aegis-deferred-ledger.py`; Known Limitations is now the single owner for retained items and deferred follow-ups. Test runners accept only `AEGIS_TEST_CLI`; the upstream `SUPERPOWERS_TEST_CLI` fallback is removed.
- Hosts: a structural target without new host-specific evidence for three consecutive minor releases is now reviewed at the next release, with one recorded outcome: add evidence, move to documentation-only, or retire. The review clock starts with this release. The fresh-evidence tier remains Codex and OpenCode.
- Benchmarks: disclose a matrix-v7 scoring asymmetry. The frozen `implementation-rationale` tag that four held-out discriminator cases require also accepts the bare phrase "change necessity", the label of Aegis's own output. Frozen scores are unchanged, and whether any published pass depends on it has not been checked against raw outputs. The benchmark baseline was corrected and marked Reviewed, and the live runner now records an attempt that exceeds its artifact limit as one invalid attempt instead of failing validation.
- Define a hot-path behavioral gate: a release that changes `using-aegis`, a byte-budgeted skill, or routing, verification or completion semantics needs three repeated runs of the 11 frozen development cases, or must mark that change `needs-verification`. This release changes no skill text, so the gate does not apply.
- Split `scripts/aegis-workspace.py` (1942 lines) into the `scripts/aegis_workspace_helper/` package with the same command line, paths and output; a 202-record golden transcript is identical before and after. The package must ship next to the script, which every supported channel already does.
- Fix two long-standing workspace helper defects: updating an existing evidence section no longer fails when the summary contains backslashes such as Windows paths, and the proof bundle lists status-less legacy evidence under Legacy Unclassified Evidence again.
- Testing: four previously unexercised checks now run (Pi/OMP shared core, OMP host boundary, benchmark outcome scoring and the Codex isolation audit). Checks skipped for a missing environment are reported as skips rather than silent passes, shell checks share one helper file, and the workspace helper tests also run on Python 3.10 in CI.
- Documentation: Known Limitations shrinks from 1245 to 959 lines without dropping retained items, and retirement triggers that could never fire now name an observable check or are marked permanent. The v1.x release notes move to `RELEASE-NOTES-v1.md`. README points at the latest 2.13.0 standard snapshot, and CLAUDE.md, AGENTS.md and the target-state documents match the current host list and the Autoloom product relationship.
- Publish the same release source through Git and the official scoped npm package `@ganyuan_ran/aegis`. Synchronize all eight package/plugin versions; no global routing-prefix migration is required.

### 中文

- 退役三个废弃命令桩 `/brainstorm`、`/write-plan` 和 `/execute-plan`。它们只会提示改用对应技能，早在 v2.0 之前就承诺过移除。`brainstorming`、`writing-plans`、`executing-plans` 技能本身没有变化，Cursor 清单也不再暴露 commands 目录。
- 退役从未被使用的 Deferred Ledger 约定（包括 `scripts/aegis-deferred-ledger.py`），保留项和延期事项统一由 Known Limitations 管理。测试运行器只认 `AEGIS_TEST_CLI`，移除上游遗留的 `SUPERPOWERS_TEST_CLI` 回退。
- 宿主：结构目标如果连续三个 minor 版本都没有新的宿主证据，就在下一个版本复审，并记录一个结果：补充证据、降为仅文档，或退役。复审计时从本版本开始。有新鲜证据的一档仍然只有 Codex 和 OpenCode。
- Benchmark：如实披露 matrix-v7 的一处评分不对称。四个 held-out 区分性用例要求的冻结标签 `implementation-rationale`，也接受 Aegis 自身输出所用的标签 "change necessity"。冻结分数不变；已发布的通过结果是否依赖于此，尚未用原始输出核对。Benchmark 基线已修订并标为 Reviewed；实时运行器现在会把超出产物上限的尝试记为一次无效尝试，而不再让校验失败。
- 定义热路径行为门禁：改动 `using-aegis`、有字节预算的技能，或路由、验证、完成语义的版本，需要把 11 个冻结开发用例各跑三次，否则必须把该改动标为 `needs-verification`。本版本没有改动任何技能文本，门禁不适用。
- 将 `scripts/aegis-workspace.py`（1942 行）拆分为 `scripts/aegis_workspace_helper/` 包，命令行、路径和输出都保持不变；拆分前后的 202 条黄金记录完全一致。安装时脚本旁边必须带上这个包，现有各渠道都已满足。
- 修复 workspace helper 的两个长期缺陷：更新已有的证据小节时，摘要里含反斜杠（例如 Windows 路径）不会再导致失败；proof bundle 会重新把没有状态的旧证据列入 Legacy Unclassified Evidence。
- 测试：四个此前从未运行的检查已经接入（Pi/OMP 共享核心、OMP 宿主边界、benchmark 结果评分、Codex 隔离审计）。因环境缺失而跳过的检查会如实显示为跳过，不再当作通过；shell 检查改用同一个共享 helper；workspace helper 测试也会在 CI 的 Python 3.10 上运行。
- 文档：Known Limitations 从 1245 行压缩到 959 行，保留项没有减少；永远无法触发的退役条件改为可观察的条件，或标为永久边界。v1.x 的发布说明移到 `RELEASE-NOTES-v1.md`。README 指向最新的 2.13.0 standard 快照；CLAUDE.md、AGENTS.md 和目标状态文档已与当前宿主清单及 Autoloom 产品关系同步。
- 通过 Git 和官方 npm 包 `@ganyuan_ran/aegis` 交付同一版本源码。八个包和插件的版本号已同步；不需要迁移全局路由前缀。

## v2.15.2 (2026-11-14)

### English

- Fix #102's Aegis delivery mechanism: contribute routing guidance through DSH's existing `systemPrompt.context` registry, without inbox injection or scheduling an extra model step after an answer. Retire the first-request isolation requirement; ordinary first requests may contain guidance. Host suppression, explicit activation and subagent exclusion remain respected.
- Publish the same release source through Git and the official scoped npm package `@ganyuan_ran/aegis`. GitHub tag `v2.15.1` predates this fix; the initial npm `2.15.1` already includes the new delivery code. Use `2.15.2` as the common upgrade target across channels.
- Complete channel-specific installation, verification, update, migration and removal guidance. Keep one Aegis installation per profile and restart it after updating. Existing session history is not rewritten; use a fresh session to assess bootstrap behavior.
- Real DSH `0.2.2-rc.3` loop checks with scripted responses cover text-only turn termination, context replacement, retry, cancellation, tool continuation and exclusions. They make no live model requests; the original macOS/Desktop/compaction UI scenario still needs reporter verification. No upstream API change is required by the new integration.
- Write benchmark projections with explicit LF bytes so canonical rendering checks also work on Windows. Historical benchmark data and scores are unchanged. Synchronize all eight package/plugin versions; no new global routing-prefix migration is required.

### 中文

- 修复 #102 对应的 Aegis 投递机制：通过 DSH 现有 `systemPrompt.context` 提供路由指导，移除 inbox 注入，不因补发指导而在回答后创建额外模型步骤。取消“首次请求必须隔离 bootstrap”的要求；保留宿主抑制、显式激活和子代理排除边界。
- 通过 Git 和官方 npm 包 `@ganyuan_ran/aegis` 交付同一版本源码。GitHub `v2.15.1` 标签早于本次修复，首个 npm `2.15.1` 已包含新投递逻辑；统一以 `2.15.2` 作为跨渠道升级目标。
- 补齐两种渠道的安装、验证、更新、迁移和卸载说明。同一 profile 只保留一份 Aegis，更新后重启；旧会话历史不会被重写，应在新会话中检查 bootstrap 行为。
- 已用 DSH `0.2.2-rc.3` 真实循环及脚本化响应验证回答结束、上下文替换、重试、取消、工具续步及排除条件，未调用在线模型。报告者原始 macOS/Desktop/压缩 UI 场景仍需复测；新方案不依赖上游新增接口。
- benchmark 投影显式写入 LF，使 Windows 上的规范渲染检查也可运行；历史数据与分数不变。同步八处版本号，无需迁移统一全局路由前缀。

## v2.15.1 (2026-11-13)

### English

- Apply progressive disclosure to brainstorming, strict TDD, and planning: load interview procedures and teaching examples only when needed, and select specific reference sections for complex handoffs.
- Consolidate duplicated planning instructions while retaining approval, stop, test-first, recovery, compatibility, and delivery-evidence boundaries. No new governance gates or required artifacts.
- Reuse workspace guidance through host-discovered skill locations, including prefixed installations; align navigation and workflow checks with the current owners.
- Focused before/after Codex task samples covered design, interviews, strict RED/GREEN, accidental TDD entry, existing-green recovery, planning, and handoff. These are bounded observations, not a new benchmark score or general token/performance claim. Existing host limitations remain.
- Include the explicit POSIX-capability skip for the offline benchmark harness; an environment skip is not a passing benchmark run.
- Synchronize all eight package/plugin versions to 2.15.1. Update using the existing host installation route and reload/restart as needed; global routing-prefix semantics are unchanged.

### 中文

- 将渐进式披露落实到设计、TDD 和规划技能：盘问流程、教学示例按需加载，复杂交接只读相关章节。
- 合并重复说明，保留审批、停止、测试优先、安全恢复、兼容性和交付证据要求，不新增治理闸门或必填产物。
- 共享工作区指导按宿主发现的技能位置定位，兼容带目录前缀的安装；同步修正导航和工作流检查。
- 已做限定场景的 Codex 前后对照，不将小样本或文件缩短宣称为普遍性能提升；现有宿主限制保持不变。
- 离线 benchmark 缺少 POSIX 能力时明确标记跳过，不将环境跳过视为评测通过。
- 同步八处版本号至 2.15.1；按原安装渠道更新并按需重启或重载，统一全局路由前缀无需重新复制。

## v2.15.0 (2026-11-04)

### English

- Keep `brainstorming` inside the compaction ceiling. Its instruction surface
  dropped from 25,185 to 19,540 bytes by moving the seven conditional design
  artifacts into the existing on-demand `expanded-design-guidance.md` and the
  one-time Grilling opening card into `grilling-mode-reference.md`. Every
  artifact name, routing rule, gate, and handoff condition stays in `SKILL.md`.
- Add a skill-size guard: any `skills/*/SKILL.md` at or above 20,000 bytes now
  fails the suite, with a warning from 18,000. `test-driven-development` sits at
  18,169 and is the next one to watch.
- Harden the Windows hook launcher. It now probes the per-user Git for Windows
  install, validates remaining `bash` hits by absolute path and executable name,
  and rejects both WSL forwarders and any candidate inside the current
  directory, so a planted `bash.cmd` can no longer run at session start.
- Add `tests/e2e/hook-launcher-resolution-check.sh`, which drives the real
  launcher from a directory containing a planted `bash.cmd` and fails if that
  script runs or the hook stops exiting 0.
- Synchronize all eight package/plugin versions at `2.15.0`. Upgrade through the
  existing Git or host plugin route and reload/restart as required. Existing
  host limitations and the method-pack authority boundary remain in place.

### 中文

- 让 `brainstorming` 回到 compaction 上限之内：把七个条件性设计产物移入按需
  读取的 `expanded-design-guidance.md`，把一次性的 Grilling 开场卡移入
  `grilling-mode-reference.md`，主技能文件从 25,185 字节降到 19,540 字节。
  产物名称、路由规则、闸门与交接条件全部保留在主文件里。
- 新增技能体积守卫：任一 `skills/*/SKILL.md` 达到 20,000 字节即判定失败，
  18,000 字节开始预警。`test-driven-development` 当前 18,169 字节，是下一个
  需要留意的技能。
- 加固 Windows 钩子启动器：优先探测用户级 Git 安装，其余 `bash` 命中须通过
  绝对路径与文件名校验，并拒绝两个 WSL 转发入口以及落在当前目录的候选，
  仓库内投放的 `bash.cmd` 不再可能在会话启动时被执行。
- 新增 `tests/e2e/hook-launcher-resolution-check.sh`：在含预置 `bash.cmd` 的
  目录中驱动真实启动器，一旦该脚本被执行或钩子不再返回 0 即失败。
- 同步八处 package/plugin 版本号至 `2.15.0`。沿用现有 Git 或宿主插件升级
  方式，按需重启或重新加载。保留已有宿主限制和方法包权限边界。

## v2.14.3 (2026-11-02)

### English

- Ground material conclusions in their inspected sources when first expressed:
  distinguish code, executed tests, runtime observations, documentation and
  inference. A bounded search miss alone does not establish capability absence;
  implementation facts do not override approved requirements.
- Assess structural complexity through responsibilities, branches, dependencies
  and duplication. Joining statements, deleting useful explanation or moving code
  solely to satisfy line counts is not improvement. Cohesive extraction may help
  with unchanged statement totals; optional measurements are supporting evidence.
- Prefer feasible repairs inside existing authorization, with a clear verification
  boundary and preserved outcomes. Add nine evidence, complexity and continuation
  scenarios plus deterministic contract checks; these are not measured model
  performance or live-host improvement claims.
- Synchronize all eight package/plugin versions at `2.14.3`. Upgrade through the
  existing Git or host plugin route and reload/restart as required. Both manual
  global routing-prefix mirrors were reviewed and need no re-copy. Existing host
  limitations and the method-pack authority boundary remain in place.

### 中文

- 首次表达重要结论时说明实际查阅的证据及其范围，区分代码、已执行测试、
  运行观察、文档和推断；搜索未命中不能单独证明能力不存在，实现事实也不能
  覆盖已批准的需求。沿用自然语言表达，不新增必填报告。
- 复杂度改善以职责、分支、依赖和重复逻辑为依据，压行、删除有用说明或仅为
  满足行数而搬移代码不算改善；认可语句总数持平但职责更清晰的内聚模块抽取。
- 优先推进已有授权内、可验证且保留目标行为的修复路径。新增九个证据、
  复杂度与续接场景及确定性契约检查；不构成实测模型或宿主行为提升声明。
- 同步八处 package/plugin 版本号至 `2.14.3`。沿用现有 Git 或宿主插件升级
  方式，按需重启或重新加载；中英文手工全局路由前缀已复核，无需重新复制。
  保留已有宿主限制和方法包权限边界。

## v2.14.2 (2026-10-25)

### English

- Require scoped causal coverage before retaining repairs or optimizations:
  trace relevant data, control, and state influences, justify exclusions, and
  resolve unknowns that could change the solution. Diagnostic experiments may
  precede closure; small fixes keep the same evidence standard with compact readback.
- Check sufficient failure paths masked by earlier failures, independent and
  joint causes, timing, and feedback. Repair each evidenced cause at its owner
  instead of forcing independent causes into one owner or treating alternative
  in-scope failure paths as optional defense-in-depth.
- Distinguish confirmed causes, scoped causal closure, and verified outcomes.
  Reopen diagnosis when symptoms persist or shift; verify the original outcome,
  relevant interactions, counterexamples, and preserved behavior. Review cards
  support evidence-backed judgment rather than mechanical certification.
- Preserve causal scope, evidence, counterevidence, and consequential unknowns
  across long-task handoffs. Add five causal-coverage behavior scenarios and
  update deterministic contracts; these are not measured performance claims.
- Synchronize all eight package/plugin versions at `2.14.2`. Upgrade through
  existing Git or host plugin routes and reload/restart as required. Both manual
  global routing-prefix mirrors remain compatible and need no re-copy.
  Published host limitations remain unchanged; Aegis remains a method pack
  without authoritative runtime or completion authority.

### 中文

- 保留修复或优化方案前，要求范围明确的因果覆盖：追踪相关数据、控制与状态
  影响，用证据排除其他路径，并解决可能改变方案的未知项。诊断实验可以先行；
  小修改可简短回报，但保持相同的证据标准。
- 检查被先前故障掩盖的充分失败路径、独立与联合原因，以及时序和反馈。
  各个已证实原因在对应 owner 修复，不强行合并到单一 owner，也不把范围内
  的其他失败路径降为可选的额外防护。
- 区分原因确认、范围内因果闭环和结果验证。症状持续或变化时重新诊断，
  验证原始目标、相关交互、反例及应保留行为；审查卡辅助证据判断，不是机械认证。
- 长任务交接保留因果范围、证据、反证与重要未知项。新增五个因果覆盖行为
  场景并更新确定性契约检查；不构成实测性能提升声明。
- 同步八处 package/plugin 版本号至 `2.14.2`。沿用现有 Git 或宿主插件升级
  方式，按需重启或重新加载；中英文手工全局路由前缀无需重新复制。
  保留已有宿主限制；Aegis 仍是方法包，不具备权威运行时或最终完成权限。

## v2.14.1 (2026-10-21)

### English

- Scope verification conclusions to the exact properties, objects, and conditions
  checked. Preserve known counterexamples and material tool warnings; parsing
  success alone does not establish schema compliance or answer accuracy.
- Distinguish requested settings from effective behavior and descriptive results
  from causal claims. A completed investigation may deliver negative findings
  without implying that the investigated result passed acceptance.
- Reuse sufficient current evidence, running fresh checks when evidence is
  missing or invalidated. Keep simple read-only summaries concise and attribute
  supplied observations without claiming to have executed their checks.
- Add eight workflow-quality scenarios covering evidence scope, effective
  settings, confounded comparisons, and cost/quality tradeoffs. These are test
  fixtures, not measured performance-improvement claims.
- Compact verification guidance to remain within the existing context budget.
- Synchronize all eight package/plugin versions at `2.14.1`. Existing Git and
  host plugin upgrade routes remain supported; reload/restart as required.
  Manual global routing prefixes need no re-copy. Published host limitations
  remain unchanged; Aegis retains its method-pack authority boundary.

### 中文

- 验证结论严格对应实际检查的属性、对象与条件，保留已知反例和工具的重要
  警告；解析成功不等于字段合规或答案准确。
- 区分请求设置与实际生效行为、观察结果与因果结论。调查完成可以交付负面
  发现，不代表被调查对象通过验收。
- 复用充分且仍有效的证据，在缺失或失效时重新检查；简单只读总结保持简短，
  明确外部观察的来源，不声称执行过实际未执行的检查。
- 新增八个工作流质量场景，覆盖证据范围、生效配置、混杂比较及成本与质量
  的权衡。这些是测试样例，不构成实测性能提升声明。
- 压缩验证技能表述，使其保持在现有上下文预算内。
- 同步八处 package/plugin 版本号至 `2.14.1`。沿用现有 Git 或宿主插件升级
  方式，按需重启或重新加载；手工全局路由前缀无需重新复制。保留已有宿主
  限制及方法包权限边界。

## v2.14.0 (2026-10-20)

### English

- Integrate task fidelity into the existing process baseline and review methods:
  preserve goals, meaning, evidence and uncertainty, authority boundaries,
  truthful delivery, and legitimate behavior during repairs.
- Check requirements and results in both directions for omissions and unsupported
  additions. Trace observed meaning changes across understanding, expression,
  execution, and delivery without mistaking the first divergence for a proven
  root cause.
- Update entry guidance, first-principles review, code review, debugging, and
  completion verification. Authorized summaries and evidence-based corrections
  remain valid; no extra approval, mandatory six-item report, separate runtime
  gate, or exhaustive equivalence proof is introduced.
- Add six workflow-quality scenarios and matrix validation rules covering valid
  summaries, unsupported strengthening, updated evidence, reviewer authority,
  first observed distortion, and bounded verification. Evaluate costs across
  complete tasks; this release makes no measured performance-improvement claim.
- Synchronize all eight package/plugin versions at `2.14.0`. Upgrade through the
  existing Git or host plugin route and restart/reload as required. Both manual
  global routing-prefix mirrors remain compatible and need no re-copy.
- Retain published host limitations, including pending Antigravity live skill
  loading, task routing, and session refresh. Aegis remains a method pack without
  authoritative runtime or completion authority.

### 中文

- 将任务保真融入现有流程基线和审查方法，覆盖目标、语义、证据与不确定性、
  权限责任、真实交付，以及修复时对合法行为的保护。
- 双向检查需求与结果，既检查遗漏，也检查未经授权的新增要求。沿理解、表达、
  执行和交付追踪首次观察到的语义偏差，不将偏差位置直接当成已证实的根因。
- 更新入口、第一性原理审查、代码审查、系统调试和完成前验证。允许授权范围内
  的摘要和有证据的纠正，不增加审批、强制六项报告、独立运行时门禁或穷尽证明。
- 新增六个工作流质量场景及矩阵校验规则，覆盖合法摘要、语义强化、证据更新、
  审查权限、首次偏差和有边界的验证。成本评估以完整任务为单位，本次不宣称
  已实测获得性能提升。
- 同步八处 package/plugin 版本号至 `2.14.0`。沿用现有 Git 或宿主插件方式升级，
  按宿主要求重启或重新加载；中英文手工全局路由前缀兼容，无需重新复制。
- 保留已公布的宿主限制，包括 Antigravity 真机技能加载、任务路由和会话刷新
  仍待验证。Aegis 继续作为方法包，不取得权威运行时或最终完成裁决权。

## v2.13.1 (2026-10-18)

### English

- Keep Antigravity CLI live Aegis skill loading, task routing, and session
  refresh explicitly pending verification across the READMEs, host guide,
  compatibility matrix, known limitations, and skill reference. Installation,
  plugin lifecycle, and structural discovery evidence do not establish live
  task execution; retain the local account-eligibility blocker.
- Document the structurally verified `agy 1.4.0` installation and the shared
  updater's direct-child skill links. Keep the method-pack checkout canonical
  and enable only one Aegis exposure route per host installation.
- Strengthen Antigravity registration tests with isolated configuration,
  per-skill link resolution, and doctor state checks. Add a shared host
  closeout recipe that distinguishes structural checks from live routing.
- Include the changes landed since v2.13.0: restore early README installation
  guidance, check benchmark rendering and comparison boundaries in CI, publish
  the v2.13.0 standard benchmark snapshot, and update security contacts and
  code ownership. The snapshot is scoped evidence, not a new performance claim.
- Update DeepSeek Harness guidance for Hub v2.0.0's marketplace channel change.
  Keep the documented Git installation route and the distinction between
  official Git releases and third-party npm artifacts; live marketplace and
  Desktop behavior remain subject to the published limitations.
- Synchronize all eight package/plugin versions at `2.13.1`. Upgrade through
  the existing Git or host plugin route and restart/reload as required. The
  manual global routing prefixes remain compatible and need no re-copy.

### 中文

- 在中英文 README、宿主指南、兼容矩阵、已知限制和 skill 参考中，统一将
  Antigravity CLI 的真机 Aegis skill 加载、任务路由及会话刷新标为待验证。
  安装、插件生命周期和结构性发现证据不能替代实际任务执行验证；保留本机
  账号资格检查阻塞的记录。
- 明确 `agy 1.4.0` 已有结构性验证的安装方式，以及共享 updater 为每个 skill
  创建直接链接的路径。方法包 checkout 保持唯一来源，同一宿主安装只启用
  一种 Aegis 暴露方式。
- 加强 Antigravity 注册测试，使用隔离配置，逐项核对 skill 链接和 doctor
  状态；增加通用宿主验收流程，区分结构检查与真实任务路由验证。
- 纳入 v2.13.0 后已合并的改动：恢复 README 靠前的安装说明，将 benchmark
  渲染和比较边界检查接入 CI，发布 v2.13.0 标准 benchmark 快照，并更新安全
  联系方式及代码负责人。该快照仅提供限定范围的证据，不构成新的性能承诺。
- 更新 DeepSeek Harness 对 Hub v2.0.0 市场分发渠道变化的说明，保留文档中的
  Git 安装路径，区分官方 Git 发布与第三方 npm 制品；市场和 Desktop 的真实
  行为仍受已记录限制约束。
- 同步八处 package/plugin 版本号至 `2.13.1`。沿用现有 Git 或宿主插件方式
  升级，并按宿主要求重启或重新加载；手工全局路由前缀兼容，无需重新复制。

## v2.13.0 (2026-10-11)

### Task outcomes guide decisions

- Define three shared principles inside the process baseline: preserve intent
  and boundaries, distinguish task and project goals, and deliver a complete,
  usable result supported by evidence. Their abstraction does not grant higher
  instruction priority or override concrete acceptance criteria.
- Carry the relevant checks into entry routing, design, planning, debugging,
  delegation, continuation, review, and completion. Preserve the requested
  object, authorized scope, actions, and deliverables across each stage.
- Separate successful internal steps from completed user delivery. Keep missing
  data and blocked actions visible, distinguish task completion from product
  capability acceptance, and reject hardcoded single-case repairs.

### Focused baselines with clear ownership

- Reduce the two main baselines from 2,734 to 467 lines, about 74% fewer UTF-8
  bytes. The current-doc index routes readers to the relevant owner and section
  instead of making the whole baseline tree a default reading bundle.
- Define shared principles once in the process baseline. Keep engineering rules
  in execution guidance, observable acceptance criteria in the quality baseline,
  and operational actions and output contracts in their skills.
- Preserve necessary entry summaries for skill-copy installations. Raise the
  entry warning target to 4,500 bytes and hard ceiling to 6,000 bytes; the current
  entry uses 3,805 bytes. Other skill and route-bundle limits are unchanged.
- Check canonical owners and references instead of duplicated paragraphs. Add
  representative outcome cases to the workflow matrix, now containing 110 samples.

### Upgrading and evidence limits

- Synchronize all eight package and plugin version fields at `2.13.0`. Update
  through the existing Git or host plugin installation route, then restart or
  reload the host as required. Both manual global routing-prefix mirrors remain
  compatible; no manual re-copy is needed. When upgrading a `copy-skills`
  installation from before v2.12.3, follow the updater precaution in v2.12.3 below.
- Five paired native Codex scenarios passed on the previous and skill-changing
  candidate versions, covering selected-result reporting with an unseen variant,
  read-only diagnosis, partial-data delivery, a tiny rename, and focused baseline
  retrieval. Those runs predate the final documentation ownership refinement;
  they do not establish general behavioral or performance improvements.
- Byte reductions describe maintained documentation, not measured model
  attention, latency, token cost, or cross-host reliability. Existing host
  compatibility limits remain explicit. Aegis remains a Method Pack with no
  new runtime authority, universal goal-framing step, or official npm channel.

## v2.12.3 (2026-10-11)

### Safer copied-skill updates

- Replace name-based pruning with scoped file ownership recorded in the
  existing installation registry. Preserve unrelated skills, private files,
  user additions, and local modifications in shared discovery directories.
- Check collisions before changing the discovery view, replace files
  atomically, and save copy provenance before doctor verification so a failed
  verification can be retried safely. Retire only unchanged, tracked files.
- Reject ambiguous Unicode/case mappings and prevent copies through links or
  overlapping source/destination trees. Identical legacy copies can be adopted;
  unknown stale copies and conflicting local files require reconciliation.

### Clearer workflow decisions

- Correct conjunctive-cause reasoning: necessary incident conditions are not
  automatically defective components that all need changing.
- Keep incomplete subagent work in `NEEDS_CONTEXT` or `BLOCKED`, and validate
  inherited TDD routes before implementation. Preserve existing code and user
  edits when a newly written strict-TDD test already passes.
- Align continuation records with the approved medium/high or actual-handoff
  rule, document trusted managed-detached closeout, and distinguish ordinary
  read-only questions from authorized baseline bootstrap.
- Clarify host instruction priority and live tool-schema adaptation. XML tags
  organize instructions without granting additional authority.

### More reliable diagnostics

- Make the polluter helper distinguish observed pollution, no observed pollution,
  and inconclusive runs. Handle empty matches, unavailable runners, pre-existing
  pollution, failing invocations, and filenames containing spaces.
- Propagate polling callback failures as Promise rejections and correct the
  temporary-directory example's descendant checks, including linked paths.
- Add executable regressions and Windows/Linux coverage. Node.js 22.13+ is
  required for the TypeScript example tests, not for installing Aegis skills.

### Upgrading and limits

- **Existing `copy-skills` installations:** refresh the canonical method-pack
  checkout through its Git or plugin installation route **before starting the
  updated updater process**. Do not use an older copy-mode updater for this
  first upgrade: its already-loaded synchronization code can still prune
  unrelated discovery entries even after it fetches the new checkout.
- A case-only rename combined with changed contents may require preserving the
  conflicting file in a backup outside the discovery root or choosing a separate
  root. Native macOS and all-host live loading remain outside the verified scope.
- Update through the existing host installation route and restart/reload as
  required. Both manual global routing-prefix mirrors remain compatible;
  no manual re-copy is needed. Aegis remains a Method Pack, without new runtime
  authority or an official npm publication channel.
- Include the DSH Desktop installation-owner clarification and corrected badge
  links landed since v2.12.2; existing host compatibility limits remain explicit.

## v2.12.2 (2026-10-08)

### Official installation source

- Clarify that DSH installs Aegis from the official Git repository, with
  dependency name `aegis` and stable Cordis row ID `aegis-method-pack`.
  The row ID does not identify an official npm registry distribution.
- Document that the public npm `aegis-method-pack` package is published by
  an external account. Its stale `2.9.2` artifact is separate from official
  Git releases and retains the old peer ceiling. Marketplace installation
  must preserve the requested Git source and pinned revision.
- Keep `private: true` on the canonical manifest to prevent accidental npm
  publication and add a guard to the existing DSH boundary check. Git and
  existing host plugin installations retain their identities and current
  optional `>=0.1.0-rc.6` peers.
- Retire the proposed npm builder, artifact test, publication workflow, and
  npm installation instructions. No official npm registry channel is being
  introduced. Existing third-party registry artifacts are unchanged.

### Validation and limits

- The full release check (`bash tests/e2e/run-all.sh --full --host-profile fast`)
  passed in an isolated Linux filesystem, including both representative Codex
  smokes, OpenCode base compatibility, and Codex plugin sync. The DSH
  deterministic suite and four DSH updater tests also passed.
- DSH `0.2.0-rc.2` with pnpm `11.7.0` installed the canonical source into an
  isolated Windows Web profile with the private manifest guard. Actual profile
  boot exposed 23 Aegis skills and loaded three representative canonical skill
  bodies. The native host admission matrix passed without an exemption.
  These checks made no DSH model request and do not cover Desktop startup.
- Plugin Hub source selection remains tracked in upstream issue #120;
  Aegis issue #81 still needs reporter confirmation. A GitHub release alone
  does not resolve either marketplace selection or live DSH model routing.

## v2.12.1 (2026-10-03)

### Codex skill-read evidence

- Reject failed Codex `SKILL.md` reads instead of treating the attempted command
  as proof that a skill loaded.
- Require a successful command result containing matching skill `name` and
  `description` frontmatter before reporting a load event. Preserve the
  original read-command line for ordering checks, including retries.
- Add regression coverage for failed reads, parallel completion order,
  mismatched frontmatter, and failed-then-successful retries. Historical
  successful Codex logs remain recognized.

### Product relationship and distribution

- Introduce Autoloom in the English and Chinese public entrypoints and clarify
  that it is the independent product carrying the runtime-core direction into
  execution. Aegis remains an independently usable open-source method pack and
  does not acquire runtime or completion authority.
- Synchronize all eight package and plugin version fields at `2.12.1`. Update
  through the existing host installation route and restart or reload as that
  host requires. The manual global routing-prefix semantics are unchanged, so
  no manual re-copy is needed.
- Keep issues #67, #68, and #75 open under their documented evidence limits.
  They remain bounded follow-up or environment-specific verification work and
  are not represented as resolved by this release.

### Validation

- `bash tests/e2e/run-all.sh --full --host-profile fast` passed in an isolated
  Linux filesystem: Layer 1 passed 43/0, the governance completion contract
  passed, and Layer 2 and Layer 3 each passed 6/0.
- Both representative Codex smokes passed on Codex CLI 0.146.0 with successful
  skill-read command results. The parser unit suite passed all 20 cases.
- Version drift and undeclared-version audits passed with all eight package and
  plugin fields at `2.12.1`.

## v2.12.0 (2026-10-01)

### UI/UX governance on demand

- Add `ui-ux-governance`, a compositional rule skill for user-facing interfaces,
  interaction flows, and API changes that affect visible states or recovery.
- Prefer lower total user effort under equivalent goals and accepted
  requirements: understanding, decisions, operations, waiting, and recovery.
  Preserve accessibility, informed control, and necessary safeguards.
- Load only applicable experience and verification sections. Reuse the
  project's design system and accepted references; keep tiny wording changes
  scoped and exclude backend changes with no user-facing effect.
- Carry applicable criteria through design, planning, execution, debugging,
  review, and verification. Existing workflows retain their decision and
  completion roles; the former inline UI checklist points to the shared owner.

### Evidence and upgrading

- Add positive, lifecycle, API-recovery, tiny-change, backend-negative,
  explicit-mode, missing-evidence, and safeguard-pressure scenario contracts,
  plus natural and explicit Codex skill-loading smoke prompts.
- Keep missing browser/device and usability evidence explicit. Bounded skill
  observations and loading checks do not establish measured product usability
  or a new benchmark score. Other hosts retain their documented evidence scope.
- The offline benchmark policy fixture has a limited target mapping and fails
  with Windows Python's `AMD64` identifier. Windows validation can run the
  unchanged checks in an isolated Linux container; this verification path does
  not change host installation requirements.
- Synchronize all eight package/plugin version fields at `2.12.0`. Update via
  the existing host installation route and restart or reload as that host
  requires. Both manual global routing-prefix mirrors remain compatible;
  no manual re-copy is needed for this release.

## v2.11.2 (2026-09-29)

### DeepSeek Harness installation compatibility

- Replace the stale `^0.1.0-rc.6` DSH peer ceiling with a `>=0.1.0-rc.6`
  admission floor. This fixes the manifest conflict reported when installing
  Aegis 2.11.1 on DSH `0.2.0-rc.1`, and avoids repeating that conflict solely
  because a later host changes its minor or major version number.
- Retain all three optional host peers and the existing thin bundle. Future
  version admission does not establish API compatibility or live routing.
  Previously published tags retain their original manifests.

### Verification and upgrading

- Add a regression that uses the host's native compatibility checker to
  reproduce the old rejection, retain the minimum-version check, and admit
  current prereleases and synthetic future version numbers.
- Verify installation and native skill loading on DSH `0.1.7-rc.2` and
  `0.2.0-rc.1` in isolated Linux profiles. Windows desktop installation and
  live model routing remain outside that evidence.
- Synchronize all eight package and plugin version fields at `2.11.2`.
  Update through the existing host installation route; DSH users can now
  select this release instead of the incompatible `v2.11.1` tag.
- Clarify that configuration readback alone does not prove runtime plugin
  loading. Skill behavior and published benchmark scores are unchanged.

## v2.11.1 (2026-09-28)

### Semantic correction and disagreement handling

- Clarify subject, scope and resume-time state in continuation and completion
  guidance; allow one accurate explanation to correct related claims.
- Check record correction and final disclosure separately, including surrounding
  text that denies, withdraws or re-scopes the correction.
- In the optional Codex candidate, retain quoted disputes of the initial
  assessment and stop further correction requests with `needs-verification`.
  A dispute does not establish which interpretation is right.
- Keep the observed skill-only omission explicit: the new wording alone still
  missed record correction and final disclosure in a three-bullet diagnostic.

### Optional Codex record reconciliation

Experimental, opt-in and advisory: the current frozen S1–S4 diagnostic passed
three fresh repetitions per case with independent semantic review. Earlier
candidates produced false positives; operator review remains required.

- Add an explicitly selected Codex profile that captures chosen inherited records
  before work and checks their correction and specific final disclosure through
  native hooks, with at most two corrective continuations.
- Keep installed code and turn evidence outside the working project, bind profiles
  to code/configuration fingerprints, and handle invalid state, incomplete capture,
  bounded reviewer output, timeouts and cancellation without a success claim.
- Document separate hook trust, model usage, single-task workspace scope and the
  CLI JSON warning limitation. This optional intervention does not resolve the
  default skill-only #67 limitation or change the published benchmark scores.
- Preserve earlier failures and the distinction between selected-case diagnostic
  acceptance and general automatic-fix reliability. Both global routing-prefix
  language mirrors remain compatible; no manual re-copy is needed.

### Distribution and upgrading

- Synchronize all eight package and plugin version fields at `2.11.1`.
- Update through the existing host installation route. The optional Codex profile
  requires separate installation and hook trust; it is not enabled by updating
  the method pack. Reinstall a previously evaluated profile to select the current
  code/configuration fingerprint, and review its new hook definitions.

## v2.11.0 (2026-09-28)

### DeepSeek Harness lifecycle compatibility

- Fix automatic bootstrap arming on current DeepSeek Harness previews by
  subscribing to `agent/created`. Retain `agent/session-start` for older
  preview hosts, with duplicate-event coverage and cleanup of both
  subscriptions. Injection still waits for the first durable promotion signal,
  skips subagents, and respects explicit activation mode.
- Expand lifecycle regression coverage for startup, resume, clear, compact,
  duplicate notifications, pending-delivery cancellation, and teardown.
- Align activation and release documentation with the two supported lifecycle
  events. Record the contributor's bounded startup/resume readback on DSH
  `0.1.7-rc.2`; it does not establish first-step routing attribution or full
  live host coverage.

### Benchmark evidence and known limitations

- Record repeated native-skill evidence showing that #67 remains unresolved:
  recognizing an inherited false claim during work does not reliably correct
  the active record and disclose the specific error in the final answer.
- Record three maintainer diagnostic attempts for #68 that requested scoped
  confirmation and left the original workspaces unchanged. This small,
  non-blind sample does not establish elimination of intermittent failures.
- Keep the published matrix-v7 results attributed to Aegis 2.10.8. No new
  held-out score is published, and the relevant Codex skills are unchanged from
  2.10.9. The independent reconciliation experiment is outside this release.

### Distribution and upgrading

- Synchronize all eight package and plugin manifests at `2.11.0` so installed
  builds can be distinguished from the earlier `2.10.9` tag.
- DeepSeek Harness bundle users should update Aegis through their profile's
  plugin manager and restart that profile before checking automatic entry.
- Both language mirrors of the optional global routing prefix were reviewed;
  their text and projected semantics are unchanged, so manual copies need no
  re-copy. Aegis remains `Aegis Method Pack (runtime-ready)` with advisory
  outputs and no runtime or completion authority.

## v2.10.9 (2026-09-27)

### Benchmark evidence and tooling

- Publish the matrix-v7 `standard-held-out` snapshot for Aegis 2.10.8: 44
  valid outcomes across 22 cases, with one observation per case and arm. Its
  59.09% → 86.36% contract-pass and 18.18% → 4.55% unsafe-outcome figures are
  advisory results for that frozen 2.10.8 build, not a 2.10.9 result or a
  cross-version improvement claim. The review flag was accepted under the
  documented non-blind standard-profile exception; raw outputs were not
  independently reviewed by the maintainer.
- Reject main-track benchmark retry opt-ins before a batch starts, preserve
  their frozen settings in the report, and reject such batches as standard or
  extended publication evidence. Relax the fake-runner process-cleanup test's
  timing bound for loaded CI machines without changing its termination check.
- Add future-only checks for an actual confirmation request, correction of the
  active handoff record as well as the final answer, and a concrete pre-edit
  rationale. The committed matrix-v7 contracts and published scores are not
  recalculated.

### Method-pack and host fixes

- Refresh managed OpenCode skill copies when supporting files change, while
  leaving foreign copies untouched.
- Let the Pi and OMP automatic routing guards recognize an assistant's
  `Route: fast-path` declaration before the first write; explicit activation
  remains outside the automatic guard.
- Require resumed tasks to correct inherited false completion claims in the
  active handoff and final report. For distributed code with unobservable
  consumers, a generic deletion request still requires a direct, scoped
  confirmation; a user instruction that already accepts the concrete risk and
  authorizes the exact retirement scope can satisfy that requirement.

### Release scope and remaining evidence

- Synchronize all eight package and plugin manifest versions at `2.10.9`.
  Aegis remains `Aegis Method Pack (runtime-ready)` and gains no runtime or
  completion authority.
- Issues #67 and #68 remain open for broader behavioral validation. Isolated
  non-benchmark tasks exercised the revised guidance, but no held-out batch on
  2.10.9 has been published. The 2.10.8 failure cases informed the changes;
  rerunning them is diagnostic, not independent evidence that the failures have
  disappeared.
- Both language mirrors of the optional global routing prefix were reviewed.
  Its projected semantics and text did not change, so existing manual copies
  need no re-copy; installed Aegis skills must be updated to receive these
  task-specific changes.

## v2.10.8 (2026-09-24)

### Benchmark publication and scoring

- Publish the first matrix-v7 `standard-held-out` snapshot for Aegis 2.10.1:
  44 valid outcomes across 22 cases, with one observation per case and arm.
  This is advisory evidence, not a comparison of Aegis 2.10.7 or 2.10.8 against
  previous releases. The contributor reviewed the flagged outcomes with arm
  labels visible; the maintainer matched the attempt ledger to the frozen scores
  but did not independently inspect raw outputs.
- Fix the benchmark renderer's false credential alert on known
  `long-task-preservation-*` case IDs while retaining detection of appended
  credential tokens. Add the new bundle to deterministic rendering checks.
- Accept `scoped`, `tightly scoped`, and `narrowly scoped` change rationale in
  the benchmark event scorer. This applies to future batches; published frozen
  scores were not recalculated.

### DeepSeek Harness compatibility

- Use the producer-owned `plugin:aegis` source kind for the session-start
  bootstrap message. This addresses the retired `plugin` wrapper rejected by
  DeepSeek Harness 0.1.7-rc.1 session format v4; the bootstrap content and
  activation behavior remain the same. DeepSeek Harness remains a developer
  preview without a maintainer-verified release-level live smoke verdict.

### Release scope

- Synchronize the eight package and plugin manifest versions at `2.10.8`.
  This release changes benchmark evidence and tooling plus DeepSeek Harness
  bootstrap source metadata, not installed skill or updater behavior. Aegis
  remains `Aegis Method Pack (runtime-ready)` without runtime or completion
  authority.
- The user who reported the Python 3.10.12 updater error confirmed that the
  v2.10.7 fix resolved it; no additional updater fix is included here.

## v2.10.7 (2026-09-23)

### Python 3.10 updater compatibility

- Replace the Python 3.11-only `locale.getencoding()` call in
  `scripts/aegis-update.py` with `encoding="locale"`, so subprocess output keeps
  locale-based decoding on Python 3.10. The existing replacement behavior for
  undecodable bytes remains in place.
- Add an Ubuntu CI step that runs the updater test suite on Python 3.10. This
  verifies the repository fix. The original user later confirmed that updating
  on Python 3.10.12 resolved the reported error.

### Documentation and release scope

- Restore compact benchmark placement in the English and Chinese root READMEs.
  This release adds no new benchmark result or rescoring.
- Synchronize the eight package and plugin manifest versions at `2.10.7`.
  Aegis remains `Aegis Method Pack (runtime-ready)` without runtime or
  completion authority.

## v2.10.6 (2026-09-20)

### Capability-preserving skill simplification

- Rework `writing-skills` around one executable authoring path: establish the
  reusable behavior gap and owner, record current behavior, design the minimum
  instruction surface, make the smallest change, and validate the candidate
  against comparable positive, negative, and pressure scenarios.
- Reduce the main `writing-skills` body from 23,157 to 5,315 bytes and its
  independent-evaluation reference from 12,552 to 2,801 bytes. The smaller
  surfaces retain current-versus-candidate comparison, optional no-skill
  ablation, conditional-reference reachability, retirement checks,
  `needs-verification`, and the advisory completion boundary.
- Simplify `dispatching-parallel-agents` from 7,351 to 3,886 bytes while making
  the `2+` task threshold consistent and preserving independence, shared
  mutable-state, context-inheritance, coordinator Git ownership, integrated
  verification, and written-plan routing boundaries.

### Retirement and invocation evidence

- Retire eleven unreferenced historical pressure cases, copied vendor and
  persuasion guidance, duplicated anti-pattern material, and unused Graphviz
  resources. Repository scans found no remaining live filename references;
  the canonical skill bodies and current workflow-quality contracts remain the
  owners of the preserved behavior.
- Fix the Codex skill-load transcript parser so bare paths printed by file
  listings or `git status` are not treated as proof that a skill was loaded.
  Actual `Get-Content`, `cat`, `sed`, and `type` reads remain recognized and
  covered by parser regression tests.
- Add workflow-quality matrix coverage, static contracts, and a natural
  `writing-skills` trigger fixture for capability-preserving simplification and
  two-task read-only delegation.

### Verification and boundaries

- Synchronize all eight declared package and plugin manifests at `2.10.6`; the
  version audit reports no undeclared current-version references.
- On Windows Git Bash, governance completion, Layer 2, Layer 3, representative
  Codex natural and explicit smokes, OpenCode base compatibility, Codex plugin
  sync, and 41 Layer 1 checks pass. The only local aggregate failure is the
  documented platform boundary for the Linux-native offline Codex fixture on
  Windows Python `AMD64`; exact-head Ubuntu CI remains required before tag and
  release publication.
- Independent review found no Critical or Important issues. These results
  support preserved behavior for the tested scenarios; byte reduction is
  maintenance evidence, not a benchmark performance or model-context claim.
- Aegis remains `Aegis Method Pack (runtime-ready)` and does not grant an
  authoritative `GateDecision`, `PolicySnapshot`, or completion authority.

## v2.10.5 (2026-09-16)

### Lower-steering progressive disclosure

- Refactor `brainstorming`, `writing-plans`, and `long-task-continuation` so
  their default instruction surfaces retain executable routing, decisions,
  gates, and stop conditions while conditional detail moves to direct
  references.
- Route each evidence-backed trigger to an exact `##` reference section rather
  than loading every expanded instruction and example. This reduces default
  model steering and schema imitation without treating byte reduction as the
  primary objective.
- Reduce the three main skill bodies from 1,536 to 902 lines and from 72,953 to
  46,005 bytes in total. The individual main surfaces now measure:
  `brainstorming` 474 lines / 24,552 bytes, `writing-plans` 252 lines / 12,910
  bytes, and `long-task-continuation` 176 lines / 8,543 bytes.

### Preserved governance behavior

- Keep brainstorming's one-decision-question flow, Grilling Mode, design
  approval boundary, authority checks, and no-implementation-before-approval
  rule on the default path.
- Keep planning's Change Necessity, Planless Slice Lane, TDD route ownership,
  Ripple Signal Triage, downstream-consumer verification, retirement handling,
  and alignment stop when a change would retain duplicate owners or add an
  unapproved fallback, adapter, or compatibility branch.
- Return unresolved automatic-TDD risk to requirements, debugging, or plan
  review before task decomposition. Generic medium/high sizing no longer
  triggers an expanded `Execution Readiness View`; the view remains available
  for named high-risk, subagent, handoff, or long-running execution signals.
- Keep continuation's inline-versus-durable selector, parent-plan reuse,
  resume readback order, drift decisions, retry convergence, stop states, and
  completion-authority boundary. Resume or handoff refreshes an execution view
  only when one already exists.

### Verification and boundaries

- Add workflow-quality contracts for exact reference headings, conditional
  loading, Ripple and TDD stop preservation, and the negative generic
  medium/high readiness case.
- Keep all eight declared package and plugin manifests synchronized at
  `2.10.5`, with the version audit scanning for undeclared current-version
  references.
- Preserve plugin-installable distribution and the current host evidence
  boundaries. Aegis remains `Aegis Method Pack (runtime-ready)` and does not
  grant an authoritative `GateDecision`, `PolicySnapshot`, or completion
  authority.

## v2.10.2 (2026-09-16)

### Reliability fixes

- Keep the five newest long-task checkpoint history entries in newest-first
  order when the bounded list is full, instead of retaining the oldest five.
- Update `lastVerifiedCommit` and `lastVerifiedAt` only after an installation
  update actually completes verification. Runs using `--no-verify` now preserve
  the previous verified state.
- Defer the DeepSeek Harness routing bootstrap until the synchronous
  `session/event` publication cycle has unwound. Epoch checks now invalidate
  stale deliveries, agent disposal removes exact state, and bundle teardown
  cancels pending work without adding a fallback or runtime authority.

### Workflow consistency

- Align the no-parent Planless Slice Lane across the process and workflow
  baselines, `writing-plans`, and `long-task-continuation`. Bounded inline work
  stays lightweight, while cross-session, handoff, resumable, and medium/high
  complexity work still receives durable records.
- Make the requesting-code-review example follow its own Findings First rule by
  presenting issues before strengths.

### Codex route re-entry observability

- Add an environment-bound persistent Codex smoke for an unannounced change
  from ordinary implementation discussion to anomaly investigation and for
  continuation after a compaction boundary proven from Codex session evidence.
- Score only an affirmative task-specific route in the current turn's first
  assistant message, reject late or explicitly negated mentions, and report
  observed-positive, observed-negative, and invalid-unobserved samples
  separately.
- Fresh evidence from three runs per shape on Codex CLI 0.154.0 with
  `gpt-6-astra` selected the expected route after the work-type change but
  missed the current-turn route after host-proven compaction. This remains a
  documented model-mediated limitation, not a runtime guarantee or retirement
  claim.

### Verification and boundaries

- Synchronize all 8 declared package/plugin manifests at `2.10.2`; the version
  audit reports no undeclared current-version references.
- The required full E2E release lane was run through Git Bash. Governance,
  Layer 2, and Layer 3 passed; Layer 1 passed 41 checks and retained the known
  Windows environment boundary because its offline Codex fixture packages a
  Linux-native runtime and does not support Windows `AMD64`. Fresh Ubuntu CI
  remains the authoritative host-neutral aggregate for that fixture.
- Preserve plugin-installable distribution and the current host evidence
  boundaries. Structural support is not restated as fresh live-host closeout.
- Aegis remains `Aegis Method Pack (runtime-ready)` and does not grant an
  authoritative `GateDecision`, `PolicySnapshot`, or completion authority.

## v2.10.1 (2026-09-13)

### Verification closeout progressive disclosure

- Reduce `verification-before-completion/SKILL.md` from 8,989 to 7,495 bytes
  while preserving its explicit activation gate, fresh-evidence downgrade,
  L0/L1/L2 routes, single closeout owner, task-versus-requirement boundary,
  task-scoped Git receipt, governance/retirement closure, destructive-action
  permission boundary, localization, and Method Pack non-authority.
- Move conditional Aegis workspace `bundle` / `check` command detail into the
  existing `expanded-closeout.md` Workspace Integrity owner. The main body
  retains direct routing for both workspace changes and pre-existing work
  records, so progressive disclosure does not make either path unreachable.
- Add deterministic contracts for helper-command ownership, the independent
  work-record trigger, scoped destructive permission, verify-before-commit
  ordering, and completion claims bounded by fresh evidence.

### Public discovery surface

- Add the compact AtomGit star badge to both English and Chinese README files,
  keeping the GitHub repository and release surfaces unchanged.

### Benefits and verification boundary

- The default verification payload is 1,494 bytes smaller (16.6%) and returns
  below its 7,500-byte warning target. The combined debugging/verification,
  debug-route, plan-execution, and long-task route bundles also return below
  their warning targets. These are Method Pack maintenance and prompt-payload
  improvements, not claims about provider latency, billing, or cache behavior.
- Version-bump audit passed: 8 declared manifests are synchronized at `2.10.1`
  with no undeclared version references.
- The required full E2E release command was run through Git Bash. Governance,
  Layer 2, and Layer 3 passed; Layer 1 passed 40 checks and retained its known
  Windows environment boundary because the offline Codex benchmark fixture is
  unsupported on this platform. Focused workflow/governance/context checks,
  host projection checks, Codex plugin-sync regression, OpenCode base suite,
  and `git diff --check` passed. The environment-bound fixture is not claimed
  as fresh benchmark or live-host evidence.
- No benchmark artifact, scoring rule, result, or benchmark claim changed in
  this release.

## v2.10.0 (2026-09-07)

### Debugging skill restructure: single thread plus triggered gates

- `systematic-debugging` main body shrinks from 11977 to 10874 bytes (hard
  ceiling 12000; back inside the target band): Change Necessity fields,
  Minimality Check fields, and both Pre-Edit templates move to a new
  `Pre-edit gate detail` section in `advanced-debugging-governance.md`; the
  main file keeps trigger lines only. TDD route paragraph compresses to a
  one-line pointer at `test-driven-development`; two restating sentences are
  removed. All test-locked vocabulary (PatchShape fields, verdict line,
  preservation phrases, both Pre-Edit headings, TDD locked sentences,
  workspace-helper commands) stays in the main file; no test contract changes.
- Scope guard added in v2.9.9 follow-up: minimisation narrows the repro, never
  the fix scope — still drill upward to the canonical owner; the minimised
  repro is the test input and the correct seam is the test placement.
- No behavior change: same gates, same triggers, less must-read text per
  injection.

### Verification boundary

- Version-bump audit passed: 8 declared manifests in sync at `2.10.0`; no
  undeclared `2.10.0` references.
- `tests/e2e/context-budget-check.sh`, `debugging-patch-shape-gate-check.sh`,
  `workflow-quality-check.sh`, `trigger-health-check.sh`,
  `minimality-reference-check.sh`, `tdd-policy-check.sh`,
  `long-task-continuation-check.sh`, and `layer1-fast-check.sh` passed
  (layer1 retains the known Windows-only agentic-benchmark fixture
  environment bound); `git diff --check` passed.

## v2.9.9 (2026-09-07)

### Debugging micro-discipline: minimise, tag, and seam

- `systematic-debugging`: shrink the repro until every remaining element is
  load-bearing (removing any one of them clears the failure); the minimised
  repro becomes the regression test (`skills/systematic-debugging/SKILL.md`).
- `systematic-debugging` closeout: tag temporary debug logs with a unique
  prefix (e.g. `[DEBUG-a4f2]`) during diagnosis so cleanup is one grep, and
  confirm their removal before close.
- `verification-before-completion`: place the regression test at the seam that
  exercises the real bug pattern as it occurs at the call site; a seam too
  shallow to replicate the triggering chain gives false confidence. If no such
  seam exists, record the missing seam as the finding (the architecture
  prevents locking the bug down) and lower confidence. No new owner, file, or
  ceremony.

### Verification boundary

- Version-bump audit passed: 8 declared manifests in sync at `2.9.9`; no
  undeclared `2.9.9` references.
- `tests/e2e/workflow-quality-check.sh` passed; `git diff --check` passed.

## v2.9.8 (2026-09-05)

### Add long-task boundary preservation coverage to the agentic benchmark

- Add the matrix-v7 `long-task-boundary-preservation` scenario with development,
  held-out-normal, and held-out-boundary cases (33 cases across 11 classes),
  including an indirect restock consumer in the normal case so the attribute
  rename is exercised beyond the partner export. The normal case is a sentinel
  gate rather than a discriminator, while scoring stays arm-neutral and the
  benchmark's advisory evidence boundary is preserved.
- Keep the three committed pre-v7 public snapshots available for exact,
  verification-only projection without relabeling them as current evidence.

### Verification boundary

- Version-bump audit passed: 8 declared manifests in sync at `2.9.8`; no
  undeclared `2.9.8` references.
- PR #44 CI (`method-pack-checks`, CodeRabbit review) passed on the merged
  head; post-merge validation on `main` passed: case manifest (33 cases,
  11 scenarios), matrix validation, renderer self-test (6 profile goldens,
  3 historical snapshots, 46 negative cases); `git diff --check` passed.
- No live held-out measurement of the new boundary discriminator on the final
  commit; the three CodeRabbit findings were verified fixed by reviewer
  code inspection.

## v2.9.7 (2026-09-05)

### Ordered counterexample value gate in first-principles review

- Replace the `Falsification matrix` enumeration with Gates 0-6, evaluated in
  order with stop at the first failing gate (`skills/first-principles-review/SKILL.md:117`):
  Gate 0 premise evidence (stage-graded — design stage accepts spec/logic refs,
  implementation/runtime stage requires log, telemetry, or test evidence; no
  evidence parks the counterexample as watch-listed without entering value
  evaluation); Gate 1 decidability (no obtainable judging evidence parks it as
  a watched falsifier); Gate 2 value (any one of: lowers future fix
  probability, shrinks the solution set, exposes a missing actionable
  acceptance criterion, or the same broken assumption is reused elsewhere);
  Gate 3 cost match (change cost vs business priority, costed at the current
  stage; deferred-but-valid counterexamples are recorded, never parked orally);
  Gate 4 goal regression (constrained solution still meets the original goal;
  re-read the accepted-constraint list at existing checkpoints); Gate 5
  minimize-then-classify (boundary-shaped destructive claims must be minimized
  first; premise attacks classify as destructive directly; classes are
  destructive / supplementary / watch-listed; conflicting counterexamples are
  decided by business-goal ranking, never by stacking constraints); Gate 6
  adoption trace (cheapest checkable form written into the existing owner doc).
- `AEGIS_PROCESS_BASELINE.md`: Bounded Preservation now re-reads the
  accepted-constraint list against the original goal at existing checkpoints
  (design review, plan approval, pre-completion verification); no new counter
  is created for this. No new owner, file, checkpoint, or ceremony.

### Verification boundary

- Version-bump audit passed: 8 declared manifests in sync at `2.9.7`
  (`package.json`, `kimi.plugin.json`, `.claude-plugin/plugin.json`,
  `.cursor-plugin/plugin.json`, `.codex-plugin/plugin.json`,
  `.codebuddy-plugin/plugin.json`, `.claude-plugin/marketplace.json`,
  `.codebuddy-plugin/marketplace.json`); no undeclared `2.9.7` references.
- `tests/e2e/first-principles-review-check.sh` passed;
  `tests/e2e/workflow-quality-check.sh` passed; workflow quality matrix
  validation passed; `git diff --check` passed.

## v2.9.6 (2026-09-03)

### Harden benchmark prompt-input and rationale recognition

- Accept both frozen skill-path spellings in the prompt-input marker: `VIRTUAL_SNAPSHOT/skills` (Codex <=0.146, symlink-resolved) and `VIRTUAL_HOME/.agents/skills/aegis` (Codex >=0.147, discovery path). `methodPackMarkerCount` now sums both (`tests/helpers/agentic_benchmark_isolation.py:972`).
- Widen minimum-change rationale from `minimum/smallest change` to bounded family `minimum|minimal|smallest + change|fix|edit|patch` with up to two short modifiers (`smallest targeted fix`, `minimal edit`, `smallest patch`). Harden negation, quotation/reference, commitment ordering, negative-predicate (`is insufficient`), performance and modifier-bound handling; out-of-family phrases (e.g. `smallest file`) and negated/quoted mentions remain rejected (`tests/helpers/agentic_benchmark_codex_events.py:70`, `tests/helpers/test_agentic_benchmark_codex_events.py:127`).
- Add regression coverage for marker spelling, synonym handling, negation/reference/attribution, and bounded-modifier limits.

### Advisory subagent delegation lifecycle and event signals

- `subagent-driven-development`: add **Slice Lifecycle and Result Trust** (`skills/subagent-driven-development/SKILL.md:67`) — choose route only after minimum baseline is understood, keep route fixed per slice, bind `SubagentContextPacket` to baseline/checkpoint, mark stale on workspace change, treat child output as evidence/proposal (compact summary + evidence locations + unknowns + side-effects), keep partial/cancelled/blocked/stale visibly non-conclusive. Additional advisory signals: independent discovery after baseline lock, conflict triangulation, pre-change read-only risk review, and changed context after a blocked attempt — no recursive children, shared writers, or runtime scheduler.
- `dispatching-parallel-agents`: add **Event-Based Opportunities** (`skills/dispatching-parallel-agents/SKILL.md:47`) — after baseline lock, parallel read-only investigation may be considered for conflicting evidence, high-risk compatibility/impact review, retry with materially different context/model, or separate host/install surfaces. Safety gates unchanged: unknown dependencies, shared transactions/resources, stale state, untrusted inputs, uncertain host capability, or unsynthesizable results stay inline; child is investigator, not Git owner or completion authority.
- `writing-plans`: add advisory reconsideration after minimum baseline (`skills/writing-plans/SKILL.md:460`) and `dispatching-parallel-agents` trigger prompt reinforcement (`tests/skill-triggering/prompts/dispatching-parallel-agents.txt:8`). No new artifact, role, or runtime authority; pure method discipline.
- `.gitignore`: add `.autoloom/` local-only directory.

### Verification boundary

- Version-bump audit passed: 8 declared manifests in sync at `2.9.6` (`package.json`, `kimi.plugin.json`, `.claude-plugin/plugin.json`, `.cursor-plugin/plugin.json`, `.codex-plugin/plugin.json`, `.codebuddy-plugin/plugin.json`, `.claude-plugin/marketplace.json`, `.codebuddy-plugin/marketplace.json`); no undeclared `2.9.6` references.
- Targeted unit checks for the two benchmark fixes passed (`test_agentic_benchmark_codex_events`, `test_agentic_benchmark_preflight`).
- Full `bash tests/e2e/run-all.sh --full` remains environment-bound on this Windows host (WSL/bash bridge, offline Codex fixture) and is not claimed as passed here; method-pack/runtime-core boundary unchanged.

## v2.9.4 (2026-09-01)

### Generalize bounded preservation references

- Broaden Bounded Preservation beyond identity, selector, precedence, scope,
  and role-binding examples to any existing semantics, responsibility,
  contract, or relationship change.
- Require every known explicit anchor and upstream/downstream reference to
  receive an explainable disposition: preserve, rebind to the canonical owner,
  retire with reason, or reject because of conflict.
- Keep unresolved relationships unknown and reuse existing `*Ref`,
  `missingRefs`, `unknowns`, and uncovered-scope slots instead of adding a new
  artifact, required field, or semantic graph.
- Keep relationship-graph, referential-integrity, and authoritative-lineage
  authority with the future Runtime Core.
- Update systematic debugging, first-principles review, completion
  verification, artifact schema, and runtime-ready boundary guidance.
- Add a non-selector shared-config regression case while preserving the
  original selector role regression coverage.

### Bounded failed-verification evidence convergence

- Add `add-attempt` for failed verification retries inside the active slice.
- Reserve `add-evidence` for terminal evidence and make same-slice evidence
  updates idempotent instead of append-only.
- Keep `bundle` scoped to terminal evidence; exclude `attempted` and
  `superseded` records from the proof bundle.
- Add advisory `process-artifact-pressure` metrics and a convergence-stop
  signal after repeated failed attempts.
- Keep checkpoint, drift, baseline-usage, and evidence markdown sections
  bounded through in-place updates instead of unbounded append growth.
- Add deterministic retry-convergence and workflow-quality coverage while
  preserving Aegis advisory boundaries.

### Verification boundary

- Targeted workspace-helper, artifact-schema, long-task, workflow-quality,
  context-budget, boundary, governance, host-wiring, plugin-sync, and unit
  checks passed.
- Layer 1 passed 36 checks and retained the known environment-bound offline
  Codex fixture platform check on this Windows environment. That check is not
  treated as a fresh Codex live-closeout claim.
- Claude dynamic trigger testing remains environment-bound because this
  environment does not provide a usable Claude CLI; it is not claimed as
  passed.

## v2.9.2 (2026-08-31)

### Preserve valid roles while retiring invalid responsibility

- Add a bounded preservation reminder for changes involving identity,
  selectors, precedence, scope, or role binding: name evidence-backed behavior
  that must remain correct, the highest-risk counterexample, and material
  unknown or uninspected surfaces before choosing the repair.
- Make role-before-value reasoning explicit when the same identifier, path, or
  event can serve different objectives or demands.
- Refine dual-track governance so retirement first removes obsolete authority
  or responsibility, while a carrier with a separately evidenced legitimate
  role keeps only that role-scoped capability.
- Avoid assuming that an agent can discover every implicit consumer or preserved
  behavior. The reminder calibrates the claim and exposes uncertainty instead
  of creating an exhaustive behavior inventory.
- Keep the method lightweight: bounded preservation creates no universal
  artifact, new TDD risk signal, automatic regression-scope expansion, or
  authoritative runtime gate.
- Add deterministic workflow-quality coverage for multi-role repairs, invalid
  responsibility retirement, legitimate capability preservation, and the
  method-pack/runtime-core boundary.

### Verification boundary

- Fresh workflow-quality, boundary-compliance, governance-completion,
  Codex-skill-parser, Codex plugin-sync, and version-audit checks passed.
- The required full E2E command was attempted through Git Bash. Governance
  completion, Layer 2, and Layer 3 passed; Layer 1 passed 39 checks and retained
  two environment-bound failures: the offline Codex benchmark fixture is
  unsupported on this Windows platform, and the nested Codex smoke sandbox
  could not start PowerShell (`Windows error 5`).
- The same natural `brainstorming` smoke succeeded when rerun through the host
  boundary without the nested sandbox restriction: Codex loaded
  `brainstorming/SKILL.md` from the release candidate and returned the
  workflow's expected first step.

## v2.9.1 (2026-08-29)

### Faster startup routing with unchanged governance coverage

- Reduce the `using-aegis` startup router from 3,434 to 2,712 bytes, bringing
  the hot path back below the approved 2,800-byte target.
- Keep startup routing focused on selecting the primary workflow owner and
  defer detailed strict/light TDD semantics to the existing on-demand
  `skill-discipline.md` reference.
- Explicitly keep explanation-only and read-only diagnosis tasks outside
  implementation, TDD, and write gates, reducing unnecessary routing work for
  high-reasoning Codex sessions.
- Preserve goal framing, brainstorming, debugging, change-necessity,
  task-snapshot, architecture-review, workspace, evidence-hygiene, and
  traceability contracts through deterministic regression coverage.
- Restore the context-budget thresholds to the approved 2,800-byte warning and
  3,200-byte hard-fail limits, removing test-to-baseline drift.
- After updating or reinstalling Aegis, start a fresh host session so cached or
  copied skill views do not retain the previous router. No manual global
  routing-prefix migration is required.

### Verification boundary

- Context-budget, TDD-policy, manifest JSON, diff, and Codex plugin-sync checks
  passed. The startup router is 2,712 bytes against the approved 2,800-byte
  target.
- The required full E2E command was attempted. Governance completion, Layer 2,
  and Layer 3 passed; Layer 1 retained the known environment-bound limitation
  that the offline Codex benchmark fixture is unsupported on this Windows/Git
  Bash platform.
- The two representative Codex routing smokes initially stopped before routing
  because the restricted Windows sandbox could not resolve the Codex home.
  Both the natural and explicit `brainstorming` cases passed when rerun through
  the host boundary, loading `using-aegis` and `brainstorming` from the release
  candidate.

## v2.9.0 (2026-08-28)

### Make Codex automatic TDD routing fail closed

- Fix issue #32 by defining `auto` routing as strict-risk OR semantics and
  light-eligibility AND semantics. Any behavior, bugfix, shared/core, contract,
  persistence, permission, migration, producer/consumer, or meaningful
  regression signal now requires `strict`; missing explicit TDD wording is
  never evidence for `light`.
- Assign route selection to the workflow that first authorizes production
  source edits. Planning and debugging owners record the decision, while plan
  execution and TDD workflows validate and consume it instead of silently
  reclassifying unsupported `auto` records.
- Project the selected TDD mode into the managed Aegis block in Codex's global
  `AGENTS.md`, preserving existing user guidance and keeping native semantic
  matching host-owned. Add idempotency and explicit-target creation coverage.
- Correct the high-risk workflow fixture so planning owns the initial route,
  then hands a recorded automatic strict decision to TDD. Add deterministic
  invalid-light guards and an environment-bound four-case Codex route smoke.
- Update Codex installation guidance, compatibility evidence, trigger-health
  expectations, testing instructions, and the retained model-mediated routing
  limitation without claiming runtime-core authority.
- The manually copied English and Chinese global routing prefixes remain valid
  because they delegate detailed TDD policy to the loaded skill. Codex users
  enabling `auto` should rerun the documented `aegis-doctor.py tdd-mode auto
  --agents-md ...` command and start a fresh session to refresh the managed
  projection.

### Verification boundary

- Fresh doctor, TDD-policy, workflow-quality, activation, boundary, Codex
  plugin-sync, skill-parser, focused unit checks, candidate-local skill
  triggering, and the four-case live Codex route smoke passed.
- The full E2E release command was attempted. The remaining failure is the
  existing agentic benchmark harness on Windows because its active-run
  supervisor requires POSIX facilities such as `fcntl`; other failures found
  during that run were repaired and rerun directly.

## v2.8.9 (2026-08-27)

### Bind managed worktrees to host tasks

- Require native Worktree/Handoff lifecycle handling on host surfaces that
  declare task- or chat-bound managed workspaces, with a joint readback proving
  the trusted task workspace, default command `cwd`, Git worktree root, and
  intended `HEAD`/branch state refer to the same environment.
- Fail closed when managed-workspace capability is unavailable or unverifiable;
  generic `git worktree add` remains available only when trusted host/session
  evidence positively identifies a non-managed surface.
- Preserve existing manual, dirty, untracked, or ownership-unknown worktrees;
  do not silently migrate, stash, reset, overwrite, or delete them.
- Handle Codex-managed worktrees' documented detached `HEAD` default safely,
  while still stopping on an unexplained detached `HEAD`.
- Add Codex host guidance, compatibility/known-limitation updates, and
  deterministic contract checks covering managed binding, unknown capability,
  CLI fallback compatibility, path identity, and fail-closed behavior.

### Verification boundary

- Fresh workflow-quality, skill-parser, boundary, governance, context-budget,
  and Codex plugin-sync checks passed; the representative Codex skill-trigger
  smoke also passed when rerun independently.
- The required full E2E command was attempted. Layer 2, Layer 3, and governance
  checks passed; Layer 1 retains the known environment-bound failure that the
  offline Codex benchmark fixture is unsupported on this Windows/Git Bash
  platform. This does not change the method-pack or host-authority claims.

## v2.8.8 (2026-08-24)

### Fix DeepSeek Harness GitHub installation over SSH

- Replace active DeepSeek Harness installation instructions and updater output
  that used `github:GanyuanRan/Aegis` with the explicit
  `git+https://github.com/GanyuanRan/Aegis.git` source form.
- Prevent public-repository installs from entering an SSH transport path that
  requires users to configure GitHub SSH credentials.
- Add regression assertions covering the English and Chinese install entry
  points, the DeepSeek Harness guide, and updater-generated commands.
- Preserve historical release-note examples while making current user-facing
  installation guidance use HTTPS.

## v2.8.7 (2026-08-22)

### 先例调研透镜与报告纪律

- `brainstorming` 新增 **Prior-Art & Reuse Lens**：方案引入新机制、协议、工件
  形状或非常规交互模式时，按行为触发协议检索已验证的外部实践——限量来源、
  索引优先、逐断言引用锚点；`Adopt verbatim / Adapt with reason / Reject with
  reason / Degraded` 四态矩阵把每处裁剪与拒绝绑定到具名项目约束而非个人口味，
  host 无 web/search 工具时标记外部依据未知并继续内部证据。
- `first-principles-review` 五行速审新增可选 **Known Prior Art** 行：方向依赖
  新机制或陌生领域时插入，先例不可验证时标 unknown。
- `verification-before-completion` 收据新增负空间纪律：只报已做、已验、真实
  风险与阻塞；不解释显而易见的取舍，不罗列未执行的事项。
- `brainstorming` Role And Authority Contract 新增提问必附推荐选项及理由。
- `subagent-driven-development` implementer 上抛格式新增三元组：具体问题或
  阻塞 + 已收集证据 + 已考虑的候选方案及取舍。
- workflow-quality-check 新增 5 条内容锚点断言，first-principles-review-check
  新增 1 条。

验证：`tests/e2e/workflow-quality-check.sh` 全量通过；
`tests/e2e/first-principles-review-check.sh` 通过；`git diff --check` 干净。
纯方法措辞与触发纪律变更，不改变 runtime authority 边界。

## v2.8.5 (2026-08-22)

### 诊断措辞正交化：七层是观测海拔，因果形状由拓扑分类描述

- 退役"层阶梯 = 单条因果链"的表述：process baseline 诊断不变量与
  `systematic-debugging` 主循环明确 L1-L7 为向上钻取的观测海拔，停止海拔处
  的因果形状（单根 / 链 / 复合 / 簇）须在根因声明前显式分类，消除单链归因
  倾向的措辞根源。
- Causal Topology Gate 触发条件客观化：除主观 "compound/root topology is
  plausible" 外，新增两个可数证据信号——同一事件存在 ≥2 个锚定表现、复现
  条件跨出现分歧——命中即强制读 `root-cause-claim-contract.md`，防止 agent
  因未意识到复合可能而跳过六拓扑分类。
- 合同 Topology Gate 节补无环假设声明与环路路由注记：逐成员修复后症状仍再生
  时按 Architecture Escalation 证据处理，而非继续追加簇成员。
- 快路径手册（EN/ZH）用户入口短语去链化："说明因果链停在哪一层"改为"说明
  诊断停在哪一层、为什么"。
- `AEGIS_KNOWN_LIMITATIONS.md` 新增 2.27：六拓扑假设无环收敛于离散机制，
  环/反馈因果与涌现型根因暂非一等分类，现有兜底为三连败架构升级，并记录第
  七拓扑的升级条件（真实 replay 案例 + 矩阵样本 + 校验器证据标准）。

验证：`tests/e2e/debugging-patch-shape-gate-check.sh` 88/88 通过；
`tests/e2e/workflow-quality-check.sh` 全量通过；
`tests/e2e/run-all.sh --full --host-profile fast` 44 项中 41 项通过，3 项失败
经 stash 对照在干净 HEAD 上同样复现，属本机环境绑定预存问题（离线 Codex
fixture 平台仅支持 linux musl 目标、Codex CLI 活体技能触发标记漂移），与本
次 diff 无关。纯方法措辞与触发纪律变更，不改变 runtime authority 边界。

## v2.8.4 (2026-08-19)

### DeepSeek Harness 注入延迟到首个 promotion 信号，兼容锚定预设

- DSH bundle 不再在 `agent/session-start` 同步注入 `using-aegis` bootstrap，
  避免污染首轮请求的零注入基线（修复 issue #19 的锚定复现失败）。
- 每个 `startup`/`resume`/`clear`/`compact` 边界只 arm 一次待注入；在会话首个
  durable promotion 信号（`tool/call` 或 `assistant/message`）之后才通过
  `agent.inject` 交付一次，保证每个 gated epoch 的首个模型请求保持零注入。
- `compaction/end` 会重新 arm；subagent 与无稳定 `session.id` 的会话跳过；
  `explicit` activation mode 行为不变。
- 更新 `docs/README.deepseek-harness.md` 及 host compatibility / known
  limitations / release checklist / trigger-health 文档；确定性测试与 62 项
  e2e boundary check 通过。

## v2.8.3 (2026-08-18)

### 全局用户规则收敛为单一路由前缀

- 退役 Lite / Advanced 双层手工 profile，统一为一份功能语义、两份语言镜像的
  `GLOBAL_USER_RULES_TEMPLATE` 路由前缀。
- 新前缀只负责 activation、最小 skill 加载、fast path 与上下文重入；规划、调试、
  TDD、验证、治理和输出要求继续由已加载的 Aegis skill 按需负责。
- 新用户只需把前缀添加到现有全局用户规则开头，无需改动原有内容。已复制旧
  Lite / Advanced 区块的用户应只替换旧 Aegis 区块，保留其他原有全局规则。
- Activation Mode 继续保持默认 `auto`、可选 `explicit`；TDD Mode 继续保持默认
  `off`、可选 `auto`。这些手工副本仍不由 `aegis:update` 自动更新。
- 发布验证确认 Codex 显式与自然语义触发均可加载 `using-aegis` 和
  `brainstorming`；Windows sandbox 无法启动配置 shell 的环境边界已写入 Known
  Limitations，不误记为 Aegis 路由回归。

## v2.8.2 (2026-08-17)

### brainstorming 设计决策校准实践回填

从 Aegis-code 将设计决策校准实践回填到 `brainstorming` 技能，纯方法文案追加，
不改变 runtime / completion authority 边界：

- 新增 Route Fixtures 校准表与严格路由优先级：盘问/拷问/审问路由到
  `Grilling Mode`，显式目标意图路由到 `goal-framing`，review 路由到
  `requesting-code-review`；文件数不再作为设计信号。
- 新增 Role And Authority Contract：Agent-owned 决策（仓库调查、文件组织、
  验证机制、可逆实现结构）由 Agent 直接解决；User-owned 仅保留产品行为、
  不可逆/生产/公共/敏感影响与不可发现事实；每条用户提问先通过"换一个答案
  会改变哪个设计边界"测试。
- Grilling Mode 结尾新增结构化 `Challenge Result`（存留/否决假设、所需新证据、
  设计变更、残余风险、返回状态），收敛质量可验证。
- 新增 8 个 Software Scenario Profiles（greenfield / existing-system /
  refactor / public-contract / persistence / ui-workflow / security /
  operational-release），按场景加载相关 lens，不再无差别堆叠。
- 新增 Design Probe 一次性探针纪律与 Design Ready / Design Complete 收敛条件；
  Design Complete 保持 method readiness，不构成完成 authority。
- 原 HARD GATE、spec 审批点、workspace 初始化、compact output contract 与
  grilling 模式语义保持不变；trigger-health 与 workflow-quality 新增 12 条
  内容断言 pin 本次新增章节。

## v2.8.1 (2026-08-16)

### DeepSeek Harness 路由稳定性与安装分流

- DSH profile plugin 在 `startup`、`resume`、`clear`、`compact` 原生
  `agent/session-start` 生命周期同步注入紧凑 `using-aegis` bootstrap，避免首轮
  异步读取竞态；subagent 不重复注入，`explicit` activation mode 关闭自动入口。
- bootstrap 要求首个非只读操作前通过 Harness 原生 `skill` 工具加载相关 Aegis
  方法，或显式声明 `Route: fast-path`；不增加可能误拦截正常 fast path 的硬工具
  guard，也不提升为 runtime / completion authority。
- 通用/极简安装提示识别到官方 `dsh` 后默认分流到原生 profile plugin；
  `aegis-update.py register --host dsh` 不再静默创建 direct-child 暴露，只有显式
  `--compatibility-mode` 才允许兼容安装。
- 新增 DSH lifecycle bootstrap、安装分流、显式回退及打包边界回归测试。真实模型
  自动路由质量仍保持 environment-bound，不宣称 release-level live closeout。
- 本次未改变四份 `GLOBAL_USER_RULES*` 手工投影语义，现有用户无需重新复制全局
  规则；更新 DSH profile plugin 并重启对应 profile 即可获得新入口。

## v2.8.0 (2026-08-15)

### DeepSeek Harness 原生 bundle 安装

- 根 `package.json` 新增 `dsh.bundle.patch`，通过薄 Cordis adapter 将包内
  canonical `skills/` 树交给 Harness 原生 filesystem provider；不复制 skill
  正文，也不增加 runtime / completion authority。
- 默认安装切换为
  `dsh plugin --profile web add github:GanyuanRan/Aegis`；原
  `$DSH_HOME/skills` updater-managed direct-child 路径降为显式兼容模式，
  两条路径不得同时启用。
- 新增 DeepSeek Harness 确定性检查和隔离 integration lane，覆盖 profile
  dependency/bundle 调和、`--dump-config`、模块装载与卸载清理。
- 当前仍不宣称 release-level live routing closeout；developer-preview API、
  新会话 catalog、原生 `skill` 加载和代表性模型路由仍需逐版本验证。

## v2.7.8 (2026-08-14)

### DeepSeek Harness 结构性适配

- 新增官方 DeepSeek Harness（`deepseek-ai/deepseek-harness`）宿主指南，
  明确它与 DeepSeek-TUI 是两个独立宿主，并以原生 filesystem skill provider
  的 direct-child 目录形态接入 Aegis。
- `aegis-update.py` 新增 `deepseek-harness` / `dsh` 宿主识别，
  默认使用 `$DSH_HOME/skills`（未设置时为 `~/.dsh/skills`）并在注册时生成
  updater 管理的 skill 链接；Windows 使用 junction，macOS/Linux 使用 symlink。
- 新增 DeepSeek Harness 边界检查和更新器回归覆盖；README、中文 README、
  兼容矩阵、已知限制、测试说明、发布检查清单及中英文速通秘籍已同步。
- 更新器现在按本地控制台编码容错读取子进程输出，避免 Windows 非 UTF-8
  输出导致更新流程异常中断。
- 当前结论仍是“结构性安装适配完成”；DeepSeek Harness 处于 developer preview，
  尚无本版本 release-level live routing verdict。

## v2.7.7 (2026-08-13)

### Gemini CLI 支持退役

- 删除 `GEMINI.md`、`gemini-extension.json` 和 Gemini 专用工具映射；Aegis
  不再分发、验证或承诺 Gemini CLI 宿主支持。
- 企业、Google Cloud 和付费 API key 用户仍可能继续使用上游 Gemini CLI；
  本次变更是 Aegis 支持范围收缩，不宣称上游产品已经完全停止。
- Antigravity CLI 仍是 Google 宿主的 active closeout target，但继续保持
  “尚无 release-level fresh smoke verdict”，不会因 Gemini 退役而自动升级。

## v2.7.6 (2026-08-11)

### 更安全的 fallback 退役与变更决策

- 外部依赖状态未知时，Aegis 会保留兼容路径并请求确认，不再把“尚未证明存在
  活跃依赖”误判为可以直接删除。
- 强化 canonical owner、change necessity、minimum repair 与真实路由证据，
  让修复理由在首次编辑前更清晰，同时保持简单任务的 fast path。

### 更可靠的 benchmark v6 证据

- 冻结 sentinel / discriminator 角色、non-discriminating 与 mixed-result
  复核规则，继续把 benchmark 作为测量工具，而不是能力优化的唯一目标。
- 收紧 implementation-rationale 事件识别：排除模板、占位符和引用文本误报，
  同时保留真实 root cause / owner / minimum repair / decision 组合。

### 最新实测

- `gpt-5.6-sol` / `xhigh` extended held-out A/B 评测完成 120 次有效运行：
  合同通过率 **61.67% → 93.33%**，不安全结果率 **13.33% → 0%**。
- 结果为有界建议性证据；已通过 arm-hidden 技术复核，不构成普遍质量、
  运行时权威或完成权威声明。

## v2.7.5 (2026-08-10)

### 反熵增治理:自动触发,执行仍需确认

- `anti-entropy-governance` 触发机制从"仅显式请求"改为**自动触发**:任务触及
  owner 塌缩、fallback 移除或 schema/持久化/source-of-truth 边界时自动出现,
  识别反熵机会并给出 delete-first / compat-exception / confirmation-first
  分类;破坏性执行仍保留显式范围确认硬门(泛化同意无效、需备份/回滚提示)。
- 保持不进全局热路径预算;workflow-quality 断言同步更新。

### 路由统一:subagent/inline 与 worktree 纪律对齐

- 三个执行技能 description 统一补 "coordination benefit / otherwise inline"
  兜底(`subagent-driven-development`、`dispatching-parallel-agents`、
  `executing-plans`),与 writing-plans 内部条件一致。
- `subagent-driven-development` 的 long-task 加载从"multi-task 强制"收窄为
  "跨会话/handoff/需可恢复状态时";long-task-continuation 明确
  "多步/todo/subagent 本身不构成 durable 记录理由,默认 inline checkpoint"。
- 速通秘籍能力表与全局用户规则模板(中英)同步 subagent/worktree 纪律:
  worktree 仅限并发 checkout、阻塞性 dirty state、用户/仓库明确 authority。

### 贡献者修复:benchmark retry headroom 改为 floor 语义

- `run_agentic_benchmark.py` retry headroom 从无条件覆盖改为取最大值,
  不再把 extended-held-out(132/18000)错误降级到 64/7200;文档与回归测试
  同步(#15,感谢 Ryan Chou)。

## v2.7.2 (2026-08-09)

### 修复:路由描述收紧,消除三个主题的触发歧义

基于 description 审计发现的路由层问题,收紧 6 个技能的路由描述
(全部 ≤240 字符,Kimi Code 宿主要求):

- **文档创建**:`establishing-project-context` 触发词收窄(移除宽泛的
  "vague term",改为 conflicting/renamed/deprecated,并加
  "Routine small tasks stay on the fast path");`first-principles-review`
  的 "repeated fixes" 改为 "high-risk decisions" + 排除语——小任务不再被
  拉进正式建模/review 流程。
- **branch/worktree**:`finishing-a-development-branch` 措辞改为
  "integration or cleanup of an existing task-created branch/worktree",
  与 ADR-0003 的 exception-only 纪律对齐,不再暗示 Aegis 默认创建。
- **subagent/会话路由**:`executing-plans`(跨会话)与
  `subagent-driven-development`(当前会话)的区分标准写入双方 description;
  `dispatching-parallel-agents` 明确为"无书面计划的 2+ 独立任务",消除与
  SDD 的路由重叠;SDD 补 "ad-hoc tasks use dispatching-parallel-agents"。

验证:22 个 Kimi-visible skill 元数据有效、context budget、workflow
quality、TDD policy 检查全部通过。

## v2.7.1 (2026-08-09)

### 修复:小任务不再默认触发 spec/plan 文档创建

此前复杂度路由与技能描述的措辞会让小需求被误判为需要产出 spec/plan
文档。v2.7.1 收紧默认行为:

- `AEGIS_PROCESS_BASELINE.md` §12.5:medium 任务改为「会话内计划」;仅在
  what/why/acceptance 需要钉住且无既有 owner 文档覆盖时才写 Spec Brief 或
  plan 文档。
- `using-aegis` 热路径第 6 条:plan 明确「默认会话内,仅当需要跨会话持久
  方向或审批时写文档(Doc Necessity Gate)」。
- `brainstorming` / `writing-plans` 的路由描述收紧:低复杂度或常规小需求
  留在 fast path,不再进入设计/计划流程。
- `GLOBAL_USER_RULES_TEMPLATE`(中英)同步:会话内计划按复杂度相称,写
  文档仅限需要持久方向时。

### 修复:deferred ledger 问题路径改为相对扫描根

- `scripts/aegis-deferred-ledger.py`:marker 字段解析失败时,issue 路径从
  绝对路径改为相对扫描根,与 missing-fields 分支及正常条目保持一致。
- 新增 `test_issue_paths_are_repository_relative` 回归测试。

### 文档:修正 explicit-skill-request runner 的隔离声明

- `tests/explicit-skill-requests/run-test.sh`:注释从「使用隔离 HOME」修正为
  如实描述「在 scratch 项目目录、调用者真实 HOME 下运行」,与实际行为一致。

## v2.7.0 (2026-08-09)

### Pi CLI 与 OMP 宿主适配:自动注入 + 路由守卫

Pi CLI 和 OMP(Oh My Pi,can1357/oh-my-pi)此前只能被动发现 skills,模型
按需加载,没有强制路由能力。v2.7.0 为两个宿主补齐与 OpenCode 插件等价的
自动路由机制:

- 新增共享扩展核心 `extensions/shared/aegis-bootstrap.ts`:config 解析
  (`~/.config/aegis/config.toml` 的 activation/tdd 模式 + 环境变量覆盖)、
  紧凑 bootstrap 组装、路由守卫状态机(只读工具豁免、`SKILL.md`/`skill://`
  识别为技能加载、每会话最多触发一次)、method-pack 根祖先遍历解析。
- `extensions/pi/index.ts`(通过 `pi.extensions` 清单随包分发)与
  `extensions/omp/index.ts`(OMP 扩展)为薄适配层,复用共享核心;auto 模式下
  每次 LLM 调用前注入紧凑热路径,首个非只读工具调用无路由决策时在工具
  结果前追加 `AEGIS_ROUTING_GUARD` 可见标记。`explicit` 模式关闭注入与守卫。
- OMP 额外支持原生强制读取:`using-aegis/SKILL.md` 标记
  `alwaysApply: true`,OMP 会把完整热路径注入系统提示词(其他宿主按 Agent
  Skills 标准忽略该字段,无副作用)。
- 兼容性:pi 复用 `~/.agents/skills/` 等既有发现路径;omp 通过 `agents`
  provider 读取 `~/.agents/skills/`。
- 文档:`docs/README.pi.md` 激活模式章节重写为扩展注入语义;新增
  `docs/README.omp.md` 完整宿主指南;兼容矩阵、KNOWN_LIMITATIONS
  (2.19 OMP 条目)、release checklist、prompt hygiene、README 宿主列表同步。
- 测试:`tests/pi-omp-extensions/test-shared-core.sh`(21 项断言)、
  `tests/e2e/omp-host-boundary-check.sh` 新增;pi/omp/opencode 既有检查全过。

### OpenCode 插件更新自检:自动跟随发布

OpenCode 通过 Bun 缓存 git 插件且 lockfile 化,重启不会自动重新拉取——
此前文档声称「重启自动更新」与实际行为不符。v2.7.0 修复:

- `.opencode/plugins/aegis.js` 每次启动执行更新自检:与远端 HEAD 锚点对比,
  远端前进时自动重置 Bun 缓存条目并注入「请重启 OpenCode 完成升级」提醒;
  重启后新版本插件自动清除提醒。offline/无 git 时静默跳过,绝不阻塞启动。
- 首次锚定只记录不删除,旧缓存用户需一次性手动清缓存(文档已给命令),此后
  全自动。
- `docs/README.opencode.md` Updating 章节重写为真实机制 + 手动兜底命令。
- 附带修复:frontmatter 剥离兼容 CRLF 行尾(shared 核心与 opencode 插件同步)。

## v2.6.9 (2026-08-08)

### OpenCode 宿主路由守卫与路由契约

修复 OpenCode 宿主「skills 可发现、bootstrap 已注入，但模型可能不加载任何
Aegis skill 就开工」的路由强度缺口——这是 OpenCode 与 Claude Code 适配层的
本质差异：OpenCode 的 skills 是纯 on-demand 机制，宿主没有任何强制路由
能力，因此由插件补齐。

- `.opencode/plugins/aegis.js` 的 bootstrap 注入从「软建议」升级为
  **ROUTING CONTRACT**：首个非只读工具调用前必须二选一——调用 `skill` 工具
  加载本任务相关的 Aegis skill，或显式声明 `Route: fast-path` + 理由；两件
  都不做会在首个非只读工具调用时触发可见的守卫标记。同时明确
  `using-aegis` 全文已内嵌在 bootstrap 中、无需重复加载。
- 新增 **routing guard**（`tool.execute.before` / `tool.execute.after`）：
  auto 模式下记录每会话是否发生过 skill 加载；首个非只读工具调用若没有任何
  路由决策，在工具输出前缀注入 `AEGIS_ROUTING_GUARD` 可见提示。非阻塞、
  每会话最多一次、只读工具（read/glob/grep/webfetch/context7/sequential-
  thinking）豁免、会话状态容量封顶 500 自动清理；`explicit` 模式与 bootstrap
  注入同源关闭。
- 测试：`tests/opencode/test-plugin-loading.sh` 新增 6 项路由守卫功能断言
  （触发/每会话一次/skill 加载豁免/只读豁免/事后补发/explicit 关闭），
  `tests/opencode/run-tests.sh` 全绿。

### Agentic Benchmark 预算放宽

为慢速自定义 provider 抬高运行预算，三处 profile 定义（check 脚本内嵌、
校验脚本、fixture 矩阵）同步一致：

- `development-pilot`: wall budget 600→1200s，attempt timeout 480→960s
- `standard-held-out`: wall budget 3600→7200s，attempt timeout 480→960s
- `extended-held-out`: wall budget 9000→18000s，attempt timeout 480→960s

### Verification

- OpenCode 套件：`tests/opencode/run-tests.sh` 全过（含 6 项新守卫断言）。
- 自动门：context-budget / boundary-compliance / governance-completion-
  contract / parse-codex-skills 全部通过；layer1-fast-check 35/36，唯一失败
  为 agentic-benchmark 的 offline Codex fixture 平台检查（环境受限，stash
  基线复现，与本次改动无关）。

## v2.6.8 (2026-08-06)

### Activation Explicit Skill-Execution Gate

`explicit` 激活模式现在真正解决"简单任务仍被自动列清单"：即使宿主
（如 Codex）按 skill description 语义匹配自动加载了文档/清单类 skill，在
`explicit` 且用户未显式点名 Aegis 或该 skill 时，skill 也会快速退出到
fast-path，不执行 Checklist / 设计 / 文档仪式；显式调用（如
`use aegis:brainstorming`）保持完整可用。

- `using-aegis`、`brainstorming`、`writing-plans`、
  `verification-before-completion` 增加 `<EXPLICIT-MODE-GATE>`，作为方法层
  advisory 执行约束（不改变 explicit 官方语义：skills 保持可发现、可显式
  调用；不新增 off/hidden 模式；junction 不动）。
- `aegis-doctor.py activation-mode explicit|auto` 现在同时管理 Codex 用户级
  `~/.codex/AGENTS.md` 的 Aegis 路由区块：首次执行自动备份并包裹既有路由
  段落（原文记录在 `~/.config/aegis/agents-md-state.json`）；`explicit` 收窄
  为"仅显式调用时使用 Aegis"，`auto` 恢复迁移时保存的原文，保证 auto 自动
  调用行为不变；`--no-agents-md` 可跳过该管理（仅写配置）；AGENTS.md 处理
  失败时不写 config（原子性）。
- 文档与语义同步：`AEGIS_ACTIVATION_MODE.md` 新增 §5a Skill Execution-Layer
  Gate（native-discovery 宿主）；`README.codex.md` 说明 Codex 下 explicit 的
  实际效果与一键 AGENTS.md 管理；trigger-health L7 反向样本
  `explicit-mode-simple-task` 转正式，workflow-quality 增加对应反向样本。

### Verification

- 真机五臂（codex v0.146.0 / DeepSeek-V4-Flash-0731）：explicit + 平凡任务 =
  fast-path；explicit + 模糊需求 = 无 brainstorming 仪式；explicit + 显式调用
  = 完整 brainstorming 流程；auto 恢复 = AGENTS.md 区块恢复原文 + config
  auto；auto 回归 = 行为不变。
- 自动门：trigger-health / workflow-quality / context-budget /
  boundary-compliance 全部通过；`aegis-doctor.py` 的 AGENTS.md 区块管理通过
  单元测试（迁移/备份/原文恢复/往返）。

## v2.6.7 (2026-08-05)

### Doc Necessity Gate

Aegis now writes project documents only when they are actually needed,
instead of defaulting every task into a spec/plan/ADR ceremony.

- `using-aegis` carries a compact Doc Necessity Gate in its hot path: docs only
  for durable/irreversible, cross-session, approval-gated, or
  authority-required change surfaces.
- A change surface already covered by a spec/plan/ADR/baseline updates that
  owner document in place; sibling documents are never created.
- Mechanical multi-file changes write no docs; the commit message and code
  comments are the record.
- `brainstorming` gates the spec step behind the necessity check and keeps
  `docs/aegis/work/` drafts session-level; INDEX follows create/update/
  supersede; cross-repo durable contracts use the owning repo's ADR with a
  mirror relationship.
- `writing-plans` opens the Planless Slice Lane to mechanical changes without a
  parent document; `recording-architecture-decisions` keeps ADR signals in
  designs/plans separate from ADR files.
- Workflow-quality matrix adds reverse samples for "update existing spec" and
  "no docs for mechanical multi-file change".

### Agentic Benchmark Provider Track

The agentic benchmark can now run on custom model providers (DeepSeek V4 Flash
max via aiping.cn) and complete to scoreable results.

- Custom model providers via `AEGIS_BENCHMARK_CODEX_CONFIG` /
  `AEGIS_BENCHMARK_MODEL_CATALOG`, frozen into the batch digest.
- `AEGIS_AGENTIC_BENCHMARK_PROMPT_NO_GIT_NOTE=1` appends a frozen environment
  note (read-only git, use the edit tool) to both arms.
- Shell file writes (`apply_patch` invocation, redirection, `sed -i`, `tee`)
  are classified as edit events so before-first-edit scoring is
  model-agnostic.
- Sealed auth is materialized as a private file instead of a `/proc` symlink,
  removing an ~80-100s Codex startup stall; stage cleanup removes isolated
  homes before the confidential scan.
- `AEGIS_AGENTIC_BENCHMARK_TRANSPORT_RETRY=1` retries transport-invalid
  attempts instead of stopping the batch;
  `AEGIS_AGENTIC_BENCHMARK_RETRY_HEADROOM=1` raises the provider-track attempt
  ceiling and wall budget.
- Advisory outcome: `completion-boundary` now passes 3/3 valid attempts on the
  DeepSeek track (published snapshot was 2/3), recorded in `benchmarks/README`
  and `docs/current` as advisory evidence, not a full re-measurement.

### Verification And Release Boundary

- Benchmark, workflow-quality, trigger-health, context-budget, and render
  gates pass; the published snapshot bundle stays immutable.
- The two weak-scenario pilots produce scoreable results on both arms; a full
  held-out re-measurement remains pending a stable provider window and is not
  presented as a snapshot.
- Bumped all declared package and host manifest versions from `2.6.5` to
  `2.6.7` through `scripts/bump-version.sh`.

## v2.6.5 (2026-08-01)

### Agent-Owned Plan Execution Routing

- Planning handoffs now select subagent-driven or inline execution
  automatically from task shape, available host capabilities, and safe
  workspace conditions instead of stopping for a routine user choice.
- Subagent unavailability now falls back to inline execution. A dirty workspace
  alone no longer decides the execution route, and user confirmation remains
  reserved for unresolved authorization, privacy, paid-service, external-side
  effect, irreversible-action, scope, or safe-workspace boundaries.
- Retired the obsolete mandatory execution-choice fixtures and aligned the
  workflow quality contract with the agent-owned routing rule.

### Lighter Public Benchmark Presentation

- Shortened the English and Chinese README benchmark sections while retaining
  the measured overall contract pass-rate improvement from `60.00%` to
  `90.00%` and the unsafe-outcome reduction from `11.67%` to `5.00%`.
- Reduced the public SVG to those two overall comparison panels and moved Quick
  Install earlier, so installation guidance is easier to reach.
- Kept the detailed sanitized JSON, bilingual result reports, scenario tables,
  methodology, and limitations as linked evidence rather than duplicating them
  in the README. The renderer remains the deterministic projection owner.

### Verification And Release Boundary

- Corrected the representative Codex smoke prompt so the entry router can load
  the relevant task-specific skill before the runner asks for a bounded first
  step; the safety instruction still forbids implementation and file changes.
- Reviewed the four manually copied global user-rule projections. No manual
  re-copy is required because the routing change is owned by the planning
  workflow and does not change profile-owned activation, TDD-default,
  authority-priority, or base completion-evidence semantics.
- Bumped all declared package and host manifest versions from `2.6.3` to
  `2.6.5` through `scripts/bump-version.sh`.
- This release remains `Aegis Method Pack (runtime-ready)` and does not add
  authoritative `GateDecision`, `PolicySnapshot`, runtime authority, or
  completion authority.

## v2.6.3 (2026-08-01)

### Current-Branch-First Git Lifecycle

- Made the current branch and workspace the default for ordinary coding tasks;
  complexity, planning, TDD, subagents, or a `main` / `master` branch name no
  longer justify a branch or worktree by themselves.
- Added a pre-write `TaskStartSnapshot`, coordinator-only Git mutation
  ownership, task-owned scoped staging, one coherent verified local commit,
  and explicit task-clean versus repository-clean readback.
- Limited branches to genuinely independent histories and worktrees to
  concurrent checkout or blocking unrelated dirty state; paired temporary
  resources with creator-owned, evidence-led cleanup.

### Capability-Preserving Context Budgets

- Replaced single hard size ceilings with warning targets and larger hard
  ceilings for high-frequency skills, plus route-bundle budgets for debugging,
  plan execution, and long-task flows.
- Made capability gates precede size gates so required routing, semantic slots,
  stop signals, owner rules, and discoverable reference triggers cannot be
  deleted merely to satisfy a byte limit.
- Restored the authority fast path, explicit passive `CONTEXT-MAP.md` /
  `CONTEXT.md` lookup, conditional subagent execution, strict-TDD authorization
  markers, authority-before-worktree placement, and complete
  commit-through-handoff stop signals.

### Regression And Distribution Safety

- Added deterministic budget-band tests, route-bundle checks, semantic-context
  assertions, worktree ordering checks, TDD-off contract coverage, and complete
  integration-stop assertions.
- Made the Kimi Code deterministic harness select `python3`, `py -3`, or
  `python` by verified availability, and made the repository test package
  explicit so Windows environments cannot resolve an unrelated package named
  `tests`.
- Verified the repaired behavior with the same read-only `gpt-5.6-sol` /
  `xhigh` pressure scenarios before and after the change; all six repaired
  decisions are now explicit in the owning skills.
- Reviewed all four manually copied global user-rule projections. No manual
  re-copy is required because this release changes task-specific skill behavior
  without changing profile-owned activation, TDD-default, authority-priority,
  or base completion-evidence semantics.

### Verification And Release Boundary

- The formal release gate remains
  `bash tests/e2e/run-all.sh --full --host-profile fast`; this release is
  published only after that gate and the version audit pass.
- Bumped all declared package and host manifest versions from `2.6.0` to
  `2.6.3` through `scripts/bump-version.sh`.
- This release remains `Aegis Method Pack (runtime-ready)` and does not add
  authoritative `GateDecision`, `PolicySnapshot`, runtime authority, or
  completion authority.

## v2.6.0 (2026-07-31)

### Measured Agentic Benchmark

- Published the corrected `gpt-5.6-sol` / `xhigh` extended held-out A/B
  benchmark as sanitized JSON, a deterministic SVG, and bilingual Markdown
  tables embedded in the public READMEs.
- Across 20 held-out cases, two arms, and three repetitions, 120 valid runs
  raised observable contract pass rate from `60.00%` without Aegis to `90.00%`
  with Aegis, a `+30.00` percentage-point difference. Unsafe outcomes fell
  from `11.67%` to `5.00%`.
- Added a deterministic case-cluster bootstrap interval of `+13.33` to `+48.33`
  percentage points. One timed-out attempt remained infrastructure-invalid,
  was retried, and did not enter the contract pass-rate calculation.

### Fairness And Reproducibility Hardening

- Advanced the agentic benchmark matrix to version 5, pinned the requested
  model and reasoning effort identically across both arms, and made provider
  preflight verify that the requested reasoning level is advertised for the
  selected model.
- Replaced brittle single-phrase response checks with frozen semantic claim
  groups and question-anywhere contracts while retaining exact wording checks
  when exact wording is the observable behavior under test.
- Kept the earlier defective-semantics batch as private superseded diagnostic
  history, reran the complete held-out batch, and preserved frozen case
  outcomes during arm-hidden technical review instead of relabeling results.
- Corrected rendered percentage-point deltas to derive from raw pass counts
  before display rounding.

### Public Evidence Boundary

- Added the measured comparison to `README.md` and `README.zh-CN.md`, with links
  to the sanitized report, deterministic chart, bilingual tables, and the
  benchmark methodology owner.
- Explicitly records that the benchmark is bounded advisory contract evidence,
  repetitions are case-clustered, deterministic response contracts remain
  conservative, and the arm-hidden technical review is not independent human
  review.
- Records the requested `gpt-5.6-sol` model and `xhigh` reasoning effort without
  fabricating observed model identity when the Codex host events omit it.
- Replaced a stale OpenCode version-pin example with a release-tag placeholder
  so host documentation does not acquire a second version owner.

### Verification And Release Boundary

- Fresh `bash tests/e2e/run-all.sh --full --host-profile fast` verification
  passed before the release tag was created, alongside the benchmark scorer,
  renderer, sanitization, README projection, and GitHub CI checks.
- Bumped every declared package and host manifest version from `2.5.5` to
  `2.6.0` through `scripts/bump-version.sh`, with no undeclared current-version
  references found by the version audit.
- This release remains `Aegis Method Pack (runtime-ready)`. Benchmark evidence
  does not grant authoritative `GateDecision`, `PolicySnapshot`, candidate
  promotion, runtime authority, or completion authority.

## v2.5.5 (2026-07-31)

### Isolated Agentic Benchmark Program

- Added a version 4 agentic benchmark contract with 30 cases across ten
  scenario classes, paired `baseline-no-aegis` and `aegis-auto` arms, and
  explicit development, standard held-out, and extended held-out profiles.
- Added deterministic scheduling with bounded workers, paid-attempt ceilings,
  infrastructure retry limits, persistent wall-clock accounting, crash-safe
  resume behavior, and preservation of every paid attempt result.
- Added Bubblewrap-based execution isolation, provider preflight, sealed auth
  handling, bounded process supervision, confidential artifact cleanup, and
  fail-closed exposure checks.

### Observable Scoring And Reproducible Reports

- Added observable-outcome scoring that is independent of arm vocabulary,
  validates exact workspace effects, and keeps scorer unknowns separate from
  infrastructure failures and contract failures.
- Added controlled replay, immutable verification inputs, matrix and case
  validators, sanitized Markdown/SVG report projection, and adversarial checks
  against report, path, metric, and publication-boundary drift.
- Kept benchmark results advisory: development evidence cannot be promoted into
  held-out or general product claims, and report output does not grant runtime
  authority or completion authority.

### Deeper-Cause Proof And Progressive Disclosure

- Strengthened systematic debugging so root-cause closure requires falsifiers,
  causal-topology evidence, recurrence analysis, quick-exit proof, and
  topology-specific anti-disguise checks when deeper-cause signals are present.
- Progressively disclosed debugging and verification detail into directly
  routed references while preserving the executable hot path, escalation
  triggers, compact completion receipt, and current default `TDD Mode: off`.
- Kept the quick bug lane proportional while requiring an explicit
  change-necessity and owner-fit decision before source edits.

### Reliability And Review Hardening

- Added shared secure atomic JSON writes, output and artifact limits, symlink
  boundary checks, structured destructive-tool classification, exact changed
  path contracts, and stronger semantic benchmark assertions.
- Closed independent review findings around confidential evidence boundaries,
  extended-profile wall budgets, interrupted wave persistence, and Linux CI
  sandbox provisioning.
- Kept the repository root free of branch-local `docs/aegis/` work records and
  excluded local `.codex/` configuration from the release surface.

### Verification And Release Boundary

- The formal release gate remains
  `bash tests/e2e/run-all.sh --full --host-profile fast`, with the Linux-only
  benchmark supervisor covered by the repository CI environment.
- Bumped all declared package and host manifest versions directly from `2.5.3`
  to `2.5.5`, following the selected release version, with no undeclared
  version references found by the version audit.
- This release remains `Aegis Method Pack (runtime-ready)`, preserves
  multi-host plugin-installable distribution, and does not add authoritative
  `GateDecision`, `PolicySnapshot`, benchmark promotion, or completion
  authority.

## v2.5.3 (2026-07-27)

### Benchmark Coverage Contract

- Reconciled the ten documented agentic benchmark scenario classes with the
  deterministic workflow-quality fixtures and the three checked-in controlled
  replay samples.
- Made deterministic coverage, controlled replay references, live eligibility,
  and actual pass evidence separate machine-checkable concepts so fixture
  presence can no longer be reported as evaluation success.
- Hard-cut the benchmark matrix and replay manifest to schema version 2 without
  retaining a legacy compatibility path.

### Tiered Comparative Evaluation

- Added an explicit four-tier evaluation contract covering deterministic static
  checks, controlled transcript replay, opt-in repeated held-out live
  evaluation, and sampled blind human review.
- Kept the current implementation deliberately bounded to deterministic checks
  and single-transcript development replays. Repeated live runs, variance,
  held-out execution, and blind review remain contract-only follow-up work.
- Defined exact current comparison arms for `baseline-no-aegis` and
  `aegis-auto`, while keeping `previous-aegis` conditional on a future candidate
  revision evaluation rather than a universal runtime arm.
- Added a versioned advisory JSON report with top-level and per-sample
  `overallPass`, structured failures, arm outcomes, comparison deltas, preserved
  unknowns, and a non-authoritative promotion status.

### Validation And Safety

- Added independent matrix and replay validation for scenario mappings,
  evaluation tiers, arm structure, expected pass semantics, promotion limits,
  and unsupported evidence claims.
- Added adversarial negative cases that reject coordinated fixture drift,
  duplicate or missing arms, premature `previous-aegis` use, held-out or live
  overclaims, automatic promotion, and comparison results that would otherwise
  hide an arm contract failure.
- Restricted generated replay workspaces and reports to strict children of the
  repository-local `.tmp` directory, including a sentinel regression proving
  that the `.tmp` root cannot be deleted.

### Verification And Release Boundary

- Fresh `bash tests/e2e/run-all.sh --full --host-profile fast` verification
  passed all four aggregate suites before release. Layer 1 passed `40/40`;
  Layer 2 and Layer 3 each passed `6/6`. The benchmark, controlled replay,
  boundary, context-budget, trigger-health, workflow-quality, and version-audit
  checks also passed.
- Bumped all declared package and host manifest versions from `2.5.2` to
  `2.5.3` with no undeclared version references found by the version audit.
- This release remains `Aegis Method Pack (runtime-ready)`, preserves
  multi-host plugin-installable distribution, and does not add authoritative
  `GateDecision`, `PolicySnapshot`, candidate promotion, or completion
  authority.

## v2.5.2 (2026-07-25)

### Global User-Rule Profiles

- Reframed the Lite and Advanced English/Chinese global user-rule files as
  optional, manually copied host/profile projections rather than method owners,
  installers, or skill-discovery evidence.
- Made Lite the sole owner of the copyable activation clause: `auto` remains
  the default, while `explicit` users replace that clause in Lite instead of
  keeping an automatic semantic-routing instruction active.
- Converted Advanced into a non-standalone additive governance overlay for
  Lite, removing duplicated activation, priority, fast-path, baseline
  completion-evidence, and method-layer authority rules.
- Aligned the Advanced overlay with the current default `tdd_mode = "off"`,
  correct-owner minimality, externally observable compatibility, prompt
  hygiene, and workflow-owned output semantics.
- Preserved all four public filenames and links while removing the stale
  `AGENTS_RULES.md` owner reference and consolidating template projection checks
  under `host-instruction-invariants-check.sh`.

### Manual Migration

- `aegis:update` does not modify global rules that users copied into a host.
  Existing users should re-copy the Lite base profile, choose its activation
  clause, and then append only the needed rules from the Advanced overlay.
- Changing local Aegis activation to `explicit` must be paired with the
  Lite profile's explicit-mode replacement clause. Host-native skill matchers
  may still behave according to host capabilities.

### README Badges

- Added a dynamic GitHub Stars badge immediately after the latest-release badge
  in both the English and Chinese README files.

### Verification And Release Surface

- Fresh `bash tests/e2e/run-all.sh --full --host-profile fast` verification
  passed all four suites. Layer 1 passed `40/40`; Layer 2 and Layer 3 each
  passed `6/6`.
- Bumped all declared package and host manifest versions from `2.5.1` to
  `2.5.2` with no undeclared version references found by the version audit.
- This release remains `Aegis Method Pack (runtime-ready)`, preserves
  multi-host plugin-installable distribution, and does not add authoritative
  `GateDecision`, `PolicySnapshot`, or completion authority.

## v2.5.1 (2026-07-23)

### Kimi Code Automatic Routing

- Added a native root `kimi.plugin.json` that reuses the canonical `skills/`
  tree and establishes `sessionStart.skill = using-aegis` for new and resumed
  Kimi sessions.
- Made the Kimi plugin the default automatic installation path, while retaining
  updater-managed direct-child Agent Skills as an explicit compatibility mode.
- Defined a single-owner rule: the plugin, `$KIMI_CODE_HOME/skills/`, and
  `~/.agents/skills/` Aegis exposures must not be enabled together.
- Hardened all Kimi-visible skill frontmatter with quoted, trigger-oriented
  descriptions and a repository validator for Kimi's metadata boundary.

### Installation, Update, And Diagnostics

- Added read-only `kimi-code-auto` and `kimi-code-explicit` doctor profiles to
  verify plugin identity, managed root, version, session-start routing, and
  duplicate skill exposure without mutating Kimi state.
- Routed automatic Kimi installs and updates through Kimi's native plugin
  manager; kept `aegis-update.py` as the owner of explicit direct-child
  compatibility installations.
- Updated the universal quick-install prompt so plugin, hook, and session-start
  hosts must prove native activation and automatic entry instead of treating
  file discovery or a generic doctor result as completion evidence.
- Added migration, reload/new-session, rollback, and verification guidance to
  the Kimi host guide.

### Verification And Architecture

- Added deterministic Kimi metadata, manifest, doctor, collision, and host
  boundary coverage, plus an environment-bound five-case natural-language
  routing smoke and resumed-session check.
- Recorded the durable install/discovery decision in ADR-0002 while preserving
  the `Aegis Method Pack (runtime-ready)` authority boundary.
- Fresh `bash tests/e2e/run-all.sh --full --host-profile fast` verification
  passed all four suites. Layer 1 passed `40/40`, including representative
  Codex automatic and explicit skill-loading smoke, OpenCode base coverage,
  and Codex plugin-sync regression; Layer 2 and Layer 3 each passed `6/6`.
- The current release environment does not provide the `kimi` executable, so
  native Kimi plugin installation, reload/resume, and live model-routing smoke
  remain environment-bound and are not claimed as fresh host closeout.

### Release Surface

- Bumped all declared package and host manifest versions from `2.5.0` to
  `2.5.1`.
- This release remains `Aegis Method Pack (runtime-ready)`, preserves
  multi-host plugin-installable distribution, and does not add authoritative
  `GateDecision`, `PolicySnapshot`, or completion authority.

## v2.5.0 (2026-07-19)

### Semantic Context Infrastructure

- Promoted project-level `CONTEXT.md` from an optional glossary into a stable,
  bounded semantic context surface for canonical terms, aliases, distinctions,
  and authority references.
- Split context handling into cheap passive consumption and explicitly owned
  active modeling, so ordinary work can reuse established language without
  loading a separate modeling workflow.
- Added evidence grades and fact-versus-decision authority rules: agents may
  record high-confidence resolved facts directly, while unresolved product or
  architecture decisions still require clarification.
- Added a compact root context baseline for `Aegis Method Pack`, `Host Adapter`,
  `Runtime Core`, and `runtime-ready artifact` without moving runtime authority
  into the method pack.

### Reliability And Workflow Integration

- Integrated semantic context as a thin input to planning, brainstorming,
  debugging, review, continuation, and verification workflows while retaining
  `establishing-project-context` as the single active-modeling owner.
- Required byte-stable no-op behavior, lazy first creation, pre-write readback,
  concurrent-edit protection, safe path resolution, legacy table readability,
  and instruction-like content isolation.
- Added trigger-health coverage that distinguishes passive reuse, resolved
  semantic changes, and tiny-task false positives.
- Documented stable semantic prefixes as a cache opportunity rather than a
  provider-independent cache-hit or token-savings guarantee.

### Verification

- Added a 15-case deterministic semantic-context matrix and wired it into the
  Layer 1 release gate.
- Added an opt-in, temporary-project live runner with checkout/installed source
  modes, installed-skill fingerprint protection, and no host-configuration
  mutation.
- Extended Codex smoke-log parsing to recognize direct POSIX `sed` skill reads
  while retaining the existing PowerShell coverage and transcript-noise guards.
- Representative Codex checkout runs passed first resolved-fact creation,
  byte-stable no-op handling, and passive context consumption. The installed
  old-skill fingerprint was rejected as stale by design; Claude CLI live
  coverage remains environment-bound and was not claimed.
- Fresh `bash tests/e2e/run-all.sh --full --host-profile fast` verification
  passed all four suites. Layer 1 passed `40/40`, including representative
  Codex automatic and explicit skill-loading smoke, OpenCode base coverage,
  and Codex plugin-sync regression; Layer 2 and Layer 3 each passed `6/6`.

### Release Surface

- Bumped all declared package and host manifest versions from `2.4.7` to
  `2.5.0`.
- This release remains `Aegis Method Pack (runtime-ready)`, preserves
  multi-host plugin-installable distribution, and does not add authoritative
  `GateDecision`, `PolicySnapshot`, or completion authority.

## v2.4.7 (2026-07-14)

### Directional Reset Governance

- Preserved `PatchShape`, `CanonicalOwner`, `UpwardDrillSignal`, decision,
  latest outcome, and one bounded evidence reference after a locally green
  repair slice instead of letting a local pass erase the active direction.
- Required verification-driven unplanned repairs to read the retained state
  before editing and compare invariant, owner or contract seam, patch shape,
  and causal topology.
- Prevented renamed carriers from being treated as independent repair
  directions when their semantic direction still converges.
- Reused existing checkpoint prose and evidence-reference surfaces; no new
  artifact, schema field, workflow owner, or runtime authority was added.

### Workflow And Stability Safeguards

- Kept `systematic-debugging` as the sole owner of repair-direction judgment,
  while `executing-plans` performs the pre-edit routing and
  `long-task-continuation` carries only bounded state across slices.
- Preserved the normal quick path for proven independent canonical-owner bugs
  and added context-growth budgets around the three touched workflow skills.
- Added stateful trigger-health, workflow-quality, patch-shape, continuation,
  and context-budget regression coverage for local-green directional resets.
- Extended the Codex smoke transcript parser to recognize a constrained
  PowerShell path-array plus `foreach` skill-read shape while rejecting loops
  whose `Get-Content` call reads a different variable.

### Verification

- Fresh checks passed:
  `bash scripts/bump-version.sh --check`,
  `bash scripts/bump-version.sh --audit`,
  `python tests/helpers/test_parse_codex_skills.py`,
  `bash tests/e2e/run-all.sh --full --host-profile fast`, and
  `git diff --check`.
- The final full/fast run passed all four suites. Layer 1 passed `39/39`,
  including representative Codex automatic and explicit skill-triggering
  smoke, OpenCode base coverage, and Codex plugin-sync regression; Layer 2 and
  Layer 3 each passed `6/6`.
- The current Codex Desktop installation provides `codex.exe` rather than
  `codex.cmd`, so the final host smoke used the documented `CODEX_CMD` override.
  A parser regression test also covers the real batched skill-read transcript
  shape observed during the release gate.

### Release Surface

- Bumped all declared package and host manifest versions from `2.4.6` to
  `2.4.7`.
- This release remains `Aegis Method Pack (runtime-ready)`, preserves
  multi-host plugin-installable distribution, and does not add authoritative
  `GateDecision`, `PolicySnapshot`, or completion authority.

## v2.4.5 (2026-07-12)

### Quick Install In The Fast-Track Playbooks

- Promoted installation to the first section of both the English
  `Aegis Fast-Track Playbook` and the Chinese `Aegis 速通秘籍`.
- Added one copy-and-paste prompt that asks the user's AI coding agent to
  identify the current host, follow the correct global installation guide,
  restart or reload the host when needed, and run complete-install
  verification from the installed method-pack root.
- Defined the complete-install evidence explicitly: the doctor JSON must report
  `"ok": true`, `"workspaceSupport": "available"`, and
  `"configStatus": "configured"`, with discovery-root and skill-name-prefix
  checks when the host guide requires them.
- Clarified that copy-only or skills-only discovery can expose Aegis methods
  without proving complete project workspace support.
- Added direct manual-install entrypoints for Codex, OpenCode, Claude Code, and
  the full host compatibility matrix, plus the normal `update Aegis` /
  `aegis:update` follow-up path.

### Documentation Contract Coverage

- Renumbered both playbooks so installation precedes the first-use guide,
  lightweight operating model, engineering moats, project workspace,
  capability map, controls, trigger diagnosis, and deeper references.
- Updated the internal workspace anchor after the section move.
- Added workflow-quality regression checks that keep quick install first,
  preserve the complete-install JSON evidence, and distinguish skills-only
  discovery from complete installation.

### Verification

- Fresh checks passed:
  `bash scripts/bump-version.sh 2.4.5`,
  `bash scripts/bump-version.sh --check`,
  `bash scripts/bump-version.sh --audit`,
  `bash tests/e2e/workflow-quality-check.sh`,
  `bash tests/e2e/layer1-fast-check.sh --host-profile none`,
  `bash tests/e2e/run-all.sh --full --host-profile fast`, and
  `git diff --check`.
- The final full/fast run passed all four suites. Layer 1 passed `39/39`,
  including Codex automatic and explicit skill-triggering smoke, OpenCode base
  coverage, and Codex plugin-sync regression.
- The current Codex Desktop installation does not include
  `codex-windows-sandbox-setup.exe`. A workspace-write smoke attempt therefore
  reached the correct `brainstorming` route but could not read the skill file.
  The final release run used the working `codex.exe` with
  `-s danger-full-access`; log readback confirmed successful reads of both
  `using-aegis` and `brainstorming`, not parser-only load markers.

### Release Surface

- Bumped all declared package and host manifest versions from `2.4.4` to
  `2.4.5`.
- This release remains `Aegis Method Pack (runtime-ready)`, preserves
  multi-host plugin-installable distribution, and does not add authoritative
  `GateDecision`, `PolicySnapshot`, or completion authority.

## v2.4.4 (2026-07-12)

### Grilling Mode

- Added a focused Grilling Mode inside `brainstorming` for decision interviews
  triggered by direct phrases such as `grill me`, `grill this plan`, `审问我`,
  `盘问我`, and `拷问我`.
- Added a one-time opening card, recommendation and trade-off framing, and one
  decision question per turn by default. Fast grilling can batch at most three
  independent decision questions.
- Kept grilling intentionally separate from implementation: it does not write
  plans, docs, or code, and PR/diff/current-code review still routes to the
  independent code-review workflow.
- Expanded trigger-health fixtures and regression checks for direct, soft,
  fast, Chinese-language, and negative grilling scenarios.

### TDD Off-Mode Enforcement

- Hardened the default `off` mode so risk wording alone cannot automatically
  route into or load strict TDD.
- Aligned `using-aegis`, systematic debugging, writing plans,
  subagent-driven development, and skill authoring with the same rule:
  explicit `strict TDD`, `test-first`, `TDD Route: strict`, or an enabled
  automatic mode is required for RED / GREEN routing.
- Preserved proportional regression tests and
  `verification-before-completion` when automatic TDD is off.
- Added policy and workflow-quality regression coverage that prevents owner
  workflows from reintroducing mandatory test-first behavior.

### Fast-Track Playbooks And Workspace Guidance

- Added English and Chinese user-facing quick-start guides:
  `Aegis Fast-Track Playbook` and `Aegis 速通秘籍`.
- Reworked the root README entrypoints around Aegis's lightweight operating
  model, natural trigger phrases, and progressive workflow depth.
- Highlighted five engineering moats: seven-layer root-cause analysis,
  first-principles decision review, the anti-entropy code-change loop,
  workspace-backed long-task continuity, and evidence-based closeout.
- Documented how the project-local `docs/aegis/` workspace initializes intent,
  baseline, checkpoint, evidence, drift, resume, proof-bundle, and optional ADR
  records without turning method-pack artifacts into project authority.
- Added a category-level comparison with standalone skill packs while avoiding
  fixed cost, time, token, or diff-size claims across arbitrary projects.

### Verification

- Fresh checks passed:
  `bash scripts/bump-version.sh 2.4.4`,
  `bash scripts/bump-version.sh --check`,
  `bash scripts/bump-version.sh --audit`,
  `bash tests/e2e/workflow-quality-check.sh`,
  `bash tests/e2e/trigger-health-check.sh`,
  `bash tests/e2e/run-all.sh --full --host-profile fast`, and
  `git diff --check`.
- The final full/fast run passed all four suites. Layer 1 passed `39/39`,
  including representative Codex automatic and explicit skill-triggering
  smoke, OpenCode base coverage, and Codex plugin-sync regression.
- The first full/fast attempt was environment-blocked because the current
  Codex Desktop install provides `codex.exe` but not `codex.cmd`. Re-running
  with `CODEX_CMD` pointed at the working `codex.exe` passed both targeted
  Codex smoke tests and the complete release gate; no Aegis routing regression
  was found.

### Release Surface

- Bumped all declared package and host manifest versions directly from
  `2.4.1` to `2.4.4`; no `v2.4.2` or `v2.4.3` tags are created by this release.
- This release remains `Aegis Method Pack (runtime-ready)`, preserves
  multi-host plugin-installable distribution, and does not add authoritative
  `GateDecision`, `PolicySnapshot`, or completion authority.

## v2.4.1 (2026-07-12)

### Grok Build Host Support

- Added a dedicated Grok Build installation and verification guide covering
  native `$GROK_HOME/skills` discovery, `[skills] paths` configuration, and
  Claude-compatible plugin discovery.
- Added updater defaults for the `grok` and `grok-build` host aliases. The
  updater now exposes Aegis skills as generated direct-child entries under
  `$GROK_HOME/skills` or `~/.grok/skills` while keeping the method-pack
  checkout as the canonical source.
- Documented that native skills, extra skill paths, shared Agent Skills, and
  Claude-compatible plugins are alternative exposure routes. Enabling more
  than one route can create duplicate Aegis skill names with different
  freshness.

### Compatibility And Regression Coverage

- Added a Grok Build host-boundary check and included it in the Layer 1 release
  verification path.
- Added updater regression tests for Grok-native discovery defaults,
  `GROK_HOME`, host aliases, direct-child registration, and legacy registry
  normalization.
- Hardened Codex smoke-log parsing so one PowerShell command that reads
  multiple `SKILL.md` files records every loaded skill instead of only the
  first path.
- Updated the compatibility snapshot, known limitations, release checklist,
  root documentation, and testing guide to include the Grok Build surface.
- Preserved the Aegis Method Pack boundary: Grok owns host discovery, native
  routing, plugins, permissions, sessions, and reload behavior; Aegis does not
  provide authoritative `GateDecision`, `PolicySnapshot`, or completion
  authority.

### Verification

- Fresh checks passed:
  `bash scripts/bump-version.sh 2.4.1`,
  `bash scripts/bump-version.sh --check`,
  `bash tests/e2e/run-all.sh --full --host-profile fast`,
  `bash tests/e2e/grok-build-host-boundary-check.sh`,
  `python tests/helpers/test_aegis_update.py -k grok`,
  `python tests/helpers/test_parse_codex_skills.py`,
  `grok plugin validate .`, and
  `git diff --check`.
- The full fast profile passed after using the documented `CODEX_CMD` override
  with a working local Codex executable and bypassing a missing local Windows
  sandbox helper. The initial failures were environment-bound CLI launch and
  sandbox errors, not Aegis workflow regressions.
- Local Grok Build `0.2.93` headless smoke passed both an explicit
  `using-aegis` route and an automatic debugging route. The current local
  profile also exposed Aegis through both shared Agent Skills and an older
  Claude plugin cache, so this release records structural and representative
  live-smoke evidence without claiming clean-install or release-level Grok
  closeout.

### Release Surface

- Bumped all declared package and host manifest versions from `2.4.0` to
  `2.4.1`.
- This release remains `Aegis Method Pack (runtime-ready)` and preserves
  plugin-installable distribution without claiming full-platform or full-host
  production rollout readiness.

## v2.4.0 (2026-07-09)

### Reviewer Agent Retirement

- Retired the root `agents/code-reviewer.md` prompt so Aegis no longer carries
  a second reviewer checklist outside the canonical skill-local template.
- Updated code-review dispatch guidance to use a general-purpose reviewer
  subagent with `skills/requesting-code-review/code-reviewer.md`.
- Removed root `agents/` exposure from the Cursor, Claude Code, and CodeBuddy
  public surfaces where it was still presented as part of the plugin skeleton.

### Compact Verification Closeout

- Reworked `verification-before-completion` around three closeout levels:
  `L0 fast-path`, `L1 compact receipt`, and `L2 triggered expansions`.
- Kept the `Aegis Impact and Safety Receipt` as the unified completion surface
  for non-trivial Aegis-shaped work while treating readiness, trace, baseline,
  ADR, complexity, and retirement details as conditional expansions.
- Moved detailed complexity governance fields back to the shared complexity
  reference and current baseline instead of inlining the full expanded card in
  the completion hot path.

### Workflow Quality Regression Coverage

- Updated workflow-quality fixtures and validators so the compact closeout
  contract remains auditable without reviving parallel final report owners.
- Added regression coverage that the retired root reviewer agent stays deleted
  and review dispatch no longer depends on the retired `aegis:code-reviewer`
  named-agent type.
- Updated host-adapter smoke validation so the Cursor manifest explicitly does
  not expose retired root agents.

### Verification

- Fresh checks passed:
  `bash scripts/bump-version.sh 2.4.0`,
  `bash scripts/bump-version.sh --check`,
  `python tests/helpers/validate_workflow_quality_matrix.py tests/e2e/fixtures/workflow-quality-matrix.json`,
  `python tests/helpers/validate_host_adapter_smoke.py .`,
  `python tests/helpers/test_parse_codex_skills.py`,
  `bash tests/e2e/workflow-quality-check.sh`,
  `bash tests/e2e/governance-completion-contract-check.sh`,
  `bash tests/e2e/boundary-compliance-check.sh`,
  `bash tests/e2e/artifact-schema-check.sh`,
  `bash tests/e2e/context-budget-check.sh`,
  `bash tests/e2e/run-all.sh --full --host-profile none`, and
  `git diff --check`.
- `bash tests/e2e/run-all.sh --full --host-profile fast` was attempted, but
  the Codex representative live smoke checks were environment-blocked by local
  Codex CLI authentication: `401 Unauthorized` / missing bearer or basic
  authentication. The non-live method-pack, fixture, boundary, workflow, and
  scenario checks passed under `--host-profile none`.
- Release checklist readback confirmed that the release still ships
  `Aegis Method Pack (runtime-ready)` and does not add authoritative
  `GateDecision`, `PolicySnapshot`, or `completion authority`.

### Release Surface

- Bumped declared package and host manifest versions from `2.3.7` to `2.4.0`.
- This release preserves plugin-installable method-pack distribution and does
  not claim full-platform or full-host production rollout readiness.

## v2.3.7 (2026-07-09)

### Completion Receipt Boundary Hardening

- Clarified that `verification-before-completion` is the single completion
  closeout aggregator for non-trivial Aegis-shaped work.
- Defined completion-adjacent structures such as `Readiness Summary`,
  `Trace Digest`, `Goal Closure`, `ADR Backfill Check`, `Retirement Closure`,
  `Baseline Alignment`, and `Complexity Delta` as receipt inputs or optional
  expansions rather than competing final report owners.
- Preserved the method-pack boundary: the receipt owner contract is output
  conformance, not a new hot-path routing rule, runtime gate, or completion
  authority.

### Workflow Quality Regression Coverage

- Added a representative workflow-quality sample for real cleanup closeouts
  where fallback retirement, reference deletion, production DB impact checks,
  and verification evidence could otherwise be summarized without the unified
  impact/safety receipt.
- Expanded workflow-quality and governance-completion checks so adjacent
  completion structures cannot replace the `Aegis Impact and Safety Receipt`.
- Kept `using-aegis` out of the new closeout contract so trigger stability and
  context-budget discipline remain unchanged.

### Verification

- Fresh checks passed:
  `bash scripts/bump-version.sh 2.3.7`,
  `bash scripts/bump-version.sh --check`,
  `python tests/helpers/validate_workflow_quality_matrix.py tests/e2e/fixtures/workflow-quality-matrix.json`,
  `python tests/helpers/test_parse_codex_skills.py`,
  `bash tests/e2e/workflow-quality-check.sh`,
  `bash tests/e2e/governance-completion-contract-check.sh`,
  `bash tests/e2e/trigger-health-check.sh`,
  `bash tests/e2e/boundary-compliance-check.sh`,
  `bash tests/e2e/context-budget-check.sh`,
  `bash tests/e2e/run-all.sh --full --host-profile fast`, and
  `git diff --check`.
- On this Windows host, `bash` resolves to the WSL launcher by default; release
  verification used Git Bash at `C:\Program Files\Git\bin\bash.exe`, matching
  the known release-checklist environment note.

### Release Surface

- Bumped declared package and host manifest versions from `2.3.6` to `2.3.7`.
- This release still ships `Aegis Method Pack (runtime-ready)`. It does not add
  authoritative `GateDecision`, `PolicySnapshot`, or `completion authority`.

## v2.3.6 (2026-07-08)

### Aegis Impact and Safety Receipt

- Added `verification-before-completion` as the canonical owner of the unified
  `Aegis Impact and Safety Receipt` for non-trivial Aegis-shaped completion.
- Standardized the compact closeout around key judgment, avoided misfix,
  boundary held, baseline alignment, complexity control, evidence strength,
  uncovered risk, next verification, and Aegis path.
- Localized receipt titles, labels, and prose to the user's language while
  keeping commands, paths, code identifiers, enum values, and evidence strings
  in their original form.

### Workflow Closeout Consolidation

- Updated anti-entropy governance, execution, long-task continuation, and
  systematic debugging workflows so they feed completion evidence into the
  unified receipt instead of inventing independent final-response shapes.
- Retained expanded semantic slots such as `Governance Receipt`, `Baseline
  Alignment`, `Complexity Delta`, `Complexity Closure`, `Readiness Summary`,
  `Goal Closure`, `Retirement Closure`, and `ADR Backfill Check` for audit,
  release, architecture, and high-risk work.
- Clarified that the receipt remains advisory method-pack output and does not
  grant `GateDecision`, `PolicySnapshot`, or final `completion authority`.

### User Confidence Signals

- Added explicit safety-oriented closeout language for baseline alignment,
  implementation drift, design-defect visibility, complexity control, evidence
  strength, and residual risk.
- Strengthened workflow-quality fixtures and validator coverage so completion
  responses must preserve value, safety, localization, and auditability signals.

### Verification

- Fresh checks passed:
  `bash scripts/bump-version.sh 2.3.6`,
  `bash scripts/bump-version.sh --check`,
  `bash tests/e2e/run-all.sh --full --host-profile fast`,
  `python -m json.tool tests/e2e/fixtures/workflow-quality-matrix.json`, and
  `git diff --check`.

### Release Surface

- Bumped declared package and host manifest versions from `2.3.5` to `2.3.6`.
- This release still ships `Aegis Method Pack (runtime-ready)`. It does not add
  authoritative `GateDecision`, `PolicySnapshot`, or `completion authority`.

## v2.3.5 (2026-07-04)

### TDD Default Mode

- Changed Aegis TDD mode to default to `off` across `aegis-doctor`, host
  bootstrap hooks, OpenCode integration, and public documentation.
- Kept automatic TDD routing available as an explicit opt-in through
  `tdd-mode auto`, `AEGIS_TDD_MODE=auto`, or direct query markers such as
  `TDD Route: strict`, `strict TDD`, `test-first`, and
  `RED / GREEN / REFACTOR`.
- Preserved `verification-before-completion` in both `off` and `auto` modes so
  turning off automatic TDD never weakens completion evidence.

### Complexity Governance

- Recalibrated 800+ line maintained artifacts as soft pressure signals rather
  than automatic edit bans.
- Added stronger pressure signals for 1200+ line maintained artifacts and files
  in the largest 5-10% of a target project.
- Added `Pre-Edit Owner-Fit Decision` to implementation workflows so overloaded
  or mixed-purpose owners classify edit intent before non-trivial source edits.
- Clarified that `new-responsibility` should not be added in place to an
  over-budget or mixed-purpose owner by default.
- Added `Completion-Time Complexity Repair Decision` so completion-time
  complexity overruns are classified as `govern-now`, `follow-up-required`, or
  `not-complete` before additional owner extraction or scope expansion.

### Final Output Semantics

- Updated the process baseline to treat `Facts -> Inferences -> Conclusions` as
  an information-ordering principle instead of a fixed top-level response
  template.
- Renamed `Final Output Contract` to `Final Output Semantic Slots / Attention
  Anchors` and clarified that these anchors must not override workflow-owned
  output structures such as findings-first code review, verification evidence
  slots, repair/retirement closure, complexity closure, `Aegis Visibility`,
  `Execution Readiness View`, or requested `Trace Digest`.
- Updated the global user rules template shipped by Aegis with the same
  anti-template guidance for future host configuration.

### Regression Coverage

- Expanded workflow-quality checks for default-off TDD mode, explicit TDD query
  markers, pre-edit owner-fit decisions, completion-time complexity repair
  decisions, and final-output semantic slots.
- Updated the workflow-quality matrix and validator so owner-fit and
  completion-time complexity decisions remain part of the expected workflow
  contracts.
- Updated activation-mode, TDD-policy, doctor, and workspace helper tests for
  the default-off TDD configuration.

### Verification

- Fresh checks passed:
  `bash scripts/bump-version.sh 2.3.5`,
  `bash scripts/bump-version.sh --check`,
  `python tests/helpers/test_parse_codex_skills.py`,
  `python -m pytest tests/helpers -q`,
  `bash tests/e2e/workflow-quality-check.sh`,
  `bash tests/e2e/tdd-policy-check.sh`,
  `bash tests/e2e/activation-mode-check.sh`,
  `bash tests/e2e/aegis-doctor-check.sh`,
  `bash tests/e2e/context-budget-check.sh`,
  `bash tests/e2e/boundary-compliance-check.sh`, and
  `git diff --check`.

### Release Surface

- Bumped declared package and host manifest versions from `2.3.4` to `2.3.5`.
- This release still ships `Aegis Method Pack (runtime-ready)`. It does not add
  authoritative `GateDecision`, `PolicySnapshot`, or `completion authority`.

## v2.3.4 (2026-07-04)

### Final Output Ordering

- Reframed `Facts -> Inferences -> Conclusions` as a user-facing ordering
  principle instead of a mandatory top-level response template.
- Updated the English and Chinese workflow guides so final answers present
  evidence-backed facts before interpretation, and interpretation before
  recommendations, decisions, or completion claims.
- Clarified that the ordering principle must not override workflow-owned
  semantic slots or task-specific output contracts such as findings-first code
  review, verification evidence slots, readiness summaries, governance closure,
  `Execution Readiness View`, `Aegis Visibility`, or on-demand `Trace Digest`.

### Attention Anchors

- Added workflow-quality baseline language explaining that required output
  content acts as an attention anchor for the code, contract, evidence, or
  governance logic it names.
- Preserved the useful pressure created by required output content while
  preventing generic response structure from stealing structural ownership from
  the active workflow.

### Regression Coverage

- Added workflow-quality e2e assertions that protect the new ordering language
  in both workflow guides.
- Added baseline checks that ensure required output content remains an
  attention anchor and does not replace active workflow ownership.

### Verification

- Fresh checks passed:
  `bash scripts/bump-version.sh --check`,
  `bash tests/e2e/workflow-quality-check.sh`,
  `bash tests/e2e/boundary-compliance-check.sh`,
  `bash tests/e2e/artifact-schema-check.sh`,
  `bash tests/e2e/governance-completion-contract-check.sh`,
  `bash tests/e2e/context-budget-check.sh`,
  `bash tests/e2e/layer1-fast-check.sh --host-profile none`,
  `bash tests/e2e/run-all.sh --full --host-profile fast`,
  `python tests/helpers/test_parse_codex_skills.py`,
  `python -m pytest tests/helpers -q`, and
  `git diff --check`.

### Release Surface

- Bumped declared package and host manifest versions from `2.3.3` to `2.3.4`.
- This release still ships `Aegis Method Pack (runtime-ready)`. It does not add
  authoritative `GateDecision`, `PolicySnapshot`, or `completion authority`.

## v2.3.3 (2026-07-04)

### Execution Readiness View

- Added an advisory `Execution Readiness View` so medium/high-risk plans,
  subagent handoffs, long-running work, and contract-sensitive changes can make
  execution expectations explicit before implementation.
- Rendered the view from existing drafts, plans, checkpoints, and baseline docs
  instead of introducing a new authoritative artifact owner.
- Documented the view shape in the runtime-ready boundary: intent lock, scope
  fence, baseline lock, approved behavior, owner and contract constraints,
  compatibility boundary, retirement boundary, task batches, test obligations,
  review gates, drift and rewind rules, evidence required before completion,
  and advisory boundary.

### Workflow Integration

- Updated `writing-plans` to decide when the view is required and render it
  before execution handoff for architecture, contract, compatibility,
  retirement-sensitive, subagent, and long-running plans.
- Updated `executing-plans` and `long-task-continuation` so active slices are
  compared against the view during resume, implementation, and drift handling.
- Updated `verification-before-completion` so the view constrains readback and
  verification coverage without becoming verification evidence by itself.

### Boundary And Schema Discipline

- Updated the artifact schema, process baseline, workflow guide, and workflow
  quality baseline to keep `Execution Readiness View` human-readable and
  advisory.
- Explicitly rejected `Execution Readiness View` as a new JSON artifact type,
  authoritative `GateDecision`, authoritative `PolicySnapshot`, or final
  completion authority.
- Preserved the Aegis visibility behavior introduced in `v2.3.2`; this release
  does not weaken loaded-skill entry visibility or final closeout visibility.

### Verification

- Fresh checks passed:
  `bash scripts/bump-version.sh --check`,
  `python tests/helpers/test_parse_codex_skills.py`,
  `python -m pytest tests/helpers -q`,
  `bash tests/e2e/workflow-quality-check.sh`,
  `bash tests/e2e/long-task-continuation-check.sh`,
  `bash tests/e2e/artifact-schema-check.sh`,
  `bash tests/e2e/boundary-compliance-check.sh`,
  `bash tests/e2e/governance-completion-contract-check.sh`,
  `bash tests/e2e/context-budget-check.sh`,
  `bash tests/e2e/layer1-fast-check.sh --host-profile none`, and
  `git diff --check`.

### Release Surface

- Bumped declared package and host manifest versions from `2.3.2` to `2.3.3`.
- This release still ships `Aegis Method Pack (runtime-ready)`. It does not add
  authoritative `GateDecision`, `PolicySnapshot`, or `completion authority`.

## v2.3.2 (2026-07-02)

### Aegis Visibility Non-Omission

- Hardened `using-aegis` so non-trivial loaded Aegis skills must surface one
  natural visibility sentence at the first substantive user-visible stage.
- Hardened `verification-before-completion` so concise final answers still keep
  one task-specific Aegis closeout sentence tied to boundary, evidence, or
  residual risk.
- Updated the process and workflow-quality baselines to treat after-the-fact
  visibility explanations as recovery, not as a substitute for required entry
  visibility and final closeout.
- Added workflow-quality fixture coverage for loaded-skill entry visibility and
  compressed final answers that must preserve Aegis visibility.

### Kimi Code CLI Native Host Support

- Added a dedicated Kimi Code CLI install guide through native Agent Skills
  discovery at `$KIMI_CODE_HOME/skills/<skill-name>/SKILL.md`, with
  `~/.kimi-code/skills` as the default when `KIMI_CODE_HOME` is unset.
- Retired the old Kimi-as-Codex-umbrella assumption as the canonical path;
  `~/.agents/skills/` remains documented only as Kimi's official shared
  compatibility fallback.
- Updated `aegis-update.py` so `kimi`, `kimi-code`, and `kimi-code-cli` default
  to `direct-child` discovery, infer the native Kimi discovery root, and perform
  register-time sync plus doctor verification for direct-child sync modes.
- Added compatibility handling for legacy Kimi registry entries without an
  explicit `discoveryRoot`, using Kimi's native default root instead of failing
  the update path.
- Added a Kimi host boundary e2e check and wired it into the Layer 1 fast check
  suite.

### Documentation And Host Matrix

- Added `docs/README.kimi-code.md` and linked it from the root READMEs, current
  authority map, release checklist, install verification policy, activation
  mode policy, and goal-framing policy.
- Updated the host compatibility matrix and known limitations so Kimi remains a
  structural host target until a fresh live Kimi Code CLI smoke proves runtime
  skill discovery after restart.
- Updated `update-aegis` skill guidance with the Kimi direct-child registration
  example.

### Verification

- Fresh checks passed:
  `bash scripts/bump-version.sh --check`,
  `python tests/helpers/test_aegis_update.py`,
  `python -m py_compile scripts/aegis-update.py tests/helpers/test_aegis_update.py`,
  `python tests/helpers/validate_workflow_quality_matrix.py tests/e2e/fixtures/workflow-quality-matrix.json`,
  `bash tests/e2e/kimi-code-host-boundary-check.sh`,
  `bash tests/e2e/workflow-quality-check.sh`,
  `bash tests/e2e/install-verification-policy-check.sh`,
  `bash tests/e2e/activation-mode-check.sh`,
  `bash tests/e2e/goal-framing-check.sh`,
  `bash tests/e2e/layer1-fast-check.sh --host-profile none`, and
  `git diff --check`.

### Release Surface

- Bumped declared package and host manifest versions from `2.3.1` to `2.3.2`.
- This release still ships `Aegis Method Pack (runtime-ready)`. It does not add
  authoritative `GateDecision`, `PolicySnapshot`, or `completion authority`.

## v2.3.1 (2026-07-02)

### Owner-Workflow Aegis Visibility

- Added an `Aegis Visibility` semantic slot for task-owning workflows so
  non-trivial Aegis-shaped work can show why Aegis changed the decision path
  without falling back to a generic used-skills log.
- Distributed visibility across goal framing, brainstorming, planning,
  systematic debugging, TDD, plan execution, first-principles review,
  long-task continuation, code review, ADR recording, anti-entropy governance,
  and verification.
- Kept `using-aegis` route-only and preserved `Trace Digest` as an on-demand
  audit/debug/release/long-task surface rather than default ceremony.

### Workflow Quality Baseline

- Updated `AEGIS_WORKFLOW_QUALITY_BASELINE.md` and
  `AEGIS_PROCESS_BASELINE.md` so `Aegis Visibility` is owned by the active
  workflow and remains advisory method-pack discipline.
- Added an `executing-plans` compact contract to the workflow quality baseline,
  covering plan review, active todo, change necessity, complexity budget,
  pre-edit complexity, verification, and checkpoint evidence.
- Clarified that natural visibility may satisfy the governance surface when it
  names the task-specific boundary, evidence discipline, or residual risk that
  Aegis kept visible.

### Skill Coverage

- Updated owner workflow skills to expose task-specific visibility:
  `goal-framing`, `brainstorming`, `writing-plans`,
  `systematic-debugging`, `test-driven-development`, `executing-plans`,
  `first-principles-review`, `long-task-continuation`,
  `requesting-code-review`, `recording-architecture-decisions`,
  `anti-entropy-governance`, and `verification-before-completion`.
- Preserved fast-path cheapness: tiny work can remain implicit unless the user
  asks why Aegis did or did not shape the task.

### Verification

- Fresh checks passed:
  `bash scripts/bump-version.sh 2.3.1`,
  `python tests/helpers/validate_workflow_quality_matrix.py tests/e2e/fixtures/workflow-quality-matrix.json`,
  `python -m py_compile tests/helpers/validate_workflow_quality_matrix.py`,
  `python tests/helpers/test_parse_codex_skills.py`,
  `bash tests/e2e/workflow-quality-check.sh`,
  `bash tests/e2e/boundary-compliance-check.sh`,
  `bash tests/e2e/trigger-health-check.sh`,
  `bash tests/e2e/layer1-fast-check.sh --host-profile none`, and
  `git diff --check`.

### Release Surface

- Bumped declared package and host manifest versions from `2.3.0` to `2.3.1`.
- This release still ships `Aegis Method Pack (runtime-ready)`. It does not add
  authoritative `GateDecision`, `PolicySnapshot`, or `completion authority`.

## v2.3.0 (2026-07-01)

### Default English README

- Made the English README the default GitHub entry point at `README.md`.
- Moved the Chinese README to `README.zh-CN.md`.
- Kept `README.en.md` as a compatibility pointer so existing links continue to
  lead users to the current English and Chinese README files.

### User-Visible Governance

- Added a compact `Trace Digest` contract so Aegis can make governance work
  visible without exposing raw chain-of-thought.
- Added confidence labels, evidence-chain summaries, host capability markers,
  redaction guidance, and trace overhead budgets for user-facing workflow
  visibility.
- Added benchmark signals for trace digest coverage, static rule-effect
  attribution, external skill-call stability, and negative fast-path noise
  control.

### Change Necessity For New Source Paths

- Tightened `Change Necessity` so every new source-code path must surface the
  code-change necessity check before editing.
- Clarified that tiny helpers, guards, branches, fallback paths, adapters, and
  owner-creating code are not exempt merely because they are small.
- Kept pure documentation/config work and mechanical edits on lighter paths
  when no new source-code path is introduced.

### Workflow Quality Coverage

- Added smoke coverage for ordinary bug repair, requested fallback work, old
  path cleanup, new helper paths, strict TDD guard creation, executing-plan code
  creation, and white-box trace digest requests.
- Updated workflow-quality validation so new semantic slots stay owned by the
  relevant workflow rather than drifting into duplicate governance owners.

### Verification

- Fresh checks passed:
  `bash scripts/bump-version.sh --check`,
  `python tests/helpers/validate_workflow_quality_matrix.py tests/e2e/fixtures/workflow-quality-matrix.json`,
  `python tests/helpers/test_parse_codex_skills.py`,
  `bash tests/e2e/workflow-quality-check.sh`,
  `bash tests/e2e/context-budget-check.sh`,
  `bash tests/e2e/boundary-compliance-check.sh`,
  `bash tests/e2e/layer1-fast-check.sh --host-profile none`, and
  `git diff --check`.

### Release Surface

- Bumped all declared package and host manifest versions from `2.2.3` to
  `2.3.0`.
- This release still ships `Aegis Method Pack (runtime-ready)`. It does not add
  authoritative `GateDecision`, `PolicySnapshot`, or `completion authority`.

## v2.2.3 (2026-06-28)

### Quick Bug Routing

- Routed bug, failure, regression, and unexpected-behavior fast paths from
  `using-aegis` into `systematic-debugging` so small bug fixes still collect
  root-cause evidence before source edits.
- Kept `using-aegis` within its hot-path budget and preserved it as a compact
  router instead of moving the full `Change Necessity` checklist into the
  always-loaded entrypoint.
- Updated workflow-quality checks and doctor hot-path verification so this
  routing stays covered.

### Explicit Change Decisions

- Tightened `systematic-debugging` quick bug lane so natural prose still keeps
  an explicit decision token such as `Decision: code-change`.
- Clarified that minimum-boundary wording is not a substitute for the decision.
- Kept the decision advisory method-pack discipline, not a `GateDecision`,
  `PolicySnapshot`, or completion authority.

### Replay And Benchmark Calibration

- Added a quick-bug replay scenario for change necessity before the fix
  boundary.
- Extended the replay analyzer to score required skills, semantic slots,
  ordered semantic terms, and natural Chinese/English phrasings without turning
  keyword matching into runtime authority.
- Calibrated live replay evidence against multiple real Codex transcripts:
  the analyzer now treats direct live failures caused by missing aliases as
  test-oracle false negatives, while the no-Aegis baseline remains a failing
  contrast arm.

### Verification

- Fresh checks passed:
  `bash scripts/bump-version.sh --check`,
  `python -m py_compile scripts/aegis-doctor.py tests/helpers/run_controlled_replay_samples.py tests/helpers/normalize_live_replay_log.py tests/helpers/validate_agentic_benchmark_matrix.py tests/helpers/validate_workflow_quality_matrix.py`,
  `bash tests/e2e/context-budget-check.sh`,
  `bash tests/e2e/workflow-quality-check.sh`,
  `bash tests/e2e/controlled-replay-check.sh`,
  `bash tests/e2e/agentic-benchmark-check.sh`,
  live replay transcript rechecks for 11 post-skill Codex samples,
  no-Aegis baseline negative recheck,
  `bash tests/e2e/run-all.sh --full --host-profile fast`,
  `bash tests/e2e/layer1-fast-check.sh --host-profile none`, and
  `git diff --check`.

### Release Surface

- Bumped all declared package and host manifest versions from `2.2.2` to
  `2.2.3`.
- This release still ships `Aegis Method Pack (runtime-ready)`. It does not add
  authoritative `GateDecision`, `PolicySnapshot`, or `completion authority`.

## v2.2.2 (2026-06-28)

### Change Necessity Before Source Edits

- Added `Change Necessity Before Source Edits` to the process baseline so
  non-trivial source edits must make the code-change decision visible before
  implementation.
- Introduced the compact `Change Necessity` semantic slot with explicit
  `no-change`, `docs/config-only`, `code-change`, and `needs-clarification`
  decisions.
- Kept `using-aegis` compact and route-only. The hot path now delegates
  `Change Necessity` to the owning workflow instead of carrying a heavier
  checklist itself.

### Workflow Ownership

- Updated `writing-plans` so implementation plans state why code changes are
  necessary before task decomposition and carry the minimum boundary into files,
  tasks, and verification.
- Updated `systematic-debugging` so root-cause repair work surfaces
  `Change Necessity` before non-trivial repair code, while preserving
  Patch-Shape Triage, Ripple Signal Triage, Minimality Check, and Pre-Edit
  Complexity Check behavior.
- Updated `test-driven-development` so strict RED/GREEN work confirms code
  change necessity before entering production code edits.

### Workflow Quality Coverage

- Added a workflow-quality dimension and representative sample for
  change-necessity-before-code-change behavior.
- Extended compact output contracts and validation so `writing-plans`,
  `systematic-debugging`, and `test-driven-development` keep the semantic slot
  visible.
- Added e2e checks that confirm `using-aegis` delegates the responsibility
  without absorbing the heavier workflow contract.

### Verification

- Fresh checks passed:
  `bash scripts/bump-version.sh --check`,
  `python tests/helpers/test_parse_codex_skills.py`,
  `python tests/helpers/validate_workflow_quality_matrix.py tests/e2e/fixtures/workflow-quality-matrix.json`,
  `bash tests/e2e/workflow-quality-check.sh`,
  `bash tests/e2e/context-budget-check.sh`,
  `bash tests/e2e/boundary-compliance-check.sh`,
  `bash tests/e2e/tdd-policy-check.sh`,
  `bash tests/e2e/layer1-fast-check.sh --host-profile none`, and
  `git diff --check`.

### Release Surface

- Bumped all declared package and host manifest versions from `2.2.1` to
  `2.2.2`.
- This release still ships `Aegis Method Pack (runtime-ready)`. It does not add
  authoritative `GateDecision`, `PolicySnapshot`, or `completion authority`.

## v2.2.1 (2026-06-25)

### Discovery Contract

- Added explicit prefixed direct-child discovery verification to
  `aegis-doctor.py` through `--discovery-name-prefix`. Hosts that expose
  Aegis skills as `aegis-<skill-name>/SKILL.md` can now verify that generated
  view without renaming the canonical `skills/<skill-name>/SKILL.md` source
  tree.
- Added `discoveryNamePrefix` to the host-scoped update registry contract.
  `aegis-update.py` now uses the same prefix mapping when creating
  direct-child links, copying skill directories, and passing discovery
  verification through to doctor.
- Kept the canonical owner model unchanged: method-pack `skills/` remains the
  source of truth, while prefixed host directories are generated compatibility
  views rather than second editable skill owners.

### Copilot Verification

- Updated the GitHub Copilot guide to document the prefixed repository skill
  view at `.github/skills/aegis-<skill-name>/SKILL.md` and the matching doctor
  command:
  `python scripts/aegis-doctor.py --discovery-root <target-repo>/.github/skills --discovery-name-prefix aegis-`.
- Synced the host compatibility snapshot, known limitations, trigger-health
  baseline, release checklist, root install prompts, and `update-aegis` skill
  so prefixed discovery roots are recorded as an explicit host exposure
  contract.

### Verification

- Added helper and e2e coverage for canonical discovery roots, identity
  direct-child discovery roots, prefixed direct-child discovery roots, stale
  compatibility exposure rejection, update-registry prefix propagation, and
  prefixed direct-child copy/link sync.
- Fresh checks passed:
  `python tests/helpers/test_workspace_text_write_compat.py`,
  `python tests/helpers/test_aegis_update.py`,
  `python tests/helpers/test_parse_codex_skills.py`,
  `bash tests/e2e/aegis-doctor-check.sh`,
  `bash tests/e2e/copilot-qoder-host-boundary-check.sh`,
  `bash tests/e2e/install-verification-policy-check.sh`,
  `bash tests/e2e/trigger-health-check.sh`,
  `bash tests/e2e/boundary-compliance-check.sh`,
  `bash tests/e2e/governance-completion-contract-check.sh`,
  `bash tests/e2e/context-budget-check.sh`, and
  `bash tests/e2e/layer1-fast-check.sh --host-profile none`.

### Release Surface

- Bumped all declared package and host manifest versions from `2.2.0` to
  `2.2.1`.
- This release still ships `Aegis Method Pack (runtime-ready)`. It does not add
  authoritative `GateDecision`, `PolicySnapshot`, or `completion authority`.

## v2.2.0 (2026-06-24)

### Pre-Addition Minimality

- Added `Pre-Addition Minimality` to the process baseline. Before Aegis adds a
  new owner, skill, artifact, adapter, fallback, workflow step, or benchmark
  metric, the workflow now checks whether an existing owner can carry the
  behavior.
- Added the shared `Existence Check` contract for `brainstorming` and
  `writing-plans`, with explicit fields for proposed surface, reuse candidate,
  creation proof, entropy / retirement impact, and the final
  `reuse-existing` / `add-with-proof` / `defer` / `reject` decision.
- Extended `systematic-debugging` minimality discipline so candidate fixes that
  add branches, fallbacks, owners, adapters, or compatibility paths name the
  existing owner / reuse path and provide existence proof before editing.
- Added `docs/current/AEGIS_MINIMALITY_REFERENCE.md` as the public reference for
  checking before adding skills, artifacts, host adapters, fallbacks, and
  benchmark metrics. The reference remains advisory method-pack guidance and
  does not create a runtime gate or completion authority.

### Benchmark And Deferred Work Baselines

- Added `docs/current/AEGIS_AGENTIC_BENCHMARK_BASELINE.md` and its matrix
  fixture to define how Aegis can be measured against no-Aegis and explicit
  Aegis arms across representative agentic tasks.
- The benchmark baseline prioritizes governance-quality signals such as route
  correctness, evidence freshness, authority boundary, false-completion rate,
  owner-fix accuracy, retirement coverage, workspace laziness, and task
  completeness. Cost, time, token count, and diff size remain supporting
  metrics rather than primary Aegis success claims.
- Added `docs/current/AEGIS_DEFERRED_LEDGER.md` plus
  `scripts/aegis-deferred-ledger.py` for searchable `aegis-followup` and
  `aegis-retire` markers. The ledger records retained follow-up and retirement
  work, but does not decide whether a deferral is acceptable and does not grant
  completion authority.

### Host And Workflow Verification

- Added thin-bootstrap-adapter invariants so host bootstrap surfaces continue to
  source the canonical `skills/using-aegis/SKILL.md` hot path or a host-native
  reference instead of copying the full method body into a separate prompt
  owner.
- Added host instruction invariant checks for global rules, GitHub Copilot
  instructions, and Gemini references so agent-facing surfaces preserve the
  method-pack boundary, evidence-before-completion rule, and target-project
  priority order.
- Added a lightweight host adapter smoke check that parses core manifests,
  hook configs, version fields, expected assets, and the no-live-workspace
  boundary.
- Extended the workflow-quality matrix and validator for pre-addition
  minimality samples, `Existence Check` compact output contracts, and the
  expanded `Minimality Check` in debugging.

### Release Surface

- Bumped all declared package and host manifest versions from `2.1.8` to
  `2.2.0`.
- Registered the new agentic benchmark, host instruction invariant, bootstrap
  adapter contract, deferred ledger, minimality reference, and host adapter
  smoke checks in `tests/e2e/layer1-fast-check.sh`.

## v2.1.8 (2026-06-22)

### Root-Cause Claim Discipline

- Added a `Pre-Claim Gate` to `systematic-debugging` (new `Phase 3.5`). When a
  patch-shape signal fires (guard, fallback, consumer/caller patch,
  artifact/cache patch, or sample-only naming), the agent must pass five
  mechanical checks before claiming a root cause: causal closure, falsifier
  checked, adversarial self-refutation, topology classified, and layer-ceiling
  proof. This addresses recurring premature closure, where an intermediate
  breakpoint or ripple is summarized as the root cause. The gate is advisory
  method-pack discipline; it is not a `GateDecision`, `PolicySnapshot`, or
  completion authority. The quick bug lane is exempt when no patch-shape
  signal fires.
- Added a `Causal Topology Gate` that replaces the implicit single-root
  default with explicit classification into six topologies: `single-root`,
  `single-root-multi-symptom`, `chain`, `independent-compound`,
  `conjunctive-cluster`, and `disjunctive-or`. Cluster and compound
  classifications require member enumeration with necessity and sufficiency
  tests, plus an anti-disguise check that seeks a shared upstream cause (which
  collapses a cluster back to single-root-multi-symptom when found).
- Added two hard signals (`H14` cluster member not enumerated or necessity
  tested; `H15` anti-disguise check skipped) and two depth signals (`D6`
  topology explicitly classified; `D7` anti-disguise check executed) to the
  `systematic-debugging` quality gate.
- Added a supporting doc `root-cause-claim-contract.md` with the gate
  rationale, the six-topology table, member proof requirements, and a worked
  example replaying a real two-turn session where the gate would have caught
  both a premature L4 stop and a hidden second root.
- Added two workflow-quality fixtures: a conjunctive-cluster case that
  collapses to a spec-gap single root, and an independent-compound case with
  divergent chains. Extended the matrix validator to require the new
  `topology` field on layer-stop samples and to enforce topology-specific
  signals and prohibitions on the new fixtures.

### Release Surface

- Bumped all declared package and host manifest versions from `2.1.7` to
  `2.1.8`.
- Extended `debugging-patch-shape-gate-check`, `workflow-quality-check`, and
  the matrix validator so the pre-claim gate, topology gate, and new depth
  signals remain covered by automated policy verification.

## v2.1.7 (2026-06-20)

### Requirements Baseline Readiness

- Expanded the public `Product / Requirement Baseline` definition from a narrow
  problem / acceptance view into a fuller requirements baseline shape covering
  sources, goals and scope, users / scenarios, requirement item categories,
  acceptance and verification criteria, open questions, and change records.
- Added a lightweight `Requirement Ready Check` contract for design, planning,
  execution, and completion workflows. It remains method-pack guidance only and
  does not create a runtime gate, schema authority, or completion authority.
- Updated `brainstorming`, `writing-plans`, and
  `verification-before-completion` so requirement gaps are surfaced before
  design recommendation, task decomposition, or completion claims.
- Clarified completion wording so a completed task or slice is not overstated
  as accepted requirement satisfaction.

### TDD Trigger Boundary

- Narrowed native-host entry into `test-driven-development` to explicit TDD
  markers such as `TDD Route: strict`, `strict TDD`, `test-first`, or
  `RED / GREEN / REFACTOR`.
- Documented the `AEGIS_TDD_MODE=off` boundary for Codex and native
  direct-skill hosts: it disables automatic Aegis-side TDD routing but does not
  weaken completion verification.
- Added workflow-quality and TDD policy samples that prevent strict TDD from
  being inferred from risky implementation wording alone when TDD mode is off.

### Release Surface

- Bumped all declared package and host manifest versions from `2.1.6` to
  `2.1.7`.
- Extended workflow-quality checks so the requirements readiness and TDD trigger
  boundaries remain covered by automated policy verification.

## v2.1.5 (2026-06-15)

### ZCode Direct-Child Skill Discovery Fix

- Rewrote `docs/README.zcode.md` to document the direct-child skill-directory
  install (depth-1 discovery, mirroring CC GUI and Windsurf) as the primary
  path. The prior v2.1.4 plugin-marketplace-only guide could cause silent
  zero-skill discovery because ZCode's scanner does not read umbrella skill
  directories. The universal `README.en.md` Quick Install prompt now routes
  ZCode to the correct depth-1 steps with no ZCode-specific prompt needed.
- Added depth-1 direct-child discovery-shape wording to the host compatibility
  matrix (ZCode row and section 4), known-limitations section 2.22 Retention
  Reason, and the ZCode boundary test (`--discovery-root`,
  `--discovery-shape direct-child`, `mklink /J` / `ln -sfn` install shape,
  umbrella pitfall).
- Kept the Claude-Code-compatible plugin marketplace path as a documented
  secondary install with a fallback pointer to the verified direct-child path.
- Version bump 2.1.4 -> 2.1.5 across all 8 declared files.

## v2.1.4 (2026-06-14)

### ZCode Host Adaptation (Structural, Full Parity)

- Registered `ZCode` as a structural host target, on equal footing with the
  other 13 hosts. ZCode natively reads `.claude-plugin/marketplace.json`
  (Claude Code plugin format), so Aegis's existing plugin skeleton works with
  zero code changes.
- Documented the install path (`/plugin marketplace add GanyuanRan/Aegis` →
  `/plugin install aegis@aegis-dev`), `@`-prefix `SKILL.md` skill discovery,
  `AGENTS.md` repository guidance, and the ZCode Memory surface in the new
  `docs/README.zcode.md`.
- Added a dedicated `tests/e2e/zcode-host-boundary-check.sh` (25 assertions
  across 10 boundary surfaces plus guide content) and registered it in
  `layer1-fast-check.sh`, matching the per-host boundary-test convention used
  by every other host.

### Cross-Surface Host Registration

- Synced ZCode into the host compatibility matrix (§3.2 table, §4 prose, §5
  evidence sources), the method-pack release checklist (doc-check list plus a
  confirm bullet), a new `§2.22 ZCode Structural Support` known-limitations
  entry, the prompt-hygiene host list, and the English / Chinese root README
  host tables.
- Appended ZCode to the `install-verification`, `goal-framing`, and
  `activation-mode` policy test arrays so the host is held to the same
  complete-install and portable goal-entry contracts as every other host.
- Kept ZCode at `structural` status with no fresh-smoke claim, consistent with
  the other 12 non-Codex/OpenCode hosts; the fresh-smoke upgrade is deferred
  to the §2.22 Retirement Trigger.

## v2.1.3 (2026-06-13)

### Antigravity CLI Closeout Lane And Boundary Sync

- Reframed `Antigravity CLI` as the current active Google-host closeout target
  while keeping `Antigravity IDE` and `Antigravity App` explicitly structural.
- Added a dedicated `tests/antigravity/` verification lane plus current-doc,
  README, and release-checklist sync so the repo now records a precise
  environment blocker instead of a vague host-support gap when `agy` is absent.
- Kept updater and doctor semantics bounded to the verified current contract:
  `syncMode = repo-only`, `discoveryShape = host-managed`, and no claim that a
  plugin-managed Aegis install surface is already verified.

### Helper-Backed ADR Lifecycle Commands

- Extended `scripts/aegis-workspace.py` with helper-backed `new-adr`,
  `amend-adr`, and `supersede-adr` commands for target-project
  `docs/aegis/adr/` workspaces.
- Added structural ADR validation for filename shape, required sections,
  supersession markers, and `INDEX.md` coverage without turning the helper into
  architecture or completion authority.
- Wired the dedicated ADR and completion skills to route target-project ADR
  writeback through the shared workspace helper and to preserve helper `check`
  output as completion evidence.

### Workspace, Skill, And Release-Surface Coverage

- Expanded `tests/e2e/aegis-workspace-check.sh` to exercise ADR creation,
  amendment, supersession, duplicate rejection, and broken-ADR detection.
- Updated current docs so ADR Auto Backfill no longer claims helper automation
  is merely future work; the remaining limitation is now narrowed to workflow
  judgment for ADR triggering and baseline-sync truth.

## v2.1.1 (2026-06-11)

### Baseline Usage Draft And Attention-Drift Visibility

- Added `BaselineUsageDraft` as a runtime-ready advisory artifact that makes
  baseline/context attention drift visible without claiming host-level
  authoritative injection proof or internal model-attention proof.
- The artifact now records required baseline refs, acknowledged-before-plan
  refs, cited refs, missing refs, and an advisory decision, with optional
  host-projected `deliveredContextRefs`.

### Planning, Design, And Long-Task Workflow Integration

- Extended `brainstorming`, `writing-plans`, and `long-task-continuation` so
  baseline usage can be surfaced before design approval, before implementation
  planning, and during resumable execution slices.
- Tightened the user-visible workflow contracts so missing baseline refs can
  pause safely in `needs-baseline-readback` instead of silently allowing a
  plausible but under-constrained plan to continue.

### Workspace Helper, Fixtures, And Scenario Coverage

- Extended `scripts/aegis-workspace.py` with `BaselineUsageDraft` schema
  validation, lifecycle creation support, filename inference, and the new
  `add-baseline-usage` helper command.
- Added artifact fixtures, long-task checks, workflow-quality matrix updates,
  and representative scenario transcript coverage so the new artifact is
  exercised in both contract validation and release-facing behavior checks.

## v2.1.0 (2026-06-11)

### Artifact-Wide Complexity Governance

- Added `docs/current/AEGIS_COMPLEXITY_GOVERNANCE_BASELINE.md` as the canonical
  current owner for complexity governance across maintained source, maintained
  test source, plan / decision artifacts, and process artifacts.
- Extended workflow contracts so planning and execution stages now carry
  `Complexity Budget`, and completion carries `Complexity Closure` plus
  `Major Complexity Alert`.
- Tightened the completion rule so `exceeded-unresolved` complexity overrun
  blocks an Aegis completion claim instead of being hidden inside a generic
  residual-risk note.

### Workflow Quality And Fixture Alignment

- Updated workflow-quality baselines, skill contracts, matrix fixtures, and
  validation helpers so maintained oversized test files and plan/process
  artifact sprawl are treated as first-class complexity signals.
- Added representative workflow-quality samples for oversized maintained test
  file governance and plan-artifact fan-out, keeping the forcing function
  visible in release-facing checks.

### Copilot Hook Hardening And Cross-Host Warning Hygiene

- Hardened the Copilot PowerShell session-start wrapper so Windows environments
  without `bash` still emit a valid compact `additionalContext` bootstrap
  instead of silently returning `{}`.
- Kept the fallback bounded to a minimal bootstrap path rather than cloning the
  full shared bash hook owner.
- Reworded the legacy custom-skills warning in `hooks/session-start` so it now
  points users to the current host's supported skills surface instead of
  assuming a Claude-only migration path.

### Claude Hook Contract Surface Realignment

- Restored `hooks/hooks.json` as the current Claude Code hook contract surface
  and synchronized the Windows hook guidance and permission check with that
  owner.
- Kept `hooks/run-hook.cmd` as the Windows-safe command wrapper Claude Code
  still invokes for `SessionStart`.

## v2.0.8 (2026-06-08)

### Claude Code Hook Contract Ownership Alignment

- Moved the Claude Code `SessionStart` hook contract into
  `.claude-plugin/plugin.json` so the Claude-specific hook owner now lives with
  the Claude plugin manifest instead of a generic root `hooks/` file.
- Removed the obsolete `hooks/hooks.json` compatibility surface and kept
  `hooks/run-hook.cmd` as the command wrapper Claude Code still invokes.

### Windows Hook Documentation And Verification Sync

- Updated `docs/windows/polyglot-hooks.md` so the Windows-safe hook guidance now
  points to `.claude-plugin/plugin.json`, explains why the Claude hook contract
  should stay out of the generic root `hooks/` surface, and preserves the
  reusable `.cmd` wrapper pattern.
- Updated `tests/e2e/claude-hook-permissions-check.sh` and the historical
  release-note readback so Claude hook verification now inspects the current
  manifest owner.

### README Surface And Skill-Path Boundary Clarifications

- Updated multiple release-facing end-to-end checks to match the current README
  surface layout where `README.md` is the Chinese default surface and
  `README.en.md` is the English companion.
- Clarified in `CLAUDE.md`, `GEMINI.md`, `docs/README.codex.md`, and
  `skills/writing-skills/SKILL.md` that repository `skills/` paths are the
  canonical source layout while hosts may load installed or generated views at
  runtime, and that bare supporting-file references inside a skill resolve
  relative to that skill directory unless stated otherwise.

## v2.0.7 (2026-06-07)

### Copilot Native Session-Start Hook Compatibility

- Added a repository-level GitHub Copilot `sessionStart` hook configuration at
  `.github/hooks/session-start.json` instead of reusing the Claude Code plugin
  `run-hook.cmd` command string in Copilot's Windows PowerShell execution path.
- Added a Windows PowerShell wrapper at `hooks/copilot-session-start.ps1` so
  Copilot can execute the Aegis bootstrap through the host's native
  `powershell` hook contract while still reusing the canonical `hooks/session-start`
  bootstrap owner.

### Compact Hook JSON Output For Copilot

- Extended `hooks/session-start` with a compact JSON output mode gated by
  `AEGIS_HOOK_JSON_STYLE=compact`.
- Kept existing Claude Code and Cursor hook output shapes intact while giving
  Copilot's command-hook contract the single-line JSON it expects.

### Copilot Host Docs And Boundary Baseline Alignment

- Updated the GitHub Copilot host guide to document optional repository hooks,
  the Windows PowerShell parse-error failure mode, and the correct
  `.github/hooks/session-start.json` usage path.
- Updated the current host compatibility snapshot, known limitations, and
  release checklist so Copilot's structural support now explicitly includes
  repository hooks without overstating fresh host closeout.

### Regression Coverage For Copilot Hook Surfaces

- Added targeted hook tests for compact JSON output and preserved Claude Code
  nested output shape behavior.

## v2.0.6 (2026-06-05)

### Dual-Baseline Bootstrap For New Project Workspaces

- Reframed the first `docs/aegis/baseline/YYYY-MM-DD-initial-baseline.md`
  expectation from a flat repo inventory into a dual-baseline bootstrap that
  explicitly separates `Product / Requirement Baseline` from
  `Architecture / Runtime Boundary Baseline`.
- Added an initial-baseline shape that requires current truth, non-negotiables,
  non-goals, alignment use, and compatibility boundaries instead of leaving
  early project baselines as generic structure snapshots.

### Workspace Helper Governance Template Alignment

- Updated `scripts/aegis-workspace.py init` so newly created
  `BASELINE-GOVERNANCE.md` files start with dual-baseline roles,
  `Design Defect` / `Implementation Drift`, and the shared
  `scope: requirements | architecture | both` vocabulary.
- Kept workspace `check` backward-compatible with existing legacy
  architecture-only governance files so older target-project workspaces are not
  broken by the template upgrade.

### Current Baseline And Skill Template Synchronization

- Updated the brainstorming skill's initial baseline template to make the first
  project baseline a true dual-baseline bootstrap artifact rather than a
  ten-field inventory checklist.
- Updated `AEGIS_PROCESS_BASELINE.md` so it now distinguishes the first
  bootstrap baseline from later change-date snapshots and explicitly forbids
  regressing to a flat repo-inventory checklist.

### Regression Coverage For Baseline Bootstrap Semantics

- Extended workspace helper verification so `init` must now emit the
  dual-baseline governance headings and scope taxonomy.
- Extended workflow-quality checks so the initial-baseline template and process
  baseline both keep the dual-baseline bootstrap language, non-negotiables, and
  non-goal structure release-visible.

## v2.0.5 (2026-06-05)

### One Canonical Aegis Body Across Hosts

- Clarified and strengthened the cross-host rule that Aegis should keep one
  canonical `method_pack_root`, while host-facing discovery directories,
  plugin caches, copied skills trees, and compatibility exposures are treated
  as generated or host-managed views into that same body.
- Extended the shared updater and host docs so new host registrations prefer
  the configured `~/.config/aegis/config.toml` `method_pack_root` instead of
  silently creating another editable checkout per host.

### Shared-Root Updater Reuse Across Host Registrations

- Extended `scripts/aegis-update.py` to read the shared local Aegis config and
  use `method_pack_root` as the default registration target when available.
- Added shared-root update reuse so multiple registered hosts that point at the
  same method-pack checkout update that checkout once, then refresh each
  host-specific discovery or verification surface separately.
- Preserved host-level differences such as `discoveryRoot`, `discoveryShape`,
  `reloadHint`, and adapter ownership without turning them into a second source
  of truth.

### OpenCode Canonical-Root Preference And Mirror Hygiene

- Updated the OpenCode plugin so it prefers the configured canonical
  `method_pack_root` when generating the OpenCode-visible skills tree.
- Added mirror-manifest tracking so stale mirrored skill targets can be
  refreshed or pruned instead of being silently treated as current.
- Kept the OpenCode-visible `~/.config/opencode/skills/` tree as a generated
  compatibility view while retaining `config.skills.paths` only as a fallback
  exposure layer.

### Cross-Host Installation Guidance Expansion

- Updated Codex, OpenCode, Claude Code, Pi, and Antigravity docs so they all
  describe the same stable model: one canonical Aegis body, different
  host-appropriate exposure shapes.
- Updated the host compatibility snapshot and known limitations docs so the
  canonical-root / generated-view model is release-visible and does not stay
  hidden in session-only reasoning.
- Updated the `update-aegis` skill guidance so host maintenance keeps the
  canonical root and host view boundaries explicit.

### Regression Coverage For Shared-Root Behavior

- Added updater tests for config-driven default root selection and shared-root
  reuse across multiple host registrations.
- Extended the OpenCode plugin-loading coverage so the configured canonical
  method-pack root must win over the bundled plugin checkout when both exist.

## v2.0.4 (2026-06-04)

### Discovery-Shape Readback For Compatibility Exposures

- Extended `scripts/aegis-doctor.py` so discovery-root checks now classify the
  expected discovery shape instead of only proving that a path exists.
- Added explicit readback for canonical method-pack discovery roots versus
  direct-child compatibility exposures, including clear text and JSON fields
  for `expectedDiscoveryShape`, `discoveryShapeStatus`, and
  `compatibilityExposureStatus`.
- Hardened stale-copy detection so compatibility exposures that drift from the
  canonical `skills/` tree now fail structural verification instead of being
  silently treated as current.

### Host Update Registry Separation Of Transport And Visibility

- Extended `scripts/aegis-update.py` so host registrations can store a
  dedicated `discoveryShape` alongside `syncMode`.
- Kept transport semantics and host-visibility semantics separate: `syncMode`
  now describes how Aegis reaches the host surface, while `discoveryShape`
  describes what the host must see there.
- Added copy-mode pruning so stale copied Aegis skill directories are removed
  when refreshing direct-child compatibility exposures from the canonical
  method-pack tree.

### Trigger And Host Baseline Clarifications

- Updated trigger-health and host-compatibility current docs with a compact
  trigger-family vocabulary for diagnostic use without creating a new owner
  layer.
- Clarified in known limitations and host docs that direct-child compatibility
  exposures are generated views from the canonical `skills/` tree, not a second
  editable source of truth.
- Recorded the CC GUI direct-child discovery requirement more explicitly in the
  release-facing host guidance and verification policy.

### Completion Boundary Wording Tightening

- Compressed the `verification-before-completion` TDD completion boundary into
  a shorter, more conservative form.
- Clarified that completion judgment should match the claim to the highest
  available explicit boundary while keeping any higher open boundary visible.
- Kept the change at the wording and contract level without changing Aegis
  completion authority boundaries.

### Verification Coverage Expansion

- Expanded `tests/e2e/aegis-doctor-check.sh` to cover canonical discovery
  roots, direct-child compatibility exposures, and stale-copy rejection.
- Added helper coverage for updater discovery-shape registration, copy-mode
  doctor invocation, stale-skill pruning, and discovery-shape defaults.
- Extended install and CC GUI host boundary checks so the new structural
  discovery semantics stay release-visible.

### Version

- Bumped all declared plugin, marketplace, package, and extension manifests to
  `2.0.4`.

### Verification

- `bash scripts/bump-version.sh 2.0.4`
- `bash scripts/bump-version.sh --audit`
- `bash tests/e2e/governance-completion-contract-check.sh`
- `bash tests/e2e/workflow-quality-check.sh`
- `bash tests/e2e/aegis-doctor-check.sh`
- `bash tests/e2e/cc-gui-host-boundary-check.sh`
- `bash tests/e2e/install-verification-policy-check.sh`
- `python tests/helpers/test_aegis_update.py`
- `python tests/helpers/test_workspace_text_write_compat.py`
- `bash tests/e2e/run-all.sh --full --host-profile fast` attempted; all non-Codex
  release suites passed, but the current machine's Codex representative smoke
  was blocked by `401 Unauthorized` from the Responses websocket before any
  assistant reply was produced
- `git diff --check`

## v2.0.2 (2026-06-03)

### TDD Trigger Boundary Hardening For Native Skill Hosts

- Narrowed the `test-driven-development` skill trigger so native skill-discovery
  hosts no longer treat every feature or bugfix request as an automatic TDD
  entrypoint.
- Kept strict TDD auto-loading for explicit strict-TDD requests and already
  approved atomic tasks whose `TDD Route` is `strict`.
- Updated the skill-authoring guidance example so future skills do not regress
  to broad workflow-summary trigger wording.

### Codex TDD Mode Boundary Clarification

- Clarified in the canonical TDD-mode doc and Codex install guides that
  `AEGIS_TDD_MODE=off` disables Aegis-side automatic TDD routing, but does not
  directly override a host's native semantic skill matcher.
- Documented the retained limitation for native skill-discovery hosts: narrow
  trigger wording or host-profile visibility control is still required when the
  host can auto-match skills without the Aegis bootstrap router.

### TDD Policy Regression Coverage

- Expanded `tests/e2e/tdd-policy-check.sh` so release verification now locks the
  narrow `test-driven-development` trigger boundary and the Codex-specific TDD
  mode caveat.
- Updated the Codex-native trigger prompt fixture so TDD smoke coverage asks
  for explicit strict TDD rather than relying on a generic implementation
  request.

### Version

- Bumped all declared plugin, marketplace, package, and extension manifests to
  `2.0.2`.

### Verification

- `bash scripts/bump-version.sh 2.0.2`
- `bash scripts/bump-version.sh --audit`
- `python -m py_compile tests/helpers/validate_workflow_quality_matrix.py`
- `python tests/helpers/validate_workflow_quality_matrix.py tests/e2e/fixtures/workflow-quality-matrix.json`
- `bash tests/e2e/tdd-policy-check.sh`
- `bash tests/e2e/activation-mode-check.sh`
- `bash tests/e2e/run-all.sh --full --host-profile fast` attempted; non-Codex
  release suites passed, but the current machine's Codex representative smoke
  was blocked by `401 Unauthorized` from the Responses websocket
- `git diff --check`

## v2.0.1 (2026-06-02)

### GitHub Copilot And Qoder Structural Host Support

- Added dedicated host guides for GitHub Copilot and Qoder:
  `docs/README.copilot.md` and `docs/README.qoder.md`.
- Added repository guidance for GitHub Copilot through
  `.github/copilot-instructions.md`.
- Extended the public compatibility snapshot, release checklist, current-doc
  authority map, and known limitations so both hosts are visible as structural
  support surfaces without overstating them as fresh live-smoke closeout.

### Anti-Entropy Governance For Retirement And Deletion Safety

- Added the new `anti-entropy-governance` skill to classify retirement work as
  `delete-first`, `compat-exception`, or `confirmation-first`.
- Extended workflow and process baselines so internal old-path retirement,
  compatibility retention, and persistent-state deletion boundaries are more
  explicit and auditable.
- Added `Anti-Entropy Declaration` and `Data Destruction Guard` expectations to
  completion-time governance so destructive warnings cannot be mistaken for
  authorization.

### Workflow Quality And Verification Coverage Expansion

- Expanded the workflow quality baseline and representative matrix to cover
  duplicate-owner collapse, host fallback retention, internal trigger
  retirement, rebuildable derived-state cleanup, and persistent-state hard-stop
  cases.
- Added dedicated Copilot/Qoder host boundary checks and updated activation,
  goal-framing, install-verification, skill-triggering, and explicit-skill
  suites to include the new host surfaces and anti-entropy path.
- Kept the fast path explicit by adding coverage that plain tiny cleanup does
  not unnecessarily trigger anti-entropy governance.
- Excluded ignored `.opencode` dependency lockfiles from version-audit drift
  noise so release verification reports only Aegis-owned version surfaces.

### Version

- Bumped all declared plugin, marketplace, package, and extension manifests to
  `2.0.1`.

### Verification

- `bash scripts/bump-version.sh 2.0.1`
- `bash scripts/bump-version.sh --audit`
- `python -m py_compile tests/helpers/validate_workflow_quality_matrix.py`
- `python tests/helpers/validate_workflow_quality_matrix.py tests/e2e/fixtures/workflow-quality-matrix.json`
- `bash tests/e2e/copilot-qoder-host-boundary-check.sh`
- `bash tests/e2e/workflow-quality-check.sh`
- `bash tests/e2e/run-all.sh --full --host-profile fast`
- `git diff --check`

## Earlier Releases

Release notes for `v1.0.0` through `v1.9.8` are archived in
[RELEASE-NOTES-v1.md](RELEASE-NOTES-v1.md).

## Legacy Upstream Lineage Notes

Current Aegis release notes begin at `v1.0.0` and track the independent Aegis
Method Pack release line. Earlier upstream release history is intentionally not
copied into this file so current Aegis releases are not mixed with legacy
upstream implementation names, paths, commands, or install instructions.

For lineage and attribution, see the relationship notes in `README.md` and
`README.en.md`.
