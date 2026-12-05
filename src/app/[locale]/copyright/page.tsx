import type { Metadata } from "next";

export const metadata: Metadata = {
  title: "Copyright & Takedown",
  description: "Copyright information and takedown request process for eNotes Nepal.",
};

export default function CopyrightPage() {
  return (
    <main className="site-container py-16">
      <h1 className="text-3xl font-bold text-brand-dark">Copyright & Takedown</h1>
      <p className="mt-2 text-sm text-muted">Draft — pending owner review</p>
      <div className="mt-8 max-w-2xl space-y-6 text-sm leading-7 text-brand-dark">
        <section>
          <h2 className="text-xl font-bold">Our content</h2>
          <p>
            Original notes and materials on eNotes Nepal are © eNotes Nepal. You may share
            links to our pages but may not copy or republish our content without permission.
          </p>
        </section>
        <section>
          <h2 className="text-xl font-bold">Third-party content</h2>
          <p>
            We link to external past papers and resources. These are not hosted by eNotes Nepal.
            Rights remain with their original publishers. If you believe content on our site
            infringes your copyright, please contact us.
          </p>
        </section>
        <section>
          <h2 className="text-xl font-bold">Takedown requests</h2>
          <p>
            To request removal of content, email us with: (1) the URL of the content,
            (2) proof of ownership, and (3) a description of the infringement. We will
            respond within 7 business days.
          </p>
        </section>
        <section>
          <h2 className="text-xl font-bold">Contact</h2>
          <p>
            Use the Contact page or email the address listed there for all copyright inquiries.
          </p>
        </section>
      </div>
    </main>
  );
}
