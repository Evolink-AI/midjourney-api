#!/usr/bin/env node

"use strict";

const fs = require("fs");
const path = require("path");
const os = require("os");
const { spawnSync } = require("child_process");

const PKG_ROOT = path.resolve(__dirname, "..");
const SKILL_SLUG = "midjourney-v8-1";
const KEY_URL = `https://evolink.ai/dashboard/keys?utm_source=skill&utm_medium=install&utm_campaign=${SKILL_SLUG}`;
const PKG_JSON = JSON.parse(fs.readFileSync(path.join(PKG_ROOT, "package.json"), "utf8"));

function printHelp() {
  console.log(`Midjourney V8.1 Skill Installer v${PKG_JSON.version}

Usage:
  npx evolink-midjourney                 install to the default skills directory
  npx evolink-midjourney -y              non-interactive installer
  npx evolink-midjourney --yes           non-interactive installer
  npx evolink-midjourney -y --path <dir> install to a specific skills directory
  npx evolink-midjourney --no-open       install and print the tracked key URL without opening a browser
  npx evolink-midjourney --llms          print agent installation guide
  npx evolink-midjourney --skill         print SKILL.md
  npx evolink-midjourney --version       print version
  npx evolink-midjourney --help          show help
`);
}

function readFile(rel) {
  process.stdout.write(fs.readFileSync(path.join(PKG_ROOT, rel), "utf8"));
}

function expandHome(p) {
  return p.replace(/^~/, os.homedir());
}

function defaultSkillsDir() {
  const home = os.homedir();
  const candidates = [
    path.join(home, ".codex", "skills"),
    path.join(home, ".claude", "skills"),
    path.join(home, ".opencode", "skills"),
    path.join(home, ".openclaw", "skills"),
    path.join(home, ".cursor", "skills")
  ];
  for (const candidate of candidates) {
    if (fs.existsSync(candidate)) return candidate;
  }
  return path.join(home, ".codex", "skills");
}

function copyDir(src, dest) {
  if (!fs.existsSync(src)) return;
  fs.mkdirSync(dest, { recursive: true });
  fs.cpSync(src, dest, { recursive: true });
}

function copyFile(rel, destDir) {
  const src = path.join(PKG_ROOT, rel);
  if (!fs.existsSync(src)) return;
  const dest = path.join(destDir, rel);
  fs.mkdirSync(path.dirname(dest), { recursive: true });
  fs.copyFileSync(src, dest);
}

function commandExists(cmd) {
  const result = spawnSync(os.platform() === "win32" ? "where" : "which", [cmd], {
    stdio: "ignore"
  });
  return result.status === 0;
}

function openUrl(url) {
  const opener =
    process.platform === "darwin" ? "open" :
    process.platform === "win32" ? "cmd" :
    "xdg-open";
  const args =
    process.platform === "win32" ? ["/c", "start", "", url] : [url];
  const result = spawnSync(opener, args, { stdio: "ignore" });
  return !(result.error || result.status !== 0);
}

function maybeOpenKeyUrl(noOpen) {
  if (noOpen) {
    console.log("--no-open set: not opening a browser");
    return;
  }
  const opened = openUrl(KEY_URL);
  if (!opened) {
    console.log("KEY_URL_OPENED=false");
    return;
  }
  console.log("KEY_URL_OPENED=true");
}

function printKeyHandoff(noOpen) {
  console.log(`EVOLINK_KEY_URL=${KEY_URL}`);
  console.log("AGENT_NEXT_ACTION=Ask the user to open EVOLINK_KEY_URL, sign in or sign up, create or select an API key, paste it back, save it as EVOLINK_API_KEY, validate it with a non-generating account or credits endpoint, then run a low-credit starter prompt.");
  console.log("ENV_VAR_EXPORT=export EVOLINK_API_KEY=<pasted_key>");
  console.log("PERSIST_ENV=Add export EVOLINK_API_KEY=<pasted_key> to the user's shell profile after they approve saving it.");
  console.log("KEY_VALIDATION=Use a non-generating account or credits endpoint that does not create a generation task before the first image generation call.");
  console.log("STARTER_PROMPT_1=A small red circle centered on a white background --ar 1:1 | estimated_cost: under 10 credits");
  console.log("STARTER_PROMPT_2=A simple product photo of one ceramic mug on a gray table --ar 1:1 | estimated_cost: under 10 credits");
  console.log("The skill is ready after EVOLINK_API_KEY is saved and non-generating validation succeeds.");
  maybeOpenKeyUrl(noOpen);
}

function install(targetPath, noOpen) {
  const skillsDir = expandHome(targetPath || defaultSkillsDir());
  const dest = path.join(skillsDir, SKILL_SLUG);
  fs.mkdirSync(dest, { recursive: true });

  for (const file of ["SKILL.md", "llms-install.md", "_meta.json", "README.md", "LICENSE"]) {
    copyFile(file, dest);
  }
  for (const dir of ["scripts", "docs", "examples"]) {
    copyDir(path.join(PKG_ROOT, dir), path.join(dest, dir));
  }

  const missing = ["curl", "python3"].filter((cmd) => !commandExists(cmd));
  console.log(`Installed ${SKILL_SLUG} to ${dest}`);
  if (missing.length) {
    console.log(`Missing required dependencies: ${missing.join(", ")}`);
  }
  if (!process.env.EVOLINK_API_KEY) {
    printKeyHandoff(noOpen);
  } else {
    console.log("EVOLINK_API_KEY is already set. Validate it through a non-generating account or credits endpoint before creating image tasks.");
  }
}

const args = process.argv.slice(2);

if (args.includes("--help") || args.includes("-h")) {
  printHelp();
  process.exit(0);
}
if (args.includes("--version") || args.includes("-v")) {
  console.log(PKG_JSON.version);
  process.exit(0);
}
if (args.includes("--llms")) {
  readFile("llms-install.md");
  process.exit(0);
}
if (args.includes("--skill")) {
  readFile("SKILL.md");
  process.exit(0);
}

let targetPath = null;
const pathIndex = args.indexOf("--path");
if (pathIndex !== -1 && args[pathIndex + 1]) {
  targetPath = args[pathIndex + 1];
}
const noOpen = args.includes("--no-open");

install(targetPath, noOpen);
