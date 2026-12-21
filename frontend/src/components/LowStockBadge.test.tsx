import { render, screen } from '@testing-library/react';
import { describe, it, expect } from 'vitest';
import { LowStockBadge } from './LowStockBadge';
import type { Part } from '../types/part';

const base: Part = {
  partId: 1,
  catalogNumber: 'X',
  name: 'X',
  category: 'X',
  manufacturer: 'X',
  location: null,
  currentQuantity: 5,
  unit: 'szt.',
  minimumLevel: 10,
  purchasePrice: 1,
  salePrice: 2,
  supplierId: 1,
  status: 3,
};

describe('LowStockBadge', (): void => {
  it('renders when quantity < minimumLevel', (): void => {
    render(<LowStockBadge part={{ ...base, currentQuantity: 5, minimumLevel: 10 }} />);
    expect(screen.getByText(/poniżej minimum/i)).toBeInTheDocument();
  });

  it('does not render when quantity >= minimumLevel', (): void => {
    const { container } = render(
      <LowStockBadge part={{ ...base, currentQuantity: 10, minimumLevel: 10 }} />,
    );
    expect(container).toBeEmptyDOMElement();
  });
});
