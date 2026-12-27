# Design: migrate-visual-contract-1-1-0

## Scope

Declare the repository's user interfaces and remove the two config keys that
Givn 1.x made built-in. This change has no product specification
(`.givn-skip` = `specs`): no host or system behaviour changes, so there is no
scenario to bind.

## Decisions

| ID | Decision | Rejected |
|---|---|---|
| D1 | `user-interfaces: [none]`. Operator decision, 2026-12-27: there is nothing to check visually in a Nix configuration. | `cli`: adds a transcript contract to future changes. `web`, `tui`: no such interface is in scope. |
| D2 | Remove `addons.dev_principles` and `addons.challenge`. Both are built-in core behaviour. | Keeping them: `givn status` keeps reporting the 1.0 transition. |
| D3 | Remove the `verify` and `verify-e2e` hook entries. Givn 1.x refuses them and runs both commands itself. | Keeping them: `givn check tasks` aborts. |

## Changes

- `givn/config.yaml`: add `user-interfaces: [none]`, delete the two addon keys and the
  retired hook entries. The spec traceability hooks stay.
- No tokens, screen descriptions, visual references or visual evidence.

## Verification

| Claim | Command |
|---|---|
| Declaration resolves | `givn status --change migrate-visual-contract-1-1-0` prints `User interfaces: none` |
| Obsolete keys are gone | `grep -nE 'dev_principles: |challenge: ' givn/config.yaml` prints nothing |
| Retired hooks are gone | `grep -nE -e '- verify(-e2e)?$' givn/config.yaml` prints nothing |
| Runners do not branch on the result scope | `git grep GIVN_RESULT_SCOPE -- scripts givn/commands.yaml` exits 1 |

## Persona and use case

Persona: none (no user-visible surface). Use-case ID `migrate-visual-contract`
is maintenance only; no `usecase.md`.

## Rollback

Revert the revision that changes `givn/config.yaml`. No host is deployed.

## Observations outside this change

- `scripts/givn-scenario-count.py` counts every change and permanent feature
  file and ignores `GIVN_FEATURES`, which the runner contract names as the
  selected corpus.
- `scripts/givn-verify.sh` and `scripts/givn-verify-e2e.sh` do not use
  `GIVN_FEATURES` either. Fixing the runners needs a separate change.
