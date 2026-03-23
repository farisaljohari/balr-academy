import { Injectable, Logger } from '@nestjs/common';
import { createCanvas, loadImage, Canvas } from 'canvas';
import * as path from 'path';
import * as fs from 'fs';

@Injectable()
export class NotificationBannerService {
  private readonly logger = new Logger(NotificationBannerService.name);

  private readonly WIDTH = 1200;
  private readonly HEIGHT = 628;

  private logoImage: any = null;
  private logoLoadAttempted = false;

  /**
   * Pre-load the BALR logo image from disk or remote URL
   */
  async loadLogo(): Promise<void> {
    if (this.logoLoadAttempted) return;
    this.logoLoadAttempted = true;

    try {
      // Try local logo first (process.cwd() = project root in Docker)
      const localPath = path.resolve(
        process.cwd(),
        'assets/balr_notification_logo.png',
      );
      if (fs.existsSync(localPath)) {
        this.logoImage = await loadImage(localPath);
        this.logger.log('Loaded BALR logo from local assets');
        return;
      }

      // Fallback: load from CloudFront/S3
      const cloudFrontDomain = process.env.CLOUDFRONT_DOMAIN;
      if (cloudFrontDomain) {
        const url = `https://${cloudFrontDomain}/drills/videos/balr-notification-logo.png`;
        this.logoImage = await loadImage(url);
        this.logger.log('Loaded BALR logo from CloudFront');
        return;
      }

      this.logger.warn('No BALR logo found — banners will use text fallback');
    } catch (error) {
      this.logger.warn(`Failed to load BALR logo: ${error.message}`);
    }
  }

  /**
   * Generate a premium 1200×628 notification banner as PNG Buffer
   */
  async generateBanner(
    title: string,
    subtitle: string,
  ): Promise<Buffer> {
    await this.loadLogo();

    const canvas = createCanvas(this.WIDTH, this.HEIGHT);
    const ctx = canvas.getContext('2d');

    // ── 1. Deep black gradient background ──
    const bgGrad = ctx.createLinearGradient(0, 0, this.WIDTH, this.HEIGHT);
    bgGrad.addColorStop(0, '#000000');
    bgGrad.addColorStop(0.5, '#050505');
    bgGrad.addColorStop(1, '#0a0a0a');
    ctx.fillStyle = bgGrad;
    ctx.fillRect(0, 0, this.WIDTH, this.HEIGHT);

    // ── 2. Vignette edges ──
    this.drawVignette(ctx);

    // ── 3. Radial glow behind logo area ──
    const glowX = this.WIDTH * 0.78;
    const glowY = this.HEIGHT * 0.48;
    const glowGrad = ctx.createRadialGradient(
      glowX, glowY, 0,
      glowX, glowY, 280,
    );
    glowGrad.addColorStop(0, 'rgba(201, 168, 76, 0.12)');
    glowGrad.addColorStop(0.4, 'rgba(201, 168, 76, 0.06)');
    glowGrad.addColorStop(1, 'rgba(201, 168, 76, 0)');
    ctx.fillStyle = glowGrad;
    ctx.fillRect(0, 0, this.WIDTH, this.HEIGHT);

    // ── 4. Soft bloom lighting (center) ──
    const bloomGrad = ctx.createRadialGradient(
      this.WIDTH * 0.4, this.HEIGHT * 0.5, 0,
      this.WIDTH * 0.4, this.HEIGHT * 0.5, 400,
    );
    bloomGrad.addColorStop(0, 'rgba(255, 255, 255, 0.02)');
    bloomGrad.addColorStop(1, 'rgba(255, 255, 255, 0)');
    ctx.fillStyle = bloomGrad;
    ctx.fillRect(0, 0, this.WIDTH, this.HEIGHT);

    // ── 5. Floating gold particles ──
    this.drawGoldParticles(ctx);

    // ── 5b. Brighter gradient behind title text for lock screen visibility ──
    this.drawTextBackdrop(ctx);

    // ── 6. Logo (right side) with glow + shadow ──
    this.drawLogo(ctx);

    // ── 7. Title text (left side, large bold white) ──
    const titleEndY = this.drawTitle(ctx, title);

    // ── 8. Subtitle text (left side, smaller soft gray) ──
    const subtitleEndY = this.drawSubtitle(ctx, subtitle, titleEndY);

    // ── 9. Subtle bottom accent line ──
    this.drawAccentLine(ctx, subtitleEndY);

    // Export as optimized PNG
    return canvas.toBuffer('image/png', {
      compressionLevel: 9,
      filters: Canvas.PNG_ALL_FILTERS,
    });
  }

  private drawVignette(ctx: any): void {
    // Top edge
    const topGrad = ctx.createLinearGradient(0, 0, 0, 120);
    topGrad.addColorStop(0, 'rgba(0, 0, 0, 0.4)');
    topGrad.addColorStop(1, 'rgba(0, 0, 0, 0)');
    ctx.fillStyle = topGrad;
    ctx.fillRect(0, 0, this.WIDTH, 120);

    // Bottom edge
    const botGrad = ctx.createLinearGradient(0, this.HEIGHT - 120, 0, this.HEIGHT);
    botGrad.addColorStop(0, 'rgba(0, 0, 0, 0)');
    botGrad.addColorStop(1, 'rgba(0, 0, 0, 0.4)');
    ctx.fillStyle = botGrad;
    ctx.fillRect(0, this.HEIGHT - 120, this.WIDTH, 120);

    // Left edge
    const leftGrad = ctx.createLinearGradient(0, 0, 100, 0);
    leftGrad.addColorStop(0, 'rgba(0, 0, 0, 0.3)');
    leftGrad.addColorStop(1, 'rgba(0, 0, 0, 0)');
    ctx.fillStyle = leftGrad;
    ctx.fillRect(0, 0, 100, this.HEIGHT);

    // Right edge
    const rightGrad = ctx.createLinearGradient(this.WIDTH - 100, 0, this.WIDTH, 0);
    rightGrad.addColorStop(0, 'rgba(0, 0, 0, 0)');
    rightGrad.addColorStop(1, 'rgba(0, 0, 0, 0.3)');
    ctx.fillStyle = rightGrad;
    ctx.fillRect(this.WIDTH - 100, 0, 100, this.HEIGHT);
  }

  private drawGoldParticles(ctx: any): void {
    const particles = [
      // Large particles
      { x: 0.15, y: 0.12, r: 4, a: 0.7 },
      { x: 0.25, y: 0.85, r: 3.5, a: 0.5 },
      { x: 0.68, y: 0.08, r: 5, a: 0.8 },
      { x: 0.82, y: 0.15, r: 6, a: 0.6 },
      { x: 0.90, y: 0.78, r: 4.5, a: 0.5 },
      { x: 0.72, y: 0.90, r: 5.5, a: 0.4 },
      // Medium particles
      { x: 0.10, y: 0.55, r: 2.5, a: 0.4 },
      { x: 0.35, y: 0.22, r: 3, a: 0.5 },
      { x: 0.55, y: 0.15, r: 2, a: 0.6 },
      { x: 0.88, y: 0.45, r: 3, a: 0.4 },
      { x: 0.78, y: 0.65, r: 2.5, a: 0.5 },
      { x: 0.62, y: 0.82, r: 3, a: 0.3 },
      // Small particles (sparkle dust)
      { x: 0.20, y: 0.40, r: 1.5, a: 0.3 },
      { x: 0.42, y: 0.70, r: 1.5, a: 0.4 },
      { x: 0.58, y: 0.35, r: 1, a: 0.5 },
      { x: 0.75, y: 0.30, r: 2, a: 0.6 },
      { x: 0.85, y: 0.88, r: 1.5, a: 0.3 },
      { x: 0.30, y: 0.92, r: 2, a: 0.4 },
      { x: 0.48, y: 0.08, r: 1.5, a: 0.5 },
      { x: 0.95, y: 0.55, r: 2, a: 0.3 },
    ];

    for (const p of particles) {
      const x = this.WIDTH * p.x;
      const y = this.HEIGHT * p.y;

      // Soft glow around particle
      const glowGrad = ctx.createRadialGradient(x, y, 0, x, y, p.r * 4);
      glowGrad.addColorStop(0, `rgba(201, 168, 76, ${p.a * 0.3})`);
      glowGrad.addColorStop(1, 'rgba(201, 168, 76, 0)');
      ctx.fillStyle = glowGrad;
      ctx.beginPath();
      ctx.arc(x, y, p.r * 4, 0, Math.PI * 2);
      ctx.fill();

      // Bright core
      ctx.fillStyle = `rgba(201, 168, 76, ${p.a})`;
      ctx.beginPath();
      ctx.arc(x, y, p.r, 0, Math.PI * 2);
      ctx.fill();
    }
  }

  private drawLogo(ctx: any): void {
    const logoSize = 200;
    const logoX = this.WIDTH - logoSize - 100;
    const logoY = (this.HEIGHT - logoSize) / 2;
    const centerX = logoX + logoSize / 2;
    const centerY = logoY + logoSize / 2;

    // Shadow under logo
    ctx.save();
    ctx.shadowColor = 'rgba(0, 0, 0, 0.6)';
    ctx.shadowBlur = 40;
    ctx.shadowOffsetX = 0;
    ctx.shadowOffsetY = 8;

    if (this.logoImage) {
      // Draw actual logo image
      ctx.drawImage(this.logoImage, logoX, logoY, logoSize, logoSize);
    } else {
      // Text fallback: circular badge with "BALR"
      ctx.beginPath();
      ctx.arc(centerX, centerY, logoSize / 2, 0, Math.PI * 2);
      ctx.fillStyle = 'rgba(201, 168, 76, 0.08)';
      ctx.fill();

      ctx.fillStyle = '#C9A84C';
      ctx.font = 'bold 56px "Helvetica Neue", Helvetica, Arial, sans-serif';
      ctx.textAlign = 'center';
      ctx.textBaseline = 'middle';
      ctx.fillText('BALR', centerX, centerY - 10);

      ctx.fillStyle = 'rgba(201, 168, 76, 0.7)';
      ctx.font = '16px "Helvetica Neue", Helvetica, Arial, sans-serif';
      ctx.fillText('SOCCER TRAINING', centerX, centerY + 30);
    }

    ctx.restore();
  }

  private drawTitle(ctx: any, title: string): number {
    const x = 80;
    const y = this.HEIGHT * 0.15;
    const maxWidth = this.WIDTH * 0.52;

    // Text shadow for depth
    ctx.save();
    ctx.shadowColor = 'rgba(0, 0, 0, 0.5)';
    ctx.shadowBlur = 12;
    ctx.shadowOffsetY = 2;

    ctx.fillStyle = '#FFFFFF';
    ctx.font = 'bold 52px "Helvetica Neue", Helvetica, Arial, sans-serif';
    ctx.textAlign = 'left';
    ctx.textBaseline = 'middle';

    // Word-wrap if needed
    const words = title.split(' ');
    let line = '';
    let lineY = y;
    const lineHeight = 62;

    for (const word of words) {
      const testLine = line ? `${line} ${word}` : word;
      const metrics = ctx.measureText(testLine);
      if (metrics.width > maxWidth && line) {
        ctx.fillText(line, x, lineY);
        line = word;
        lineY += lineHeight;
      } else {
        line = testLine;
      }
    }
    ctx.fillText(line, x, lineY);

    ctx.restore();

    // Return the Y position where the title ended
    return lineY;
  }

  private drawSubtitle(ctx: any, subtitle: string, titleEndY: number): number {
    const x = 80;
    const maxWidth = this.WIDTH * 0.52;

    ctx.save();
    ctx.shadowColor = 'rgba(0, 0, 0, 0.3)';
    ctx.shadowBlur = 8;
    ctx.shadowOffsetY = 1;

    ctx.fillStyle = 'rgba(255, 255, 255, 0.6)';
    ctx.font = '28px "Helvetica Neue", Helvetica, Arial, sans-serif';
    ctx.textAlign = 'left';
    ctx.textBaseline = 'middle';

    // Position dynamically below where the title ended (with 30px gap)
    const y = titleEndY + 50;

    const words = subtitle.split(' ');
    let line = '';
    let lineY = y;
    const lineHeight = 36;

    for (const word of words) {
      const testLine = line ? `${line} ${word}` : word;
      const metrics = ctx.measureText(testLine);
      if (metrics.width > maxWidth && line) {
        ctx.fillText(line, x, lineY);
        line = word;
        lineY += lineHeight;
      } else {
        line = testLine;
      }
    }
    ctx.fillText(line, x, lineY);

    ctx.restore();

    // Return the Y position where the subtitle ended
    return lineY;
  }

  private drawTextBackdrop(ctx: any): void {
    // Subtle bright gradient behind the title/subtitle area
    // Improves text contrast on dark lock screens
    const grad = ctx.createLinearGradient(0, 0, 0, this.HEIGHT * 0.45);
    grad.addColorStop(0, 'rgba(255, 255, 255, 0.04)');
    grad.addColorStop(0.5, 'rgba(255, 255, 255, 0.02)');
    grad.addColorStop(1, 'rgba(255, 255, 255, 0)');
    ctx.fillStyle = grad;
    ctx.fillRect(40, 0, this.WIDTH * 0.55, this.HEIGHT * 0.45);

    // Soft radial glow centered on the title area
    const glowGrad = ctx.createRadialGradient(
      this.WIDTH * 0.28, this.HEIGHT * 0.2, 0,
      this.WIDTH * 0.28, this.HEIGHT * 0.2, 300,
    );
    glowGrad.addColorStop(0, 'rgba(255, 255, 255, 0.05)');
    glowGrad.addColorStop(0.6, 'rgba(255, 255, 255, 0.02)');
    glowGrad.addColorStop(1, 'rgba(255, 255, 255, 0)');
    ctx.fillStyle = glowGrad;
    ctx.fillRect(0, 0, this.WIDTH * 0.6, this.HEIGHT * 0.45);
  }

  private drawAccentLine(ctx: any, subtitleEndY: number): void {
    const lineY = subtitleEndY + 30;
    const gradient = ctx.createLinearGradient(80, 0, 400, 0);
    gradient.addColorStop(0, 'rgba(201, 168, 76, 0.6)');
    gradient.addColorStop(1, 'rgba(201, 168, 76, 0)');
    ctx.fillStyle = gradient;
    ctx.fillRect(80, lineY, 320, 2);
  }
}
