"""Arma casas completas (techo + frontón + muro + puerta + ventanas) con las piezas de Anokolisa.
Uso: python3 -I casas.py CARPETA_ASSETS CARPETA_SALIDA
"""
import sys, os
from PIL import Image, ImageDraw

A, OUT = sys.argv[1], sys.argv[2]
B = os.path.join(A, 'Environment/Structures/Buildings')
MUROS = Image.open(f'{B}/Walls.png').convert('RGBA')
PROPS = Image.open(f'{B}/Props.png').convert('RGBA')
TECHOS = Image.open(f'{B}/Roofs.png').convert('RGBA')

TECHO = {'madera': (0, 6, 128, 95), 'verde': (128, 6, 256, 95)}
MURO = {'blanco': (288, 184, 384, 240), 'ladrillo': (480, 184, 576, 240), 'troncos': (0, 184, 96, 240), 'tablas': (192, 184, 288, 240)}
PUERTA = {'arco': (197, 64, 219, 96), 'tablas': (101, 29, 123, 64), 'hierro': (145, 25, 167, 66)}
VENTANA = (132, 99, 156, 124)

def muro_ancho(box, ancho):
    pieza = MUROS.crop(box); w, h = pieza.size
    out = Image.new('RGBA', (ancho, h))
    # bordes de la pieza a los lados y el centro repetido
    out.alpha_composite(pieza.crop((0, 0, 32, h)), (0, 0))
    x = 32
    while x < ancho - 32:
        out.alpha_composite(pieza.crop((32, 0, 64, h)), (x, 0)); x += 32
    out.alpha_composite(pieza.crop((w - 32, 0, w, h)), (ancho - 32, 0))
    return out

def casa(techo='madera', muro='blanco', puerta='tablas', ventanas=2):
    t = TECHOS.crop(TECHO[techo]); tw, th = t.size
    # quita la puntita suelta que trae la pieza debajo del techo
    tpx = t.load()
    semillas = [(x, y) for x in range(tw // 2 - 4, tw // 2 + 4) for y in range(th - 6, th) if tpx[x, y][3] > 0]
    while semillas:
        x, y = semillas.pop()
        if 0 <= x < tw and 0 <= y < th and tpx[x, y][3] > 0:
            tpx[x, y] = (0, 0, 0, 0)
            semillas += [(x + 1, y), (x - 1, y), (x, y + 1), (x, y - 1)]
    m = muro_ancho(MURO[muro], tw); mw, mh = m.size
    alto = th + mh - 8
    out = Image.new('RGBA', (tw, alto))
    tp = t.load()
    # frontón: lo que queda bajo el techo, relleno con el color del muro y un marco de madera
    revoque = m.getpixel((20, 14)); viga = (92, 58, 34, 255)
    d = ImageDraw.Draw(out)
    fondo_techo = []
    for x in range(tw):
        ys = [y for y in range(th) if tp[x, y][3] > 0]
        fondo_techo.append(max(ys) if ys else 0)
    for x in range(tw):
        d.line([(x, fondo_techo[x] - 2), (x, th)], fill=revoque)
    d.line([(tw // 2, 30), (tw // 2, th)], fill=viga, width=3)
    d.line([(10, th - 2), (tw - 10, th - 2)], fill=viga, width=3)
    out.alpha_composite(m, (0, th - 8))
    out.alpha_composite(t, (0, 0))
    # puerta y ventanas
    p = PROPS.crop(PUERTA[puerta]); pw, ph = p.size
    out.alpha_composite(p, (tw // 2 - pw // 2, alto - ph))
    v = PROPS.crop(VENTANA)
    huecos = [tw // 2 - pw // 2 - 34, tw // 2 + pw // 2 + 10][:ventanas]
    for vx in huecos:
        out.alpha_composite(v, (vx, th + 6))
    return out

os.makedirs(OUT, exist_ok=True)
modelos = {
    'casa_madera': casa('madera', 'blanco', 'tablas'),
    'casa_verde': casa('verde', 'blanco', 'arco'),
    'casa_ladrillo': casa('madera', 'ladrillo', 'arco'),
    'casa_troncos': casa('verde', 'troncos', 'tablas'),
}
for n, im in modelos.items():
    im.save(os.path.join(OUT, n + '.png'))
print({n: im.size for n, im in modelos.items()})
