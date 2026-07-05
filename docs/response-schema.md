# Midjourney API Response Schema

## Create Task Response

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

## Completed Task Response

```json
{
  "id": "task-unified-xxx",
  "status": "completed",
  "progress": 100,
  "model": "mj-v8.1",
  "results": [
    "https://media.evolink.ai/..."
  ]
}
```

A Midjourney V8.1 fast or turbo generation request targets four images, but moderation may reduce the number of returned outputs. Draft mode returns lightweight sketch images and is intended for exploration.

## Failed Task Response

```json
{
  "id": "task-unified-xxx",
  "status": "failed",
  "error": {
    "code": "invalid_request",
    "message": "Explain what went wrong."
  }
}
```

Generated image URLs are temporary. Save completed results promptly.
