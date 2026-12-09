import answers from "./literature-exercises.json";

export function englishDemo(grade: number, subject: string) {
  if (subject !== "english") return;
  if (grade === 11) return { slug: "the-selfish-giant" as const, title: "The Selfish Giant", author: "Oscar Wilde", source: "https://moecdc.gov.np/storage/gallery/1673318499.pdf" };
  if (grade === 12) return { slug: "neighbours" as const, title: "Neighbours", author: "Tim Winton", source: "https://learning.cehrd.gov.np/pluginfile.php/624/mod_resource/content/1/english12.pdf" };
}

export function EnglishExercises({ demo }: { demo: NonNullable<ReturnType<typeof englishDemo>> }) {
  return <section lang="en" className="site-container py-8">
    <article className="max-w-3xl space-y-5 rounded-2xl border border-border bg-surface p-6 leading-relaxed">
      <h2 className="text-xl font-bold">Textbook exercise answers</h2>
      {answers[demo.slug].map((group, index) => <section key={index} className="space-y-3">
        <h3 className="font-bold">{["Understanding the text", "Reference to the context", "Reference beyond the text"][index]}</h3>
        {group.map((answer, item) => <p className="whitespace-pre-line" key={item}>{demo.slug === "the-selfish-giant" && index > 0 ? "" : String.fromCharCode(97 + item) + ". "}{answer}</p>)}
      </section>)}
      <p className="text-sm text-muted">Story by {demo.author} · Original answers by eNotes Nepal · <a className="underline" href={demo.source}>CDC textbook</a></p>
    </article>
  </section>;
}
