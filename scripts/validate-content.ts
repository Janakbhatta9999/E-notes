import { readdirSync, readFileSync, existsSync } from "fs";
import { join } from "path";

const contentDir = join(process.cwd(), "content");
let errors = 0;

function walk(dir: string): string[] {
  if (!existsSync(dir)) return [];
  const out: string[] = [];
  for (const entry of readdirSync(dir, { withFileTypes: true })) {
    const full = join(dir, entry.name);
    if (entry.isDirectory()) out.push(...walk(full));
    else if (entry.name.endsWith(".mdx")) out.push(full);
  }
  return out;
}

const files = walk(contentDir);
const slugs = new Set<string>();

for (const file of files) {
  const raw = readFileSync(file, "utf8");
  const match = raw.match(/^---\n([\s\S]*?)\n---/);
  if (!match) {
    console.error(`Missing frontmatter: ${file}`);
    errors++;
    continue;
  }
  const fm = match[1];
  for (const field of ["stream", "grade", "subject", "chapter", "language", "type", "status"]) {
    if (!new RegExp(`^${field}:`, "m").test(fm)) {
      console.error(`Missing field '${field}' in ${file}`);
      errors++;
    }
  }
  const slugMatch = fm.match(/^slug:\s*(.+)$/m);
  const slug = slugMatch ? slugMatch[1].trim() : file;
  if (slugs.has(slug)) {
    console.error(`Duplicate slug: ${slug}`);
    errors++;
  }
  slugs.add(slug);
}

console.log(`Validated ${files.length} notes, ${errors} errors.`);
process.exit(errors > 0 ? 1 : 0);