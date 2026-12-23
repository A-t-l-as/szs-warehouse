import { useEffect, useMemo, useState } from 'react';
import type { ChangeEvent, ReactNode } from 'react';
import { fetchParts } from '../api/parts';
import { submitOrder, submitOrderWithNewParts } from '../api/delivery';
import { parseDeliveryFile } from '../lib/parseDeliveryFile';
import { NewPartForm } from '../components/NewPartForm';
import type { DeliveryOrder, OrderSubmit } from '../types/delivery';
import type { NewPart, Part } from '../types/part';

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
  const [supplierId, setSupplierId] = useState<number>(0);
  const [requestedAt, setRequestedAt] = useState<string>(() => {
    const d = new Date();
    d.setMinutes(d.getMinutes() - d.getTimezoneOffset());
    return d.toISOString().slice(0, 16);
  });
  const [expectedDeliveryDate, setExpectedDeliveryDate] = useState<string>('');
  const [priority, setPriority] = useState<1 | 2 | 3>(1);
  const [rows, setRows] = useState<{ partId: number; quantity: number }[]>([
    { partId: 0, quantity: NaN },
  ]);
  const [mode, setMode] = useState<'file' | 'manual'>('file');
  const [showNewPart, setShowNewPart] = useState<boolean>(false);
  const [unregisteredParts, setUnregisteredParts] = useState<NewPart[]>([]);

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

  const partsForSupplier = useMemo(() => {
    if (!supplierId) return [] as Part[];
    return (parts ?? []).filter((p) => p.supplierId === supplierId);
  }, [parts, supplierId]);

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

  const addRow = (): void => setRows((r) => [...r, { partId: 0, quantity: NaN }]);
  const removeRow = (i: number): void => setRows((r) => r.filter((_, idx) => idx !== i));
  const setRow = (i: number, patch: Partial<{ partId: number; quantity: number }>): void =>
    setRows((r) => r.map((row, idx) => (idx === i ? { ...row, ...patch } : row)));

  const onSubmitManual = async (): Promise<void> => {
    setError(null);
    setSuccess(null);
    setOrder(null);

    if (!supplierId) {
      setError('Wybierz dostawcę');
      return;
    }
    if (!expectedDeliveryDate || !requestedAt) {
      setError('Podaj datę zgłoszenia/dostawy');
      return;
    }
    if (expectedDeliveryDate < requestedAt.slice(0, 10)) {
      setError('Data dostawy musi być późniejsza od daty zgłoszenia');
      return;
    }

    const selectedRows = rows.filter((r) => r.partId !== 0 && r.quantity > 0);
    if (selectedRows.length === 0 && unregisteredParts.length === 0) {
      setError('Dodaj co najmniej jedną pozycję');
      return;
    }

    const invalid = selectedRows.find((r) => {
      const p = partsById.get(r.partId);
      return p && p.supplierId !== supplierId;
    });
    if (invalid) {
      setError('Wybrana część nie należy do wybranego dostawcy');
      return;
    }

    setBusy(true);
    try {
      const purchasedParts = selectedRows.map((r) => ({
        partId: r.partId,
        currentQuantity: r.quantity,
      }));
      const body = {
        supplierId,
        requestedAt: requestedAt.length === 16 ? `${requestedAt}:00` : requestedAt,
        expectedDeliveryDate,
        priority,
        purchasedParts,
      };
      if (unregisteredParts.length > 0) {
        await submitOrderWithNewParts({
          ...body,
          unregisteredParts: unregisteredParts.map((p) => ({
            catalogNumber: p.catalogNumber,
            name: p.name,
            category: p.category,
            manufacturer: p.manufacturer,
            location: p.location,
            currentQuantity: p.currentQuantity,
            unit: p.unit,
            minimumLevel: p.minimumLevel,
            purchasePrice: p.purchasePrice,
            salePrice: p.salePrice,
            supplierId: p.supplierId,
          })),
        });
      } else {
        await submitOrder(body);
      }
      setSuccess('Dostawa wysłana (zamówienie utworzone).');
      setRows([{ partId: 0, quantity: NaN }]);
      setUnregisteredParts([]);
    } catch (e) {
      setError(e instanceof Error ? e.message : 'Nie udało się wysłać');
    } finally {
      setBusy(false);
    }
  };

  return (
    <>
      <div
        style={{
          display: 'flex',
          alignItems: 'center',
          justifyContent: 'space-between',
          marginBottom: 16,
        }}
      >
        <h1 className="page-title" style={{ margin: 0 }}>
          Przyjmij dostawę
        </h1>
        <div style={{ display: 'flex', gap: 8 }}>
          <button
            className={`btn ${mode === 'file' ? '' : 'btn-secondary'}`}
            type="button"
            onClick={() => {
              setMode('file');
              setError(null);
              setSuccess(null);
            }}
          >
            Z pliku
          </button>
          <button
            className={`btn ${mode === 'manual' ? '' : 'btn-secondary'}`}
            type="button"
            onClick={() => {
              setMode('manual');
              setError(null);
              setSuccess(null);
            }}
          >
            Formularz
          </button>
        </div>
      </div>

      {error && <div className="error">{error}</div>}
      {success && <div className="success">{success}</div>}

      {mode === 'file' && (
        <>
          <div className="delivery-hint">
            Plik JSON: <code>supplierId</code>, <code>requestedAt</code>,{' '}
            <code>expectedDeliveryDate</code>, <code>priority</code>, <code>purchasedParts</code> (
            <code>partId</code>, <code>quantity</code>).
            <details className="delivery-hint-details">
              <summary className="delivery-hint-button">Przykład</summary>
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
          </div>
          <div className="toolbar">
            <input type="file" accept=".json" onChange={onFileChange} />
            {fileName && <span style={{ marginLeft: 8, color: 'var(--muted)' }}>{fileName}</span>}
          </div>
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
                    <th>NR Katalogowy</th>
                    <th>Nazwa</th>
                    <th>Kategoria</th>
                    <th>Producent</th>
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
                        <td>{part ? part.name : '- - -'}</td>
                        <td>{part ? part.category : '- - -'}</td>
                        <td>{part ? part.manufacturer : '- - -'}</td>
                        <td>
                          {row.quantity}
                          {part ? ` ${part.unit}` : ''}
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
      )}

      {mode === 'manual' && (
        <div className="table-wrap" style={{ padding: 16, marginTop: 16 }}>
          <h2 className="page-title" style={{ fontSize: '1rem' }}>
            Wypełnij ręcznie formularz przyjęcia
          </h2>

          <div className="field">
            <label>Dostawca</label>
            <select
              value={supplierId}
              onChange={(e) => {
                setSupplierId(Number(e.target.value));
                setRows([{ partId: 0, quantity: NaN }]);
                setShowNewPart(false);
              }}
            >
              <option value={0}>- - - wybierz - - -</option>
              {suppliers.map((s) => (
                <option key={s.id} value={s.id}>
                  {s.name}
                </option>
              ))}
            </select>
          </div>

          <div className="field">
            <label>Data zgłoszenia</label>
            <input
              type="datetime-local"
              value={requestedAt}
              readOnly={true}
              onChange={(e) => setRequestedAt(e.target.value)}
            />
          </div>

          <div className="field">
            <label>Oczekiwana dostawa</label>
            <input
              type="date"
              value={expectedDeliveryDate}
              onChange={(e) => setExpectedDeliveryDate(e.target.value)}
            />
          </div>

          <div className="field">
            <label>Priorytet</label>
            <select
              value={priority}
              onChange={(e) => setPriority(Number(e.target.value) as 1 | 2 | 3)}
            >
              <option value={1}>Niski</option>
              <option value={2}>Normalny</option>
              <option value={3}>Pilny</option>
            </select>
          </div>

          <table className="stock-table">
            <thead>
              <tr>
                <th>#</th>
                <th>Część</th>
                <th>Ilość</th>
                <th />
              </tr>
            </thead>
            <tbody>
              {rows.map((row, i) => (
                <tr key={i}>
                  <td>{i + 1}</td>
                  <td>
                    <select
                      value={row.partId}
                      onChange={(e) => setRow(i, { partId: Number(e.target.value) })}
                    >
                      <option value={0}>
                        {supplierId
                          ? '- - - wybierz część - - -'
                          : '- - - najpierw wybierz dostawcę - - -'}
                      </option>
                      {partsForSupplier.map((p) => (
                        <option key={p.partId} value={p.partId}>
                          {p.catalogNumber} - {p.name}
                        </option>
                      ))}
                    </select>
                  </td>
                  <td>
                    <input
                      type="number"
                      value={row.quantity}
                      onChange={(e) => setRow(i, { quantity: Number(e.target.value) })}
                      style={{ width: 100, textAlign: 'center' }}
                    />
                  </td>
                  <td>
                    <button
                      className="btn btn-secondary"
                      type="button"
                      onClick={() => removeRow(i)}
                      disabled={rows.length === 1}
                    >
                      Usuń
                    </button>
                  </td>
                </tr>
              ))}
            </tbody>
          </table>

          <div style={{ display: 'flex', gap: 8, marginTop: 12, flexWrap: 'wrap' }}>
            <button className="btn btn-secondary" type="button" onClick={addRow}>
              Dodaj pozycję
            </button>
            <button className="btn" type="button" onClick={onSubmitManual} disabled={busy}>
              {busy ? 'Wysyłanie. . .' : 'Wyślij dostawę'}
            </button>
            <button
              className="btn btn-secondary"
              type="button"
              onClick={() => setShowNewPart((v) => !v)}
              disabled={!supplierId}
              title={!supplierId ? 'Najpierw wybierz dostawcę' : undefined}
              style={{ minWidth: 420, whiteSpace: 'nowrap', textAlign: 'center' }}
            >
              {!supplierId
                ? 'Nowa część (wybierz najpierw dostawcę)'
                : showNewPart
                  ? 'Ukryj nową część'
                  : 'Nowa część'}
            </button>
          </div>

          {showNewPart && supplierId > 0 && (
            <NewPartForm
              supplierId={supplierId}
              onCreated={(p) => {
                setUnregisteredParts((prev) => [...(prev ?? []), p]);
                setShowNewPart(false);
              }}
              onCancel={() => setShowNewPart(false)}
            />
          )}
          {unregisteredParts.length > 0 && (
            <div style={{ marginTop: 12 }}>
              <strong>Nowe części (zostaną zarejestrowane przy wysłaniu):</strong>
              <ul style={{ margin: '8px 0 0', paddingLeft: 18 }}>
                {unregisteredParts.map((p, i) => (
                  <li key={`${p.catalogNumber}-${i}`} style={{ marginBottom: 4 }}>
                    {p.catalogNumber} - {p.name}: {p.currentQuantity} {p.unit}{' '}
                    <button
                      className="btn btn-secondary"
                      type="button"
                      onClick={() =>
                        setUnregisteredParts((prev) => prev.filter((_, idx) => idx !== i))
                      }
                    >
                      Usuń
                    </button>
                  </li>
                ))}
              </ul>
            </div>
          )}
        </div>
      )}
    </>
  );
}
