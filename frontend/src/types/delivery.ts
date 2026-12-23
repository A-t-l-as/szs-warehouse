export interface DeliveryPartRow {
  partId: number;
  quantity: number;
}

export interface DeliveryOrder {
  supplierId: number;
  requestedAt: string;
  expectedDeliveryDate: string;
  priority: 1 | 2 | 3;
  purchasedParts: DeliveryPartRow[];
}

export interface OrderSubmit {
  supplierId: number;
  requestedAt: string;
  expectedDeliveryDate: string;
  priority: number;
  purchasedParts: { partId: number; currentQuantity: number }[];
}

export interface OrderSubmitWithNewParts extends OrderSubmit {
  unregisteredParts: {
    catalogNumber: string;
    name: string;
    category: string;
    manufacturer: string;
    location: string | null;
    currentQuantity: number;
    unit: string;
    minimumLevel: number;
    purchasePrice: number;
    salePrice: number;
    supplierId: number;
  }[];
}
