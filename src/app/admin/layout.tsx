import type { Metadata } from "next";

export const metadata: Metadata = {
  title: {
    template: "%s | Admin · eNotes Nepal",
    default: "Admin · eNotes Nepal",
  },
  robots: {
    index: false,
    follow: false,
  },
};

export default function AdminRootLayout({ children }: { children: React.ReactNode }) {
  return <div className="min-h-screen bg-page-bg text-text">{children}</div>;
}
