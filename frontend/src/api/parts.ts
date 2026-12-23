import { apiFetch } from './http.ts';
import type { Part } from '../types/part.ts';

export async function fetchParts(): Promise<Part[]> {
  const res: Response = await apiFetch('/api/parts/with-suppliers');
  return (await res.json()) as Part[];
}

// export async function createPart(newPart: NewPart): Promise<Part> {
//   const res = await apiFetch('/api/parts', {
//     method: 'POST',
//     headers: { 'Content-Type': 'application/json' },
//     body: JSON.stringify(newPart),
//   });
//   return (await res.json()) as Part;
// }

export async function updatePart(part: Part): Promise<Part> {
  const res = await apiFetch('/api/parts/', {
    method: 'PUT',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify(part),
  });
  return (await res.json()) as Part;
}

export async function archivePart(partId: number): Promise<number> {
  const res = await apiFetch(`/api/parts/${partId}`, { method: 'DELETE' });
  return (await res.json()) as number;
}
