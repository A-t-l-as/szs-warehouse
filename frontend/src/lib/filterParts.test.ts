import { describe, it, expect } from 'vitest';
import { filterParts } from './filterParts';
import type { Part } from '../types/part';

const p = (over: Partial<Part>): Part => ({
  partId: 1,
  catalogNumber: 'CAF7779',
  name: 'Filtr kabinowy',
  category: 'Filtry',
  manufacturer: 'Bosch',
  location: 'A-01-02',
  currentQuantity: 9,
  unit: 'szt.',
  minimumLevel: 10,
  purchasePrice: 18.5,
  salePrice: 37.68,
  supplierId: 1,
  supplierName: 'AAAAAAAAAAAAAAA',
  status: 3,
  ...over,
});

describe('filterParts', () => {
  it('matches by manufacturer (case-insensitive)', () => {
    const out = filterParts([p({}), p({ name: 'Klocki', manufacturer: 'Brembo' })], 'bosch');
    expect(out).toHaveLength(1);
    expect(out[0].manufacturer).toBe('Bosch');
  });

  it('returns all when query is empty', () => {
    const all = [p({}), p({ name: 'X' })];
    expect(filterParts(all, '   ')).toHaveLength(2);
  });
});
