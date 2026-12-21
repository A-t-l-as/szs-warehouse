import type { DeliveryOrder, DeliveryPartRow } from '../types/delivery';

const ISO_DATE_TIME = /^\d{4}-\d{2}-\d{2}T\d{2}:\d{2}(:\d{2})?$/;
const ISO_DATE = /^\d{4}-\d{2}-\d{2}$/;

function fail(msg: string): never {
  throw new Error(msg);
}

function toNumber(v: unknown, field: string): number {
  const n = typeof v === 'number' ? v : Number(v);
  if (!Number.isFinite(n)) {
    fail(`Pole "${field}" musi być liczbą`);
  }
  return n;
}

function toPriority(v: unknown): 1 | 2 | 3 {
  const n = toNumber(v, 'priority');
  if (n !== 1 && n !== 2 && n !== 3) {
    fail('Pole "priority" musi być 1, 2 lub 3');
  }
  return n as 1 | 2 | 3;
}

function validateParts(raw: unknown): DeliveryPartRow[] {
  if (!Array.isArray(raw) || raw.length === 0) fail('Lista "purchasedParts" nie może być pusta');
  return raw.map((item, idx) => {
    if (typeof item !== 'object' || item === null) {
      fail(`Pozycja ${idx + 1} jest nieprawidłowa`);
    }
    const rec = item as Record<string, unknown>;
    const partId = toNumber(rec.partId, `purchasedParts[${idx}].partId`);
    const qtyRaw = rec.quantity ?? rec.currentQuantity;
    const quantity = toNumber(qtyRaw, `purchasedParts[${idx}].quantity`);
    if (quantity <= 0) {
      fail(`Pozycja ${idx + 1}: ilość musi być > 0`);
    }
    return { partId, quantity };
  });
}

function buildOrder(data: Record<string, unknown>): DeliveryOrder {
  const supplierId = toNumber(data.supplierId, 'supplierId');
  const requestedAt = String(data.requestedAt ?? '');
  if (!ISO_DATE_TIME.test(requestedAt))
    fail('Pole "requestedAt" musi mieć format ISO (YYYY-MM-DDTHH:mm:ss)');
  const expectedDeliveryDate = String(data.expectedDeliveryDate ?? '');
  if (!ISO_DATE.test(expectedDeliveryDate))
    fail('Pole "expectedDeliveryDate" musi mieć format YYYY-MM-DD');
  const priority = toPriority(data.priority);
  const purchasedParts = validateParts(data.purchasedParts);
  return { supplierId, requestedAt, expectedDeliveryDate, priority, purchasedParts };
}

export function parseJsonDelivery(text: string): DeliveryOrder {
  let parsed: unknown;
  try {
    parsed = JSON.parse(text);
  } catch {
    fail('Plik nie jest poprawnym JSONem');
  }
  if (typeof parsed !== 'object' || parsed === null || Array.isArray(parsed)) {
    fail('JSON musi być obiektem');
  }
  return buildOrder(parsed as Record<string, unknown>);
}

export function parseDeliveryFile(filename: string, text: string): DeliveryOrder {
  if (!filename.toLowerCase().endsWith('.json')) {
    fail('Obsługiwany jest tylko plik .json');
  }
  return parseJsonDelivery(text);
}
