# Release Notes

## 0.1.2

Install CTA correction for the real `skills` CLI.

- Replaces the non-executable `skills.sh add evolink-midjourney@latest` primary CTA with `npx skills add https://github.com/Evolink-AI/midjourney-api/tree/main/skills/midjourney-v8-1`.
- Adds `skills/midjourney-v8-1/` so registry installs include `SKILL.md`, runtime scripts, docs, and examples.
- Keeps `npx evolink-midjourney@latest -y --path <skills-dir> --no-open` as the direct npm fallback/CLI path.
- Updates local validation markers so the release audit checks the real primary Agent install command.

## 0.1.1

Contract compliance release candidate for the EvoLink Skill + API release contract.

- Adds a materialized npm-facing `README.npm.md` with npm/package UTM key links.
- Adds a staging publish flow that copies `README.npm.md` to `README.md` and excludes localized `README.*.md` files from the npm payload.
- Makes `skills.sh add evolink-midjourney@latest` the primary Agent install command.
- Keeps `npx evolink-midjourney@latest -y --path <skills-dir> --no-open` as the fallback/direct CLI path.
- Updates installer output to print `EVOLINK_KEY_URL`, `AGENT_NEXT_ACTION`, persistent `EVOLINK_API_KEY` guidance, non-generating key validation guidance, and two low-credit starter prompts.
- Separates GitHub README, npm package page, and installer-runtime UTM attribution.
- Extends `scripts/validate_repo.py` to block stale npm README payloads and forbidden npm README attribution.
- Adds contract-required quickstart, API reference, and task lifecycle docs.
- Adds attribution headers to runtime and first-run examples.
- Adds GitHub community files and issue templates.
