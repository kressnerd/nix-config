# Tasks: migrate-visual-contract-1-1-0

No scenarios (`.givn-skip` = `specs`). Each task records its evidence.

- [x] **1** Declare `user-interfaces: [none]`.
  - `givn status --change migrate-visual-contract-1-1-0` prints `User interfaces: none`.
- [x] **2** Remove `addons.dev_principles` and `addons.challenge`.
  - `grep -nE 'dev_principles: |challenge: ' givn/config.yaml` exits 1.
- [x] **3** Remove the retired `verify` and `verify-e2e` hooks.
  - `grep -nE -e '- verify(-e2e)?$' givn/config.yaml` exits 1.
- [x] **4** Check the runner contract.
  - `git grep GIVN_RESULT_SCOPE -- scripts givn/commands.yaml` exits 1.
- [ ] **5** Commit the change.
- [ ] **6** Pass the gates and archive on a Linux host.
  - Blocked by the 21 traceability findings in other changes, and by
    `scripts/givn-verify-e2e.sh` refusing to run on Darwin.
