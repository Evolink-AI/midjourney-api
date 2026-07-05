#!/usr/bin/env node

import fs from "node:fs";
import path from "node:path";
import { fileURLToPath } from "node:url";

const root = path.resolve(path.dirname(fileURLToPath(import.meta.url)), "..");
const outDir = path.join(root, ".release", "npm");

function copyFile(srcRel, destRel = srcRel) {
  const src = path.join(root, srcRel);
  const dest = path.join(outDir, destRel);
  fs.mkdirSync(path.dirname(dest), { recursive: true });
  fs.copyFileSync(src, dest);
}

function copyDir(srcRel, destRel = srcRel) {
  const src = path.join(root, srcRel);
  const dest = path.join(outDir, destRel);
  fs.mkdirSync(path.dirname(dest), { recursive: true });
  fs.cpSync(src, dest, { recursive: true });
}

fs.rmSync(outDir, { recursive: true, force: true });
fs.mkdirSync(outDir, { recursive: true });

const packageJson = JSON.parse(fs.readFileSync(path.join(root, "package.json"), "utf8"));
packageJson.files = [
  "bin/",
  "SKILL.md",
  "llms-install.md",
  "_meta.json",
  "scripts/midjourney-v8-1.sh",
  "docs/",
  "examples/",
  "assets/banner.jpg",
  "README.md",
  "LICENSE",
];
packageJson.scripts = {
  "check": "node --check bin/cli.js && bash -n scripts/midjourney-v8-1.sh",
};

copyFile("README.npm.md", "README.md");
for (const rel of ["package.json", "SKILL.md", "llms-install.md", "_meta.json", "LICENSE"]) {
  copyFile(rel);
}
for (const rel of ["bin", "docs", "examples", "assets"]) {
  copyDir(rel);
}

fs.mkdirSync(path.join(outDir, "scripts"), { recursive: true });
copyFile("scripts/midjourney-v8-1.sh");

fs.writeFileSync(
  path.join(outDir, "package.json"),
  `${JSON.stringify(packageJson, null, 2)}\n`,
  "utf8",
);
fs.writeFileSync(
  path.join(outDir, ".npmignore"),
  [
    ".git/",
    ".github/",
    ".release/",
    "reports/",
    "API_REPO_AUDIT.md",
    "scripts/validate_repo.py",
    "scripts/prepare-npm-package.mjs",
    "README.*.md",
    "**/__pycache__/",
    "**/*.pyc",
    "",
  ].join("\n"),
  "utf8",
);

console.log(outDir);
