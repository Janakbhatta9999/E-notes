"use client";

import Link from "next/link";

export default function LocaleError({ reset }: { error: Error; reset: () => void }) {
  return (
    <div className="grid min-h-[60vh] place-items-center px-4">
      <div className="max-w-md text-center">
        <p className="text-sm font-bold uppercase tracking-widest text-science">Error</p>
        <h1 className="mt-3 text-3xl font-bold text-brand-dark">Something went wrong</h1>
        <p className="mt-3 text-muted">An unexpected error occurred. Please try again.</p>
        <div className="mt-6 flex justify-center gap-3">
          <button onClick={() => reset()} className="inline-flex rounded-lg bg-science px-5 py-3 text-sm font-bold text-white">
            Try again
          </button>
          <Link href="/en" className="inline-flex rounded-lg border border-border bg-white px-5 py-3 text-sm font-bold text-brand-dark">
            Home
          </Link>
        </div>
      </div>
    </div>
  );
}