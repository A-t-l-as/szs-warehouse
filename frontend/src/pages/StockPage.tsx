import { type ChangeEvent, type ReactNode, useEffect, useMemo, useState } from 'react';
import { fetchParts } from '../api/parts.ts';
import { type Part } from '../types/part.ts';
import { filterParts } from '../lib/filterParts.ts';
import { sortParts } from '../lib/sortParts.ts';
import type { SortKey, SortDir } from '../lib/sortParts.ts';
import { StockTable } from '../components/StockTable.tsx';

type ColumnKey =
  | 'catalogNumber'
  | 'name'
  | 'category'
  | 'manufacturer'
  | 'currentQuantity'
  | 'minimumLevel'
  | 'purchasePrice'
  | 'salePrice'
  | 'status'
  | 'location'
  | 'supplierName';

const ALL_COLUMNS: { key: ColumnKey; label: string }[] = [
  { key: 'catalogNumber', label: 'NR katalogowy' },
  { key: 'name', label: 'Nazwa' },
  { key: 'category', label: 'Kategoria' },
  { key: 'manufacturer', label: 'Producent' },
  { key: 'currentQuantity', label: 'Ilość' },
  { key: 'minimumLevel', label: 'Min.' },
  { key: 'purchasePrice', label: 'Cena zakupu' },
  { key: 'salePrice', label: 'Cena sprzedaży' },
  { key: 'status', label: 'Status' },
  { key: 'location', label: 'Lokalizacja' },
  { key: 'supplierName', label: 'Dostawca' },
];

const VISIBLE_COLUMNS_KEY = 'szs.visibleColumns';

function loadVisibleColumns(): Set<ColumnKey> {
  try {
    const raw = localStorage.getItem(VISIBLE_COLUMNS_KEY);
    if (!raw) return new Set(ALL_COLUMNS.map((c) => c.key));
    const arr = JSON.parse(raw) as string[];
    if (!Array.isArray(arr)) return new Set(ALL_COLUMNS.map((c) => c.key));
    // tylko znane klucze (na wypadek zmiany ALL_COLUMNS)
    const valid = arr.filter((k): k is ColumnKey => ALL_COLUMNS.some((c) => c.key === k));
    return new Set(valid);
  } catch {
    return new Set(ALL_COLUMNS.map((c) => c.key));
  }
}

export function StockPage(): ReactNode {
  const [parts, setParts] = useState<Part[] | null>(null);
  const [error, setError] = useState<string | null>(null);
  const [query, setQuery] = useState<string>('');
  const [sortKey, setSortKey] = useState<SortKey>('name');
  const [sortDir, setSortDir] = useState<SortDir>('asc');
  const [visibleColumns, setVisibleColumns] = useState<Set<ColumnKey>>(loadVisibleColumns);

  useEffect((): (() => void) => {
    let cancelled: boolean = false;
    void fetchParts()
      .then((data: Part[]): void => {
        if (!cancelled) {
          setParts(data);
        }
      })
      .catch((e: unknown): void => {
        if (!cancelled) {
          setError(e instanceof Error ? e.message : String(e));
        }
      });
    return (): void => {
      cancelled = true;
    };
  }, []);
  useEffect((): void => {
    localStorage.setItem(VISIBLE_COLUMNS_KEY, JSON.stringify(Array.from(visibleColumns)));
  }, [visibleColumns]);

  const visible: Part[] = useMemo((): Part[] => {
    if (!parts) {
      return [];
    }
    return sortParts(filterParts(parts, query), sortKey, sortDir);
  }, [parts, query, sortKey, sortDir]);

  const onSort: (key: SortKey) => void = (key: SortKey): void => {
    if (key === sortKey) {
      setSortDir((d: SortDir): 'asc' | 'desc' => (d === 'asc' ? 'desc' : 'asc'));
    } else {
      setSortKey(key);
      setSortDir('asc');
    }
  };

  if (error) {
    return <div className="error">ERROR: {error}</div>;
  }
  if (parts === null) {
    return <div className="loading">LOADING. . .</div>;
  }

  return (
    <>
      <h1 className="page-title">Stan magazynu</h1>
      <div className="toolbar">
        <input
          type="search"
          placeholder="Wyszukaj. . ."
          value={query}
          onChange={(e: ChangeEvent<HTMLInputElement>): void => setQuery(e.target.value)}
        />
      </div>
      <div className="table-wrap">
        <div
          style={{
            display: 'flex',
            flexWrap: 'wrap',
            gap: 65,
            marginBottom: 9,
            marginLeft: 12,
            marginTop: 6,
          }}
        >
          {ALL_COLUMNS.map((c) => (
            <label
              key={c.key}
              style={{ display: 'flex', alignItems: 'center', gap: 4, fontSize: '0.85rem' }}
            >
              <input
                type="checkbox"
                checked={visibleColumns.has(c.key)}
                onChange={(e) => {
                  setVisibleColumns((prev) => {
                    const next = new Set(prev);
                    if (e.target.checked) next.add(c.key);
                    else next.delete(c.key);
                    return next;
                  });
                }}
                style={{ width: 18, height: 18, accentColor: 'var(--primary)', cursor: 'pointer' }}
              />
              {c.label}
            </label>
          ))}
        </div>
        <StockTable
          parts={visible}
          sortKey={sortKey}
          sortDir={sortDir}
          onSort={onSort}
          visibleColumns={visibleColumns}
        />{' '}
      </div>
    </>
  );
}
