"""Viste al muñeco base de Anokolisa (Body_A) con pelo, túnica y pantalón.
Uso: python3 -I vestir_personaje.py CARPETA_ASSETS CARPETA_SALIDA PELO TUNICA PANTALON
Los colores van en hexadecimal, por ejemplo 3a2418 2f6fb5 3b3b4a.
"""
import sys, os
from PIL import Image

A, OUT = sys.argv[1], sys.argv[2]
PELO, TUNICA, PANT = (tuple(int(c[i:i+2], 16) for i in (0, 2, 4)) for c in sys.argv[3:6])
BASE = os.path.join(A, 'Entities/Characters/Body_A/Animations')
HOJAS = {
    'idle_abajo': 'Idle_Base/Idle_Down-Sheet.png', 'idle_lado': 'Idle_Base/Idle_Side-Sheet.png', 'idle_arriba': 'Idle_Base/Idle_Up-Sheet.png',
    'andar_abajo': 'Walk_Base/Walk_Down-Sheet.png', 'andar_lado': 'Walk_Base/Walk_Side-Sheet.png', 'andar_arriba': 'Walk_Base/Walk_Up-Sheet.png',
}

def es_piel(p):
    r, g, b, a = p
    return a > 0 and r > g > b and r - b > 40 and r > 90

def tono(color, lum):
    # oscurece o aclara el color según la luz del píxel original (mantiene el sombreado)
    k = 0.45 + lum * 0.9
    return tuple(max(0, min(255, int(c * k))) for c in color) + (255,)

def vestir(im, arriba):
    im = im.convert('RGBA'); px = im.load(); W, H = im.size
    for fx in range(0, W, 64):
        ys = [y for y in range(H) for x in range(fx, fx + 64) if px[x, y][3] > 0]
        if not ys: continue
        top, bot = min(ys), max(ys); h = bot - top + 1
        for y in range(top, bot + 1):
            r = (y - top) / h
            for x in range(fx, fx + 64):
                p = px[x, y]
                if not es_piel(p): continue
                lum = (p[0] * 0.3 + p[1] * 0.59 + p[2] * 0.11) / 200
                if r < (0.40 if arriba else 0.17):
                    px[x, y] = tono(PELO, lum * 0.9)
                elif 0.43 <= r < 0.74:
                    px[x, y] = tono(TUNICA, lum)
                elif r >= 0.74:
                    px[x, y] = tono(PANT, lum * 0.9)
    return im

os.makedirs(OUT, exist_ok=True)
for nombre, f in HOJAS.items():
    vestir(Image.open(os.path.join(BASE, f)), 'arriba' in nombre).save(os.path.join(OUT, nombre + '.png'))
print('listo')
