# Voice ordering/booking platform — starter scaffold

This is a minimal, runnable skeleton of the architecture from the design doc.
It's meant to be a starting point for real implementation, not a finished
system — most functions are stubs with TODOs marking exactly what needs a
real API call.

## What's here

```
prisma/schema.prisma          Data model: Tenant, CatalogItem, CatalogOverlay,
                               BusinessFaq, AgentConfig, CallLog, Transaction
src/adapters/
  pos-adapter.interface.ts    The common contract every backend integration
                               implements (getCatalog, checkAvailability,
                               createOrder)
  toast-adapter.ts            Stub implementation for Toast — TODOs mark
                               where real Toast API calls go
  adapter-registry.ts         Resolves the right adapter per tenant; this is
                               how adding a new POS never touches agent logic
src/telephony/
  inbound-call-webhook.ts     Entry point for an inbound call: resolves
                               tenant by dialed number, logs the call,
                               hands off to the conversation engine
```

## What's intentionally NOT here yet

- The actual STT → LLM → TTS conversation loop (`startConversationSession`
  is a stub). This is where Claude's API gets called with the tenant's
  catalog + overlay + FAQ data as context, and where function-calling out
  to the adapter registry happens.
- Real Toast/Clover/Square API calls — the adapter interface and one stub
  are here so the pattern is clear; each real integration is a scoped,
  separate piece of work.
- The onboarding/admin web app (the screens prototyped so far as HTML —
  menu overlay editor, dashboard, call review) aren't wired to this backend
  yet. They're static prototypes proving the UX; connecting them to real
  data means building the API routes this scaffold implies (e.g.
  `GET /api/tenants/:id/catalog`, `PATCH /api/catalog-items/:id/overlay`).
- Auth, encryption of backend credentials, and multi-tenant request scoping
  middleware — required before this touches real data.

## Getting it running locally

```bash
npm install
# set DATABASE_URL in a .env file (any Postgres instance)
npm run prisma:migrate
npm run typecheck
```

## Suggested next slice of work

1. Build one real adapter end-to-end (recommend Toast or Square first —
   both have modern OAuth + well-documented REST APIs) so the
   getCatalog → checkAvailability → createOrder path is proven against a
   real sandbox account.
2. Build the conversation session handler with a text-only stub first
   (skip STT/TTS) — prove the agent can hold a menu-aware conversation
   using Claude's API before adding real-time voice.
3. Wire the menu overlay editor prototype to real
   `GET/PATCH /api/catalog-items` routes backed by this schema.
