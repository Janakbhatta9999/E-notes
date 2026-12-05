import type { Metadata } from "next";

export const metadata: Metadata = {
  title: "Terms of Use",
  description: "Terms and conditions for using eNotes Nepal.",
};

export default function TermsPage() {
  return (
    <main className="site-container py-16">
      <h1 className="text-3xl font-bold text-brand-dark">Terms of Use</h1>
      <p className="mt-2 text-sm text-muted">Draft — pending owner review</p>
      <div className="mt-8 max-w-2xl space-y-6 text-sm leading-7 text-brand-dark">
        <section>
          <h2 className="text-xl font-bold">Acceptable use</h2>
          <p>
            eNotes Nepal provides study materials for personal, non-commercial educational use.
            You may not redistribute, sell, or republish our original content without permission.
          </p>
        </section>
        <section>
          <h2 className="text-xl font-bold">No warranty</h2>
          <p>
            Notes are study aids, not official CDC publications. While we strive for accuracy,
            we cannot guarantee that all content is error-free. Always cross-check with your
            official textbook and curriculum.
          </p>
        </section>
        <section>
          <h2 className="text-xl font-bold">Limitation of liability</h2>
          <p>
            eNotes Nepal is not liable for any academic outcomes resulting from the use of
            our materials. Use at your own discretion.
          </p>
        </section>
        <section>
          <h2 className="text-xl font-bold">Changes</h2>
          <p>
            We may update these terms at any time. Continued use of the site constitutes
            acceptance of the updated terms.
          </p>
        </section>
      </div>
    </main>
  );
}
