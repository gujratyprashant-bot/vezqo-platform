import type { MetadataRoute } from "next";

const siteUrl = "https://www.vezqo.lol";

export default function robots(): MetadataRoute.Robots {
  return {
    rules: {
      userAgent: "*",
      allow: "/",
      disallow: ["/account/", "/login", "/signup", "/forgot-password", "/control-room/", "/api/"],
    },
    sitemap: `${siteUrl}/sitemap.xml`,
    host: siteUrl,
  };
}
