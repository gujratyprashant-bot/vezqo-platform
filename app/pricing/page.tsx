"use server";

import Link from "next/link";
import Logo from "@/app/components/logo";
import { createClient } from "@/lib/supabase/server";

export const revalidate = 60;

type PackageRow = {
  id: string;
  code: string;
  name: string;
  responses: number;
  price_paise: number;
  currency: "INR" | "USD";
};

const descriptions: Record<string, string> = {
  quick: "A focused first signal for an early-stage idea.",
  viral: "A larger audience to see how interest holds up.",
  brand: "Broader feedback for more confident decisions.",
  pro_report: "A substantial response pool for deeper validation.",
};

function formatPrice(pricePaise: number, currency: "INR" | "USD") {
  return new Intl.NumberFormat("en-IN", {
    style: "currency",
    currency,
    maximumFractionDigits: 0,
  }).format(pricePaise / 100);
}

export default async function PricingPage() {
  const supabase = await createClient();
  const { data, error } = await supabase
    .from("packages")
    .select("id,code,name,responses,price_paise,currency")
    .eq("active", true)
    .order("sort", { ascending: true });

  const packages = (data ?? []) as PackageRow[];

  return (
    <main className="vz-shell vz-pricing-page">
      <div className="vz-topline">
        <span>IDEAS IN. REAL SIGNAL OUT.</span>
        <span>VEZQO / SIMPLE, ONE-TIME PACKAGES <b>●</b></span>
      </div>
      <header className="vz-nav">
        <Logo />
        <nav className="vz-navlinks" aria-label="Main navigation">
          <Link href="/">HOME</Link>
          <Link href="/#how-it-works">HOW IT WORKS</Link>
          <Link href="/leaderboard">LEADERBOARD</Link>
          <Link href="/partner">PARTNERS</Link>
        </nav>
        <div className="vz-nav-actions">
          <Link className="vz-login" href="/login">LOG IN</Link>
          <Link className="vz-nav-cta" href="/signup">LAUNCH AN IDEA <span>↗</span></Link>
        </div>
      </header>

      <section className="vz-pricing-hero">
        <div className="vz-kicker"><i /> CLEAR PRICING / NO SUBSCRIPTION REQUIRED</div>
        <h1>PAY FOR THE<br /><em>RESPONSES.</em></h1>
        <p>Choose the response volume that fits your question. Every package is a one-time purchase; you can review the options before starting checkout.</p>
        <div className="vz-pricing-proof">
          <span>01 / ONE-TIME PACKAGES</span>
          <span>02 / SECURE CASHFREE CHECKOUT</span>
          <span>03 / INR PRICING</span>
        </div>
      </section>

      <section className="vz-pricing-content">
        <div className="vz-section-label">
          <span>01 / CHOOSE YOUR RESPONSE VOLUME</span>
          <span>TRANSPARENT. UPFRONT. SIMPLE.</span>
        </div>
        {error ? (
          <div className="vz-pricing-empty" role="status">
            <h2>Pricing is temporarily unavailable.</h2>
            <p>Please try again shortly or return to your workspace later.</p>
            <Link href="/signup">CREATE YOUR ACCOUNT ↗</Link>
          </div>
        ) : packages.length === 0 ? (
          <div className="vz-pricing-empty" role="status">
            <h2>No packages are currently available.</h2>
            <p>Please check back soon.</p>
            <Link href="/signup">CREATE YOUR ACCOUNT ↗</Link>
          </div>
        ) : (
          <div className="vz-pricing-grid">
            {packages.map((pack, index) => (
              <article className="vz-pricing-card" key={pack.id}>
                <div className="vz-pricing-card-top">
                  <span>PACKAGE / {String(index + 1).padStart(2, "0")}</span>
                  <span>{pack.code.replaceAll("_", " ").toUpperCase()}</span>
                </div>
                <h2>{pack.name}</h2>
                <p className="vz-pricing-description">{descriptions[pack.code] ?? "A response package for your next idea test."}</p>
                <div className="vz-pricing-volume">
                  <strong>{pack.responses.toLocaleString("en-IN")}</strong>
                  <span>RESPONSES</span>
                </div>
                <div className="vz-pricing-price">{formatPrice(pack.price_paise, pack.currency)}</div>
                <p className="vz-pricing-once">ONE-TIME PAYMENT</p>
                <Link className="vz-pricing-cta" href="/signup">GET STARTED <span>↗</span></Link>
              </article>
            ))}
          </div>
        )}
        <p className="vz-pricing-note">Checkout is available after you create an account and save a valid mobile number. No payment is taken on this page.</p>
      </section>

      <section className="vz-pricing-bottom">
        <span>THE NEXT MOVE STARTS WITH A QUESTION.</span>
        <h2>TEST THE IDEA.<br /><em>NOT YOUR LUCK.</em></h2>
        <Link className="vz-button" href="/signup">START YOUR FIRST TEST <span>↗</span></Link>
      </section>

      <footer className="vz-footer">
        <div className="vz-footer-brand"><Logo /><p>Ideas. Votes. Impact.</p></div>
        <nav>
          <Link href="/">HOME</Link>
          <Link href="/pricing">PRICING</Link>
          <Link href="/leaderboard">LEADERBOARD</Link>
          <Link href="/partner">PARTNERS</Link>
          <Link href="/login">LOG IN</Link>
          <Link href="/signup">SIGN UP</Link>
        </nav>
        <div className="vz-footer-bottom">
          <span>© {new Date().getFullYear()} VEZQO. ALL RIGHTS RESERVED.</span>
          <span>BUILT FOR IDEAS THAT DESERVE A REAL ANSWER.</span>
        </div>
      </footer>
    </main>
  );
}
