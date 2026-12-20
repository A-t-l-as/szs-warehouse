import { apiFetch } from './http';
import type { OrderSubmit } from '../types/delivery';

export async function submitOrder(order: OrderSubmit): Promise<void> {
  await apiFetch('/api/delivery/submit', {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify(order),
  });
}
