import { revalidateTag } from "next/cache";

export const catalogueCacheTag = "academic-data";

export function invalidateCatalogue() {
  revalidateTag(catalogueCacheTag, { expire: 0 });
}
