#!/usr/bin/env bash
# ─────────────────────────────────────────────────────────────────────────────
# 03 · Payments → CRM → Meta CAPI — Revenue Attribution Bridge — smoke tests
# Import the workflow, ACTIVATE it (exposes the production webhook), then run me.
# Zero env vars required. Override the host with N8N_BASE_URL if needed.
# ─────────────────────────────────────────────────────────────────────────────
set -u

BASE="${N8N_BASE_URL:-http://127.0.0.1:5678}"
HOOK="$BASE/webhook/payment-webhook"
pp() { python3 -m json.tool 2>/dev/null || cat; }

echo "POST -> $HOOK"
echo

# (a) EMAIL MATCH — $3,795, mixed-case email matches Sarah Jennings (ct_1001)
echo "════ (a) EMAIL MATCH · \$3,795 · Sarah Jennings ════"
echo "expect: matched=true, match_method=email, revenue_booked=3795"
curl -sS -X POST "$HOOK" -H 'Content-Type: application/json' -d '{
  "type":"payment.created",
  "data":{"object":{"payment":{
    "id":"sqpmt_A3795",
    "amount_money":{"amount":379500,"currency":"USD"},
    "buyer_email_address":"Sarah.Jennings@gmail.com",
    "buyer_phone_number":"",
    "note":"6-week board & train program",
    "created_at":"2026-07-16T14:03:00Z"
  }}}
}' | pp
echo; echo

# (b) THE MONEY TEST — $450, NO email, phone-only matches Tyler Brooks (ct_1005)
echo "════ (b) the-79-percent-test · \$450 · NO email · phone-only → Tyler Brooks ════"
echo "expect: matched=true, match_method=phone  (email-only would have MISSED this)"
curl -sS -X POST "$HOOK" -H 'Content-Type: application/json' -d '{
  "type":"payment.created",
  "data":{"object":{"payment":{
    "id":"sqpmt_B0450",
    "amount_money":{"amount":45000,"currency":"USD"},
    "buyer_email_address":"",
    "buyer_phone_number":"+1 (718) 555-0133",
    "note":"Puppy starter package",
    "created_at":"2026-07-16T15:20:00Z"
  }}}
}' | pp
echo; echo

# (c) UNMATCHED — $120, unknown email + phone → review queue
echo "════ (c) UNMATCHED · \$120 · unknown buyer → review queue ════"
echo "expect: matched=false, action=queued for manual match"
curl -sS -X POST "$HOOK" -H 'Content-Type: application/json' -d '{
  "type":"payment.created",
  "data":{"object":{"payment":{
    "id":"sqpmt_C0120",
    "amount_money":{"amount":12000,"currency":"USD"},
    "buyer_email_address":"walkin@example.com",
    "buyer_phone_number":"+1 (206) 555-9999",
    "note":"Single session — walk-in",
    "created_at":"2026-07-16T16:45:00Z"
  }}}
}' | pp
echo; echo
