"use client";

import { createClient } from "@supabase/supabase-js";
import { useSyncExternalStore } from "react";
import type { Database } from "@/lib/supabase/database.types";

let browserClient: ReturnType<typeof createClient<Database>> | null = null;
const subscribeToHydration = () => () => {};
const getBrowserSnapshot = () => true;
const getServerSnapshot = () => false;

export function useBrowserReady() {
  return useSyncExternalStore(subscribeToHydration, getBrowserSnapshot, getServerSnapshot);
}

export function createBrowserSupabaseClient() {
  const url = process.env.NEXT_PUBLIC_SUPABASE_URL;
  const publishableKey =
    process.env.NEXT_PUBLIC_SUPABASE_PUBLISHABLE_KEY ??
    process.env.NEXT_PUBLIC_SUPABASE_ANON_KEY;

  if (!url || !publishableKey) {
    return null;
  }

  browserClient ??= createClient<Database>(url, publishableKey);
  return browserClient;
}
