import { transporter } from '../config/mailer';
import { env } from '../config/env';
import { logger } from '../config/logger';

export interface SendMailOptions {
  to: string;
  subject: string;
  html: string;
  text?: string;
}

export const emailService = {
  async sendMail(options: SendMailOptions): Promise<void> {
    logger.info(`Sending email to ${options.to} — "${options.subject}"`);
    logger.info(`From: ${env.MAIL_FROM}`);
    await transporter.sendMail({
      from:    env.MAIL_FROM,
      to:      options.to,
      subject: options.subject,
      html:    options.html,
      text:    options.text,
    });
    logger.info(`Email sent to ${options.to} — "${options.subject}"`);
  },

  async sendDriverVerification(to: string, driverName: string, tempPassword: string, verifyUrl: string): Promise<void> {
    await emailService.sendMail({
      to,
      subject: 'Welcome to RestoreIndia — Verify Your Driver Account',
      text: `Hello ${driverName}, your account has been created.\nUsername: ${driverName}\nEmail: ${to}\nPassword: ${tempPassword}\nPlease verify your email to activate login: ${verifyUrl}`,
      html: `
        <div style="font-family:sans-serif;max-width:520px;margin:auto;padding:24px;border:1px solid #e5e7eb;border-radius:8px">
          <h2 style="color:#1f2937;margin-bottom:8px">RestoreIndia — Driver Account Created</h2>
          <p style="color:#4b5563">Hello <strong>${driverName}</strong>,</p>
          <p style="color:#4b5563">Your lorry driver account has been created. Use the login credentials below after verifying your email.</p>
          <table style="width:100%;margin:16px 0;border-collapse:collapse;border:1px solid #e5e7eb;border-radius:6px">
            <tr style="background:#f3f4f6">
              <td style="padding:10px 14px;color:#6b7280;font-size:13px;width:40%">Username</td>
              <td style="padding:10px 14px;font-weight:600;color:#1f2937">${driverName}</td>
            </tr>
            <tr>
              <td style="padding:10px 14px;color:#6b7280;font-size:13px">Email (Login ID)</td>
              <td style="padding:10px 14px;font-weight:600;color:#1f2937">${to}</td>
            </tr>
            <tr style="background:#f3f4f6">
              <td style="padding:10px 14px;color:#6b7280;font-size:13px">Password</td>
              <td style="padding:10px 14px;font-weight:700;color:#2563eb;letter-spacing:2px;font-size:16px">${tempPassword}</td>
            </tr>
          </table>
          <p style="color:#4b5563;font-size:13px;margin-bottom:20px">Click the button below to verify your email and activate your account.</p>
          <div style="text-align:center;margin:24px 0">
            <a href="${verifyUrl}" style="display:inline-block;padding:12px 28px;background:#2563eb;color:#fff;text-decoration:none;border-radius:6px;font-weight:600;font-size:15px">Verify My Email</a>
          </div>
          <p style="color:#9ca3af;font-size:12px">This verification link expires in <strong>24 hours</strong>. If you did not expect this email, please ignore it.</p>
        </div>`,
    });
  },

  async sendJobApplicationNotification(to: string, subject: string, message: string): Promise<void> {
    await emailService.sendMail({
      to,
      subject,
      html: `
        <div style="font-family:sans-serif;max-width:520px;margin:auto;padding:24px;border:1px solid #e5e7eb;border-radius:8px">
          <h2 style="color:#1f2937;margin-bottom:8px">RestoreIndia — Job Application Update</h2>
          <p style="color:#4b5563;font-size:15px;line-height:1.6">${message}</p>
          <p style="color:#9ca3af;font-size:12px;margin-top:24px">This is an automated notification from RestoreIndia.</p>
        </div>`,
    });
  },

  async sendHireThankYou(to: string, employerName: string): Promise<void> {
    await emailService.sendMail({
      to,
      subject: 'Thank you for hiring through Restore India',
      html: `
        <div style="font-family:sans-serif;max-width:520px;margin:auto;padding:24px;border:1px solid #e5e7eb;border-radius:8px">
          <h2 style="color:#1f2937;margin-bottom:8px">Thank You from Restore India</h2>
          <p style="color:#4b5563;font-size:15px;line-height:1.6">Dear ${employerName},</p>
          <p style="color:#4b5563;font-size:15px;line-height:1.6">
            Thank you for hiring through Restore India. Your support helps create employment opportunities
            and strengthens our local workforce and communities.
          </p>
          <p style="color:#4b5563;font-size:15px;line-height:1.6">
            We are grateful for your partnership in making a difference.
          </p>
          <p style="color:#9ca3af;font-size:12px;margin-top:24px">— The Restore India Team</p>
        </div>`,
    });
  },

  async sendOTP(to: string, otp: string): Promise<void> {
    await emailService.sendMail({
      to,
      subject: 'Your OTP for RestoreIndia Registration',
      text: `Your OTP is ${otp}. It expires in 10 minutes.`,
      html: `
        <div style="font-family:sans-serif;max-width:480px;margin:auto;padding:24px;border:1px solid #e5e7eb;border-radius:8px">
          <h2 style="color:#1f2937;margin-bottom:8px">RestoreIndia — Email Verification</h2>
          <p style="color:#4b5563">Use the OTP below to complete your registration:</p>
          <div style="text-align:center;margin:24px 0">
            <span style="font-size:36px;font-weight:bold;letter-spacing:12px;color:#2563eb">${otp}</span>
          </div>
          <p style="color:#4b5563">This code expires in <strong>10 minutes</strong>.</p>
          <p style="color:#9ca3af;font-size:12px">If you did not request this, please ignore this email.</p>
        </div>`,
    });
  },
};
