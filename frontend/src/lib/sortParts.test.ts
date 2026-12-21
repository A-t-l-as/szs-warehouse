import { describe, it, expect } from 'vitest';
import { sortParts } from './sortParts';
import type { Part } from '../types/part';

const p: (over: Partial<Part>) => Part = (over: Partial<Part>): Part => ({
  partId: 1,
  catalogNumber: 'A',
  name: 'A',
  category: 'K',
  manufacturer: 'P',
  location: null,
  currentQuantity: 0,
  unit: 'szt.',
  minimumLevel: 0,
  purchasePrice: 0,
  salePrice: 0,
  supplierId: 1,
  supplierName: 'B',
  status: 1,
  ...over,
});

describe('sortParts', (): void => {
  it('sorts by name asc', (): void => {
    const out: Part[] = sortParts([p({ name: 'B' }), p({ name: 'A' })], 'name', 'asc');
    expect(out.map((x: Part): string => x.name)).toEqual(['A', 'B']);
  });

  it('sorts by currentQuantity desc', (): void => {
    const out: Part[] = sortParts(
      [p({ currentQuantity: 1 }), p({ currentQuantity: 9 })],
      'currentQuantity',
      'desc',
    );
    expect(out.map((x: Part): number => x.currentQuantity)).toEqual([9, 1]);
  });
});
