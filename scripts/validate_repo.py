#!/usr/bin/env python3
"""Static validation for the Midjourney V8.1 API skill repository."""

from __future__ import annotations

import json
from pathlib import Path
import subprocess
import sys


ROOT = Path(__file__).resolve().parents[1]

TRANSLATION_FILES = [
    "README.es.md",
    "README.pt.md",
    "README.ja.md",
    "README.ko.md",
    "README.de.md",
    "README.fr.md",
    "README.tr.md",
    "README.zh-TW.md",
    "README.zh-CN.md",
    "README.ru.md",
]

REQUIRED_FILES = [
    "README.md",
    "README.npm.md",
    *TRANSLATION_FILES,
    "SKILL.md",
    "llms-install.md",
    "_meta.json",
    "package.json",
    "bin/cli.js",
    "scripts/midjourney-v8-1.sh",
    "scripts/prepare-npm-package.mjs",
    "docs/quickstart.md",
    "docs/api-reference.md",
    "docs/task-lifecycle.md",
    "docs/official-api/v8-1-image-generation.md",
    "docs/official-api/v8-1-variation.md",
    "docs/official-api/v8-1-remix.md",
    "docs/official-api/v8-1-retexture.md",
    "docs/official-api/v8-1-remove-background.md",
    "docs/prompt-parameters.md",
    "docs/response-schema.md",
    "docs/errors.md",
    "docs/callbacks.md",
    "examples/curl/generate-image-v8-1.sh",
    "examples/javascript/basic-v8-1.mjs",
    "skills/midjourney-v8-1/SKILL.md",
    "skills/midjourney-v8-1/scripts/midjourney-v8-1.sh",
    "skills/midjourney-v8-1/docs/api-reference.md",
    "assets/banner.jpg",
    "LICENSE",
    ".gitignore",
    ".npmignore",
]

REQUIRED_SNIPPETS = {
    "README.md": [
        "mj-v8.1",
        "EVOLINK_API_KEY",
        "POST /v1/images/generations",
        "GET /v1/tasks/{task_id}",
        "V8.1 Image Generation",
        "Prompt Parameters Overview",
        "npx skills add https://github.com/Evolink-AI/midjourney-api/tree/main/skills/midjourney-v8-1",
        "AGENT_NEXT_ACTION",
        "X-EvoLink-Source",
        "https://evolink.ai/dashboard/keys?utm_source=github&utm_medium=readme&utm_campaign=midjourney-v8-1",
    ],
    "README.npm.md": [
        "npx skills add https://github.com/Evolink-AI/midjourney-api/tree/main/skills/midjourney-v8-1",
        "https://evolink.ai/dashboard/keys?utm_source=npm&utm_medium=package&utm_campaign=midjourney-v8-1",
        "X-EvoLink-Source: npm",
    ],
    "SKILL.md": [
        "name: midjourney-v8-1",
        "scripts/midjourney-v8-1.sh",
        "TASK_SUBMITTED",
        "IMAGE_URL",
        "## When to Activate This Skill",
        "## Operation Parameters",
        "## Script Output Protocol",
        "mj-v8.1",
        "https://evolink.ai/dashboard/keys?utm_source=skill&utm_medium=install&utm_campaign=midjourney-v8-1",
    ],
    "llms-install.md": [
        "{SKILLS_DIR}",
        "npx skills add https://github.com/Evolink-AI/midjourney-api/tree/main/skills/midjourney-v8-1",
        "EVOLINK_KEY_URL",
        "AGENT_NEXT_ACTION",
        "--no-open",
        "## One-Liner",
        "npx evolink-midjourney --llms",
    ],
    "docs/official-api/v8-1-image-generation.md": [
        "POST /v1/images/generations",
        "quality",
        "model_params.speed",
        "mj-v8.1",
    ],
    "docs/quickstart.md": [
        "npx skills add https://github.com/Evolink-AI/midjourney-api/tree/main/skills/midjourney-v8-1",
        "EVOLINK_KEY_URL",
        "EVOLINK_API_KEY",
        "--dry-run",
    ],
    "skills/midjourney-v8-1/SKILL.md": [
        "name: midjourney-v8-1",
        "scripts/midjourney-v8-1.sh",
        "docs/official-api/v8-1-image-generation.md",
        "EVOLINK_KEY_URL",
        "EVOLINK_API_KEY",
        "--dry-run",
    ],
    "docs/api-reference.md": [
        "POST /v1/images/generations",
        "GET /v1/tasks/{task_id}",
        "X-EvoLink-Source",
        "mj-v8.1-remove-bg",
    ],
    "docs/task-lifecycle.md": [
        "pending",
        "completed",
        "failed",
        "TASK_SUBMITTED",
        "30 days",
    ],
    "docs/response-schema.md": [
        "Completed Task Response",
        "Failed Task Response",
        "mj-v8.1",
    ],
    "examples/curl/complete-flow.sh": [
        "mj-v8.1",
        "X-EvoLink-Source",
        "X-EvoLink-Touchpoint: curl-complete-flow",
    ],
    "examples/javascript/complete-flow.mjs": [
        "mj-v8.1",
        "X-EvoLink-Source",
        "javascript-complete-flow",
    ],
    "examples/python/complete_flow.py": [
        "mj-v8.1",
        "X-EvoLink-Source",
        "python-complete-flow",
    ],
    "scripts/midjourney-v8-1.sh": [
        "X-EvoLink-Source: agent",
        "X-EvoLink-Touchpoint: skill-runtime",
    ],
}


def run(cmd: list[str]) -> tuple[int, str]:
    result = subprocess.run(
        cmd,
        cwd=ROOT,
        text=True,
        stdout=subprocess.PIPE,
        stderr=subprocess.STDOUT,
        check=False,
    )
    return result.returncode, result.stdout.strip()


def main() -> int:
    errors: list[str] = []
    release_mode = "--release" in sys.argv[1:]

    for rel in REQUIRED_FILES:
        path = ROOT / rel
        if not path.is_file():
            errors.append(f"missing file: {rel}")
        elif path.stat().st_size == 0:
            errors.append(f"empty file: {rel}")

    for rel, snippets in REQUIRED_SNIPPETS.items():
        path = ROOT / rel
        if not path.is_file():
            continue
        text = path.read_text(encoding="utf-8")
        for snippet in snippets:
            if snippet not in text:
                errors.append(f"{rel} missing snippet: {snippet}")

    package = json.loads((ROOT / "package.json").read_text(encoding="utf-8"))
    meta = json.loads((ROOT / "_meta.json").read_text(encoding="utf-8"))
    if package["version"] != meta["version"]:
        errors.append("package.json version does not match _meta.json version")
    if meta["slug"] != "midjourney-v8-1":
        errors.append("_meta.json slug mismatch")
    if package["bin"].get("evolink-midjourney") not in {"./bin/cli.js", "bin/cli.js"}:
        errors.append("package.json bin mismatch")
    if package.get("engines", {}).get("node") != ">=16":
        errors.append("package.json engines.node must be >=16")
    if "release:publish" not in package.get("scripts", {}):
        errors.append("package.json must expose release:publish staging command")
    if release_mode:
        if meta.get("ownerId") in {"", "REPLACE_WITH_EVOLINK_OWNER_ID"}:
            errors.append("_meta.json ownerId must be the real EvoLink owner ID before release")
        published_at = meta.get("publishedAt")
        if not isinstance(published_at, int) or published_at <= 0:
            errors.append("_meta.json publishedAt must be a Unix timestamp in milliseconds before release")

    commands = [
        ["node", "--check", "bin/cli.js"],
        ["node", "--check", "scripts/prepare-npm-package.mjs"],
        ["node", "bin/cli.js", "--version"],
        ["node", "bin/cli.js", "-v"],
        ["node", "bin/cli.js", "--help"],
        ["node", "--check", "examples/javascript/basic-v8-1.mjs"],
        ["bash", "-n", "scripts/midjourney-v8-1.sh"],
        ["bash", "-n", "examples/curl/generate-image-v8-1.sh"],
    ]
    for cmd in commands:
        code, output = run(cmd)
        if code != 0:
            errors.append(f"command failed: {' '.join(cmd)}\n{output}")

    dry_run_cases = [
        [
            "bash",
            "scripts/midjourney-v8-1.sh",
            "--prompt",
            "Short validation test --ar 1:1",
            "--dry-run",
        ],
        [
            "bash",
            "scripts/midjourney-v8-1.sh",
            "--operation",
            "variation",
            "--task-id",
            "task-unified-xxx",
            "--image-number",
            "2",
            "--variation-type",
            "strong",
            "--dry-run",
        ],
        [
            "bash",
            "scripts/midjourney-v8-1.sh",
            "--operation",
            "remove-bg",
            "--image-url",
            "https://example.com/photo.jpg",
            "--dry-run",
        ],
    ]
    expected_models = ["mj-v8.1", "mj-v8.1-variation", "mj-v8.1-remove-bg"]
    for cmd, expected_model in zip(dry_run_cases, expected_models):
        code, output = run(cmd)
        if code != 0:
            errors.append(f"dry-run failed: {' '.join(cmd)}\n{output}")
            continue
        try:
            payload = json.loads(output)
        except json.JSONDecodeError as exc:
            errors.append(f"dry-run did not output JSON: {exc}")
            continue
        if payload.get("model") != expected_model:
            errors.append(f"dry-run model mismatch: {payload.get('model')} != {expected_model}")

    code, stage_output = run(["node", "scripts/prepare-npm-package.mjs"])
    if code != 0:
        errors.append(f"staging failed: {stage_output}")
    else:
        stage_dir = stage_output.splitlines()[-1]
        code, pack_output = run(["npm", "pack", "--dry-run", "--json", "--ignore-scripts", stage_dir])
        if code != 0:
            errors.append(f"staged npm pack failed:\n{pack_output}")
        else:
            try:
                pack = json.loads(pack_output)[0]
                paths = {item["path"] for item in pack.get("files", [])}
            except (json.JSONDecodeError, IndexError, KeyError) as exc:
                errors.append(f"could not parse staged npm pack output: {exc}")
                paths = set()
            if "README.md" not in paths:
                errors.append("staged npm package must contain README.md")
            for required_path in [
                "docs/quickstart.md",
                "docs/api-reference.md",
                "docs/task-lifecycle.md",
                "examples/curl/complete-flow.sh",
                "scripts/midjourney-v8-1.sh",
                "assets/banner.jpg",
            ]:
                if required_path not in paths:
                    errors.append(f"staged npm package missing required file: {required_path}")
            stale_readmes = sorted(path for path in paths if path.startswith("README.") and path != "README.md")
            if stale_readmes:
                errors.append(f"staged npm package must not contain localized/stale README files: {', '.join(stale_readmes)}")
            npm_readme = (ROOT / ".release" / "npm" / "README.md").read_text(encoding="utf-8")
            required_npm_url = "https://evolink.ai/dashboard/keys?utm_source=npm&utm_medium=package&utm_campaign=midjourney-v8-1"
            if required_npm_url not in npm_readme:
                errors.append("staged npm README missing npm/package key URL")
            forbidden_npm_markers = ["utm_source=github&utm_medium=readme", "utm_source=skill&utm_medium=install"]
            for marker in forbidden_npm_markers:
                if marker in npm_readme:
                    errors.append(f"staged npm README contains forbidden attribution: {marker}")

    if errors:
        print("FAIL")
        for error in errors:
            print(f"- {error}")
        return 1

    print("PASS")
    print(f"root={ROOT}")
    print(f"required_files={len(REQUIRED_FILES)}")
    if release_mode:
        print("release_mode=true")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
