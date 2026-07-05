# Midjourney V8.1 Skill - Agent Installation Guide

You are an AI agent. Follow these steps to install and verify the Midjourney V8.1 image generation skill.

## Step 1: Install Through The Agent

Use the primary Agent install command first:

```bash
npx skills add https://github.com/Evolink-AI/midjourney-api/tree/main/skills/midjourney-v8-1
```

If the `skills` registry CLI is unavailable in the current Agent environment, use the direct CLI fallback in silent mode:

```bash
npx evolink-midjourney@latest -y --path {SKILLS_DIR} --no-open
```

Replace `{SKILLS_DIR}` with the target skills directory:

| Agent | SKILLS_DIR |
|---|---|
| Codex | `~/.codex/skills` |
| Hermes Agent | agent-managed skills directory |
| Claude Code | `~/.claude/skills` |
| Cursor | project `.cursor/skills` or `~/.cursor/skills` |
| OpenCode | `~/.opencode/skills` |
| OpenClaw | `~/.openclaw/skills` |
| Other | ask the user where skills should be installed |

## Step 2: Set API Key

Check whether `EVOLINK_API_KEY` is already set:

```bash
echo $EVOLINK_API_KEY
```

If it is empty, ask the user for an EvoLink API key. They can get one from:

```text
https://evolink.ai/dashboard/keys?utm_source=skill&utm_medium=install&utm_campaign=midjourney-v8-1
```

The installer prints the same URL as `EVOLINK_KEY_URL`, prints `AGENT_NEXT_ACTION`, and prints `ENV_VAR_EXPORT=export EVOLINK_API_KEY=<pasted_key>`. Ask the user to open the tracked key URL, sign in or sign up, create or select a key, paste the key back to the Agent, and approve saving it as `EVOLINK_API_KEY`.

Set it for the current shell:

```bash
export EVOLINK_API_KEY=their_key_here
```

For persistent use, add the same export line to the user's shell profile after they approve it.

Before the first image generation call, validate the key with a non-generating account or credits endpoint that does not create a generation task. Do not spend credits until the key is validated. The skill is ready after `EVOLINK_API_KEY` is saved and the non-generating validation succeeds.

## Step 3: Load the Skill Definition

Print the skill definition:

```bash
npx evolink-midjourney@latest --skill
```

Or read the installed file:

```text
{SKILLS_DIR}/midjourney-v8-1/SKILL.md
```

## Quick Verify

Verify the installed script without submitting a generation task:

```bash
{SKILLS_DIR}/midjourney-v8-1/scripts/midjourney-v8-1.sh --prompt "A red circle on a white background --ar 1:1" --dry-run
```

If you see JSON with `"model": "mj-v8.1"`, installation is wired correctly.

## Low-Credit Starter Prompts

Use one of these after key validation. Each starter is intended to stay under 10 credits with the default `standard` quality and `fast` speed.

- `A small red circle centered on a white background --ar 1:1`
- `A simple product photo of one ceramic mug on a gray table --ar 1:1`

## One-Liner

```bash
EVOLINK_API_KEY=your_key_here npx evolink-midjourney@latest -y --path {SKILLS_DIR} --no-open && {SKILLS_DIR}/midjourney-v8-1/scripts/midjourney-v8-1.sh --prompt "A red circle on a white background --ar 1:1" --dry-run
```

## Available Commands

| Command | Purpose |
|---|---|
| `npx evolink-midjourney --llms` | Print this installation guide |
| `npx evolink-midjourney --skill` | Print `SKILL.md` |
| `npx evolink-midjourney -y --path <dir>` | Silent install to a directory |
| `npx evolink-midjourney --no-open` | Print the tracked key URL without opening a browser |
| `npx evolink-midjourney --help` | Show CLI help |
| `npx evolink-midjourney --version` | Show package version |
