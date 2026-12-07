#!/usr/bin/env python3
import struct, sys, zlib

def chunk(tag, data):
    return struct.pack(">I", len(data)) + tag + data + struct.pack(">I", zlib.crc32(tag + data) & 0xFFFFFFFF)

def main():
    path = sys.argv[1]
    w = h = 1024
    cx = cy = 511.5
    rows = []
    for y in range(h):
        row = bytearray()
        for x in range(w):
            dx, dy = x - cx, y - cy
            r2 = dx * dx + dy * dy
            ring = 168 * 168 <= r2 <= 214 * 214
            bar = abs(dx) <= 28 and -20 <= dy <= 250
            if ring or bar:
                row += bytes((244, 241, 234))
            else:
                row += bytes((16, 17, 20))
        rows.append(b"\x00" + bytes(row))
    raw = b"".join(rows)
    png = b"\x89PNG\r\n\x1a\n"
    png += chunk(b"IHDR", struct.pack(">IIBBBBB", w, h, 8, 2, 0, 0, 0))
    png += chunk(b"IDAT", zlib.compress(raw, 9))
    png += chunk(b"IEND", b"")
    os_path = path
    with open(os_path, "wb") as f:
        f.write(png)

if __name__ == "__main__":
    main()
