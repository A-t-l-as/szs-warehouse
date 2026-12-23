import { useEffect, useState } from 'react';
import type { ReactNode } from 'react';
import { fetchParts, archivePart } from '../api/parts';
import type { Part } from '../types/part';

export function ArchivePartPage(): ReactNode {
  const [parts, setParts] = useState<Part[] | null>(null);
  const [selectedId, setSelectedId] = useState<number>(0);
  const [error, setError] = useState<string | null>(null);
  const [success, setSuccess] = useState<string | null>(null);
  const [busy, setBusy] = useState(false);

  const load = async (): Promise<void> => {
    try {
      setParts(await fetchParts());
    } catch (e) {
      setError(e instanceof Error ? e.message : String(e));
    }
  };

  useEffect(() => {
    let cancelled = false;
    void fetchParts()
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

  const selected = (parts ?? []).find((p) => p.partId === selectedId) ?? null;

  const onArchive = async (): Promise<void> => {
    if (!selectedId) return;
    setError(null);
    setSuccess(null);
    setBusy(true);
    try {
      await archivePart(selectedId);
      setSuccess('Część zarchiwizowana.');
      setSelectedId(0);
      await load();
    } catch (e) {
      setError(e instanceof Error ? e.message : 'Nie udało się zarchiwizować');
    } finally {
      setBusy(false);
    }
  };

  if (parts === null) return <div className="loading">LOADING. . .</div>;

  return (
    <>
      <h1 className="page-title">Usuń/Archiwizuj wpis</h1>
      {error && <div className="error">{error}</div>}
      {success && <div className="success">{success}</div>}

      <div className="table-wrap" style={{ padding: 16 }}>
        <div className="field">
          <label>Część</label>
          <select
            value={selectedId}
            onChange={(e) => {
              setSelectedId(Number(e.target.value));
              setError(null);
              setSuccess(null);
            }}
          >
            <option value={0}>- - - wybierz część - - -</option>
            {(parts ?? []).map((p) => (
              <option key={p.partId} value={p.partId}>
                {p.catalogNumber} - {p.name}
                {p.status === 4 ? ' (zarchiwizowana)' : ''}
              </option>
            ))}
          </select>
        </div>

        {selected && (
          <>
            <p style={{ color: 'var(--muted)', fontSize: '0.9rem' }}>
              {selected.catalogNumber} — {selected.name}, stan: {selected.currentQuantity}{' '}
              {selected.unit}
            </p>
            <button
              className="btn"
              type="button"
              onClick={onArchive}
              disabled={busy || selected.status === 4}
              title={selected.status === 4 ? 'Część jest już zarchiwizowana' : undefined}
            >
              {busy
                ? 'Archiwizowanie. . .'
                : selected.status === 4
                  ? 'Już zarchiwizowana'
                  : 'Archiwizuj'}
            </button>
          </>
        )}
      </div>
    </>
  );
}
