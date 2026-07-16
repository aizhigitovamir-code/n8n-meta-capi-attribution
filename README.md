# n8n · Payments → CRM → Meta CAPI Attribution Bridge

Stop losing conversions to broken tracking. This n8n workflow takes a **payment webhook**, matches the customer to a CRM contact by **email OR phone**, books the revenue, and fires a **deduplicated Meta Conversions API (CAPI) Purchase** event — so Meta optimises on money that actually banked, not pixel guesses. Unmatched payments drop into a **review queue** instead of vanishing.

Part of the [n8n Automation Suite](https://github.com/aizhigitovamir-code/n8n-automation-suite).

## Why CAPI + dedup
iOS and ad-blockers eat browser-pixel conversions. Server-side CAPI recovers them — but if the pixel *and* CAPI both fire, you double-count. This bridge sends CAPI with a shared `event_id` so Meta dedupes against the pixel, and it matches revenue to a real contact first, so you only ever report banked money.

## Run
```bash
n8n import:workflow --input=workflow.json
PORT=5678 ./test.sh          # live end-to-end proof, PASS/FAIL per assertion
```
Demo-mode runnable with zero credentials (local sink); flips to live with env vars — Meta Graph/CAPI, your CRM (e.g. GoHighLevel), and Stripe/Square.

## Honest scope
Built and tested in demo mode. The attribution pattern here is the same one running in production for a real client. Truth over shine.

MIT — see [LICENSE](LICENSE).
