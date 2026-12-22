import { z } from 'zod';

export const sendOtpSchema = z.object({
  email: z.string().email('Valid email is required'),
  users: z.object({
    usertype: z.coerce.number().int().positive(),
  }),
});

export const verifyOTPAndRegisterSchema = z.object({
  email: z.string().email('Valid email is required'),
  otp:   z.string().length(6, 'OTP must be exactly 6 digits').regex(/^\d+$/, 'OTP must be numeric'),
  users: z.object({
    username: z.string().min(3).max(500),
    password: z.string().min(8, 'Password must be at least 8 characters'),
    usertype: z.coerce.number().int().positive(),
    mobileno: z.string().min(10).max(15).optional(),
    usercode: z.string().max(200).optional(),
    status:   z.coerce.number().int().default(1),
  }),
});

export const loginSchema = z.object({
  identifier: z.string().min(1, 'identifier is required'),
  password:   z.string().min(1, 'password is required'),
  usertype:   z.coerce.number().int().positive('usertype is required'),
});
