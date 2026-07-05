# Release Notes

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
