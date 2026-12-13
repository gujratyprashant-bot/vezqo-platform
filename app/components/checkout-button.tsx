"use client";

import { useEffect, useRef, useState } from "react";
import { createPortal } from "react-dom";

type CashfreeResult = {
  error?: { message?: string };
  redirect?: boolean;
  paymentDetails?: { paymentMessage?: string };
};

type CashfreeCheckout = (options: {
  paymentSessionId: string;
  redirectTarget: HTMLElement;
  appearance?: { width?: string; height?: string };
}) => Promise<CashfreeResult>;

declare global {
  interface Window {
    Cashfree?: (options: { mode: "sandbox" | "production" }) => {
      checkout: CashfreeCheckout;
    };
  }
}

type Props = {
  testId: string;
  packageCode: string;
  packageName: string;
  pricePaise: number;
};

type CheckoutSession = {
  orderId: string;
  paymentSessionId: string;
  environment: "production" | "sandbox";
};

function loadCashfree(): Promise<void> {
  if (window.Cashfree) return Promise.resolve();
  return new Promise((resolve, reject) => {
    const existing = document.querySelector<HTMLScriptElement>('script[data-cashfree-sdk="true"]');
    const script = existing ?? document.createElement("script");
    const onReady = () => window.Cashfree ? resolve() : reject(new Error("Cashfree checkout could not load."));
    script.addEventListener("load", onReady, { once: true });
    script.addEventListener("error", () => reject(new Error("Secure checkout could not load. Check your connection and retry.")), { once: true });
    if (!existing) {
      script.src = "https://sdk.cashfree.com/js/v3/cashfree.js";
      script.async = true;
      script.dataset.cashfreeSdk = "true";
      document.head.appendChild(script);
    }
  });
}

export default function CheckoutButton({ testId, packageCode, packageName, pricePaise }: Props) {
  const [busy, setBusy] = useState(false);
  const [portalReady, setPortalReady] = useState(false);

  useEffect(() => { setPortalReady(true); }, []);
  const [message, setMessage] = useState("");
  const [session, setSession] = useState<CheckoutSession | null>(null);
  const [frameError, setFrameError] = useState("");
  const checkoutHostRef = useRef<HTMLDivElement>(null);
  const startedSessionRef = useRef<string | null>(null);

  const formattedPrice = (pricePaise / 100).toLocaleString("en-IN", {
    style: "currency",
    currency: "INR",
    maximumFractionDigits: 0,
  });

  useEffect(() => {
    if (!session || !checkoutHostRef.current || !window.Cashfree) return;
    if (startedSessionRef.current === session.paymentSessionId) return;
    startedSessionRef.current = session.paymentSessionId;

    let active = true;
    const cashfree = window.Cashfree({
      mode: session.environment === "production" ? "production" : "sandbox",
    });

    cashfree.checkout({
      paymentSessionId: session.paymentSessionId,
      redirectTarget: checkoutHostRef.current,
      appearance: { width: "100%", height: "640px" },
    }).then((result) => {
      if (!active) return;
      if (result?.paymentDetails || result?.redirect) {
        window.location.assign(`/payment/return?order_id=${encodeURIComponent(session.orderId)}`);
        return;
      }
      if (result?.error) {
        setFrameError(result.error.message || "Payment could not be completed. Please try again.");
        setBusy(false);
      }
    }).catch(() => {
      if (!active) return;
      setFrameError("Secure payment window could not be opened. Please close this panel and retry.");
      setBusy(false);
    });

    return () => { active = false; };
  }, [session]);

  async function beginCheckout() {
    if (busy) return;
    setBusy(true);
    setMessage("");
    setFrameError("");
    try {
      await loadCashfree();
      const response = await fetch("/api/payments/create-order", {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({ testId, packageCode }),
      });
      const result = await response.json().catch(() => null);
      if (!response.ok) {
        const details = [
          result?.providerStatus ? `HTTP ${result.providerStatus}` : "",
          result?.providerCode ?? "",
          result?.providerMessage ?? "",
          result?.environment ? `Environment: ${result.environment}` : "",
          result?.requestId ? `Request: ${result.requestId}` : "",
        ].filter(Boolean).join(" · ");
        throw new Error([result?.error ?? "Unable to start checkout.", details].filter(Boolean).join(" "));
      }
      if (!result?.paymentSessionId || !result?.orderId) {
        throw new Error("Cashfree did not return a valid payment session. Please retry.");
      }
      setSession({
        orderId: result.orderId,
        paymentSessionId: result.paymentSessionId,
        environment: result.environment === "production" ? "production" : "sandbox",
      });
    } catch (error) {
      setMessage(error instanceof Error ? error.message : "Checkout could not be opened.");
      setBusy(false);
    }
  }

  function closeCheckout() {
    setSession(null);
    setBusy(false);
    setFrameError("");
    startedSessionRef.current = null;
  }

  return (
    <>
      <div className="vz-checkout-option">
        <div>
          <strong>{packageName}</strong>
          <span>{formattedPrice}</span>
        </div>
        <button type="button" onClick={beginCheckout} disabled={busy}>
          {busy ? "PREPARING SECURE CHECKOUT…" : "CHOOSE PACKAGE ↗"}
        </button>
        {message && <p role="alert">{message}</p>}
      </div>

      {session && portalReady && createPortal((
        <div className="vz-pay-overlay" role="dialog" aria-modal="true" aria-label="VEZQO secure checkout">
          <button className="vz-pay-backdrop" type="button" aria-label="Close checkout" onClick={closeCheckout} />
          <section className="vz-pay-window">
            <header className="vz-pay-header">
              <a className="vz-pay-brand" href="/" aria-label="VEZQO home">
                <span className="vz-pay-brand-mark">V</span>
                <span>VEZQO<span>.</span></span>
              </a>
              <div className="vz-pay-secure"><i /> SECURE CHECKOUT <b>·</b> CASHFREE</div>
              <button className="vz-pay-close" type="button" onClick={closeCheckout} aria-label="Close checkout">×</button>
            </header>

            <div className="vz-pay-content">
              <aside className="vz-pay-summary">
                <span className="vz-pay-kicker">YOUR NEXT MOVE / CHECKOUT</span>
                <h2>Make your<br /><em>signal count.</em></h2>
                <p>Put your idea in front of real people. Get the responses you need to make a clearer decision.</p>
                <div className="vz-pay-order">
                  <span>SELECTED PACKAGE</span>
                  <strong>{packageName}</strong>
                  <small>VEZQO audience responses</small>
                  <div className="vz-pay-rule" />
                  <div className="vz-pay-total"><span>TOTAL</span><strong>{formattedPrice}</strong></div>
                </div>
                <div className="vz-pay-assurance">
                  <span><i>✓</i> Encrypted payment session</span>
                  <span><i>✓</i> Payment verified server-side</span>
                </div>
                <div className="vz-pay-footnote">YOUR IDEA. REAL PEOPLE. A CLEARER ANSWER.</div>
              </aside>

              <div className="vz-pay-methods">
                <div className="vz-pay-methods-heading">
                  <span className="vz-pay-kicker">PAYMENT / 01</span>
                  <h3>Complete your payment.</h3>
                  <p>Choose a payment method in the secure payment panel below.</p>
                </div>
                {frameError && <p className="vz-pay-error" role="alert">{frameError}</p>}
                <div className="vz-pay-frame">
                  <div className="vz-pay-frame-loading"><i /> Loading secure payment methods…</div>
                  <div ref={checkoutHostRef} className="vz-pay-frame-host" />
                </div>
                <div className="vz-pay-provider-note"><span>SECURED BY</span><strong>cashfree<span>.</span></strong><i /> <span>VEZQO NEVER STORES YOUR CARD DETAILS</span></div>
              </div>
            </div>
          </section>
        </div>
      ), document.body)}
    </>
  );
}
