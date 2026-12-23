import { useEffect, useMemo, useState } from 'react';
import type { ReactNode, SubmitEvent } from 'react';
import { fetchParts, updatePart } from '../api/parts';
import { ApiError } from '../api/http';
import { loadLocalParts, updateLocalPart } from '../lib/localParts';
import { PART_STATUS_LABEL_PL } from '../types/part';
import type { NewPart, Part, PartStatusCode } from '../types/part';

export function EditPartPage(): ReactNode {
  const [parts, setParts] = useState<Part[] | null>(null);
  const [selectedId, setSelectedId] = useState<number>(0);
  const [catalogNumber, setCatalogNumber] = useState('');
  const [name, setName] = useState('');
  const [category, setCategory] = useState('');
  const [manufacturer, setManufacturer] = useState('');
  const [currentQuantity, setCurrentQuantity] = useState(0);
  const [location, setLocation] = useState('');
  const [unit, setUnit] = useState('szt.');
  const [minimumLevel, setMinimumLevel] = useState(0);
  const [purchasePrice, setPurchasePrice] = useState(0);
  const [salePrice, setSalePrice] = useState(0);
  const [supplierId, setSupplierId] = useState(0);
  const [status, setStatus] = useState<PartStatusCode>(1);
  const [error, setError] = useState<string | null>(null);
  const [success, setSuccess] = useState<string | null>(null);
  const [busy, setBusy] = useState(false);

  const STATUS_OPTIONS: { code: PartStatusCode; label: string }[] = [
    { code: 1, label: PART_STATUS_LABEL_PL.available },
    { code: 2, label: PART_STATUS_LABEL_PL.issued },
    { code: 3, label: PART_STATUS_LABEL_PL.needsRestock },
    { code: 4, label: PART_STATUS_LABEL_PL.archived },
  ];

  useEffect((): (() => void) => {
    let cancelled: boolean = false;
    fetchParts()
      .then((data: Part[]): void => {
        if (!cancelled) setParts([...data, ...loadLocalParts()]);
      })
      .catch((e: unknown): void => {
        if (!cancelled) setError(e instanceof Error ? e.message : String(e));
      });
    return (): void => {
      cancelled = true;
    };
  }, []);

  const suppliers = useMemo(() => {
    const map = new Map<number, string>();
    for (const p of parts ?? []) {
      if (p.supplierId != null && !map.has(p.supplierId)) {
        map.set(p.supplierId, p.supplierName ?? `Dostawca #${p.supplierId}`);
      }
    }
    return Array.from(map.entries()).map(([id, nm]) => ({ id, name: nm }));
  }, [parts]);

  const onSelect = (id: number): void => {
    setSelectedId(id);
    setError(null);
    setSuccess(null);
    const p = (parts ?? []).find((x) => x.partId === id);
    if (!p) return;
    setCatalogNumber(p.catalogNumber);
    setName(p.name);
    setCategory(p.category);
    setManufacturer(p.manufacturer);
    setLocation(p.location ?? '');
    setCurrentQuantity(p.currentQuantity);
    setUnit(p.unit);
    setMinimumLevel(p.minimumLevel);
    setPurchasePrice(p.purchasePrice);
    setSalePrice(p.salePrice);
    setSupplierId(p.supplierId);
    setStatus(p.status);
  };

  const onSubmit = async (e: SubmitEvent): Promise<void> => {
    e.preventDefault();
    setError(null);
    setSuccess(null);

    if (!selectedId) {
      setError('Wybierz część');
      return;
    }
    if (
      !catalogNumber.trim() ||
      !name.trim() ||
      !category.trim() ||
      !manufacturer.trim() ||
      !unit.trim()
    ) {
      setError('Uzupełnij wymagane pola');
      return;
    }

    const updated: NewPart = {
      catalogNumber: catalogNumber.trim(),
      name: name.trim(),
      category: category.trim(),
      manufacturer: manufacturer.trim(),
      location: location.trim() || null,
      currentQuantity,
      unit: unit.trim(),
      minimumLevel,
      purchasePrice,
      salePrice,
      supplierId,
      status,
    };

    setBusy(true);
    try {
      if (selectedId < 0) {
        const supplierName =
          suppliers.find((s) => s.id === supplierId)?.name ?? `Dostawca #${supplierId}`;
        const saved = updateLocalPart(selectedId, updated, supplierName);
        setParts((prev) => (prev ?? []).map((p) => (p.partId === selectedId ? saved : p)));
        setSuccess('Zapisano zmiany.');
        setSelectedId(0);
        return;
      }
      const saved = await updatePart(selectedId, updated);
      setParts((prev) => (prev ?? []).map((p) => (p.partId === selectedId ? saved : p)));
      setSuccess('Zapisano zmiany.');
      setSelectedId(0);
    } catch (err) {
      if (err instanceof ApiError && (err.status === 404 || err.status === 405)) {
        const supplierName: string =
          suppliers.find((s) => s.id === supplierId)?.name ?? `Dostawca #${supplierId}`;
        const saved = updateLocalPart(selectedId, updated, supplierName);
        setParts((prev) => (prev ?? []).map((p) => (p.partId === selectedId ? saved : p)));
        setSuccess('Zapisano zmiany.');
        setSelectedId(0);
        return;
      }
      setError(err instanceof Error ? err.message : 'Nie udało się zapisać');
    } finally {
      setBusy(false);
    }
  };

  if (parts === null) return <div className="loading">LOADING. . .</div>;

  return (
    <>
      <h1 className="page-title">Modyfikuj wpis</h1>

      {error && <div className="error">{error}</div>}
      {success && <div className="success">{success}</div>}

      <div className="table-wrap" style={{ padding: 16 }}>
        <div className="field">
          <label>Część</label>
          <select value={selectedId} onChange={(e) => onSelect(Number(e.target.value))}>
            <option value={0}>- - - wybierz część - - -</option>
            {(parts ?? []).map((p) => (
              <option key={p.partId} value={p.partId}>
                {p.catalogNumber} - {p.name}
              </option>
            ))}
          </select>
        </div>

        {selectedId !== 0 && (
          <form onSubmit={onSubmit}>
            <div className="field">
              <label>Nr katalogowy</label>
              <input
                value={catalogNumber}
                onChange={(e) => setCatalogNumber(e.target.value)}
                required
              />
            </div>
            <div className="field">
              <label>Nazwa</label>
              <input value={name} onChange={(e) => setName(e.target.value)} required />
            </div>
            <div className="field">
              <label>Kategoria</label>
              <input value={category} onChange={(e) => setCategory(e.target.value)} required />
            </div>
            <div className="field">
              <label>Producent</label>
              <input
                value={manufacturer}
                onChange={(e) => setManufacturer(e.target.value)}
                required
              />
            </div>
            <div className="field">
              <label>Lokalizacja</label>
              <input value={location} onChange={(e) => setLocation(e.target.value)} />
            </div>
            <div className="field">
              <label>Ilość</label>
              <input
                type="number"
                min={0}
                value={currentQuantity}
                onChange={(e) => setCurrentQuantity(Number(e.target.value))}
              />
            </div>
            <div className="field">
              <label>Jednostka</label>
              <input value={unit} onChange={(e) => setUnit(e.target.value)} required />
            </div>
            <div className="field">
              <label>Minimum</label>
              <input
                type="number"
                min={0}
                value={minimumLevel}
                onChange={(e) => setMinimumLevel(Number(e.target.value))}
              />
            </div>
            <div className="field">
              <label>Cena zakupu</label>
              <input
                type="number"
                min={0}
                step="0.01"
                value={purchasePrice}
                onChange={(e) => setPurchasePrice(Number(e.target.value))}
              />
            </div>
            <div className="field">
              <label>Cena sprzedaży</label>
              <input
                type="number"
                min={0}
                step="0.01"
                value={salePrice}
                onChange={(e) => setSalePrice(Number(e.target.value))}
              />
            </div>
            <div className="field">
              <label>Dostawca</label>
              <select value={supplierId} onChange={(e) => setSupplierId(Number(e.target.value))}>
                {suppliers.map((s) => (
                  <option key={s.id} value={s.id}>
                    {s.name}
                  </option>
                ))}
              </select>
            </div>
            <div className="field">
              <label>Status</label>
              <select
                value={status}
                onChange={(e) => setStatus(Number(e.target.value) as PartStatusCode)}
              >
                {STATUS_OPTIONS.map((o) => (
                  <option key={o.code} value={o.code}>
                    {o.label}
                  </option>
                ))}
              </select>
            </div>

            <p style={{ margin: '8px 0', fontSize: '0.8rem', color: 'var(--muted)' }}>
              * — pole wymagane
            </p>

            <div style={{ display: 'flex', gap: 8, marginTop: 12 }}>
              <button className="btn" type="submit" disabled={busy}>
                {busy ? 'Zapisywanie. . .' : 'Zapisz zmiany'}
              </button>
              <button className="btn btn-secondary" type="button" onClick={() => onSelect(0)}>
                Anuluj
              </button>
            </div>
          </form>
        )}
      </div>
    </>
  );
}
