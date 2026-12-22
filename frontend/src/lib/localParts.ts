import type { NewPart, Part } from '../types/part';

const KEY = 'szs.localParts';

export function loadLocalParts(): Part[] {
  try {
    const raw = localStorage.getItem(KEY);
    if (!raw) return [];
    const arr = JSON.parse(raw) as Part[];
    return Array.isArray(arr) ? arr : [];
  } catch {
    return [];
  }
}

export function saveLocalPart(newPart: NewPart, supplierName: string): Part {
  const existing = loadLocalParts();
  const minId = existing.reduce((m, p) => Math.min(m, p.partId), 0);
  const part: Part = { ...newPart, partId: minId - 1, supplierName };
  localStorage.setItem(KEY, JSON.stringify([...existing, part]));
  return part;
}

export function clearLocalParts(): void {
  localStorage.removeItem(KEY);
}
