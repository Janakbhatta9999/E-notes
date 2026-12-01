"use client";

import Link from "next/link";
import { usePathname, useRouter } from "next/navigation";
import { useState } from "react";
import { siteConfig } from "@/config/site";

const navItems = [
  { href: "/admin/dashboard", label: "Dashboard" },
  { href: "/admin/resources", label: "Resources" },
  { href: "/admin/resources/new", label: "Add Resource" },
  { href: "/admin/subjects", label: "Subjects & Chapters" },
  { href: "/admin/reports", label: "Issue Reports" },
];

export function AdminSidebar({ email }: { email: string }) {
  const pathname = usePathname();
  const router = useRouter();
  const [signingOut, setSigningOut] = useState(false);

  async function handleSignOut() {
    if (signingOut) return;
    setSigningOut(true);
    try {
      await fetch("/api/admin/session", { method: "DELETE" });
      router.replace("/admin/login");
      router.refresh();
    } finally {
      setSigningOut(false);
    }
  }

  return (
    <aside className="border-b border-slate-800 bg-brand-darkest text-white lg:min-h-screen lg:w-64 lg:shrink-0 lg:border-b-0 lg:border-r">
      <div className="flex flex-col justify-between p-5 lg:sticky lg:top-0 lg:min-h-screen">
        <div>
          <div className="flex items-center justify-between gap-3">
            <Link href="/admin/dashboard" className="font-bold tracking-tight text-white">
              {siteConfig.name} <span className="ml-1 rounded bg-science px-2 py-0.5 text-[10px] uppercase">Admin</span>
            </Link>
            <Link href="/en" className="text-xs font-semibold text-blue-200 hover:text-white lg:hidden">
              Public site →
            </Link>
          </div>
          <p className="mt-2 truncate text-xs text-slate-400" title={email}>{email}</p>

          <nav aria-label="Admin navigation" className="mt-6 flex flex-wrap gap-1.5 lg:flex-col">
            {navItems.map((item) => {
              const active = pathname === item.href || (item.href !== "/admin/resources" && pathname.startsWith(`${item.href}/`));
              return (
                <Link
                  key={item.href}
                  href={item.href}
                  aria-current={active ? "page" : undefined}
                  className={`rounded-lg px-3 py-2 text-sm font-semibold transition-colors ${
                    active ? "bg-science text-white" : "text-slate-300 hover:bg-white/10 hover:text-white"
                  }`}
                >
                  {item.label}
                </Link>
              );
            })}
          </nav>
        </div>

        <div className="mt-6 flex items-center justify-between gap-3 border-t border-slate-800 pt-4 lg:flex-col lg:items-stretch">
          <Link
            href="/en"
            className="hidden rounded-lg border border-white/15 px-3 py-2 text-center text-xs font-semibold text-slate-200 hover:bg-white/10 lg:block"
          >
            View public site →
          </Link>
          <button
            type="button"
            onClick={handleSignOut}
            disabled={signingOut}
            className="rounded-lg border border-white/15 px-3 py-2 text-xs font-bold text-white transition-colors hover:bg-white/10 disabled:opacity-50"
          >
            {signingOut ? "Signing out…" : "Sign out"}
          </button>
        </div>
      </div>
    </aside>
  );
}
