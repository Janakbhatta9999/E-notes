# Note Template

Every chapter note must follow this structure. Filename: `<subject>-<grade>-<chapter-slug>.md` in `content/notes/`.

## Front matter

```yaml
---
title_en: "Chapter title (English)"
title_ne: "अध्याय शीर्षक (Nepali)"
subject: physics
grade: 11
chapter_number: 1
unit_number: 1
curriculum_edition: "2076"
reviewed: false
reviewed_by: ""
reviewed_at: ""
---
```

## Body

1. **Learning objectives** — bullet list, 3-5 items.
2. **Key concepts** — short definitions.
3. **Detailed notes** — headings `##`, equations in KaTeX `$$...$$`.
4. **Worked examples** — numbered, with steps.
5. **Summary** — 3-5 bullet recap.
6. **Practice questions** — 5 short, 2 long.

## Rules
- No content beyond the verified curriculum.
- Equations use `$...$` inline and `$$...$$` block.
- Diagrams are SVG with alt text.
- Mark `verified: true` only after owner review.