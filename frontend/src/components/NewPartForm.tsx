import { useState } from 'react';
import type { ReactNode, SubmitEvent } from 'react';
import type { NewPart, Part } from '../types/part';
import { saveLocalPart } from '../lib/localParts';
import { createPart } from '../api/parts';
import { ApiError } from '../api/http.ts';

export function NewPartForm({
  supplierId,
  supplierName,
  onCreated,
  onCancel,
}: {
  supplierId: number;
  supplierName: string;
  onCreated: (p: Part) => void;
  onCancel: () => void;
}): ReactNode {
  const [catalogNumber, setCatalogNumber] = useState('');
  const [name, setName] = useState('');
  const [category, setCategory] = useState('');
  const [manufacturer, setManufacturer] = useState('');
  const [location, setLocation] = useState('');
  const [currentQuantity, setCurrentQuantity] = useState(0);
  const [unit, setUnit] = useState('szt.');
  const [minimumLevel, setMinimumLevel] = useState(0);
  const [purchasePrice, setPurchasePrice] = useState(0);
  const [salePrice, setSalePrice] = useState(0);
  const [error, setError] = useState<string | null>(null);

  const onSubmit = async (e: SubmitEvent): Promise<void> => {
    e.preventDefault();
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
    const newPart: NewPart = {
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
      status: 1,
    };
    try {
      const saved = await createPart(newPart);
      onCreated(saved);
    } catch (err) {
      if (err instanceof ApiError && (err.status === 404 || err.status === 405)) {
        const saved = saveLocalPart(newPart, supplierName);
        onCreated(saved);
        return;
      }
      setError(err instanceof Error ? err.message : 'Nie udało się dodać części');
    }
  };

  return (
    <form className="table-wrap" style={{ padding: 16, marginTop: 12 }} onSubmit={onSubmit}>
      <h3 style={{ marginTop: 0 }}>Nowa część</h3>{' '}
      <div className="field">
        <label>Nr katalogowy *</label>
        <input
          value={catalogNumber}
          onChange={(e) => setCatalogNumber(e.target.value)}
          required={true}
        />
      </div>
      <div className="field">
        <label>Nazwa *</label>
        <input value={name} onChange={(e) => setName(e.target.value)} required={true} />
      </div>
      <div className="field">
        <label>Kategoria *</label>
        <input value={category} onChange={(e) => setCategory(e.target.value)} required={true} />
      </div>
      <div className="field">
        <label>Producent *</label>
        <input
          value={manufacturer}
          onChange={(e) => setManufacturer(e.target.value)}
          required={true}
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
        <label>Jednostka *</label>
        <input value={unit} onChange={(e) => setUnit(e.target.value)} required={true} />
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
      {error && <div className="error">{error}</div>}
      <div style={{ display: 'flex', gap: 8 }}>
        <button className="btn" type="submit">
          Dodaj część
        </button>
        <button className="btn btn-secondary" type="button" onClick={onCancel}>
          Anuluj
        </button>
        <p style={{ margin: '8px 0', fontSize: '1.5rem', color: 'var(--muted)' }}>
          * - pole wymagane
        </p>
      </div>
    </form>
  );
}
