import { z } from 'zod';

const MAX_AMOUNT = 9_999_999_999.99;

const amountSchema = z
  .number({ invalid_type_error: 'must be a number' })
  .finite('must be a finite number')
  .nonnegative('must be zero or greater')
  .max(MAX_AMOUNT, `must be at most ${MAX_AMOUNT}`)
  .refine(
    (value) => Math.abs(value * 100 - Math.round(value * 100)) < 1e-8,
    'must have at most 2 decimal places',
  );

const categorySchema = z.preprocess(
  (value) => (typeof value === 'string' && value.trim() === '' ? null : value),
  z.string().trim().max(100).nullable().default(null),
);

export const createItemSchema = z.object({
  name: z.string().trim().min(1, 'name is required').max(150),
  sku: z
    .string()
    .trim()
    .min(1, 'sku is required')
    .max(50)
    .transform((value) => value.toUpperCase()),
  category: categorySchema,
  unit: z.string().trim().min(1, 'unit is required').max(20).default('pcs'),
  price: amountSchema,
  stockQty: amountSchema,
  status: z.boolean({ invalid_type_error: 'status must be a boolean' }).default(true),
});

export const updateItemSchema = createItemSchema;

export const itemIdParamsSchema = z.object({
  id: z.coerce.number().int('id must be an integer').positive('id must be positive'),
});

export type CreateItemInput = z.infer<typeof createItemSchema>;
export type UpdateItemInput = z.infer<typeof updateItemSchema>;
