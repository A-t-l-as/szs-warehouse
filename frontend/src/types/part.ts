export const PART_STATUS = {
  1: 'available',
  2: 'issued',
  3: 'needsRestock',
  4: 'archived',
} as const;

export type PartStatusCode = 1 | 2 | 3 | 4;
export type PartStatus = (typeof PART_STATUS)[PartStatusCode];

export const PART_STATUS_LABEL_PL: Record<PartStatus, string> = {
  available: 'Dostępna',
  issued: 'Wydana',
  needsRestock: 'Niski stan',
  archived: 'Zarchiwizowana',
};

export interface Part {
  partId: number;
  catalogNumber: string;
  name: string;
  category: string;
  manufacturer: string;
  location: string | null;
  currentQuantity: number;
  unit: string;
  minimumLevel: number;
  purchasePrice: number;
  salePrice: number;
  supplierId: number;
  supplierName: string;
  status: PartStatusCode;
}

export type NewPart = Omit<Part, 'partId' | 'supplierName' | 'currentQuantity' | 'status'>;

export function mapStatus(code: PartStatusCode): PartStatus {
  return PART_STATUS[code];
}

export function isBelowMinimum(p: Pick<Part, 'currentQuantity' | 'minimumLevel'>): boolean {
  return p.currentQuantity < p.minimumLevel;
}
