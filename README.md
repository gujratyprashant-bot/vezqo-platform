# VEZQO Platform

Fresh rebuild using Next.js App Router and TypeScript. No legacy application runtime is included.

## Local development

1. Install Node.js 20.9+.
2. Run `npm install`.
3. Copy `.env.example` to `.env.local` after services are configured.
4. Run `npm run dev`.

## Cloudflare Workers

This project uses the OpenNext Cloudflare adapter.

- Build: `npx opennextjs-cloudflare build`
- Deploy: `npx opennextjs-cloudflare deploy`
- Local Workers preview: `npm run preview`

## Revenue model

The complete VEZQO revenue strategy, product requirements, implementation dependencies, rollout order and launch safeguards are documented in [docs/revenue-model.md](docs/revenue-model.md).

The document distinguishes planned revenue streams from functionality that is already implemented. Do not treat planned streams as live products until their backend, billing, disclosures and operational controls are complete.

## Planned integrations

- A new Supabase project for authentication and database
- Server-side Cashfree integration

Never commit production credentials. Configure secrets in Cloudflare Workers secrets/environment variables.
