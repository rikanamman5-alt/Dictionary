import struct
import zlib
import math

def create_png(width, height, pixels):
    def make_chunk(chunk_type, data):
        chunk = chunk_type + data
        crc = zlib.crc32(chunk) & 0xffffffff
        return struct.pack('>I', len(data)) + chunk + struct.pack('>I', crc)

    signature = b'\x89PNG\r\n\x1a\n'
    
    ihdr = struct.pack('>IIBBBBB', width, height, 8, 6, 0, 0, 0)
    ihdr_chunk = make_chunk(b'IHDR', ihdr)
    
    raw_data = b''
    for y in range(height):
        raw_data += b'\x00'
        for x in range(width):
            idx = (y * width + x) * 4
            raw_data += bytes(pixels[idx:idx+4])
    
    compressed = zlib.compress(raw_data, 9)
    idat_chunk = make_chunk(b'IDAT', compressed)
    
    iend_chunk = make_chunk(b'IEND', b'')
    
    return signature + ihdr_chunk + idat_chunk + iend_chunk

def create_book_icon(size):
    pixels = [255, 255, 255, 0] * (size * size)
    cx, cy = size // 2, size // 2
    r = size // 2 - 2
    book_color = (99, 102, 241, 255)
    spine_color = (79, 70, 229, 255)
    page_color = (255, 255, 255, 255)
    
    for y in range(size):
        for x in range(size):
            dist = math.sqrt((x - cx) ** 2 + (y - cy) ** 2)
            idx = (y * size + x) * 4
            
            if dist <= r:
                rel_x = (x - cx) / r
                
                if abs(rel_x) < 0.15:
                    pixels[idx:idx+4] = list(spine_color)
                elif rel_x < 0:
                    pixels[idx:idx+4] = list(book_color)
                else:
                    pixels[idx:idx+4] = list(book_color)
                
                line_y = int(abs(y - cy) / (r * 0.7) * 3)
                if line_y >= 0 and line_y <= 2 and dist < r * 0.85 and abs(rel_x) > 0.2:
                    pixels[idx:idx+4] = [220, 220, 255, 255]

    return create_png(size, size, pixels)

sizes = {
    'mdpi': 48,
    'hdpi': 72,
    'xhdpi': 96,
    'xxhdpi': 144,
    'xxxhdpi': 192,
}

import os
base_path = r'C:\Users\admin\Documents\RikzFlutter\Rikz-Dictionary\flutter_application_1\assets\icon'
os.makedirs(base_path, exist_ok=True)

for name, s in sizes.items():
    png_data = create_book_icon(s)
    with open(os.path.join(base_path, f'{name}.png'), 'wb') as f:
        f.write(png_data)
    print(f'Created {name}.png ({s}x{s})')

print('\nAll icons created successfully!')