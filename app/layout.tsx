import type { Metadata, Viewport } from "next";
import "./globals.css";

const siteUrl = "https://www.vezqo.lol";

export const metadata: Metadata = {
  metadataBase: new URL(siteUrl),
  title: "VEZQO — Don't build on a guess",
  description: "Test your business idea with real people. Collect honest WANT IT or KILL IT votes and get a clearer signal before you build.",
  applicationName: "VEZQO",
  verification: {
    google: "cNmCa3YVVA0pv500kMRG9q81SEIxF090yF84qMQH57U",
  },
  alternates: {
    canonical: "/",
  },
  openGraph: {
    type: "website",
    url: siteUrl,
    siteName: "VEZQO",
    title: "VEZQO — Don't build on a guess",
    description: "Put your idea in front of real people. Get a clear signal before you build.",
  },
  twitter: {
    card: "summary",
    title: "VEZQO — Don't build on a guess",
    description: "Put your idea in front of real people. Get a clear signal before you build.",
  },
  robots: {
    index: true,
    follow: true,
  },
};

export const viewport: Viewport = {
  themeColor: "#070708",
};

export default function RootLayout({ children }: Readonly<{ children: React.ReactNode }>) {
  return <html lang="en"><body>{children}</body></html>;
}
