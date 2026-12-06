# Contributing to eNotes Nepal

## How to contribute
1. Fork the repo and create a branch.
2. Add notes as MDX in `/content/{stream}/{grade}/{subject}/{chapter}.mdx`.
3. Fill all required frontmatter fields (see docs/NOTE_TEMPLATE.md).
4. Run `npm run validate-content` locally.
5. Open a PR. CI must pass (lint, typecheck, build, validate-content, link-check).

## Note review checklist
- [ ] Aligned to CDC Secondary Education Curriculum 2076
- [ ] Original content, not copied
- [ ] References cited
- [ ] Math in KaTeX
- [ ] Nepali pages marked `reviewed: false` until native review

## Review process
- Draft → Pending Review → Approved → Published
- Unpublished notes stay as draft.