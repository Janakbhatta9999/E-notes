# AI Tutor — Provider & Configuration

## Provider
- Experiential Labs (api.experientiallabs.ai)
- Model: gpt-6-luna
- Endpoint: https://api.experientiallabs.ai/v1/chat/completions

## Configuration
- `EXPLABS_API_KEY` (server-only) — required
- `NEXT_PUBLIC_ENABLE_AI_TUTOR` — feature flag (default off)
- `AI_TUTOR_DAILY_LIMIT` — daily request cap (default 100)

## Limits
- 20 requests per IP per hour
- 100 requests per day (configurable)
- 30s timeout per request
- Max 8 messages, 1200 chars each

## Costs
- Verify pricing at Experiential Labs dashboard before enabling public access.
- Feature remains behind flag until pricing/quota confirmed.

## Security
- API key never exposed to frontend.
- Responses use published notes only as context.