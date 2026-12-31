import knex, { Knex } from 'knex';
import type { CreateItemInput } from '../../validators/item.validators';
import {
  buildCreateItemQuery,
  buildDeleteItemQuery,
  buildGetItemQuery,
  buildListItemsQuery,
  buildUpdateItemQuery,
} from './item.queries';

const db = knex({ client: 'mssql' });

const itemInput: CreateItemInput = {
  name: 'Sugar',
  sku: 'SU-001',
  category: null,
  unit: 'pcs',
  price: 45.5,
  stockQty: 10,
  status: true,
};

afterAll(async () => {
  await db.destroy();
});

function compile(builder: Knex.QueryBuilder) {
  return builder.toSQL();
}

describe('item SQL Server query builders', () => {
  it('builds ordered list query', () => {
    const query = compile(buildListItemsQuery(db));

    expect(query.sql).toBe('select * from [items] order by [name] asc, [item_id] asc');
    expect(query.bindings).toEqual([]);
  });

  it('builds item lookup by id', () => {
    const query = compile(buildGetItemQuery(db, 7));

    expect(query.sql).toBe('select top (?) * from [items] where [item_id] = ?');
    expect(query.bindings).toEqual([1, 7]);
  });

  it('builds insert with output inserted row', () => {
    const query = compile(buildCreateItemQuery(db, itemInput));

    expect(query.sql).toBe(
      'insert into [items] ([category], [name], [price], [sku], [status], [stock_qty], [unit]) output inserted.* values (?, ?, ?, ?, ?, ?, ?)',
    );
    expect(query.bindings).toEqual([null, 'Sugar', 45.5, 'SU-001', true, 10, 'pcs']);
  });

  it('builds update with refreshed timestamp and output inserted row', () => {
    const query = compile(buildUpdateItemQuery(db, 7, itemInput));

    expect(query.sql).toBe(
      'update [items] set [name] = ?, [sku] = ?, [category] = ?, [unit] = ?, [price] = ?, [stock_qty] = ?, [status] = ?, [updated_at] = CURRENT_TIMESTAMP output inserted.* where [item_id] = ?',
    );
    expect(query.bindings).toEqual(['Sugar', 'SU-001', null, 'pcs', 45.5, 10, true, 7]);
  });

  it('builds delete by id', () => {
    const query = compile(buildDeleteItemQuery(db, 7));

    expect(query.sql).toBe('delete from [items] where [item_id] = ?;select @@rowcount');
    expect(query.bindings).toEqual([7]);
  });
});
