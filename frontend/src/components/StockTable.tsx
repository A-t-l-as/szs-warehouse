import type { Part } from '../types/part.ts';
import { isBelowMinimum, mapStatus, PART_STATUS_LABEL_PL } from '../types/part.ts';
import type { SortKey, SortDir } from '../lib/sortParts.ts';
import { type ReactNode } from 'react';

interface Props {
  parts: Part[];
  sortKey: SortKey;
  sortDir: SortDir;
  onSort: (sortKey: SortKey) => void;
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

export function StockTable({ parts, sortKey, sortDir, onSort }: Props): ReactNode {
  return (
    <table className="stock-table">
      <thead>
        <tr>
          <th>#</th>
          {COLUMNS.map((c: { key: SortKey; label: string; align?: 'right' }) => (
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
              <td>{p.catalogNumber}</td>
              <td>{p.name}</td>
              <td>{p.category}</td>
              <td>{p.manufacturer}</td>
              <td style={{ textAlign: 'right' }}>
                {p.currentQuantity} {p.unit}
              </td>
              <td style={{ textAlign: 'right' }}>
                {p.minimumLevel} {p.unit}
              </td>
              <td style={{ textAlign: 'right' }}>{p.purchasePrice.toFixed(2)}</td>
              <td style={{ textAlign: 'right' }}>{p.salePrice.toFixed(2)}</td>
              <td>{PART_STATUS_LABEL_PL[mapStatus(p.status)]}</td>
              <td>{p.location ?? '---'}</td>
              <td>{p.supplierName}</td>
            </tr>
          );
        })}
      </tbody>
    </table>
  );
}
