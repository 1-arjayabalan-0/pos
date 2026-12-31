import type { CreateItemInput } from '../../validators/item.validators';
import {
  buildCreateItemQuery,
  buildDeleteItemQuery,
  buildGetItemQuery,
  buildListItemsQuery,
  buildUpdateItemQuery,
} from './item.queries';
import { itemService } from './item.service';

jest.mock('./item.queries', () => ({
  buildListItemsQuery: jest.fn(),
  buildGetItemQuery: jest.fn(),
  buildCreateItemQuery: jest.fn(),
  buildUpdateItemQuery: jest.fn(),
  buildDeleteItemQuery: jest.fn(),
}));

const mockBuildList = buildListItemsQuery as jest.Mock;
const mockBuildGet = buildGetItemQuery as jest.Mock;
const mockBuildCreate = buildCreateItemQuery as jest.Mock;
const mockBuildUpdate = buildUpdateItemQuery as jest.Mock;
const mockBuildDelete = buildDeleteItemQuery as jest.Mock;

const input: CreateItemInput = {
  name: 'Sugar',
  sku: 'SU-001',
  category: null,
  unit: 'pcs',
  price: 45.5,
  stockQty: 10,
  status: true,
};

const row = {
  item_id: 4,
  name: 'Sugar',
  sku: 'SU-001',
  category: null,
  unit: 'pcs',
  price: '45.50',
  stock_qty: '10.00',
  status: true,
  created_at: new Date('2026-12-31T09:00:00.000Z'),
  updated_at: new Date('2026-12-31T09:30:00.000Z'),
};

const expectedItem = {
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

beforeEach(() => {
  jest.clearAllMocks();
});

describe('item service', () => {
  it('lists and maps database rows to API items', async () => {
    mockBuildList.mockResolvedValue([row]);

    await expect(itemService.listItems()).resolves.toEqual([expectedItem]);
  });

  it('gets one item and throws 404 when missing', async () => {
    mockBuildGet.mockResolvedValue(row);
    await expect(itemService.getItemById(4)).resolves.toEqual(expectedItem);

    mockBuildGet.mockResolvedValue(undefined);
    await expect(itemService.getItemById(99)).rejects.toMatchObject({
      statusCode: 404,
      message: 'Item not found',
    });
  });

  it('creates an item and maps inserted row', async () => {
    mockBuildCreate.mockResolvedValue([row]);

    await expect(itemService.createItem(input)).resolves.toEqual(expectedItem);
    expect(mockBuildCreate).toHaveBeenCalledWith(expect.anything(), input);
  });

  it.each([2627, 2601])('maps SQL Server unique violation %s to 409', async (number) => {
    mockBuildCreate.mockRejectedValue({ number });

    await expect(itemService.createItem(input)).rejects.toMatchObject({
      statusCode: 409,
      message: 'An item with this SKU already exists',
    });
  });

  it('maps nested request errors to duplicate SKU conflict', async () => {
    mockBuildCreate.mockRejectedValue({ originalError: { info: { number: 2627 } } });

    await expect(itemService.createItem(input)).rejects.toMatchObject({
      statusCode: 409,
    });
  });

  it('updates an item and throws 404 when missing', async () => {
    mockBuildUpdate.mockResolvedValue([{ ...row, name: 'Brown Sugar' }]);

    await expect(itemService.updateItem(4, { ...input, name: 'Brown Sugar' })).resolves.toEqual({
      ...expectedItem,
      name: 'Brown Sugar',
    });
    expect(mockBuildUpdate).toHaveBeenCalledWith(expect.anything(), 4, {
      ...input,
      name: 'Brown Sugar',
    });

    mockBuildUpdate.mockResolvedValue([]);
    await expect(itemService.updateItem(99, input)).rejects.toMatchObject({
      statusCode: 404,
      message: 'Item not found',
    });
  });

  it('maps update duplicate SKU errors to 409', async () => {
    mockBuildUpdate.mockRejectedValue({ number: 2627 });

    await expect(itemService.updateItem(4, input)).rejects.toMatchObject({
      statusCode: 409,
      message: 'An item with this SKU already exists',
    });
  });

  it('deletes an existing item and throws 404 when missing', async () => {
    mockBuildDelete.mockResolvedValue(1);
    await expect(itemService.deleteItem(4)).resolves.toBeUndefined();
    expect(mockBuildDelete).toHaveBeenCalledWith(expect.anything(), 4);

    mockBuildDelete.mockResolvedValue(0);
    await expect(itemService.deleteItem(99)).rejects.toMatchObject({
      statusCode: 404,
      message: 'Item not found',
    });
  });
});
