import request from 'supertest';
import { buildApp } from '../../../app';
import { itemService } from '../../../services/Item/item.service';
import { AppError } from '../../../utils/AppError';

jest.mock('../../../services/Item/item.service', () => ({
  itemService: {
    listItems: jest.fn(),
    getItemById: jest.fn(),
    createItem: jest.fn(),
    updateItem: jest.fn(),
    deleteItem: jest.fn(),
  },
}));

const service = itemService as jest.Mocked<typeof itemService>;
const app = buildApp();

const item = {
  itemId: 4,
  name: 'Sugar',
  sku: 'SU-001',
  category: null,
  unit: 'pcs',
  price: 45.5,
  stockQty: 10,
  status: true,
  createdAt: '2026-12-31T09:00:00.000Z',
  updatedAt: '2026-12-31T09:30:00.000Z',
};

const validPayload = {
  name: ' Sugar ',
  sku: 'su-001',
  price: 45.5,
  stockQty: 10,
};

const normalizedPayload = {
  name: 'Sugar',
  sku: 'SU-001',
  category: null,
  unit: 'pcs',
  price: 45.5,
  stockQty: 10,
  status: true,
};

beforeEach(() => {
  jest.clearAllMocks();
});

describe('item routes', () => {
  it('lists items', async () => {
    service.listItems.mockResolvedValue([item]);

    const res = await request(app).get('/api/v1/items');

    expect(res.status).toBe(200);
    expect(res.body).toEqual({ success: true, message: 'Items fetched', data: [item] });
  });

  it('gets one item and validates the id', async () => {
    service.getItemById.mockResolvedValue(item);

    const res = await request(app).get('/api/v1/items/4');
    expect(res.status).toBe(200);
    expect(res.body).toEqual({ success: true, message: 'Item fetched', data: item });
    expect(service.getItemById).toHaveBeenCalledWith(4);

    const invalid = await request(app).get('/api/v1/items/abc');
    expect(invalid.status).toBe(400);
    expect(invalid.body).toMatchObject({ success: false, message: 'Validation failed' });
    expect(service.getItemById).toHaveBeenCalledTimes(1);
  });

  it('returns 404 when item is missing', async () => {
    service.getItemById.mockRejectedValue(AppError.notFound('Item not found'));

    const res = await request(app).get('/api/v1/items/99');

    expect(res.status).toBe(404);
    expect(res.body).toEqual({ success: false, message: 'Item not found' });
  });

  it('creates an item with normalized validated payload', async () => {
    service.createItem.mockResolvedValue(item);

    const res = await request(app).post('/api/v1/items').send(validPayload);

    expect(res.status).toBe(201);
    expect(res.body).toEqual({ success: true, message: 'Item created', data: item });
    expect(service.createItem).toHaveBeenCalledWith(normalizedPayload);
  });

  it('returns validation errors for invalid create payload', async () => {
    const res = await request(app)
      .post('/api/v1/items')
      .send({ name: '   ', sku: 'su-001', price: -1, stockQty: 10 });

    expect(res.status).toBe(400);
    expect(res.body).toMatchObject({ success: false, message: 'Validation failed' });
    expect(res.body.errors).toHaveProperty('name');
    expect(res.body.errors).toHaveProperty('price');
    expect(service.createItem).not.toHaveBeenCalled();
  });

  it('returns 409 for duplicate sku conflicts', async () => {
    service.createItem.mockRejectedValue(AppError.conflict('An item with this SKU already exists'));

    const res = await request(app).post('/api/v1/items').send(validPayload);

    expect(res.status).toBe(409);
    expect(res.body).toEqual({
      success: false,
      message: 'An item with this SKU already exists',
    });
  });

  it('updates an item', async () => {
    service.updateItem.mockResolvedValue({ ...item, name: 'Brown Sugar' });

    const res = await request(app)
      .put('/api/v1/items/4')
      .send({ ...validPayload, name: 'Brown Sugar' });

    expect(res.status).toBe(200);
    expect(res.body).toEqual({
      success: true,
      message: 'Item updated',
      data: { ...item, name: 'Brown Sugar' },
    });
    expect(service.updateItem).toHaveBeenCalledWith(4, {
      ...normalizedPayload,
      name: 'Brown Sugar',
    });
  });

  it('deletes an item with no content', async () => {
    service.deleteItem.mockResolvedValue(undefined);

    const res = await request(app).delete('/api/v1/items/4');

    expect(res.status).toBe(204);
    expect(res.text).toBe('');
    expect(service.deleteItem).toHaveBeenCalledWith(4);
  });

  it('returns 404 when deleting a missing item', async () => {
    service.deleteItem.mockRejectedValue(AppError.notFound('Item not found'));

    const res = await request(app).delete('/api/v1/items/99');

    expect(res.status).toBe(404);
    expect(res.body).toEqual({ success: false, message: 'Item not found' });
  });
});
