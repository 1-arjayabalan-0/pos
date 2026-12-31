import { createItemSchema, itemIdParamsSchema, updateItemSchema } from './item.validators';

const minimalItem = {
  name: 'Sugar',
  sku: 'su-001',
  price: 45.5,
  stockQty: 10,
};

describe('item validators', () => {
  it('parses minimal create payload with defaults and normalized fields', () => {
    const result = createItemSchema.parse({
      ...minimalItem,
      name: '  Sugar  ',
      sku: ' su-001 ',
      category: '  ',
    });

    expect(result).toEqual({
      name: 'Sugar',
      sku: 'SU-001',
      category: null,
      unit: 'pcs',
      price: 45.5,
      stockQty: 10,
      status: true,
    });
  });

  it('keeps explicit category, unit, status, and trims text', () => {
    const result = createItemSchema.parse({
      ...minimalItem,
      category: ' Grocery ',
      unit: ' kg ',
      status: false,
    });

    expect(result.category).toBe('Grocery');
    expect(result.unit).toBe('kg');
    expect(result.status).toBe(false);
  });

  it('rejects missing name, invalid price, and invalid stock quantity', () => {
    expect(createItemSchema.safeParse({ ...minimalItem, name: '   ' }).success).toBe(false);
    expect(createItemSchema.safeParse({ ...minimalItem, price: -1 }).success).toBe(false);
    expect(createItemSchema.safeParse({ ...minimalItem, price: '45.50' }).success).toBe(false);
    expect(createItemSchema.safeParse({ ...minimalItem, stockQty: -0.01 }).success).toBe(false);
  });

  it('rejects prices and quantities with more than two decimals', () => {
    expect(createItemSchema.safeParse({ ...minimalItem, price: 12.345 }).success).toBe(false);
    expect(createItemSchema.safeParse({ ...minimalItem, stockQty: 1.999 }).success).toBe(false);
    expect(createItemSchema.safeParse({ ...minimalItem, price: 19.99 }).success).toBe(true);
  });

  it('enforces max lengths for name, sku, category, and unit', () => {
    expect(createItemSchema.safeParse({ ...minimalItem, name: 'a'.repeat(151) }).success).toBe(false);
    expect(createItemSchema.safeParse({ ...minimalItem, sku: 'a'.repeat(51) }).success).toBe(false);
    expect(createItemSchema.safeParse({ ...minimalItem, category: 'a'.repeat(101) }).success).toBe(false);
    expect(createItemSchema.safeParse({ ...minimalItem, unit: 'a'.repeat(21) }).success).toBe(false);
  });

  it('validates full update payloads like create payloads', () => {
    const result = updateItemSchema.parse({
      ...minimalItem,
      sku: 'tea-1',
      status: false,
    });

    expect(result.sku).toBe('TEA-1');
    expect(result.status).toBe(false);
    expect(updateItemSchema.safeParse({ sku: 'tea-1', price: 1, stockQty: 1 }).success).toBe(false);
  });

  it('coerces positive integer item ids and rejects invalid ids', () => {
    expect(itemIdParamsSchema.parse({ id: '42' })).toEqual({ id: 42 });
    expect(itemIdParamsSchema.safeParse({ id: '0' }).success).toBe(false);
    expect(itemIdParamsSchema.safeParse({ id: '-3' }).success).toBe(false);
    expect(itemIdParamsSchema.safeParse({ id: '1.5' }).success).toBe(false);
    expect(itemIdParamsSchema.safeParse({ id: 'abc' }).success).toBe(false);
  });
});
