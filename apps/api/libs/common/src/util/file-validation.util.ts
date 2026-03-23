import { BadRequestException } from '@nestjs/common';

// Magic byte signatures for allowed file types
const IMAGE_SIGNATURES: { type: string; bytes: number[] }[] = [
  { type: 'image/jpeg', bytes: [0xff, 0xd8, 0xff] },
  { type: 'image/png', bytes: [0x89, 0x50, 0x4e, 0x47] },
  { type: 'image/webp', bytes: [0x52, 0x49, 0x46, 0x46] }, // RIFF header (WebP)
];

const VIDEO_SIGNATURES: { type: string; bytes: number[]; offset?: number }[] = [
  { type: 'video/mp4', bytes: [0x66, 0x74, 0x79, 0x70], offset: 4 }, // ftyp at offset 4
  { type: 'video/quicktime', bytes: [0x66, 0x74, 0x79, 0x70], offset: 4 },
  { type: 'video/webm', bytes: [0x1a, 0x45, 0xdf, 0xa3] }, // EBML header (WebM/MKV)
  { type: 'video/avi', bytes: [0x52, 0x49, 0x46, 0x46] }, // RIFF header (AVI)
  { type: 'video/mpeg', bytes: [0x00, 0x00, 0x01, 0xba] }, // MPEG-PS
];

function matchesSignature(
  buffer: Buffer,
  bytes: number[],
  offset: number = 0,
): boolean {
  if (buffer.length < offset + bytes.length) return false;
  return bytes.every((byte, i) => buffer[offset + i] === byte);
}

/**
 * Validates that the file buffer's magic bytes match an allowed image type.
 * Throws BadRequestException if the file content doesn't match any known image signature.
 */
export function validateImageMagicBytes(file: Express.Multer.File): void {
  if (!file.buffer || file.buffer.length < 4) {
    throw new BadRequestException('Invalid file: file is empty or too small');
  }

  const isValid = IMAGE_SIGNATURES.some((sig) =>
    matchesSignature(file.buffer, sig.bytes, 0),
  );

  if (!isValid) {
    throw new BadRequestException(
      'Invalid file content: file does not match any allowed image format (JPEG, PNG, WebP)',
    );
  }
}

/**
 * Validates that the file buffer's magic bytes match an allowed video type.
 * Throws BadRequestException if the file content doesn't match any known video signature.
 */
export function validateVideoMagicBytes(file: Express.Multer.File): void {
  if (!file.buffer || file.buffer.length < 12) {
    throw new BadRequestException('Invalid file: file is empty or too small');
  }

  const isValid = VIDEO_SIGNATURES.some((sig) =>
    matchesSignature(file.buffer, sig.bytes, sig.offset ?? 0),
  );

  if (!isValid) {
    throw new BadRequestException(
      'Invalid file content: file does not match any allowed video format',
    );
  }
}
