import { type Part } from '../types/part.ts';

export function filterParts(parts: Part[], query: string): Part[] {
  const q: string = query.trim().toLowerCase();

  if (!q) {
    return parts;
  }
  return parts.filter(
    (part: Part): boolean =>
      part.name.toLowerCase().includes(q) ||
      part.catalogNumber.toLowerCase().includes(q) ||
      part.category.toLowerCase().includes(q) ||
      part.manufacturer.toLowerCase().includes(q) ||
      (part.location ?? '').toLowerCase().includes(q) ||
      part.supplierName.toLowerCase().includes(q),
  );
}
