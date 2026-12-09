# VEZQO Revenue Model

This is the canonical revenue model for VEZQO. It is a product and implementation plan, not a statement that every stream is currently live.

## Revenue streams

### Creator revenue
1. Paid idea testing packages — existing package model: Quick (100 responses / ₹199), Viral (500 / ₹499), Brand (2,000 / ₹999), Pro Report (5,000 / ₹2,999). Confirm live package configuration before advertising these prices.
2. Premium insight reports — paid deeper analysis of response quality, audience segments, objections and next-step recommendations.
3. Featured ideas — clearly labelled paid visibility; paid placement must never influence organic leaderboard rankings.
4. Creator subscriptions — monthly/annual plans with defined test credits, report access and workspace features.
5. Extra responses — one-time top-ups after included response quota is used.

### Business and brand revenue
6. Business research plans — structured product, concept and campaign validation.
7. Brand campaigns — sponsored research and product tests with clear sponsor disclosure.
8. Sponsored challenges — brand-funded challenges with disclosed sponsorship and transparent voting rules.
9. Enterprise plans — negotiated volume, team access, reporting and support.
10. White-label licensing — license VEZQO's testing workflow to an organization under a separately agreed scope.

### Platform and partner revenue
11. API access — metered or tiered access for approved integrations, with authentication, rate limits and usage billing.
12. Affiliate commissions — disclosed partner links and tracked referrals. Affiliate relationships must not affect vote outcomes or organic rankings.

### Advertising revenue
13. Google AdSense — only after publisher/site approval and required privacy/consent disclosures.
14. Direct brand advertising — negotiated display placements with frequency limits and clear ad labels.
15. Sponsored ideas and featured category placements — visibly labelled as sponsored; separate from organic ranking.
16. Native advertising — clearly labelled paid content, visually distinguishable from user submissions.
17. Newsletter sponsorships — only after an opt-in newsletter and unsubscribe/compliance flow exist.
18. Video advertising — only in appropriate placements, with user experience and consent considered.

## Product principles
- Basic voting remains free; do not charge voters to cast ordinary votes.
- Never sell votes, manipulate WANT IT / KILL IT results, or let payment change organic ranking.
- Clearly label every paid placement, sponsorship and affiliate link.
- Do not display ads on sensitive account, authentication, checkout or payment screens.
- Keep advertiser and sponsor access separate from private creator data.
- Do not sell personal data or expose individual voter identities to advertisers.
- Keep payment credentials and provider secrets server-side.
- Refunds, taxes, invoices, privacy disclosures and advertising policies must be addressed before public commercial launch.

## Implementation status and dependencies

| Stream | Product work required | External dependency |
|---|---|---|
| Paid idea testing | Package catalogue, order creation, payment verification, activation and refunds | Cashfree production activation and verified configuration |
| Premium reports | Report generation, entitlement checks and checkout | Report quality/compute budget |
| Featured ideas | Sponsored placement inventory, duration, billing and disclosure | Moderation and ad policy |
| Subscriptions | Plans, recurring billing, entitlement and cancellation lifecycle | Payment provider recurring-payment support |
| Extra responses | Quota ledger, top-up checkout and atomic quota updates | Payment provider |
| Business research / brand campaigns | Lead intake, campaign workflow, sponsor disclosure and reporting | Business contracts and operations |
| Sponsored challenges / categories | Campaign setup, moderation, placement rules and reporting | Sponsor agreements |
| Enterprise | Team roles, organization billing, access controls and support | Contract and invoicing process |
| White-label | Tenant isolation, branding configuration, service-level controls | Contract, support and deployment model |
| API | API keys, scopes, rate limits, usage metering and billing | Security review and API terms |
| Affiliate | Partner disclosure, click/conversion tracking and payout reconciliation | Affiliate network approval |
| AdSense | Ad slots, consent/privacy handling and policy review | Google publisher approval |
| Direct/native/video/newsletter ads | Ad inventory, campaign management, labelling and measurement | Advertiser relationships and consent/compliance |

## Rollout order
1. Stabilize paid testing checkout and package activation.
2. Add premium reports, response top-ups and featured placement with strict entitlements.
3. Add creator subscriptions only after recurring billing and cancellation are tested.
4. Build business research and sponsored campaign workflows.
5. Add enterprise, white-label and API after access controls and metering are ready.
6. Add affiliate and advertising only after disclosures, privacy/consent and measurement are implemented.

## Safety and launch gates
No production billing, ad account connection, AdSense application, recurring charge, sponsor commitment, legal acceptance or public campaign activation should be performed without the owner's explicit approval. External account credentials must never be committed to the repository.
