# evolink-midjourney Contract Audit

Date: 2026-07-05
Package checked: `evolink-midjourney`
Published version checked: `0.1.0`
Local release candidate: `0.1.1`

## Initial Public Readback

`npm view evolink-midjourney@latest --json` showed:

- `latest`: `0.1.0`
- `readmeFilename`: `README.zh-TW.md`
- `dist.fileCount`: `58`
- `repository.url`: `git+https://github.com/EvoLinkAI/midjourney-api.git`

`npm view evolink-midjourney@latest readme` showed the npm package page was rendering `README.zh-TW.md`, with GitHub/readme attribution and `/signup` key links.

## Contract Failures Found

1. npm package page rendered an unintended localized README.
2. Published npm README used GitHub/readme attribution instead of npm/package attribution.
3. Published npm README used `/signup` key links instead of tracked `/dashboard/keys` key acquisition links.
4. The npm payload included localized `README.*.md` files.
5. The primary Agent install path was `npx`, not `skills.sh add`.
6. Installer output did not emit `EVOLINK_KEY_URL` or `AGENT_NEXT_ACTION`.
7. Installer output did not provide the required paste-back, `EVOLINK_API_KEY`, non-generating validation, and low-credit starter prompt handoff.
8. No materialized npm-facing `README.npm.md` existed.
9. The local validator did not block these release-contract failures.

## Fixes Applied Locally

- Added `README.npm.md` with npm/package key links.
- Added `scripts/prepare-npm-package.mjs` to build `.release/npm` as the publish payload.
- Updated `package.json` with `release:stage`, `release:pack`, and `release:publish`.
- Bumped `package.json` and `_meta.json` to `0.1.1`.
- Updated GitHub README key links to `/dashboard/keys` with GitHub/readme attribution.
- Added a GitHub README Agent install section.
- Updated `llms-install.md` to use `skills.sh add evolink-midjourney@latest` as the primary Agent install CTA.
- Updated `bin/cli.js` to print `EVOLINK_KEY_URL`, `AGENT_NEXT_ACTION`, persistent environment guidance, non-generating key validation guidance, and two low-credit starter prompts.
- Updated `SKILL.md` with tracked key handoff and validation instructions.
- Extended `scripts/validate_repo.py` to verify staging payload README hygiene and npm attribution.
- Added contract-required `docs/quickstart.md`, `docs/api-reference.md`, and `docs/task-lifecycle.md`.
- Added create-request attribution headers to runtime scripts and examples.
- Added GitHub community files and issue templates.
- Added release evidence under `reports/skill-release/20260705-midjourney-contract-audit/`.

## 2026-07-06 Install CTA Correction

Follow-up validation against the real `skills` CLI showed that `npx skills add` installs skills from GitHub sources, not npm package names. The prior primary CTA `skills.sh add evolink-midjourney@latest` was therefore not executable as a real Agent install command.

Applied correction for the next release:

- Primary Agent install command: `npx skills add https://github.com/Evolink-AI/midjourney-api/tree/main/skills/midjourney-v8-1`
- Registry skill directory: `skills/midjourney-v8-1/`, containing `SKILL.md`, runtime scripts, docs, examples, and license.
- Direct npm fallback: `npx evolink-midjourney@latest -y --path <skills-dir> --no-open`
- Local release candidate bumped to `0.1.2`.

## Local Verification

Passed:

- `python3 scripts/validate_repo.py`
- `node bin/cli.js --help`
- `node bin/cli.js -y --path <tmp> --no-open`
- `stage=$(node scripts/prepare-npm-package.mjs) && npm pack --dry-run --json --ignore-scripts "$stage"`
- `python3 /Users/cheercheung/agent-repo/agents/skill-release-agent/scripts/validate_skill_release_agent.py`
- `python3 /Users/cheercheung/agent-repo/agents/skill-release-agent/scripts/model_repo_orchestrator.py full-cycle ...`

Staging payload after fixes:

- package version: `0.1.1`
- files: `52`
- includes `README.md`
- excludes localized `README.*.md`
- includes `docs/quickstart.md`, `docs/api-reference.md`, `docs/task-lifecycle.md`, examples, runtime script, and banner asset
- npm README contains `utm_source=npm&utm_medium=package&utm_campaign=midjourney-v8-1`
- npm README does not contain `utm_source=github&utm_medium=readme`
- npm README does not contain `utm_source=skill&utm_medium=install`
- full-cycle report has no P0, P1, or P2 issues and reports `locally verified`

## Current Public State

`npm view evolink-midjourney@latest` still shows:

- version: `0.1.0`
- readmeFilename: `README.zh-TW.md`
- dist.fileCount: `58`

The visible GitHub org for the current account is `Evolink-AI`; local package metadata has been corrected to `git+https://github.com/Evolink-AI/midjourney-api.git`.

`gh repo view Evolink-AI/midjourney-api` currently returns:

- `GraphQL: Could not resolve to a Repository with the name 'Evolink-AI/midjourney-api'.`

## Strongest Supported State

Current local state: `locally verified` from the full-cycle report, with local package hygiene and sandbox/static install smoke evidence.

Not yet claimable:

- `npm published`: requires owner-approved `npm publish --access public --auth-type=web`.
- `public surfaces verified`: requires publishing `0.1.1` and then checking npm/GitHub public readback.
- `release ready`: completion gate is blocked by owner approval and real API smoke/publication boundaries in the release preflight.
- `install funnel verified`: requires live owner participation for key creation, paste-back, persistent env save, real key validation, first real call, and subsequent-call attribution.
- `backend attribution verified`: requires approved real API calls plus backend/API log evidence.
