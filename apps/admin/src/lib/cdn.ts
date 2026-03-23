/**
 * CDN utility functions for handling video URLs
 */

const CDN_BASE_URL = import.meta.env.VITE_CDN_BASE_URL || '';

/**
 * Gets the full CDN URL for a video
 * If the videoUrl already contains http/https, returns it as-is
 * Otherwise, prepends the CDN base URL
 */
export function getVideoUrl(videoUrl: string | null | undefined): string {
  if (!videoUrl) return '';

  // If URL already contains protocol, return as-is
  if (videoUrl.startsWith('http://') || videoUrl.startsWith('https://')) {
    return videoUrl;
  }

  // Remove leading slash if present to avoid double slashes
  const cleanPath = videoUrl.startsWith('/') ? videoUrl.slice(1) : videoUrl;

  // Prepend CDN base URL
  return `${CDN_BASE_URL}/${cleanPath}`;
}

/**
 * Checks if a URL is a full URL (contains protocol)
 */
export function isFullUrl(url: string | null | undefined): boolean {
  if (!url) return false;
  return url.startsWith('http://') || url.startsWith('https://');
}
