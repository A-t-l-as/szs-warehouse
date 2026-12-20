import { useState } from 'react';
import type { ReactNode } from 'react';
import { submitOrder } from '../api/delivery';

export function DeliveryPage(): ReactNode {
  const [status, setStatus] = useState<string | null>(null);
  const [busy, setBusy] = useState(false);

  const onClick = async (): Promise<void> => {
    setStatus(null);
    setBusy(true);
    try {
      await submitOrder({
        supplierId: 3,
        requestedAt: '2026-12-18T10:30:00',
        expectedDeliveryDate: '2026-12-25',
        priority: 1,
        purchasedParts: [
          { partId: 1, currentQuantity: 50 },
          { partId: 2, currentQuantity: 12 },
        ],
      });
      setStatus('OK');
    } catch (e) {
      setStatus(e instanceof Error ? e.message : String(e));
    } finally {
      setBusy(false);
    }
  };

  return (
    <>
      <h1 className="page-title">Przyjmij dostawę (test)</h1>
      <button className="btn" onClick={onClick} disabled={busy}>
        {busy ? 'Wysyłanie. . .' : 'Test submit'}
      </button>
      {status && <div className={status === 'OK' ? 'success' : 'error'}>{status}</div>}
    </>
  );
}
