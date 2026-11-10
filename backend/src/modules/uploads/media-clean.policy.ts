/**
 * Rewrites an uploaded photo to hold only what is needed to display it. A file that merely starts
 * like a JPEG could carry a script after the image, and phone photos carry GPS and device details
 * in their metadata, so segments are kept from an allow-list and everything else is dropped.
 *
 * The pixels are copied, not decoded and re-encoded: decoding a 12 MP photo in JavaScript would
 * hold the API's only thread for seconds, and the structure check gives the same protection for
 * files that are served with their exact type, `nosniff` and a sandboxing CSP.
 */

/** Far beyond any phone camera; refuses files that claim absurd sizes to exhaust a viewer. */
export const MAX_IMAGE_SIDE = 12_000;

const JPEG_EOI = Buffer.from([0xff, 0xd9]);
/** DQT, DHT, DAC, DRI, DNL: the tables a decoder needs. SOF and SOS are handled separately. */
const JPEG_TABLES = new Set([0xdb, 0xc4, 0xcc, 0xdd, 0xdc]);

const isSof = (m: number) => m >= 0xc0 && m <= 0xcf && m !== 0xc4 && m !== 0xc8 && m !== 0xcc;
const startsWith = (b: Buffer, text: string) =>
  b.length >= text.length && b.subarray(0, text.length).toString('latin1') === text;

/** The EXIF orientation (1-8) in an APP1 payload; 1 when absent or unreadable. */
export function exifOrientation(payload: Buffer): number {
  if (!startsWith(payload, 'Exif\0\0') || payload.length < 14) return 1;
  const tiff = payload.subarray(6);
  const order = tiff.subarray(0, 2).toString('latin1');
  if (order !== 'II' && order !== 'MM') return 1;
  const u16 = (at: number) => (order === 'II' ? tiff.readUInt16LE(at) : tiff.readUInt16BE(at));
  const u32 = (at: number) => (order === 'II' ? tiff.readUInt32LE(at) : tiff.readUInt32BE(at));
  if (u16(2) !== 42) return 1;
  const ifd = u32(4);
  if (ifd + 2 > tiff.length) return 1;
  const count = u16(ifd);
  for (let n = 0; n < count; n += 1) {
    const entry = ifd + 2 + n * 12;
    if (entry + 12 > tiff.length) return 1;
    if (u16(entry) === 0x0112) {
      const value = u16(entry + 8);
      return value >= 1 && value <= 8 ? value : 1;
    }
  }
  return 1;
}

/** An APP1 segment holding only the orientation, so photos stay upright without other metadata. */
function orientationSegment(orientation: number): Buffer {
  const out = Buffer.alloc(36);
  out.writeUInt16BE(0xffe1, 0);
  out.writeUInt16BE(34, 2);
  out.write('Exif\0\0', 4, 'latin1');
  out.write('MM', 10, 'latin1');
  out.writeUInt16BE(42, 12);
  out.writeUInt32BE(8, 14); // first IFD right after the header
  out.writeUInt16BE(1, 18); // one entry
  out.writeUInt16BE(0x0112, 20); // Orientation
  out.writeUInt16BE(3, 22); // SHORT
  out.writeUInt32BE(1, 24); // one value
  out.writeUInt16BE(orientation, 28);
  return out; // the remaining bytes stay zero: value padding and "no next IFD"
}

/** Where the entropy-coded data after an SOS ends: the next real marker, or -1 if none. */
function endOfScan(b: Buffer, from: number): number {
  for (let i = from; i + 1 < b.length; i += 1) {
    if (b[i] !== 0xff) continue;
    const next = b[i + 1];
    const inData = next === 0x00 || next === 0xff || (next >= 0xd0 && next <= 0xd7);
    if (!inData) return i;
  }
  return -1;
}

function cleanJpeg(b: Buffer): Buffer | null {
  const out: Buffer[] = [b.subarray(0, 2)];
  let insertAt = 1;
  let orientation = 1;
  let frame = false;
  let scan = false;
  let i = 2;

  for (;;) {
    if (b[i] !== 0xff) return null;
    let at = i + 1;
    while (b[at] === 0xff) at += 1; // fill bytes before a marker
    const marker = b[at];
    if (marker === undefined) return null; // ran out before the end marker: incomplete
    if (marker === 0xd9) break;
    if (at + 3 > b.length) return null;

    const length = b.readUInt16BE(at + 1);
    const end = at + 1 + length;
    if (length < 2 || end > b.length) return null;
    const payload = b.subarray(at + 3, end);
    const segment = Buffer.concat([Buffer.from([0xff, marker]), b.subarray(at + 1, end)]);
    i = end;

    if (marker === 0xda) {
      const stop = endOfScan(b, end);
      if (stop < 0) return null;
      out.push(segment, b.subarray(end, stop));
      scan = true;
      i = stop;
    } else if (isSof(marker)) {
      if (frame || payload.length < 5) return null;
      const height = payload.readUInt16BE(1);
      const width = payload.readUInt16BE(3);
      if (!height || !width || height > MAX_IMAGE_SIDE || width > MAX_IMAGE_SIDE) return null;
      frame = true;
      out.push(segment);
    } else if (JPEG_TABLES.has(marker)) {
      out.push(segment);
    } else if (marker === 0xe0 && startsWith(payload, 'JFIF\0')) {
      if (out.length === 1) insertAt = 2; // JFIF must stay first
      out.push(segment);
    } else if (marker === 0xee && startsWith(payload, 'Adobe')) {
      out.push(segment); // says how the colours are stored, so decoding needs it
    } else if (marker === 0xe1) {
      orientation = Math.max(orientation, exifOrientation(payload));
    } else if (marker < 0xc0 || (marker >= 0xd0 && marker <= 0xd8)) {
      return null; // no length-carrying segment uses these
    }
    // Anything else (other APPn, comments) is dropped.
  }

  if (!frame || !scan) return null;
  if (orientation !== 1) out.splice(insertAt, 0, orientationSegment(orientation));
  out.push(JPEG_EOI); // whatever follows the end marker is not part of the image
  return Buffer.concat(out);
}

const PNG_SIGNATURE = Buffer.from([0x89, 0x50, 0x4e, 0x47, 0x0d, 0x0a, 0x1a, 0x0a]);
const PNG_KEEP = new Set(['PLTE', 'IDAT', 'tRNS', 'gAMA', 'cHRM', 'sRGB', 'sBIT', 'pHYs', 'bKGD']);

function cleanPng(b: Buffer): Buffer | null {
  if (b.length < PNG_SIGNATURE.length || !b.subarray(0, 8).equals(PNG_SIGNATURE)) return null;
  const out: Buffer[] = [PNG_SIGNATURE];
  let hasData = false;
  let i = PNG_SIGNATURE.length;

  for (;;) {
    if (i + 12 > b.length) return null; // ran out before IEND: incomplete
    const length = b.readUInt32BE(i);
    const end = i + 12 + length;
    if (end > b.length) return null;
    const type = b.subarray(i + 4, i + 8).toString('latin1');

    if (out.length === 1) {
      if (type !== 'IHDR' || length !== 13) return null;
      const width = b.readUInt32BE(i + 8);
      const height = b.readUInt32BE(i + 12);
      if (!width || !height || width > MAX_IMAGE_SIDE || height > MAX_IMAGE_SIDE) return null;
      out.push(b.subarray(i, end));
    } else if (type === 'IEND') {
      if (!hasData) return null;
      out.push(b.subarray(i, end)); // whatever follows is not part of the image
      return Buffer.concat(out);
    } else if (PNG_KEEP.has(type)) {
      if (type === 'IDAT') hasData = true;
      out.push(b.subarray(i, end));
    }
    i = end;
  }
}

/**
 * The bytes to store for an upload whose type is already known from its first bytes, or null when
 * the photo is not a complete, sensible image. Voice notes are stored as they are: browsers and
 * phones only play them, and they are served with their exact type.
 */
export function cleanMedia(contentType: string, bytes: Buffer): Buffer | null {
  if (contentType === 'image/jpeg') return cleanJpeg(bytes);
  if (contentType === 'image/png') return cleanPng(bytes);
  return bytes;
}
