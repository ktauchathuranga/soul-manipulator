#!/usr/bin/env python3
"""Convert a PNG image to Klei TEX + XML format for Don't Starve Together mods."""

import struct
import sys
from PIL import Image

def png_to_tex(input_path, output_tex, output_xml, tex_name="modicon"):
    """Convert PNG to Klei .tex and .xml atlas files."""
    
    # Load and prepare image
    img = Image.open(input_path).convert("RGBA")
    
    # DST mod icons should be power-of-2 dimensions
    img = img.resize((128, 128), Image.LANCZOS)
    
    # Flip vertically — TEX format stores pixels bottom-to-top (OpenGL convention)
    img = img.transpose(Image.FLIP_TOP_BOTTOM)
    
    width, height = img.size
    
    # Klei pixel format 4 expects RGBA byte order — same as Pillow's native output
    pixel_data = img.tobytes()
    
    # === Build the TEX file ===
    magic = b"KTEX"
    
    # Header (32-bit packed):
    #   platform     :  4 bits = 0 (PC/Default)
    #   pixelformat  :  5 bits = 4 (ARGB/uncompressed)
    #   texturetype  :  4 bits = 1 (2D)
    #   mipmapcount  :  5 bits = 1 (no mipmaps, just the base level)
    #   flags        :  2 bits = 3
    #   remainder    : 12 bits = 0
    platform = 0
    pixelformat = 4
    texturetype = 1
    mipmapcount = 1
    flags = 3
    remainder = 0
    
    header = (platform & 0xF)
    header |= (pixelformat & 0x1F) << 4
    header |= (texturetype & 0xF) << 9
    header |= (mipmapcount & 0x1F) << 13
    header |= (flags & 0x3) << 18
    header |= (remainder & 0xFFF) << 20
    
    pitch = width * 4
    data_size = len(pixel_data)
    
    with open(output_tex, "wb") as f:
        f.write(magic)
        f.write(struct.pack("<I", header))
        f.write(struct.pack("<HHH", width, height, pitch))
        f.write(struct.pack("<I", data_size))
        f.write(pixel_data)
    
    print(f"Created: {output_tex} ({width}x{height}, {data_size} bytes)")
    
    # === Build the XML atlas ===
    xml_content = f'''<Atlas>
\t<Texture filename="{tex_name}.tex" />
\t<Elements>
\t\t<Element name="{tex_name}.tex" u1="0" u2="1" v1="0" v2="1" />
\t</Elements>
</Atlas>
'''
    with open(output_xml, "w") as f:
        f.write(xml_content)
    
    print(f"Created: {output_xml}")
    print("Done! Your mod icon is ready.")


if __name__ == "__main__":
    input_file = sys.argv[1] if len(sys.argv) > 1 else "image.png"
    png_to_tex(input_file, "modicon.tex", "modicon.xml")
