import { apiFetch } from './http.ts';
import type { NewPart, Part } from '../types/part.ts';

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
    supplierName: 'ABABABABABA',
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
    supplierName: 'ABABABABABA',
    status: 1, // available
  },
];

export async function fetchParts(): Promise<Part[]> {
  if (USE_MOCK) {
    return MOCK_PARTS;
  }
  const res: Response = await apiFetch('/api/parts/with-suppliers');
  return (await res.json()) as Part[];
}

export async function createPart(newPart: NewPart): Promise<Part> {
  const res = await apiFetch('/api/parts', {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify(newPart),
  });
  return (await res.json()) as Part;
}

export async function updatePart(partId: number, part: NewPart): Promise<Part> {
  const res = await apiFetch(`/api/parts/${partId}`, {
    method: 'PUT',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify(part),
  });
  return (await res.json()) as Part;
}
