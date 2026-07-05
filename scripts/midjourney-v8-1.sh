#!/usr/bin/env bash
set -euo pipefail

API_BASE="${EVOLINK_API_BASE:-https://api.evolink.ai}"
OPERATION="generate"
PROMPT=""
TASK_ID=""
IMAGE_NUMBER="0"
VARIATION_TYPE="subtle"
MODE="strong"
SPEED="fast"
QUALITY="standard"
IMAGE_URL=""
CALLBACK_URL=""
DRY_RUN="0"
MAX_POLLS="${EVOLINK_MIDJOURNEY_MAX_POLLS:-240}"
POLL_INTERVAL="${EVOLINK_MIDJOURNEY_POLL_INTERVAL:-5}"

usage() {
  cat <<'EOF'
Usage:
  midjourney-v8-1.sh --prompt <text> [options]
  midjourney-v8-1.sh --operation variation --task-id <id> [options]
  midjourney-v8-1.sh --operation remix --task-id <id> --prompt <text> [options]
  midjourney-v8-1.sh --operation retexture --image-url <url> --prompt <text> [options]
  midjourney-v8-1.sh --operation remove-bg --image-url <url> [options]

Options:
  --operation <name>       generate | variation | remix | retexture | remove-bg
  --prompt <text>          Prompt text. Required for generate, remix, and retexture
  --task-id <id>           Source task id for variation or remix
  --image-number <0..3>    Source image index for variation or remix (default: 0)
  --variation-type <type>  subtle | strong (variation only, default: subtle)
  --mode <mode>            subtle | strong (remix only, default: strong)
  --speed <speed>          draft | fast | turbo for generation; fast | turbo for edit flows
  --quality <quality>      standard | hd (generation only, default: standard)
  --image-url <url>        Input image URL for retexture or remove-bg
  --callback-url <url>     HTTPS callback URL
  --dry-run                Print payload and exit without calling the API
  --help                   Show help
EOF
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --operation) OPERATION="${2:-}"; shift 2 ;;
    --prompt) PROMPT="${2:-}"; shift 2 ;;
    --task-id) TASK_ID="${2:-}"; shift 2 ;;
    --image-number) IMAGE_NUMBER="${2:-}"; shift 2 ;;
    --variation-type) VARIATION_TYPE="${2:-}"; shift 2 ;;
    --mode) MODE="${2:-}"; shift 2 ;;
    --speed) SPEED="${2:-}"; shift 2 ;;
    --quality) QUALITY="${2:-}"; shift 2 ;;
    --image-url) IMAGE_URL="${2:-}"; shift 2 ;;
    --callback-url) CALLBACK_URL="${2:-}"; shift 2 ;;
    --dry-run) DRY_RUN="1"; shift ;;
    --help|-h) usage; exit 0 ;;
    *) echo "ERROR: unknown option $1" >&2; usage; exit 2 ;;
  esac
done

case "$OPERATION" in
  generate|variation|remix|retexture|remove-bg) ;;
  *) echo "ERROR: --operation must be generate, variation, remix, retexture, or remove-bg" >&2; exit 2 ;;
esac

if [[ ${#PROMPT} -gt 8192 ]]; then
  echo "ERROR: prompt exceeds 8192 characters" >&2
  exit 2
fi
if [[ -n "$CALLBACK_URL" && ! "$CALLBACK_URL" =~ ^https:// ]]; then
  echo "ERROR: --callback-url must use HTTPS" >&2
  exit 2
fi
if [[ ! "$IMAGE_NUMBER" =~ ^[0-3]$ ]]; then
  echo "ERROR: --image-number must be 0, 1, 2, or 3" >&2
  exit 2
fi

case "$OPERATION" in
  generate)
    [[ -n "$PROMPT" ]] || { echo "ERROR: --prompt is required for generate" >&2; exit 2; }
    [[ "$SPEED" =~ ^(draft|fast|turbo)$ ]] || { echo "ERROR: --speed must be draft, fast, or turbo" >&2; exit 2; }
    [[ "$QUALITY" =~ ^(standard|hd)$ ]] || { echo "ERROR: --quality must be standard or hd" >&2; exit 2; }
    if [[ "$SPEED" == "draft" && "$QUALITY" == "hd" ]]; then
      echo "ERROR: quality hd cannot be combined with speed draft" >&2
      exit 2
    fi
    ;;
  variation)
    [[ -n "$TASK_ID" ]] || { echo "ERROR: --task-id is required for variation" >&2; exit 2; }
    [[ "$VARIATION_TYPE" =~ ^(subtle|strong)$ ]] || { echo "ERROR: --variation-type must be subtle or strong" >&2; exit 2; }
    [[ "$SPEED" =~ ^(fast|turbo)$ ]] || { echo "ERROR: --speed must be fast or turbo for variation" >&2; exit 2; }
    ;;
  remix)
    [[ -n "$TASK_ID" ]] || { echo "ERROR: --task-id is required for remix" >&2; exit 2; }
    [[ -n "$PROMPT" ]] || { echo "ERROR: --prompt is required for remix" >&2; exit 2; }
    [[ "$MODE" =~ ^(subtle|strong)$ ]] || { echo "ERROR: --mode must be subtle or strong" >&2; exit 2; }
    [[ "$SPEED" =~ ^(fast|turbo)$ ]] || { echo "ERROR: --speed must be fast or turbo for remix" >&2; exit 2; }
    ;;
  retexture)
    [[ -n "$IMAGE_URL" ]] || { echo "ERROR: --image-url is required for retexture" >&2; exit 2; }
    [[ -n "$PROMPT" ]] || { echo "ERROR: --prompt is required for retexture" >&2; exit 2; }
    [[ "$SPEED" =~ ^(fast|turbo)$ ]] || { echo "ERROR: --speed must be fast or turbo for retexture" >&2; exit 2; }
    ;;
  remove-bg)
    [[ -n "$IMAGE_URL" ]] || { echo "ERROR: --image-url is required for remove-bg" >&2; exit 2; }
    if [[ -n "$PROMPT" ]]; then
      echo "ERROR: remove-bg does not accept prompt" >&2
      exit 2
    fi
    ;;
esac

PY_ARGS=(
  "$OPERATION"
  "$PROMPT"
  "$TASK_ID"
  "$IMAGE_NUMBER"
  "$VARIATION_TYPE"
  "$MODE"
  "$SPEED"
  "$QUALITY"
  "$IMAGE_URL"
  "$CALLBACK_URL"
)

PAYLOAD="$(python3 - "${PY_ARGS[@]}" <<'PY'
import json
import sys

operation, prompt, task_id, image_number, variation_type, mode, speed, quality, image_url, callback_url = sys.argv[1:]

model_by_operation = {
    "generate": "mj-v8.1",
    "variation": "mj-v8.1-variation",
    "remix": "mj-v8.1-remix",
    "retexture": "mj-v8.1-retexture",
    "remove-bg": "mj-v8.1-remove-bg",
}

payload = {"model": model_by_operation[operation]}

if operation == "generate":
    payload["prompt"] = prompt
    payload["quality"] = quality
    payload["model_params"] = {"speed": speed}
elif operation == "variation":
    payload["model_params"] = {
        "task_id": task_id,
        "image_number": int(image_number),
        "type": variation_type,
    }
    if prompt:
        payload["prompt"] = prompt
        payload["model_params"]["speed"] = speed
elif operation == "remix":
    payload["prompt"] = prompt
    payload["model_params"] = {
        "task_id": task_id,
        "image_number": int(image_number),
        "mode": mode,
        "speed": speed,
    }
elif operation == "retexture":
    payload["prompt"] = prompt
    payload["image_urls"] = [image_url]
    payload["model_params"] = {"speed": speed}
elif operation == "remove-bg":
    payload["image_urls"] = [image_url]

if callback_url:
    payload["callback_url"] = callback_url

print(json.dumps(payload, ensure_ascii=False, indent=2))
PY
)"

if [[ "$DRY_RUN" == "1" ]]; then
  printf '%s\n' "$PAYLOAD"
  exit 0
fi

if [[ -z "${EVOLINK_API_KEY:-}" ]]; then
  echo "ERROR: EVOLINK_API_KEY is not set" >&2
  exit 2
fi

CREATE_RESPONSE="$(curl --silent --show-error --fail-with-body \
  --request POST \
  --url "${API_BASE}/v1/images/generations" \
  --header "Authorization: Bearer ${EVOLINK_API_KEY}" \
  --header "Content-Type: application/json" \
  --header "X-EvoLink-Source: agent" \
  --header "X-EvoLink-Skill: midjourney-v8-1" \
  --header "X-EvoLink-Package: evolink-midjourney" \
  --header "X-EvoLink-Campaign: midjourney-v8-1" \
  --header "X-EvoLink-Touchpoint: skill-runtime" \
  --data "$PAYLOAD")" || {
    echo "ERROR: create request failed" >&2
    exit 1
  }

TASK_ID="$(python3 -c '
import json, sys
data = json.loads(sys.argv[1])
print(data.get("id") or data.get("task_id") or "")
' "$CREATE_RESPONSE")"

if [[ -z "$TASK_ID" ]]; then
  echo "ERROR: create response did not include id" >&2
  printf '%s\n' "$CREATE_RESPONSE" >&2
  exit 1
fi

echo "TASK_SUBMITTED: task_id=${TASK_ID}"

for ((i=1; i<=MAX_POLLS; i++)); do
  TASK_RESPONSE="$(curl --silent --show-error --fail-with-body \
    --request GET \
    --url "${API_BASE}/v1/tasks/${TASK_ID}" \
    --header "Authorization: Bearer ${EVOLINK_API_KEY}")" || {
      echo "ERROR: task query failed" >&2
      exit 1
    }

  STATUS="$(python3 -c '
import json, sys
data = json.loads(sys.argv[1])
print(data.get("status", "unknown"))
' "$TASK_RESPONSE")"
  PROGRESS="$(python3 -c '
import json, sys
data = json.loads(sys.argv[1])
print(data.get("progress", ""))
' "$TASK_RESPONSE")"

  if [[ "$STATUS" == "completed" ]]; then
    python3 -c '
import json, sys
data = json.loads(sys.argv[1])
urls = []
for key in ("results", "result_urls", "image_urls", "urls"):
    value = data.get(key)
    if isinstance(value, list):
        urls.extend(str(item) for item in value if isinstance(item, str))
for key in ("result", "output"):
    value = data.get(key)
    if isinstance(value, dict):
        for nested_key in ("results", "urls", "image_urls"):
            nested = value.get(nested_key)
            if isinstance(nested, list):
                urls.extend(str(item) for item in nested if isinstance(item, str))
for item in data.get("result_data", []) or []:
    if isinstance(item, dict):
        for key in ("image_url", "url"):
            if item.get(key):
                urls.append(str(item[key]))
for url in dict.fromkeys(urls):
    print(f"IMAGE_URL={url}")
print(json.dumps(data, ensure_ascii=False, indent=2))
' "$TASK_RESPONSE"
    echo "TASK_COMPLETED: task_id=${TASK_ID}"
    exit 0
  fi

  if [[ "$STATUS" == "failed" || "$STATUS" == "cancelled" ]]; then
    echo "ERROR: task ended with status=${STATUS}" >&2
    printf '%s\n' "$TASK_RESPONSE" >&2
    exit 1
  fi

  echo "STATUS_UPDATE: status=${STATUS} progress=${PROGRESS}"
  sleep "$POLL_INTERVAL"
done

echo "POLL_TIMEOUT: task_id=${TASK_ID}" >&2
exit 1
