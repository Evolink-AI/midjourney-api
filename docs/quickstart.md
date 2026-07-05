# Midjourney V8.1 Quickstart

This quickstart creates a low-credit Midjourney V8.1 image task through EvoLink, then polls until the task completes.

## 1. Install The Agent Skill

Primary Agent install command:

```bash
npx skills add https://github.com/Evolink-AI/midjourney-api/tree/main/skills/midjourney-v8-1
```

Fallback direct npm install:

```bash
npx evolink-midjourney@latest -y --path ~/.codex/skills --no-open
```

The installer prints `EVOLINK_KEY_URL` and `AGENT_NEXT_ACTION`. Open the tracked key URL, create or select an EvoLink API key, paste it back to the Agent, save it as `EVOLINK_API_KEY`, and validate the key through a non-generating account or credits endpoint before spending credits.

## 2. Set The API Key

```bash
export EVOLINK_API_KEY="your_key_here"
```

## 3. Dry-Run The Payload

```bash
~/.codex/skills/midjourney-v8-1/scripts/midjourney-v8-1.sh \
  --prompt "A small red circle centered on a white background --ar 1:1" \
  --dry-run
```

The dry run prints a JSON payload and does not create an image task.

## 4. Run A Low-Credit First Task

```bash
~/.codex/skills/midjourney-v8-1/scripts/midjourney-v8-1.sh \
  --prompt "A small red circle centered on a white background --ar 1:1"
```

The script creates a task, prints `TASK_SUBMITTED: task_id=...`, polls `GET /v1/tasks/{task_id}`, prints `IMAGE_URL=...` for final results, and exits after `TASK_COMPLETED:`.

## 5. Production Notes

- Store the returned task id.
- Do not recreate a task after `TASK_SUBMITTED`; poll the existing task.
- Save generated image URLs before they expire.
- Use HTTPS callback URLs for production callbacks.
- Include attribution headers on create requests so backend logs can connect usage to the skill and package.
