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
            You can browse study materials without an account. If you choose to sign in, Supabase
            Auth processes the email address or phone number associated with your account. When you
            choose phone sign-in, the configured SMS provider processes your number to deliver the
            verification code. Basic anonymous usage data may be collected for analytics.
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
            To request deletion of your optional account or ask about the information associated with
            it, contact us via the Contact page.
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
