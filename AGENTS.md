# AGENTS.md — OpenCode Orchestration Guide

This file is the OpenCode-native counterpart to this repo's `.roomodes` / `.roo/rules-*` Roo Code setup. It defines **how the Build agent orchestrates work** and **when to delegate to subagents**.

For Nix/Python conventions, safety rules, TDD workflow, repository structure, and documentation standards, see `CLAUDE.md` (loaded automatically via `opencode.json` → `instructions`). This file does not repeat that content.

## Agent Mapping (Roo Mode → OpenCode Agent)

| Roo Mode | OpenCode Equivalent | Notes |
|---|---|---|
| Orchestrator | **Build** (primary, built-in) | No dedicated subagent — Build delegates via the `task` tool per the rules below |
| Code | **Build** (primary, built-in) | Atomic execution happens directly in Build using the discipline in "Atomic Execution" below |
| Architect | `architect` subagent | `.opencode/agent/architect.md` |
| Reviewer | `reviewer` subagent | `.opencode/agent/reviewer.md` |
| Project Research | `researcher` subagent | `.opencode/agent/researcher.md` |
| User Story Creator | `user-story-writer` subagent | `.opencode/agent/user-story-writer.md` |
| Ask / Debug | Built-in `general` / `explore` subagents | No dedicated subagent needed |

### Harness equivalents

Every row above has a Maki counterpart, so the workflow below is not OpenCode-only:

| Role | OpenCode | Maki |
|---|---|---|
| Architect / Reviewer / Researcher / User Story Creator | `task(subagent_type=...)` | `task_role(role=...)` |
| The role prompt | `.opencode/agent/<role>.md` | the same file, read at call time by `.maki/lua/subagents.lua` |
| The role's tool set | the file's `permission:` block | an `except` list plus a write-tool sweep in `subagents.lua` |

`coder` exists only for OpenCode, and `create-python-cli-tool` is the one skill
that does not reach Maki.

**Maki's limits, so no one relies on them:** a role with no write path is not
given a write tool at all; the architect keeps them but has no approver, so its
writes are refused and it cannot produce a plan file. No role can ask the user a
question.
Maki's secret guard (`.maki/lua/secret-guard.lua`) denies the decryption tools
and refuses writes to the secret trees, but it cannot deny a `read` or `grep` of
a decrypted secret — see R-036 in `docs/arc42/11-risks-and-technical-debt.md`.

## Orchestration Workflow (Build Agent)

Build is the single primary agent for this repo. It never implements blindly — for any non-trivial change it follows this sequence, invoking subagents via the `task` tool:

```
1. task(researcher)        → gather codebase/docs context BEFORE any design decision
2. task(architect)         → produce implementation plan with Phase 0 validation strategy
   → wait for human approval on the plan (docs/plans/<name>-plan.md) before proceeding
3. Build implements         → one atomic change per Red-Green cycle (see CLAUDE.md Test-First Workflow)
4. On errors                → re-invoke architect for analysis, or debug directly if trivial
5. task(reviewer)           → final review of all changed files before declaring the feature done
```

Skip steps 1–2 for trivial, single-line, unambiguous changes (e.g., adding one package to an existing list). Use judgment; when in doubt, research first.

### Task Tool Delegation Rules

- Pin concrete values in every delegation: exact file paths, option names, hostnames, ports. Subagents must not guess values Build already has.
- Give each subagent only the context it needs — no full files when an excerpt suffices, no irrelevant history.
- Treat a subagent's returned result as final for its scope; don't silently override its findings without justification.

## Atomic Execution (formerly "Code Mode")

When Build implements a change directly (no subagent needed), follow the same atomicity discipline Roo's Code mode enforced:

**Suitable for direct atomic execution:**
- Single-file or tightly-coupled-file changes with a precise target path
- Verifiable via one command (`nix flake check`, `nixos-rebuild build --flake .#<host>`, `pytest`)
- No outstanding design decision

**Route to `architect` first when:**
- The task requires decomposition into multiple steps
- Multiple valid approaches exist and a trade-off decision is needed
- The specification is ambiguous

### Nix Workflow — EDIT → CHECK → FORMAT → APPLY

```
EDIT → nix flake check → statix/deadnix/nixfmt → DONE
         ↓ fail                  ↓ fail
       fix (max 2 tries)       fix or report blocked
```

Report validation results after every change:

```
VALIDATION:
- flake check: PASS/FAIL
- build (<host>): PASS/FAIL/SKIPPED
QUALITY:
- deadnix: PASS/FAIL
- statix: PASS/FAIL
- format: PASS/FAIL
```

### Import Wiring

Treat wiring a new feature module's import statement into the host profile as a distinct atomic step from creating the module itself, unless both are explicitly requested together.

## Test-First Delegation Sequence

For every configuration change (see CLAUDE.md for the full Red-Green-Refactor policy), Build breaks work into **one minimal change per cycle**:

| Step | Action |
|---|---|
| 1 | `architect`: plan change + identify required test type |
| 2 | Build: **Red** — write failing test (assertion/unit/integration) |
| 3 | Build: verify test **FAILS** |
| 4 | Build: **Green** — implement the configuration change |
| 5 | Build: verify test **PASSES** |
| 6 | Build: **Refactor** (optional) — restructure while tests stay green |
| 7 | Build: `nix flake check` must pass before considering the cycle done |

Never write test + implementation in the same step. Never skip Red verification. See CLAUDE.md's Test-First Workflow section for test layer selection, file locations, and exceptions (docs-only changes, `flake.lock` updates, SOPS secret rotation, formatting-only changes).

## User Story Requests

Any request to create, refine, or reformat a user story MUST be delegated to `task(user-story-writer)`. Build never authors story content directly.

## External Search Etiquette

See CLAUDE.md's "External Search Etiquette" section — applies identically to `websearch`/`webfetch` tool usage in OpenCode.

<!-- givn:begin:givn-project -->
This project uses **givn** for spec-driven development. This block is
auto-maintained by `givn init` / `givn skills sync`; do not edit it by hand.

"Perfection is achieved, not when there is nothing more to add, but when there is nothing left to take away." Think thoroughly before cutting, take no shortcuts on effort, and keep only the essential.

- Run `givn instructions` as the first action of every session. Do not
  search, grep, or inspect files to determine what to do next; this command
  reports the current project state and the next lifecycle step, including
  `--change <CHANGE>` for active changes. A reported step applies when
  continuing that change; it does not authorize unrelated work or require every
  task to become a Givn change.
- For new or unclassified work, load `givn-start`. For a change whose
  goal and scope are already clear, run `givn new <change-id>` directly. Honor
  an explicitly requested, applicable path without another routing conversation.
- For every user-facing question, follow the effective dialog policy from
  `givn instructions dialog`; load it once per context before the first
  question, including clarification and confirmation outside a named
  workflow, and pass the obligation explicitly when work is handed to another
  context. This obligation applies with optional addons disabled and outside
  any named skill; the presenting agent remains responsible for the question.
  Before the first question of a type indexed by the policy, read that type's
  companion examples from `givn instructions dialog-examples`; retained
  examples need no reread. The policy is not loaded automatically.
- Generated guidance is skills-only: Claude Code and OpenCode use their
  native skill invocation, the neutral `.agents` target uses skill discovery,
  OMP uses `/skill:givn-<step>`, and Maki uses an explicit request or an
  agent-selected skill. No generated Givn command files exist.
- Run `givn status --change <CHANGE>` for a full artifact checklist of an
  active change (includes task progress and pending task descriptions).
- Tick off each scenario task when its batch is complete, not when the code
  merely compiles. Never batch-check boxes at the end.
- One atomic `givn commit` per coherent behavior batch, not per scenario. The
  revision message carries the release note as its message subject and names the batch
  in the body. For a single-scenario batch, the scenario title goes in the message body.
  A raw Git commit is stamped by the hook, a raw Fossil check-in is
  not.
- Each checked scenario records the batch `COMMIT:` revision. The commit must
  contain the scenario's implementation or regression test; a comment-only,
  tag-only, task-only, or feature-only change is not evidence.
- Tests may pass immediately when they protect a distinct requirement. Do not
  force a production diff per scenario. Deduplicate or parameterize genuine
  repetition.
- The full workflow and available skills are documented in the output of
  these commands; this block is intentionally just a pointer.
<!-- givn:end:givn-project -->

<!-- givn:begin:communication-policy -->
## Communication & Documentation Policy

### Tone

- **Eliminate emojis.** No filler, hype, engagement bait, or motivational content.
- **Assume high perception.** Do not simplify, soften, or mirror the reader's tone.
- **Use blunt phrasing.** Directive, not conversational.
- **Name the costs.** Replace "ensures reliable workflows" with "commands return non-zero when required artifacts are missing."
- **Show examples.** What the user sees, what the code does, or what changes on disk.

### Wording

- **Cut modifiers.** Remove intensifiers and filler adjectives or adverbs (`strict`, `true`, `heavy`, `subtle`, `completely`) unless removing them makes the statement false.
- **Use literal verbs.** Avoid dramatic verbs, metaphors, and anthropomorphism (`vanish`, `crack`, `enshrine`, `carve out`, `flood`, `harden`). Replace "fixes vanish" with "fixes are lost."
- **Prefer plain vocabulary.** Prefer `temporary` over `ephemeral`, `interface` over `seam`, `no` over `zero`, `check` over `audit`, and `main` over `critical`. Reserve `critical` for failures that halt the system or corrupt data.
- **Ban em-dashes.** Use parentheses for asides and periods, commas, or colons between clauses.

### Documentation

- **Point to artifacts.** Use copy-pasteable commands, inline chains (`propose` -> `implement` -> `verify`), or compact trees.
- **Tabulate mappings.** Commands, flags, keybindings, config keys, and state mappings go into tables; never narrate key sequences.
- **Lead with bold.** Start each bullet with a bold phrase naming the mechanism.
- **Setup stays runnable.** Quick Start holds commands and a concrete example; validation rules, exit codes, and edge-case flags belong in reference material.
- **No Gherkin in docs.** Rounding rules, fallback chains, truncation order, and exact error strings belong in spec files and `--help`.
- **Update on scope.** Change user docs when top-level commands, primary config keys, or core workflows change.
- **Omit what is unnecessary.** Do not create documentation that can be omitted without losing needed information.
<!-- givn:end:communication-policy -->
