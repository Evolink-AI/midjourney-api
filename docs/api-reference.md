# Midjourney V8.1 API Reference

Base URL:

```text
https://api.evolink.ai
```

Authentication:

```text
Authorization: Bearer ${EVOLINK_API_KEY}
```

## Create Image Task

```text
POST /v1/images/generations
```

Required headers:

```text
Authorization: Bearer ${EVOLINK_API_KEY}
Content-Type: application/json
X-EvoLink-Source: agent
X-EvoLink-Skill: midjourney-v8-1
X-EvoLink-Package: evolink-midjourney
X-EvoLink-Campaign: midjourney-v8-1
X-EvoLink-Touchpoint: skill-runtime
```

Low-credit starter request:

```json
{
  "model": "mj-v8.1",
  "prompt": "A small red circle centered on a white background --ar 1:1",
  "quality": "standard",
  "model_params": {
    "speed": "fast"
  }
}
```

Create response:

```json
{
  "id": "task-unified-xxx",
  "object": "image.generation.task",
  "model": "mj-v8.1",
  "status": "pending",
  "progress": 0,
  "type": "image"
}
```

## Query Task

```text
GET /v1/tasks/{task_id}
```

Use the task id from the create response. Poll until `status` is `completed` or `failed`.

## V8.1 Model Variants Covered

| Workflow | Model id | Required inputs | Unsupported or restricted parameters |
|---|---|---|---|
| Image generation | `mj-v8.1` | `prompt` | `quality: "hd"` cannot be combined with `speed: "draft"` |
| Variation | `mj-v8.1-variation` | completed `task_id` | image number must be `0..3`; speed is `fast` or `turbo` |
| Remix | `mj-v8.1-remix` | completed `task_id`, `prompt` | speed is `fast` or `turbo` |
| Retexture | `mj-v8.1-retexture` | `image_urls`, `prompt` | speed is `fast` or `turbo` |
| Upload Paint | `mj-v8.1-upload-paint` | source image, mask, canvas placement fields | use the workflow doc for placement schema |
| Canvas Edit | `mj-v8.1-edit` | completed task image and canvas placement fields | use the workflow doc for placement schema |
| Remove Background | `mj-v8.1-remove-bg` | one `image_urls` entry | no prompt, speed, or quality fields |

## Callback

Add `callback_url` to the create request when you want EvoLink to notify your service on task completion.

Rules:

- callback URL must use HTTPS.
- private IP callback URLs are not valid.
- callback timeout is 10 seconds.
- EvoLink retries failed callbacks up to 3 times.

See [callbacks.md](./callbacks.md) for payload notes.
