import {type ChangeEvent, type ReactNode, useEffect, useMemo, useState} from "react";
import { fetchParts } from "../api/parts.ts";
import { type Part} from "../types/part.ts";
import { filterParts } from "../lib/filterParts.ts";
import { sortParts } from "../lib/sortParts.ts";
import type { SortKey, SortDir } from "../lib/sortParts.ts";
import { StockTable } from "../components/StockTable.tsx";

export function StockPage(): ReactNode {
  const [parts, setParts] = useState<Part[] | null>(null);
  const [error, setError] = useState<string | null>(null);
  const [query, setQuery] = useState<string>('');
  const [sortKey, setSortKey] = useState<SortKey>('name');
  const [sortDir, setSortDir] = useState<SortDir>('asc');

  useEffect((): () => void => {
    let cancelled: boolean = false;
    void fetchParts().then((data: Part[]): void => {
        if (!cancelled) {
          setParts(data);
        }
      }).catch((e: unknown): void => {
        if (!cancelled) {
          setError(e instanceof Error ? e.message : String(e));
        }
    })
    return (): void => {
      cancelled = true;
    }
  }, []);

  const visible: Part[] = useMemo((): Part[] => {
    if (!parts) {
      return [];
    }
    return sortParts(filterParts(parts, query), sortKey, sortDir);
  }, [parts, query, sortKey, sortDir]);

  const onSort: (key: SortKey) => void = (key: SortKey): void => {
    if (key === sortKey) {
      setSortDir((d: SortDir): 'asc' | 'desc'  => (d === 'asc' ? 'desc' : 'asc'));
    } else {
      setSortKey(key);
      setSortDir('asc');
    }
  }

  if (error) {
    return <div className="error">ERROR: {error}</div>;
  }
  if (parts === null) {
    return <div className="loading">LOADING. . .</div>
  }

  return (
    <div className="stock-page">
      <h1>Stan magazynu</h1>
      <input
        type="search"
        placeholder="Wyszukaj. . ."
        value={query}
        onChange={(e: ChangeEvent<HTMLInputElement, HTMLInputElement>): void => setQuery(e.target.value)}
        />
      <StockTable parts={visible} sortKey={sortKey} sortDir={sortDir} onSort={onSort}/>
    </div>
  )
}