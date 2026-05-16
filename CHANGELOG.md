## [Unreleased]

- feat: feature-flag tooling (flags.yml, make flag-new/flag-sync/flag-list, JS + Python client wrappers)
- feat: make setup takes <node|python> project type to install the right flag client
- docs: add docs/feature-flags.md covering lifecycle, local override, and when to flag


## [2.0.1] - 2026-03-26

- 5761593 fix: updated gitbuh actions with config


## [2.0.0] - 2026-03-26

- 7c2767c fix: chmod for new scripts
- 31590f1 docs: add section on releasing one of multiple merged features
- 59e21f7 docs: rewrite README for GitHub Flow architecture
- b903eb6 feat: rearchitect to GitHub Flow — single main branch, tag-driven releases
- dd23b71 fix: avoid QA redeployment during prepare-release


## v1.7.1 - 2026-03-18

- Merge pla-readme-hotfix-test into main (emergency hotfix) (Chris Blakey)
- docs: update readme with tag-main and release workflow changes (Chris Blakey)

## v1.7.0 - 2026-03-18

- fix: handle missing remote qa branch in prepare-release (Chris Blakey)
- feat: Linear-integrated PR-first workflow (Chris Blakey)
- docs: add CLAUDE.md for Claude Code guidance (Chris Blakey)

## v1.6.6 - 2025-06-21

- fix: issue with hotfix release to qa and main (Chris Blakey)

## v1.6.5 - 2025-06-20

- fix: force git fetch tags (Chris Blakey)

## v1.6.4 - 2025-06-20

- fix: fetch remote tags for latest version (Chris Blakey)

## v1.6.3 - 2025-06-20

- fix: move git pull first in tag-release (Chris Blakey)

## v1.6.2 - 2025-06-20

- fix: updated makefile to work in any repo (Chris Blakey)
- fix: updated makefile to work in any repo (Chris Blakey)
- fix: path to apply-versions.sh to allow it to work in source repo (Chris Blakey)
- chore: updated README.md with more integration details' (Chris Blakey)

## v1.6.1 - 2025-06-20

- fix: fixed the Makefile with correct targets (Chris Blakey)

## v1.6.0 - 2025-06-20

- feat: updated hotfix to relase with versions, added versions script (Chris Blakey)

## v1.5.2 - 2025-06-19

- fix: updated commit message for updating submodule (Chris Blakey)

## v1.5.1 - 2025-06-19

- fix: updated qa branch name in finish-hotfix (Chris Blakey)

## v1.5.0 - 2025-06-19

- fix: updated permissions for new scripts (Chris Blakey)
- feat: added make release for prod deployment (Chris Blakey)

## v1.4.3 - 2025-06-19

- fix: for scripts not being called in correct directory (Chris Blakey)

## v1.4.2 - 2025-06-19

- fix: updated git add command and make file (Chris Blakey)

## v1.4.1 - 2025-06-18

- fix: corrected README.md (Chris Blakey)

## v1.4.0 - 2025-06-18

- merge feature/auto-increment-version (Chris Blakey)
- feat: added auto increment of version number (Chris Blakey)

## v1.3.0 - 2025-06-13

- feat: added scripts for hotfixes (Chris Blakey)

## v1.2.4 - 2025-06-12

- fix: change the output format added extra line (Chris Blakey)

## v1.2.3 - 2025-06-12

- fix: change the output format for the changelog (Chris Blakey)

## v1.2.2 - 2025-06-12

- fix: append changelog to top of file (Chris Blakey)

## v1.2.0 - 2025-06-12

- feat: added changelog generation to tag release (Chris Blakey)

## v1.2.1 - 2025-06-12

- updated readme to correct cli calls (Chris Blakey)
