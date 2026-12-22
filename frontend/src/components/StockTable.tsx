import type { Part } from '../types/part.ts';
import { isBelowMinimum, mapStatus, PART_STATUS_LABEL_PL } from '../types/part.ts';
import type { SortKey, SortDir } from '../lib/sortParts.ts';
import { type ReactNode } from 'react';

interface Props {
  parts: Part[];
  sortKey: SortKey;
  sortDir: SortDir;
  onSort: (sortKey: SortKey) => void;
  visibleColumns: Set<string>;
}

const COLUMNS: { key: SortKey; label: string; align?: 'right' }[] = [
  { key: 'catalogNumber', label: 'NR katalogowy' },
  { key: 'name', label: 'Nazwa' },
  { key: 'category', label: 'Kategoria' },
  { key: 'manufacturer', label: 'Producent' },
  { key: 'currentQuantity', label: 'Ilość', align: 'right' },
  { key: 'minimumLevel', label: 'Min.', align: 'right' },
  { key: 'purchasePrice', label: 'Cena zakupu', align: 'right' },
  { key: 'salePrice', label: 'Cena sprzedaży', align: 'right' },
  { key: 'status', label: 'Status' },
  { key: 'location', label: 'Lokalizacja' },
  { key: 'supplierName', label: 'Dostawca' },
];

export function StockTable({ parts, sortKey, sortDir, onSort, visibleColumns }: Props): ReactNode {
  const visible = COLUMNS.filter((c) => visibleColumns.has(c.key));
  return (
    <table className="stock-table">
      <thead>
        <tr>
          <th>#</th>
          {visible.map((c) => (
            <th
              key={c.key}
              style={{ textAlign: c.align ?? 'left', cursor: 'pointer' }}
              onClick={(): void => onSort(c.key)}
            >
              {c.label}
              {sortKey === c.key ? (sortDir === 'asc' ? ' ▲' : ' ▼') : ''}
            </th>
          ))}
        </tr>
      </thead>
      <tbody>
        {parts.map((p: Part, index: number): ReactNode => {
          return (
            <tr
              key={p.partId}
              className={
                p.status === 4 ? 'row-archived' : isBelowMinimum(p) ? 'row-low' : undefined
              }
            >
              <td>{index + 1}</td>
              {visibleColumns.has('catalogNumber') && <td>{p.catalogNumber}</td>}
              {visibleColumns.has('name') && <td>{p.name}</td>}
              {visibleColumns.has('category') && <td>{p.category}</td>}
              {visibleColumns.has('manufacturer') && <td>{p.manufacturer}</td>}
              {visibleColumns.has('currentQuantity') && (
                <td style={{ textAlign: 'right' }}>
                  {p.currentQuantity} {p.unit}
                </td>
              )}
              {visibleColumns.has('minimumLevel') && (
                <td style={{ textAlign: 'right' }}>
                  {p.minimumLevel} {p.unit}
                </td>
              )}
              {visibleColumns.has('purchasePrice') && (
                <td style={{ textAlign: 'right' }}>{p.purchasePrice.toFixed(2)}</td>
              )}
              {visibleColumns.has('salePrice') && (
                <td style={{ textAlign: 'right' }}>{p.salePrice.toFixed(2)}</td>
              )}
              {visibleColumns.has('status') && <td>{PART_STATUS_LABEL_PL[mapStatus(p.status)]}</td>}
              {visibleColumns.has('location') && <td>{p.location ?? '---'}</td>}
              {visibleColumns.has('supplierName') && <td>{p.supplierName}</td>}
            </tr>
          );
        })}
      </tbody>
    </table>
  );
}
