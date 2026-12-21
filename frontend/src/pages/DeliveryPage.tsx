import { useEffect, useMemo, useState } from 'react';
import type { ChangeEvent, ReactNode } from 'react';
import { fetchParts } from '../api/parts';
import { submitOrder } from '../api/delivery';
import { parseDeliveryFile } from '../lib/parseDeliveryFile';
import type { DeliveryOrder, OrderSubmit } from '../types/delivery';
import type { Part } from '../types/part';

const PRIORITY_LABEL: Record<1 | 2 | 3, string> = {
  1: 'Niski',
  2: 'Normalny',
  3: 'Pilny',
};

function toOrderSubmit(order: DeliveryOrder): OrderSubmit {
  return {
    supplierId: order.supplierId,
    requestedAt: order.requestedAt,
    expectedDeliveryDate: order.expectedDeliveryDate,
    priority: order.priority,
    purchasedParts: order.purchasedParts.map((r) => ({
      partId: r.partId,
      currentQuantity: r.quantity,
    })),
  };
}

export function DeliveryPage(): ReactNode {
  const [parts, setParts] = useState<Part[] | null>(null);
  const [order, setOrder] = useState<DeliveryOrder | null>(null);
  const [fileName, setFileName] = useState<string | null>(null);
  const [error, setError] = useState<string | null>(null);
  const [success, setSuccess] = useState<string | null>(null);
  const [busy, setBusy] = useState(false);

  useEffect(() => {
    let cancelled = false;
    fetchParts()
      .then((data) => {
        if (!cancelled) setParts(data);
      })
      .catch((e: unknown) => {
        if (!cancelled) setError(e instanceof Error ? e.message : String(e));
      });
    return () => {
      cancelled = true;
    };
  }, []);

  const partsById = useMemo(() => {
    const map = new Map<number, Part>();
    for (const p of parts ?? []) map.set(p.partId, p);
    return map;
  }, [parts]);

  const suppliers = useMemo(() => {
    const map = new Map<number, string>();
    for (const p of parts ?? []) {
      if (p.supplierId != null && !map.has(p.supplierId)) {
        map.set(p.supplierId, p.supplierName ?? `Dostawca #${p.supplierId}`);
      }
    }
    return Array.from(map.entries()).map(([id, name]) => ({ id, name }));
  }, [parts]);

  const onFileChange = async (e: ChangeEvent<HTMLInputElement>): Promise<void> => {
    setError(null);
    setSuccess(null);
    setOrder(null);
    const file = e.target.files?.[0];
    if (!file) return;
    setFileName(file.name);
    try {
      const text = await file.text();
      setOrder(parseDeliveryFile(file.name, text));
    } catch (err) {
      setError(err instanceof Error ? err.message : 'Nieprawidłowy plik dostawy');
    }
  };

  const hasUnknownParts = useMemo(() => {
    if (!order || !parts) return false;
    return order.purchasedParts.some((r) => !partsById.has(r.partId));
  }, [order, parts, partsById]);

  const onSubmit = async (): Promise<void> => {
    if (!order) return;
    setError(null);
    setSuccess(null);
    setBusy(true);
    try {
      await submitOrder(toOrderSubmit(order));
      setSuccess('Dostawa została wysłana (zamówienie utworzone).');
      setOrder(null);
      setFileName(null);
    } catch (err) {
      setError(err instanceof Error ? err.message : 'Nie udało się wysłać dostawy');
    } finally {
      setBusy(false);
    }
  };

  return (
    <>
      <h1 className="page-title">Przyjmij dostawę z pliku</h1>

      <p className="delivery-hint">
        Plik JSON: <code>supplierId</code>, <code>requestedAt</code>,{' '}
        <code>expectedDeliveryDate</code>, <code>priority</code>, <code>purchasedParts</code> (
        <code>partId</code>, <code>quantity</code>).
        <details className="delivery-hint-details">
          <summary>Przykład</summary>
          <pre>{`{
  "supplierId": 3,
  "requestedAt": "2026-12-18T10:30:00",
  "expectedDeliveryDate": "2026-12-25",
  "priority": 1,
  "purchasedParts": [
    { "partId": 1, "quantity": 50 },
    { "partId": 2, "quantity": 12 }
  ]
}`}</pre>
        </details>
      </p>

      <div className="toolbar">
        <input type="file" accept=".json" onChange={onFileChange} />
        {fileName && <span style={{ marginLeft: 8, color: 'var(--muted)' }}>{fileName}</span>}
      </div>

      {error && <div className="error">{error}</div>}
      {success && <div className="success">{success}</div>}

      {order && (
        <div className="table-wrap">
          <div style={{ padding: '12px 16px', borderBottom: '1px solid var(--border)' }}>
            <strong>Dostawca:</strong>{' '}
            {suppliers.find((s) => s.id === order.supplierId)?.name ?? `#${order.supplierId}`}
            {' · '}
            <strong>Zgłoszono:</strong> {order.requestedAt}
            {' · '}
            <strong>Oczekiwana dostawa:</strong> {order.expectedDeliveryDate}
            {' · '}
            <strong>Priorytet:</strong> {PRIORITY_LABEL[order.priority]}
          </div>
          <table className="stock-table">
            <thead>
              <tr>
                <th>#</th>
                <th>Part ID</th>
                <th>Nazwa</th>
                <th>Ilość</th>
                <th>Status</th>
              </tr>
            </thead>
            <tbody>
              {order.purchasedParts.map((row, index) => {
                const part = partsById.get(row.partId);
                return (
                  <tr key={`${row.partId}-${index}`} className={part ? undefined : 'row-low'}>
                    <td>{index + 1}</td>
                    <td>{part ? part.catalogNumber : `#${row.partId}`}</td>
                    <td>{part ? part.name : '- (nie znaleziono)'}</td>
                    <td>
                      {row.quantity}
                      {part ? part.unit : ''}
                    </td>
                    <td>{part ? 'OK' : 'Błąd: część nie istnieje'}</td>
                  </tr>
                );
              })}
            </tbody>
          </table>
        </div>
      )}

      {order && (
        <div style={{ marginTop: 16 }}>
          <button
            className="btn"
            onClick={onSubmit}
            disabled={busy || hasUnknownParts}
            title={hasUnknownParts ? 'Niektóre części z pliku nie istnieją w bazie' : undefined}
          >
            {busy ? 'Wysyłanie. . .' : 'Wyślij dostawę'}
          </button>
        </div>
      )}
    </>
  );
}
