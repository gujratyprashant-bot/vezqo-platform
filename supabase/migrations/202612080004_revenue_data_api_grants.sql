-- Explicit Data API privileges for revenue tables (RLS policies remain the row-level boundary).
grant select on public.creator_subscriptions,
  public.featured_placements,
  public.business_campaigns,
  public.affiliate_conversions,
  public.vezqo_api_keys,
  public.advertiser_campaigns,
  public.creator_entitlements,
  public.response_quota_ledger,
  public.api_usage_events
to authenticated;

grant all on public.creator_subscriptions,
  public.featured_placements,
  public.business_campaigns,
  public.affiliate_conversions,
  public.vezqo_api_keys,
  public.advertiser_campaigns,
  public.creator_entitlements,
  public.response_quota_ledger,
  public.api_usage_events
to service_role;

-- These operational event tables are intentionally service-only.
revoke all on public.votes, public.affiliate_clicks, public.webhook_events from anon, authenticated;
