import type { Knex } from 'knex';

export async function up(knex: Knex): Promise<void> {
  await knex.raw(`
    CREATE TABLE [dbo].[items] (
      [item_id] int IDENTITY(1,1) NOT NULL,
      [name] nvarchar(150) NOT NULL,
      [sku] nvarchar(50) NOT NULL,
      [category] nvarchar(100) NULL,
      [unit] nvarchar(20) NOT NULL CONSTRAINT [DF_items_unit] DEFAULT N'pcs',
      [price] decimal(12,2) NOT NULL CONSTRAINT [DF_items_price] DEFAULT (0),
      [stock_qty] decimal(12,2) NOT NULL CONSTRAINT [DF_items_stock_qty] DEFAULT (0),
      [status] bit NOT NULL CONSTRAINT [DF_items_status] DEFAULT (1),
      [created_at] datetime2(7) NOT NULL CONSTRAINT [DF_items_created_at] DEFAULT GETDATE(),
      [updated_at] datetime2(7) NOT NULL CONSTRAINT [DF_items_updated_at] DEFAULT GETDATE(),
      CONSTRAINT [items_pkey] PRIMARY KEY ([item_id]),
      CONSTRAINT [uq_items_sku] UNIQUE ([sku])
    );
  `);
}

export async function down(knex: Knex): Promise<void> {
  await knex.raw('DROP TABLE IF EXISTS [dbo].[items];');
}
