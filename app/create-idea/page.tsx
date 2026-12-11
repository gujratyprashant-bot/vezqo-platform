import { redirect } from "next/navigation";
import { createClient } from "@/lib/supabase/server";

export default async function CreateIdeaRedirect() {
  const supabase = await createClient();
  const { data: { user } } = await supabase.auth.getUser();

  if (user) redirect("/account#create-idea");
  redirect("/signup");
}
