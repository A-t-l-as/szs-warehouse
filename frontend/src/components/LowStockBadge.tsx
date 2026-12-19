import { isBelowMinimum, type Part } from "../types/part.ts";
import type { ReactNode } from "react";

export function  LowStockBadge({ part }: { part : Part }): ReactNode {
  if (!isBelowMinimum(part)) {
    return  null;
  }
  return (
    <span
      className="low-stock-badge"
      title={`Stan ${part.currentQuantity} < minimum ${part.minimumLevel}`}
      >
      poniżej minimum
    </span>
  )
}