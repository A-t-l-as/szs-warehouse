import { type Part } from '../types/part.ts';

export type SortKey =
  | 'name'
  | 'catalogNumber'
  | 'category'
  | 'manufacturer'
  | 'currentQuantity'
  | 'minimumLevel'
  | 'purchasePrice'
  | 'salePrice'
  | 'status'
  | 'location'
  | 'supplierName';

export type SortDir = 'asc' | 'desc';

export function sortParts(parts: Part[], key: SortKey, dir: SortDir): Part[] {
  const mul: 1 | -1 = dir === 'asc' ? 1 : -1;

  return [...parts].sort((a: Part, b: Part): number => {
    const av: string | number | null = a[key];
    const bv: string | number | null = b[key];

    if (av == null && bv == null) {
      return 0;
    }
    if (av == null) {
      return 1;
    }
    if (bv == null) {
      return -1;
    }
    if (typeof av === 'number' && typeof bv === 'number') {
      return (av - bv) * mul;
    }
    return String(av).localeCompare(String(bv), 'pl') * mul;
  });
}
