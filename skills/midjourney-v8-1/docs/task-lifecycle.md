# Midjourney V8.1 Task Lifecycle

Midjourney V8.1 workflows are asynchronous. A create request starts a server-side task. Clients must keep the task id and poll or receive a callback until the task reaches a terminal state.

## States

| State | Meaning | Client action |
|---|---|---|
| `pending` | Task accepted and queued | Store the task id and continue polling |
| `running` | Task is being processed | Continue polling or wait for callback |
| `completed` | Final result is ready | Read result URLs and save assets before expiry |
| `failed` | Task could not complete | Read `error.code` and `error.message`; do not blindly resubmit |
| `cancelled` | Task was cancelled | Treat as terminal and decide whether a new task is appropriate |

## Polling Flow

1. `POST /v1/images/generations`.
2. Store `id` from the create response.
3. Poll `GET /v1/tasks/{task_id}` with a timeout.
4. Stop on `completed`, `failed`, or `cancelled`.
5. Save final image URLs before they expire.

The included script uses `EVOLINK_MIDJOURNEY_MAX_POLLS` and `EVOLINK_MIDJOURNEY_POLL_INTERVAL` for polling control.

## Callback Flow

For production systems, pass an HTTPS `callback_url` in the create request. Continue storing the task id locally so callback handling and manual polling can reconcile the same task.

Callback requirements:

- HTTPS only.
- No private IP callback URLs.
- 10 second callback timeout.
- Up to 3 callback retries.

## Retry And Timeout Guidance

- Retry network errors with backoff.
- Do not retry a create request after the local script prints `TASK_SUBMITTED`; query that task instead.
- If polling times out, keep the task id and query again later.
- Treat `failed` as terminal until the payload or prompt is corrected.

## Asset Persistence

Generated image URLs are temporary. Official V8.1 generation docs state generated links are valid for 30 days. Save production assets to your own storage before expiry.
