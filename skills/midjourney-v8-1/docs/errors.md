# Midjourney API Error Handling

| Error | Likely Cause | Fix |
|---|---|---|
| `401 Unauthorized` | Missing or invalid `EVOLINK_API_KEY` | Create or select a key at `https://evolink.ai/dashboard/keys?utm_source=github&utm_medium=readme&utm_campaign=midjourney-v8-1`, then set `export EVOLINK_API_KEY="..."` |
| `402 Payment Required` | Account has no available credits | Open `https://evolink.ai/dashboard/keys?utm_source=github&utm_medium=readme&utm_campaign=midjourney-v8-1`, check credits or billing, then retry after the account is ready |
| `400 Bad Request` | Invalid model, prompt parameter, speed mode, task ID, image number, or mask payload | Check the workflow docs and request fields |
| `404 Not Found` | Unknown task ID | Store the task ID returned by the create request |
| `429 Too Many Requests` | Rate limit or concurrency pressure | Retry with backoff or reduce concurrent tasks |
| `failed` task status | Provider-side generation failure, moderation filtering, or invalid input | Read `error.code` and `error.message`, then retry with corrected input |

Recommended client behavior:

- Check HTTP status before treating a response as successful.
- Print the API error body during development.
- Stop polling on `completed` or `failed`.
- Add a timeout to avoid infinite polling.
