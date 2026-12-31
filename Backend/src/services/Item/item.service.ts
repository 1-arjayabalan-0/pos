import { db } from '../../config/db';
import { AppError } from '../../utils/AppError';
import type { CreateItemInput, UpdateItemInput } from '../../validators/item.validators';
import {
  buildCreateItemQuery,
  buildDeleteItemQuery,
  buildGetItemQuery,
  buildListItemsQuery,
  buildUpdateItemQuery,
} from './item.queries';

export interface ItemDto {
  itemId: number;
  name: string;
  sku: string;
  category: string | null;
  unit: string;
  price: number;
  stockQty: number;
  status: boolean;
  createdAt: string;
  updatedAt: string;
}

type DbItemRow = Record<string, unknown>;

const ITEM_NOT_FOUND = 'Item not found';
const DUPLICATE_SKU = 'An item with this SKU already exists';

function firstRow(result: unknown): DbItemRow | undefined {
  if (Array.isArray(result)) {
    return result[0] as DbItemRow | undefined;
  }
  if (result && typeof result === 'object') {
    return result as DbItemRow;
  }
  return undefined;
}

function asIsoString(value: unknown): string {
  if (value instanceof Date) {
    return value.toISOString();
  }
  return new Date(String(value)).toISOString();
}

function mapItemRow(row: DbItemRow): ItemDto {
  return {
    itemId: Number(row.item_id),
    name: String(row.name),
    sku: String(row.sku),
    category: row.category == null ? null : String(row.category),
    unit: String(row.unit),
    price: Number(row.price),
    stockQty: Number(row.stock_qty),
    status: Boolean(Number(row.status)),
    createdAt: asIsoString(row.created_at),
    updatedAt: asIsoString(row.updated_at),
  };
}

function isUniqueConstraintError(err: unknown): boolean {
  if (!err || typeof err !== 'object') {
    return false;
  }
  const error = err as {
    number?: number;
    originalError?: { number?: number; info?: { number?: number } };
  };
  const number = error.number ?? error.originalError?.number ?? error.originalError?.info?.number;
  return number === 2601 || number === 2627;
}

export const itemService = {
  async listItems(): Promise<ItemDto[]> {
    const rows = (await buildListItemsQuery(db)) as unknown as DbItemRow[];
    return Array.isArray(rows) ? rows.map(mapItemRow) : [];
  },

  async getItemById(id: number): Promise<ItemDto> {
    const row = firstRow(await buildGetItemQuery(db, id));
    if (!row) {
      throw AppError.notFound(ITEM_NOT_FOUND);
    }
    return mapItemRow(row);
  },

  async createItem(input: CreateItemInput): Promise<ItemDto> {
    try {
      const row = firstRow(await buildCreateItemQuery(db, input));
      if (!row) {
        throw new Error('Item insert returned no row');
      }
      return mapItemRow(row);
    } catch (err) {
      if (isUniqueConstraintError(err)) {
        throw AppError.conflict(DUPLICATE_SKU);
      }
      throw err;
    }
  },

  async updateItem(id: number, input: UpdateItemInput): Promise<ItemDto> {
    try {
      const row = firstRow(await buildUpdateItemQuery(db, id, input));
      if (!row) {
        throw AppError.notFound(ITEM_NOT_FOUND);
      }
      return mapItemRow(row);
    } catch (err) {
      if (isUniqueConstraintError(err)) {
        throw AppError.conflict(DUPLICATE_SKU);
      }
      throw err;
    }
  },

  async deleteItem(id: number): Promise<void> {
    const deleted = Number(await buildDeleteItemQuery(db, id));
    if (deleted === 0) {
      throw AppError.notFound(ITEM_NOT_FOUND);
    }
  },
};
