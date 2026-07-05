---
name: midjourney-v8-1
description: Midjourney V8.1 image generation and editing via EvoLink API for Claude Code, OpenCode, OpenClaw, Cursor, Codex, and other agents. Supports text-to-image, image-to-image prompt URLs, variation, remix, retexture, background removal, callbacks, and async task polling.
homepage: https://github.com/Evolink-AI/midjourney-api
metadata: {"openclaw":{"homepage":"https://github.com/Evolink-AI/midjourney-api","requires":{"bins":["curl","python3"],"env":["EVOLINK_API_KEY"]},"primaryEnv":"EVOLINK_API_KEY"}}
---

# Midjourney V8.1 Generation

Use this skill to create and edit Midjourney V8.1 images through EvoLink.

## When to Activate This Skill

Activate when the user asks to:

- generate Midjourney images
- use Midjourney V8.1 or `mj-v8.1`
- create image variations from a completed Midjourney task
- remix a generated Midjourney result with a new prompt
- retexture or restyle an image URL
- remove the background from an image
- run an EvoLink Midjourney API flow from an agent

## Script Location

Resolve paths relative to this `SKILL.md`:

```text
SKILL_DIR = directory containing this SKILL.md
SCRIPT = {SKILL_DIR}/scripts/midjourney-v8-1.sh
```

## After Installation

Check whether the API key is present:

```bash
echo $EVOLINK_API_KEY
```

If it is missing, ask the user to create or select an EvoLink API key at:

```text
EVOLINK_KEY_URL=https://evolink.ai/dashboard/keys?utm_source=skill&utm_medium=install&utm_campaign=midjourney-v8-1
```

Then set:

```bash
export EVOLINK_API_KEY=your_key_here
```

After the user pastes a key, save it as `EVOLINK_API_KEY` for the current session, use `ENV_VAR_EXPORT=export EVOLINK_API_KEY=<pasted_key>` as the shell export format, ask before adding it to a persistent shell profile, and validate it with a non-generating account or credits endpoint that does not create a generation task before the first image generation call. The skill is ready after the key is saved and non-generating validation succeeds.

Low-credit starter prompts after key validation:

- `A small red circle centered on a white background --ar 1:1`
- `A simple product photo of one ceramic mug on a gray table --ar 1:1`

## Core Principles

- Ask all missing required inputs in one message.
- Do not ask for optional parameters unless the user's goal needs them.
- Use `--dry-run` only when the user wants to inspect the request before submission.
- After `TASK_SUBMITTED:` appears, do not rerun automatically; a server-side task already exists.
- Speed and quality are API fields. Do not put `--fast`, `--turbo`, `--draft`, or `--hd` in the prompt.
- Midjourney prompt parameters such as `--ar`, `--s`, `--c`, `--seed`, `--raw`, `--sref`, and `--oref` stay inside the prompt.

## Flow

1. Identify the desired operation: `generate`, `variation`, `remix`, `retexture`, or `remove-bg`.
2. Check `EVOLINK_API_KEY`. If absent, open or show the tracked key URL, ask for a pasted key, save it as `EVOLINK_API_KEY`, and validate it through a non-generating endpoint before any real image task.
3. Ask ALL missing required parameters in ONE single message. Never split required input collection into multiple rounds.
4. Execute by agent type:
   - Claude Code / Codex: run the script in the shell and keep reading output until `TASK_COMPLETED:`, `POLL_TIMEOUT:`, or `ERROR:` appears.
   - OpenClaw / OpenCode / Cursor: run the script as a blocking command; the script handles polling internally.

Critical rule: once `TASK_SUBMITTED:` appears, do not rerun the script unless the user explicitly asks. Query the task instead.

## Operation Parameters

| Operation | Required input | Optional input |
|---|---|---|
| `generate` | `--prompt` | `--speed draft|fast|turbo`, `--quality standard|hd`, `--callback-url` |
| `variation` | `--task-id` | `--image-number 0..3`, `--variation-type subtle|strong`, `--prompt`, `--speed fast|turbo` |
| `remix` | `--task-id`, `--prompt` | `--image-number 0..3`, `--mode subtle|strong`, `--speed fast|turbo` |
| `retexture` | `--image-url`, `--prompt` | `--speed fast|turbo` |
| `remove-bg` | `--image-url` | `--callback-url` |

Generation defaults: `--operation generate`, `--speed fast`, `--quality standard`.

Important restrictions:

- `--quality hd` cannot be combined with `--speed draft`.
- Image prompts and reference workflows require `fast` or `turbo`, not `draft`.
- Remove background does not accept prompt, speed, quality, or other generation controls.
- V8.1 generated links are temporary; official docs state 30 days for V8.1 generation links.

## Script Usage

Basic generation:

```bash
export EVOLINK_API_KEY=your_key_here

{SKILL_DIR}/scripts/midjourney-v8-1.sh \
  --prompt "A cinematic shot of a Maine Coon cat on a neon-lit balcony --ar 16:9 --s 500"
```

HD generation:

```bash
{SKILL_DIR}/scripts/midjourney-v8-1.sh \
  --prompt "Luxury product photography of a matte black watch --ar 1:1 --raw" \
  --quality hd \
  --speed fast
```

Variation from a completed task:

```bash
{SKILL_DIR}/scripts/midjourney-v8-1.sh \
  --operation variation \
  --task-id task-unified-xxx \
  --image-number 2 \
  --variation-type strong
```

Remix:

```bash
{SKILL_DIR}/scripts/midjourney-v8-1.sh \
  --operation remix \
  --task-id task-unified-xxx \
  --image-number 0 \
  --prompt "Convert to oil painting style --ar 1:1"
```

Retexture:

```bash
{SKILL_DIR}/scripts/midjourney-v8-1.sh \
  --operation retexture \
  --image-url "https://example.com/photo.jpg" \
  --prompt "Cyberpunk neon style"
```

Remove background:

```bash
{SKILL_DIR}/scripts/midjourney-v8-1.sh \
  --operation remove-bg \
  --image-url "https://example.com/photo.jpg"
```

Dry run:

```bash
{SKILL_DIR}/scripts/midjourney-v8-1.sh --prompt "Short test --ar 1:1" --dry-run
```

## Script Output Protocol

Parse these lines from stdout or stderr:

| Line | Agent action |
|---|---|
| `TASK_SUBMITTED: task_id=<id>` | Record the task id. Do not rerun automatically. |
| `STATUS_UPDATE: status=<status> progress=<n>` | Keep waiting unless the user asks to stop. |
| `IMAGE_URL=<url>` | Present the URL and remind the user to save the asset. |
| `TASK_COMPLETED: task_id=<id>` | Report completion and summarize the output. |
| `POLL_TIMEOUT: task_id=<id>` | Tell the user the server task may still finish; query the task later instead of resubmitting. |
| `ERROR: ...` | Surface a friendly error and suggest the smallest fix. |

Generated image links are time-limited. Tell the user to save outputs promptly.

Critical rule: `TASK_SUBMITTED:` means a task exists. Do not rerun the create request automatically.

## Error Handling

| Error | Friendly response |
|---|---|
| `EVOLINK_API_KEY is not set` | Ask the user to set `EVOLINK_API_KEY` before a real run. |
| `prompt exceeds 8192 characters` | Ask the user to shorten the prompt or split the scene. |
| `quality hd cannot be combined with speed draft` | Use `--speed fast` or `--speed turbo`, or switch to `--quality standard`. |
| `remove-bg does not accept prompt or model params` | Run remove background with only `--image-url` and optional callback. |
| `create request failed` | Check the API key, request payload, and network. Use `--dry-run` to inspect the payload. |
| `task query failed` | Keep the task id and retry only the query endpoint later. Do not recreate the task. |
| `POLL_TIMEOUT` | Explain that the local polling window ended and the task may still complete server-side. |

## Model Capabilities Summary

Midjourney V8.1 on EvoLink can generate images from text prompts, use image URLs at the beginning of prompts for image-to-image workflows, create subtle or strong variations from completed tasks, remix task results with new prompts, retexture uploaded image URLs, and remove image backgrounds. Generation and edit workflows are asynchronous.

## References

- `scripts/midjourney-v8-1.sh`
- `docs/official-api/v8-1-image-generation.md`
- `docs/official-api/v8-1-variation.md`
- `docs/official-api/v8-1-remix.md`
- `docs/official-api/v8-1-retexture.md`
- `docs/official-api/v8-1-remove-background.md`
- `docs/prompt-parameters.md`
- `docs/response-schema.md`
- `docs/errors.md`
- `docs/callbacks.md`
