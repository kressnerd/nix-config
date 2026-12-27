# Proposal: migrate-visual-contract-1-1-0

## Release note

Givn 1.1.0 prepared this visual contract migration change after managed upgrade revision `364bf9e9386cec77ff903fcbe85f96e05ae51778` from source version `0.9.20`.

## Use-Case Context

- Use-case ID: `migrate-visual-contract`

Behavior change: none

## Problem / Opportunity

Givn 1.1.0 rejects the legacy visual path. This project must leave it through this normal visual migration change. The prepared scaffold records only the migration metadata, this proposal, and the config lock.

## Proposed Solution

1. Declare the project's `user-interfaces` in `givn/config.yaml` (`web`, `tui`, `cli`, or `none`).
2. For `web` or `tui`, add `docs/design/tokens.json`, `docs/design/design-system.md`, and screen descriptions under `docs/design/screens/` for the project's real screens and states.
3. Add `record visual reference` steps to the project's existing `@e2e` scenarios for every affected screen state and screen capture size, run the project harness, and record change evidence under `evidence/visual/screens/`.
4. Complete the normal design, review, approval, and archive flow; archive promotes the approved evidence to canonical screen references.

A `none` or `cli` migration needs no screen references; a plain CLI project keeps its transcript contract.

This project declares `none`, so steps 2 to 4 do not apply. The change also
removes the obsolete `addons.dev_principles` and `addons.challenge` keys and
the retired `verify` and `verify-e2e` hook entries.

## Scope and Task Derivation

This change is a scaffold, not a completed plan. You must derive tasks from the actual project files, screens, `@e2e` scenarios, and configuration. Keep the work project-specific: do not invent tokens, screen descriptions, canonical references, project specifications, or verification evidence.

There is no `Baseline references:` grammar, no import command, and no migration-only evidence rule. Old screenshots under `evidence/visual/<scenario-slug>/` are historical only and are never imported as canonical references.

## Out of Scope

- Importing legacy screenshots or accepting migration-only visual evidence.
- Restoring acceptance of the legacy visual path.
- Rewriting `givn/ise.yaml` or inventing missing design content.
