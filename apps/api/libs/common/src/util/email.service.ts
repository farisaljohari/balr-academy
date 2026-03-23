import { Injectable } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import * as nodemailer from 'nodemailer';
import * as path from 'path';

@Injectable()
export class EmailService {
  private smtpConfig: any;

  constructor(private readonly configService: ConfigService) {
    this.smtpConfig = {
      host: this.configService.get<string>('email-config.SMTP_HOST'),
      port: this.configService.get<number>('email-config.SMTP_PORT'),
      secure: this.configService.get<boolean>('email-config.SMTP_SECURE'),
      auth: {
        user: this.configService.get<string>('email-config.SMTP_USER'),
        pass: this.configService.get<string>('email-config.SMTP_PASSWORD'),
      },
    };
  }

  async sendOTPEmail(
    email: string,
    subject: string,
    message: string,
    purpose?: string,
    otpCode?: string,
  ): Promise<void> {
    const transporter = nodemailer.createTransport(this.smtpConfig);

    const logoPath = path.join(
      process.cwd(),
      'assets', 'balr_notification_logo.png',
    );

    const mailOptions: any = {
      from: '"BALR" <noreply@balr.com>',
      to: email,
      subject,
      text: message,
    };

    if (purpose && otpCode) {
      mailOptions.html = this.buildOtpHtmlTemplate(otpCode, purpose);
      mailOptions.attachments = [
        {
          filename: 'balr-logo.png',
          path: logoPath,
          cid: 'balr-logo',
        },
      ];
    }

    try {
      await transporter.sendMail(mailOptions);
    } catch (error) {
      console.error(`Failed to send email to ${email}:`, error.message);
    }
  }

  private buildOtpHtmlTemplate(otpCode: string, purpose: string): string {
    const purposeConfig = this.getPurposeConfig(purpose);

    return `
<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>${purposeConfig.heading}</title>
</head>
<body style="margin: 0; padding: 0; background-color: #0A0A0A; font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, 'Helvetica Neue', Arial, sans-serif;">
  <table role="presentation" width="100%" cellpadding="0" cellspacing="0" style="background-color: #0A0A0A; padding: 40px 0;">
    <tr>
      <td align="center">
        <table role="presentation" width="460" cellpadding="0" cellspacing="0" style="background-color: #111111; border-radius: 16px; overflow: hidden; border: 1px solid #1E1E1E;">

          <!-- Logo Section -->
          <tr>
            <td align="center" style="padding: 40px 40px 24px 40px; background: linear-gradient(180deg, #1A1714 0%, #111111 100%);">
              <img src="cid:balr-logo" alt="BALR" width="80" height="80" style="display: block; border-radius: 16px;" />
            </td>
          </tr>

          <!-- Heading -->
          <tr>
            <td align="center" style="padding: 0 40px 8px 40px;">
              <h1 style="margin: 0; font-size: 22px; font-weight: 700; color: #FFFFFF; letter-spacing: 0.5px;">
                ${purposeConfig.heading}
              </h1>
            </td>
          </tr>

          <!-- Subtitle -->
          <tr>
            <td align="center" style="padding: 0 40px 32px 40px;">
              <p style="margin: 0; font-size: 14px; color: #888888; line-height: 1.5;">
                ${purposeConfig.subtitle}
              </p>
            </td>
          </tr>

          <!-- OTP Code Box -->
          <tr>
            <td align="center" style="padding: 0 40px 12px 40px;">
              <table role="presentation" cellpadding="0" cellspacing="0" style="background-color: #1A1714; border: 2px solid #CE9F54; border-radius: 12px;">
                <tr>
                  <td style="padding: 20px 48px;">
                    <span style="font-size: 36px; font-weight: 700; color: #CE9F54; letter-spacing: 12px; font-family: 'Courier New', monospace;">
                      ${otpCode}
                    </span>
                  </td>
                </tr>
              </table>
            </td>
          </tr>

          <!-- Expiry Notice -->
          <tr>
            <td align="center" style="padding: 0 40px 36px 40px;">
              <p style="margin: 0; font-size: 12px; color: #CE9F54;">
                This code expires in 3 minutes
              </p>
            </td>
          </tr>

          <!-- Divider -->
          <tr>
            <td style="padding: 0 40px;">
              <hr style="border: none; border-top: 1px solid #1E1E1E; margin: 0;" />
            </td>
          </tr>

          <!-- Security Notice -->
          <tr>
            <td align="center" style="padding: 24px 40px 36px 40px;">
              <p style="margin: 0; font-size: 12px; color: #555555; line-height: 1.6;">
                If you didn't request this code, you can safely ignore this email.<br/>
                Never share your verification code with anyone.
              </p>
            </td>
          </tr>

          <!-- Footer -->
          <tr>
            <td align="center" style="padding: 20px 40px; background-color: #0D0D0D; border-top: 1px solid #1E1E1E;">
              <p style="margin: 0; font-size: 11px; color: #444444;">
                &copy; ${new Date().getFullYear()} BALR. All rights reserved.
              </p>
            </td>
          </tr>

        </table>
      </td>
    </tr>
  </table>
</body>
</html>`;
  }

  async sendAccountDeletedEmail(email: string, userName: string, deletionDate: Date): Promise<void> {
    const transporter = nodemailer.createTransport(this.smtpConfig);
    const logoPath = path.join(process.cwd(), 'assets', 'balr_notification_logo.png');

    const formattedDate = deletionDate.toLocaleDateString('en-US', {
      year: 'numeric',
      month: 'long',
      day: 'numeric',
    });

    const mailOptions = {
      from: '"BALR" <noreply@balr.com>',
      to: email,
      subject: 'Account Deletion Scheduled - BALR',
      text: `Hi ${userName}, your BALR account has been scheduled for deletion. Your data will be permanently removed on ${formattedDate}. You can reactivate your account by signing in before that date.`,
      html: this.buildNotificationHtmlTemplate({
        iconEmoji: '🗑️',
        heading: 'Account Deletion Scheduled',
        greeting: `Hi ${userName},`,
        bodyLines: [
          'Your BALR account has been scheduled for deletion.',
          'All your data will be permanently removed after the grace period.',
        ],
        highlightLabel: 'Permanent deletion date',
        highlightValue: formattedDate,
        highlightColor: '#E74C3C',
        ctaText: 'You can reactivate your account anytime before this date by simply signing in with your credentials.',
        footerNote: 'If you did not request this, please sign in immediately to secure your account.',
      }),
      attachments: [
        {
          filename: 'balr-logo.png',
          path: logoPath,
          cid: 'balr-logo',
        },
      ],
    };

    try {
      await transporter.sendMail(mailOptions);
    } catch (error) {
      console.error(`Failed to send account deletion email to ${email}:`, error.message);
    }
  }

  async sendAccountReactivatedEmail(email: string, userName: string): Promise<void> {
    const transporter = nodemailer.createTransport(this.smtpConfig);
    const logoPath = path.join(process.cwd(), 'assets', 'balr_notification_logo.png');

    const mailOptions = {
      from: '"BALR" <noreply@balr.com>',
      to: email,
      subject: 'Welcome Back! Account Reactivated - BALR',
      text: `Hi ${userName}, great news! Your BALR account has been successfully reactivated. Your data and profile have been fully restored. Welcome back!`,
      html: this.buildNotificationHtmlTemplate({
        iconEmoji: '🎉',
        heading: 'Welcome Back!',
        greeting: `Hi ${userName},`,
        bodyLines: [
          'Great news! Your BALR account has been successfully reactivated.',
          'Your data and profile have been fully restored.',
        ],
        highlightLabel: 'Account status',
        highlightValue: 'Active',
        highlightColor: '#2ECC71',
        ctaText: 'You can now sign in and continue using BALR as usual. We\'re glad to have you back!',
        footerNote: 'If you did not reactivate this account, please contact our support team immediately.',
      }),
      attachments: [
        {
          filename: 'balr-logo.png',
          path: logoPath,
          cid: 'balr-logo',
        },
      ],
    };

    try {
      await transporter.sendMail(mailOptions);
    } catch (error) {
      console.error(`Failed to send reactivation email to ${email}:`, error.message);
    }
  }

  private buildNotificationHtmlTemplate(config: {
    iconEmoji: string;
    heading: string;
    greeting: string;
    bodyLines: string[];
    highlightLabel: string;
    highlightValue: string;
    highlightColor: string;
    ctaText: string;
    footerNote: string;
  }): string {
    return `
<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>${config.heading}</title>
</head>
<body style="margin: 0; padding: 0; background-color: #0A0A0A; font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, 'Helvetica Neue', Arial, sans-serif;">
  <table role="presentation" width="100%" cellpadding="0" cellspacing="0" style="background-color: #0A0A0A; padding: 40px 0;">
    <tr>
      <td align="center">
        <table role="presentation" width="460" cellpadding="0" cellspacing="0" style="background-color: #111111; border-radius: 16px; overflow: hidden; border: 1px solid #1E1E1E;">

          <!-- Logo Section -->
          <tr>
            <td align="center" style="padding: 40px 40px 24px 40px; background: linear-gradient(180deg, #1A1714 0%, #111111 100%);">
              <img src="cid:balr-logo" alt="BALR" width="80" height="80" style="display: block; border-radius: 16px;" />
            </td>
          </tr>

          <!-- Icon -->
          <tr>
            <td align="center" style="padding: 0 40px 16px 40px;">
              <span style="font-size: 48px;">${config.iconEmoji}</span>
            </td>
          </tr>

          <!-- Heading -->
          <tr>
            <td align="center" style="padding: 0 40px 8px 40px;">
              <h1 style="margin: 0; font-size: 24px; font-weight: 700; color: #FFFFFF; letter-spacing: 0.5px;">
                ${config.heading}
              </h1>
            </td>
          </tr>

          <!-- Greeting -->
          <tr>
            <td style="padding: 16px 40px 0 40px;">
              <p style="margin: 0; font-size: 15px; color: #CCCCCC; font-weight: 600;">
                ${config.greeting}
              </p>
            </td>
          </tr>

          <!-- Body Text -->
          <tr>
            <td style="padding: 12px 40px 24px 40px;">
              ${config.bodyLines.map(line => `<p style="margin: 0 0 8px 0; font-size: 14px; color: #999999; line-height: 1.6;">${line}</p>`).join('')}
            </td>
          </tr>

          <!-- Highlight Box -->
          <tr>
            <td style="padding: 0 40px 24px 40px;">
              <table role="presentation" width="100%" cellpadding="0" cellspacing="0" style="background-color: #1A1A1A; border-radius: 12px; border: 1px solid #2A2A2A;">
                <tr>
                  <td style="padding: 20px 24px;">
                    <table role="presentation" width="100%" cellpadding="0" cellspacing="0">
                      <tr>
                        <td>
                          <p style="margin: 0 0 6px 0; font-size: 11px; color: #666666; text-transform: uppercase; letter-spacing: 1.5px; font-weight: 600;">
                            ${config.highlightLabel}
                          </p>
                          <p style="margin: 0; font-size: 20px; font-weight: 700; color: ${config.highlightColor}; letter-spacing: 0.5px;">
                            ${config.highlightValue}
                          </p>
                        </td>
                      </tr>
                    </table>
                  </td>
                </tr>
              </table>
            </td>
          </tr>

          <!-- CTA Text -->
          <tr>
            <td style="padding: 0 40px 28px 40px;">
              <p style="margin: 0; font-size: 14px; color: #CE9F54; line-height: 1.6;">
                ${config.ctaText}
              </p>
            </td>
          </tr>

          <!-- Divider -->
          <tr>
            <td style="padding: 0 40px;">
              <hr style="border: none; border-top: 1px solid #1E1E1E; margin: 0;" />
            </td>
          </tr>

          <!-- Security Notice -->
          <tr>
            <td align="center" style="padding: 24px 40px 28px 40px;">
              <p style="margin: 0; font-size: 12px; color: #555555; line-height: 1.6;">
                ${config.footerNote}
              </p>
            </td>
          </tr>

          <!-- Footer -->
          <tr>
            <td align="center" style="padding: 20px 40px; background-color: #0D0D0D; border-top: 1px solid #1E1E1E;">
              <p style="margin: 0; font-size: 11px; color: #444444;">
                &copy; ${new Date().getFullYear()} BALR. All rights reserved.
              </p>
            </td>
          </tr>

        </table>
      </td>
    </tr>
  </table>
</body>
</html>`;
  }

  private getPurposeConfig(purpose: string): { heading: string; subtitle: string } {
    switch (purpose) {
      case 'email_verification':
        return {
          heading: 'Verify Your Email',
          subtitle: 'Enter the code below to verify your email address and activate your account.',
        };
      case 'password_reset':
        return {
          heading: 'Reset Your Password',
          subtitle: 'Enter the code below to reset your password. If you didn\'t request this, ignore this email.',
        };
      case 'delete_account':
        return {
          heading: 'Confirm Account Deletion',
          subtitle: 'Enter the code below to confirm the deletion of your account. This action cannot be undone after the grace period.',
        };
      case 'change_password':
        return {
          heading: 'Confirm Password Change',
          subtitle: 'Enter the code below to confirm your password change.',
        };
      default:
        return {
          heading: 'Your Verification Code',
          subtitle: 'Use the code below to complete your request.',
        };
    }
  }
}
