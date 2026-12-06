import { readdirSync, existsSync } from "fs";
import { join } from "path";

const contentDir = join(process.cwd(), "content");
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
console.log(`Published notes: ${files.length}`);
console.log("Coverage: run against DB chapters for exact % (requires Supabase).");