import * as jpeg from 'jpeg-js';
import { cleanMedia, exifOrientation, MAX_IMAGE_SIDE } from './media-clean.policy';

const seg = (marker: number, payload: Buffer | string) => {
  const body = Buffer.from(payload as string, 'latin1');
  const head = Buffer.alloc(4);
  head.writeUInt16BE(0xff00 | marker, 0);
  head.writeUInt16BE(body.length + 2, 2);
  return Buffer.concat([head, body]);
};

/** A TIFF block with GPS-like extras and an orientation tag, as a camera writes it. */
function exif(orientation: number, order: 'II' | 'MM' = 'MM'): Buffer {
  const tiff = Buffer.alloc(8 + 2 + 12 * 2 + 4);
  const u16 = (v: number, at: number) =>
    order === 'II' ? tiff.writeUInt16LE(v, at) : tiff.writeUInt16BE(v, at);
  const u32 = (v: number, at: number) =>
    order === 'II' ? tiff.writeUInt32LE(v, at) : tiff.writeUInt32BE(v, at);
  tiff.write(order, 0, 'latin1');
  u16(42, 2);
  u32(8, 4);
  u16(2, 8);
  u16(0x8825, 10); // GPS IFD pointer: must not survive
  u16(4, 12);
  u32(1, 14);
  u32(4242, 18);
  u16(0x0112, 22);
  u16(3, 24);
  u32(1, 26);
  u16(orientation, 30);
  return Buffer.concat([Buffer.from('Exif\0\0', 'latin1'), tiff]);
}

const SOI = Buffer.from([0xff, 0xd8]);
const EOI = Buffer.from([0xff, 0xd9]);
const JFIF = seg(0xe0, Buffer.from('JFIF\0\x01\x01\0\0\x01\0\x01\0\0', 'latin1'));
const DQT = seg(0xdb, Buffer.alloc(65));
const sof = (h = 2, w = 2) => {
  const p = Buffer.from([8, 0, 0, 0, 0, 1, 1, 0x11, 0]);
  p.writeUInt16BE(h, 1);
  p.writeUInt16BE(w, 3);
  return seg(0xc0, p);
};
const SOS = seg(0xda, Buffer.from([1, 1, 0, 0, 63, 0]));
// Stuffed FF 00 and a restart marker are image data, not the end of the scan.
const DATA = Buffer.from([0x12, 0xff, 0x00, 0x34, 0xff, 0xd0, 0x56]);
const minimalJpeg = Buffer.concat([SOI, JFIF, DQT, sof(), SOS, DATA, EOI]);

const chunk = (type: string, data: Buffer) => {
  const head = Buffer.alloc(8);
  head.writeUInt32BE(data.length, 0);
  head.write(type, 4, 'latin1');
  return Buffer.concat([head, data, Buffer.alloc(4)]);
};
const SIGNATURE = Buffer.from([0x89, 0x50, 0x4e, 0x47, 0x0d, 0x0a, 0x1a, 0x0a]);
const ihdr = (w = 1, h = 1) => {
  const d = Buffer.alloc(13);
  d.writeUInt32BE(w, 0);
  d.writeUInt32BE(h, 4);
  return chunk('IHDR', d);
};
const IDAT = chunk('IDAT', Buffer.from([1, 2, 3]));
const IEND = chunk('IEND', Buffer.alloc(0));
const minimalPng = Buffer.concat([SIGNATURE, ihdr(), IDAT, IEND]);

describe('cleanMedia', () => {
  describe('JPEG', () => {
    it('leaves a photo with only display data byte for byte unchanged', () => {
      expect(cleanMedia('image/jpeg', minimalJpeg)).toEqual(minimalJpeg);
    });

    it('drops EXIF, comments, other APP segments and whatever follows the image', () => {
      const dirty = Buffer.concat([
        SOI,
        JFIF,
        seg(0xe1, exif(1)),
        seg(0xe2, 'ICC_PROFILE\0secret'),
        seg(0xfe, '<script>alert(1)</script>'),
        DQT,
        sof(),
        SOS,
        DATA,
        EOI,
        Buffer.from('<html><script>alert(2)</script></html>'),
      ]);
      expect(cleanMedia('image/jpeg', dirty)).toEqual(minimalJpeg);
    });

    it('keeps the Adobe colour marker and every scan of a progressive photo', () => {
      const adobe = seg(0xee, 'Adobe\0d\0\0\0\0\0');
      const dirty = Buffer.concat([SOI, adobe, DQT, sof(), SOS, DATA, DQT, SOS, DATA, EOI]);
      expect(cleanMedia('image/jpeg', dirty)).toEqual(dirty);
    });

    it.each([3, 6, 8])('keeps orientation %i, and only that, from the EXIF', (value) => {
      const dirty = Buffer.concat([SOI, JFIF, seg(0xe1, exif(value)), DQT, sof(), SOS, DATA, EOI]);
      const clean = cleanMedia('image/jpeg', dirty)!;
      // The new APP1 follows JFIF and reads back as the same orientation.
      expect(clean.readUInt16BE(2 + JFIF.length)).toBe(0xffe1);
      const app1 = clean.subarray(2 + JFIF.length + 4, 2 + JFIF.length + 36);
      expect(exifOrientation(app1)).toBe(value);
      expect(clean.includes(Buffer.from([0x88, 0x25]))).toBe(false); // the GPS pointer is gone
      expect(clean.length).toBe(minimalJpeg.length + 36);
    });

    it('produces a photo a real decoder reads with the same pixels', () => {
      const data = Buffer.alloc(8 * 8 * 4, 0x80);
      const real = jpeg.encode({ data, width: 8, height: 8 }, 90).data;
      const soiEnd = real.subarray(0, 2);
      const dirty = Buffer.concat([
        soiEnd,
        seg(0xe1, exif(6)),
        seg(0xfe, 'Taken at 16.85, 74.58'),
        real.subarray(2),
        Buffer.from('trailing'),
      ]);
      const clean = cleanMedia('image/jpeg', dirty)!;
      expect(clean.includes(Buffer.from('Taken at'))).toBe(false);
      expect(clean.includes(Buffer.from('trailing'))).toBe(false);
      expect(jpeg.decode(clean).data).toEqual(jpeg.decode(real).data);
    });

    it.each<[string, Buffer]>([
      ['only a header', Buffer.from([0xff, 0xd8, 0xff, 0xe0, 0x00, 0x10, 0x4a, 0x46])],
      ['no end marker', Buffer.concat([SOI, DQT, sof(), SOS, DATA])],
      ['no frame', Buffer.concat([SOI, DQT, SOS, DATA, EOI])],
      ['no scan', Buffer.concat([SOI, DQT, sof(), EOI])],
      ['two frames', Buffer.concat([SOI, sof(), sof(), SOS, DATA, EOI])],
      ['script right after the header', Buffer.concat([SOI, Buffer.from('<script>')])],
      ['a segment longer than the file', Buffer.from([0xff, 0xd8, 0xff, 0xdb, 0xff, 0xff, 0x00])],
      [
        'a segment with a bad length',
        Buffer.from([0xff, 0xd8, 0xff, 0xdb, 0x00, 0x01, 0xff, 0xd9]),
      ],
      ['zero width', Buffer.concat([SOI, sof(2, 0), SOS, DATA, EOI])],
      ['an absurd size', Buffer.concat([SOI, sof(MAX_IMAGE_SIDE + 1, 2), SOS, DATA, EOI])],
    ])('refuses %s', (_name, bytes) => {
      expect(cleanMedia('image/jpeg', bytes)).toBeNull();
    });
  });

  describe('PNG', () => {
    it('leaves a photo with only display data unchanged', () => {
      expect(cleanMedia('image/png', minimalPng)).toEqual(minimalPng);
    });

    it('drops text and EXIF chunks and whatever follows the image', () => {
      const dirty = Buffer.concat([
        SIGNATURE,
        ihdr(),
        chunk('tEXt', Buffer.from('Comment\0<script>')),
        chunk('eXIf', Buffer.from('gps')),
        IDAT,
        IEND,
        Buffer.from('<html>'),
      ]);
      expect(cleanMedia('image/png', dirty)).toEqual(minimalPng);
    });

    it.each<[string, Buffer]>([
      ['only a signature', SIGNATURE],
      ['no image data', Buffer.concat([SIGNATURE, ihdr(), IEND])],
      ['no end chunk', Buffer.concat([SIGNATURE, ihdr(), IDAT])],
      ['a first chunk other than IHDR', Buffer.concat([SIGNATURE, IDAT, IEND])],
      ['a chunk longer than the file', Buffer.concat([SIGNATURE, ihdr(), IDAT.subarray(0, 8)])],
      ['an absurd size', Buffer.concat([SIGNATURE, ihdr(MAX_IMAGE_SIDE + 1, 1), IDAT, IEND])],
    ])('refuses %s', (_name, bytes) => {
      expect(cleanMedia('image/png', bytes)).toBeNull();
    });
  });

  it('stores voice notes as they are', () => {
    const note = Buffer.from('....ftypM4A rest of the file');
    expect(cleanMedia('audio/mp4', note)).toBe(note);
  });
});

describe('exifOrientation', () => {
  it.each<[string, Buffer, number]>([
    ['big-endian', exif(6, 'MM'), 6],
    ['little-endian', exif(8, 'II'), 8],
    ['out of range', exif(9), 1],
    ['not EXIF', Buffer.from('http://ns.adobe.com/xap/1.0/\0<x:xmpmeta>'), 1],
    ['too short', Buffer.from('Exif\0\0II'), 1],
    [
      'a wrong magic number',
      Buffer.concat([Buffer.from('Exif\0\0MM\0\x2b\0\0\0\x08', 'latin1')]),
      1,
    ],
    [
      'an offset past the end',
      Buffer.concat([Buffer.from('Exif\0\0MM\0\x2a\xff\xff\xff\xff', 'latin1')]),
      1,
    ],
  ])('%s', (_name, payload, expected) => {
    expect(exifOrientation(payload)).toBe(expected);
  });
});
