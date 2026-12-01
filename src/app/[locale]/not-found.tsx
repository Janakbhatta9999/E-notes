import Link from "next/link";
import { notFound } from "next/navigation";
import { isLocale } from "@/i18n";

export default function LocaleNotFound() {
  return (
    <div className="grid min-h-[60vh] place-items-center px-4">
      <div className="max-w-md text-center">
        <p className="text-sm font-bold uppercase tracking-widest text-science">404</p>
        <h1 className="mt-3 text-3xl font-bold text-brand-dark">Page not found / पृष्ठ भेटिएन</h1>
        <p className="mt-3 text-muted">
          The page or study resource you requested does not exist or has not been published yet.
        </p>
        <div className="mt-6 flex justify-center gap-3">
          <Link href="/en" className="inline-flex rounded-lg bg-science px-5 py-3 text-sm font-bold text-white">
            English Home
          </Link>
          <Link href="/ne" className="inline-flex rounded-lg border border-border bg-white px-5 py-3 text-sm font-bold text-brand-dark">
            नेपाली गृहपृष्ठ
          </Link>
        </div>
      </div>
    </div>
  );
}

export function assertLocale(value: string) {
  if (!isLocale(value)) notFound();
}
