import type { Metadata } from "next";

export const metadata: Metadata = {
  title: "Privacy Policy",
  description: "How eNotes Nepal collects, uses, and protects your data.",
};

export default function PrivacyPage() {
  return (
    <main className="site-container py-16">
      <h1 className="text-3xl font-bold text-brand-dark">Privacy Policy</h1>
      <p className="mt-2 text-sm text-muted">Draft — pending owner review</p>
      <div className="mt-8 max-w-2xl space-y-6 text-sm leading-7 text-brand-dark">
        <section>
          <h2 className="text-xl font-bold">What we collect</h2>
          <p>
            eNotes Nepal does not require sign-in. We do not collect personal information such as
            names, emails, or phone numbers. Basic anonymous usage data (page views, device type)
            may be collected via privacy-friendly analytics.
          </p>
        </section>
        <section>
          <h2 className="text-xl font-bold">AI Study Assistant</h2>
          <p>
            When you use the AI Study Assistant, your chat messages and excerpts from published
            study notes are sent to our AI provider (Experiential Labs) to generate responses.
            Do not include personal or sensitive information in your messages. Messages are not
            stored permanently by eNotes Nepal.
          </p>
        </section>
        <section>
          <h2 className="text-xl font-bold">Cookies</h2>
          <p>
            We use minimal cookies for theme preference and text size. No advertising or tracking
            cookies are used.
          </p>
        </section>
        <section>
          <h2 className="text-xl font-bold">Data deletion</h2>
          <p>
            Since we do not store personal data, there is nothing to delete. If you have questions,
            contact us via the Contact page.
          </p>
        </section>
        <section>
          <h2 className="text-xl font-bold">Contact</h2>
          <p>
            For privacy questions, email us at the address listed on the Contact page.
          </p>
        </section>
      </div>
    </main>
  );
}
