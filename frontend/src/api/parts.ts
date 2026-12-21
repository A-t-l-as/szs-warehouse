import { apiFetch } from './http.ts';
import { type Part } from '../types/part.ts';

const USE_MOCK = '';

const MOCK_PARTS: Part[] = [
  {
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
    status: 3, // needsRestock
  },
  {
    partId: 2,
    catalogNumber: 'JLM1829',
    name: 'Klocki hamulcowe',
    category: 'Hamulce',
    manufacturer: 'Brembo',
    location: null,
    currentQuantity: 25,
    unit: 'kpl.',
    minimumLevel: 4,
    purchasePrice: 53.13,
    salePrice: 85.01,
    supplierId: 1,
    status: 1, // available
  },
];

const PAGE_SIZE = 200;

async function fetchPage(page: number): Promise<Part[]> {
  const res: Response = await apiFetch(`/api/parts?limit=${PAGE_SIZE}&page=${page}`);
  return (await res.json()) as Part[];
}

export async function fetchParts(): Promise<Part[]> {
  if (USE_MOCK) {
    return MOCK_PARTS;
  }
  const all: Part[] = [];
  for (let page: number = 1; ; page++) {
    const chunk: Part[] = await fetchPage(page);
    all.push(...chunk);
    if (chunk.length < PAGE_SIZE) {
      break;
    }
    if (page > 1000) {
      throw new Error('Page > 1000');
    }
  }
  return all;
}
