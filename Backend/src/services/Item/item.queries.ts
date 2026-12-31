import type { Knex } from 'knex';
import type { CreateItemInput, UpdateItemInput } from '../../validators/item.validators';

type ItemWriteInput = CreateItemInput | UpdateItemInput;

function toItemColumns(input: ItemWriteInput) {
  return {
    name: input.name,
    sku: input.sku,
    category: input.category,
    unit: input.unit,
    price: input.price,
    stock_qty: input.stockQty,
    status: input.status,
  };
}

export function buildListItemsQuery(db: Knex): Knex.QueryBuilder {
  return db('items').select('*').orderBy('name', 'asc').orderBy('item_id', 'asc');
}

export function buildGetItemQuery(db: Knex, id: number): Knex.QueryBuilder {
  return db('items').select('*').where('item_id', id).first();
}

export function buildCreateItemQuery(db: Knex, input: ItemWriteInput): Knex.QueryBuilder {
  return db('items').insert(toItemColumns(input)).returning('*');
}

export function buildUpdateItemQuery(
  db: Knex,
  id: number,
  input: ItemWriteInput,
): Knex.QueryBuilder {
  return db('items')
    .where('item_id', id)
    .update({
      ...toItemColumns(input),
      updated_at: db.fn.now(),
    })
    .returning('*');
}

export function buildDeleteItemQuery(db: Knex, id: number): Knex.QueryBuilder {
  return db('items').where('item_id', id).del();
}
