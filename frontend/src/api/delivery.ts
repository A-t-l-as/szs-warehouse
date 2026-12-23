import { apiFetch } from './http';
import type { OrderSubmit, OrderSubmitWithNewParts } from '../types/delivery';

export async function submitOrder(order: OrderSubmit): Promise<void> {
  await apiFetch('/api/delivery/submit', {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify(order),
  });
}

export async function submitOrderWithNewParts(order: OrderSubmitWithNewParts): Promise<void> {
  await apiFetch('/api/delivery/submit/with-new-parts', {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify(order),
  });
}
