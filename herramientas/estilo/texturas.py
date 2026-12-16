"""Recorta las texturas que usan las versiones 3D (muros, techos, puerta, ventana).
Uso: python3 -I texturas.py CARPETA_ASSETS CARPETA_PROYECTO
"""
import sys, os
from PIL import Image
A, P = sys.argv[1], sys.argv[2]
B = os.path.join(A, 'Environment/Structures/Buildings')
M = Image.open(f'{B}/Walls.png').convert('RGBA')
R = Image.open(f'{B}/Roofs.png').convert('RGBA')
PR = Image.open(f'{B}/Props.png').convert('RGBA')
out = os.path.join(P, 'arte/texturas'); os.makedirs(out, exist_ok=True)
M.crop((288, 184, 384, 240)).save(f'{out}/muro_blanco.png')
M.crop((480, 184, 576, 240)).save(f'{out}/muro_ladrillo.png')
M.crop((0, 184, 96, 240)).save(f'{out}/muro_troncos.png')
R.crop((20, 40, 52, 72)).save(f'{out}/techo_madera.png')
R.crop((148, 40, 180, 72)).save(f'{out}/techo_verde.png')
PR.crop((101, 29, 123, 64)).save(f'{out}/puerta.png')
PR.crop((132, 99, 156, 124)).save(f'{out}/ventana.png')
# versión "PS2": lo mismo pero con menos resolución (se verá borroso al ampliar)
for f in os.listdir(out):
    if f.endswith('.png') and not f.startswith('ps2_'):
        im = Image.open(f'{out}/{f}')
        im.resize((max(4, im.width // 2), max(4, im.height // 2)), Image.BILINEAR).save(f'{out}/ps2_{f}')
s = Image.open(os.path.join(P, 'arte/suelo.png'))
s.resize((s.width // 2, s.height // 2), Image.BILINEAR).save(f'{out}/ps2_suelo.png')
print(sorted(os.listdir(out)))
