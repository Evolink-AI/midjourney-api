#!/usr/bin/env bash

curl --request POST \
  --url https://api.evolink.ai/v1/images/generations \
  --header "Authorization: Bearer ${EVOLINK_API_KEY}" \
  --header 'Content-Type: application/json' \
  --header 'X-EvoLink-Source: github' \
  --header 'X-EvoLink-Skill: midjourney-v8-1' \
  --header 'X-EvoLink-Package: evolink-midjourney' \
  --header 'X-EvoLink-Campaign: midjourney-v8-1' \
  --header 'X-EvoLink-Touchpoint: curl-v8-1-generation' \
  --data '{
    "model": "mj-v8.1",
    "prompt": "A cinematic shot of a Maine Coon cat on a neon-lit balcony --ar 16:9 --s 500",
    "quality": "standard",
    "model_params": {
      "speed": "fast"
    }
  }'
