// import { describe, it, expect } from 'vitest';
// import { parseDeliveryFile } from './parseDeliveryFile';
//
// const jsonOk = JSON.stringify({
//   supplierId: 3,
//   requestedAt: '2026-12-18T10:30:00',
//   expectedDeliveryDate: '2026-12-25',
//   priority: 1,
//   purchasedParts: [{ partId: 17, quantity: 50 }],
// });
//
// describe('parseDeliveryFile', () => {
//   it('parses valid JSON', () => {
//     const o = parseDeliveryFile('delivery.json', jsonOk);
//     expect(o.supplierId).toBe(3);
//     expect(o.priority).toBe(1);
//     expect(o.purchasedParts).toEqual([{ partId: 17, quantity: 50 }]);
//   });
//
//   it('throws on empty purchasedParts', () => {
//     const bad = JSON.stringify({
//       supplierId: 3,
//       requestedAt: '2026-12-18T10:30:00',
//       expectedDeliveryDate: '2026-12-25',
//       priority: 1,
//       purchasedParts: [],
//     });
//     expect(() => parseDeliveryFile('delivery.json', bad)).toThrow(/purchasedParts/);
//   });
//
//   it('throws on non-positive quantity', () => {
//     const bad = JSON.stringify({
//       supplierId: 3,
//       requestedAt: '2026-12-18T10:30:00',
//       expectedDeliveryDate: '2026-12-25',
//       priority: 1,
//       purchasedParts: [{ partId: 17, quantity: 0 }],
//     });
//     expect(() => parseDeliveryFile('delivery.json', bad)).toThrow(/ilość/i);
//   });
// });
