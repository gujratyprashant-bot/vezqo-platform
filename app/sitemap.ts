import type { MetadataRoute } from "next";
import { createAdminClient } from "@/lib/supabase/admin";

const siteUrl = "https://www.vezqo.lol";

export const revalidate = 3600;

export default async function sitemap(): Promise<MetadataRoute.Sitemap> {
  const now = new Date();
  const staticPages: MetadataRoute.Sitemap = [
    { url: siteUrl, lastModified: now, changeFrequency: "weekly", priority: 1 },
    { url: `${siteUrl}/leaderboard`, lastModified: now, changeFrequency: "daily", priority: 0.8 },
    { url: `${siteUrl}/pricing`, lastModified: now, changeFrequency: "monthly", priority: 0.7 },
    { url: `${siteUrl}/partner`, lastModified: now, changeFrequency: "monthly", priority: 0.6 },
  ];

  try {
    const supabase = createAdminClient();
    const { data, error } = await supabase
      .from("tests")
      .select("slug,created_at")
      .eq("status", "active")
      .order("created_at", { ascending: false })
      .limit(1000);

    if (error) {
      console.error("VEZQO sitemap could not load active ideas", error.message);
      return staticPages;
    }

    const publicIdeas: MetadataRoute.Sitemap = (data ?? []).map((item) => ({
      url: `${siteUrl}/p/${encodeURIComponent(item.slug)}`,
      lastModified: item.created_at ? new Date(item.created_at) : now,
      changeFrequency: "daily",
      priority: 0.7,
    }));

    return [...staticPages, ...publicIdeas];
  } catch (error) {
    console.error(
      "VEZQO sitemap generation failed",
      error instanceof Error ? error.message : "Unknown error",
    );
    return staticPages;
  }
}
