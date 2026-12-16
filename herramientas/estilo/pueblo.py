"""Diseña el pueblo de prueba y hornea el suelo en una sola imagen.
Escribe datos/pueblo.json (dónde va cada cosa, en casillas de 16 px) y arte/suelo.png.
Los tres estilos (2D, 3D pixelado y PS2) leen el mismo pueblo.json.
Uso: python3 -I pueblo.py CARPETA_ASSETS CARPETA_PROYECTO
"""
import sys, os, json, random
from PIL import Image

A, P = sys.argv[1], sys.argv[2]
T = 16
ANCHO, ALTO = 48, 34
random.seed(7)
SUELOS = Image.open(os.path.join(A, 'Environment/Tilesets/Floors_Tiles.png')).convert('RGBA')
VEG = Image.open(os.path.join(A, 'Environment/Props/Static/Vegetation.png')).convert('RGBA')

def casilla(img, cx, cy):
    return img.crop((cx * T, cy * T, cx * T + T, cy * T + T))

# 0 = césped, 1 = tierra (caminos), 2 = piedra (plaza)
mapa = [[0] * ANCHO for _ in range(ALTO)]
def rect(x0, y0, x1, y1, v):
    for y in range(y0, y1):
        for x in range(x0, x1):
            mapa[y][x] = v
rect(0, 15, 48, 19, 1)     # camino de oeste a este
rect(22, 4, 26, 34, 1)     # camino de norte a sur
rect(18, 12, 30, 22, 2)    # plaza

suelo = Image.new('RGBA', (ANCHO * T, ALTO * T))
relleno = {0: [(1, 10), (2, 10), (3, 10)], 1: [(11, 10), (12, 10), (13, 10)], 2: [(6, 10), (7, 10), (8, 10)]}
def camino(x, y):
    return mapa[y][x] if 0 <= x < ANCHO and 0 <= y < ALTO else 0
for y in range(ALTO):
    for x in range(ANCHO):
        tipo = mapa[y][x]
        if tipo == 0:
            # el césped que toca un camino lleva el camino debajo y el borde dentado encima
            vecinos = [camino(x + dx, y + dy) for dx, dy in ((0, -1), (0, 1), (-1, 0), (1, 0), (-1, -1), (1, -1), (-1, 1), (1, 1))]
            debajo = max(vecinos)
            if debajo:
                cx, cy = random.choice(relleno[debajo])
                suelo.alpha_composite(casilla(SUELOS, cx, cy), (x * T, y * T))
                n, s_, o, e, no, ne, so, se = [v > 0 for v in vecinos]
                piezas = []
                if s_: piezas.append((2, 0))
                if n: piezas.append((2, 4))
                if e: piezas.append((0, 2))
                if o: piezas.append((4, 2))
                if not piezas:
                    piezas.append((1, 1) if se else (3, 1) if so else (1, 3) if ne else (3, 3))
                for cx, cy in piezas:
                    suelo.alpha_composite(casilla(SUELOS, cx, cy), (x * T, y * T))
                continue
        cx, cy = random.choice(relleno[tipo])
        suelo.alpha_composite(casilla(SUELOS, cx, cy), (x * T, y * T))

# flores y matas sobre el césped
for _ in range(170):
    x, y = random.randrange(ANCHO), random.randrange(ALTO)
    if mapa[y][x] != 0: continue
    cx, cy = random.choice([(c, r) for r in (23, 24, 25, 26) for c in range(2, 10)] )
    suelo.alpha_composite(casilla(VEG, cx, cy), (x * T + random.randint(-3, 3), y * T + random.randint(-3, 3)))

os.makedirs(os.path.join(P, 'arte'), exist_ok=True)
suelo.save(os.path.join(P, 'arte/suelo.png'))

# objetos: x, y = casilla del PIE del objeto (abajo al centro)
casas = [
    {'modelo': 'casa_madera', 'x': 7, 'y': 14.6},
    {'modelo': 'casa_verde', 'x': 16, 'y': 11.6},
    {'modelo': 'casa_ladrillo', 'x': 33, 'y': 11.6},
    {'modelo': 'casa_troncos', 'x': 42, 'y': 14.6},
    {'modelo': 'casa_verde', 'x': 9, 'y': 28},
    {'modelo': 'casa_madera', 'x': 39, 'y': 28},
]
arboles = []
for x in range(1, 48, 3):
    if not 20 <= x <= 27: arboles.append({'x': x + random.uniform(-0.4, 0.4), 'y': 2.2 + random.uniform(-0.3, 0.5), 'v': random.choice([0, 0, 0, 1, 2, 3])})
for y in range(5, 34, 4):
    if not 14 <= y <= 20:
        arboles.append({'x': 0.8, 'y': y + random.uniform(-0.4, 0.4), 'v': random.choice([0, 0, 0, 1, 2, 3])})
        arboles.append({'x': 47.2, 'y': y + random.uniform(-0.4, 0.4), 'v': random.choice([0, 0, 0, 1, 2, 3])})
for x, y in [(17, 27), (30, 27), (31, 31), (16, 32), (4, 21), (44, 21), (19, 7), (29, 7)]:
    arboles.append({'x': x, 'y': y, 'v': random.choice([0, 0, 0, 1, 2, 3])})
rocas = [{'x': x, 'y': y, 'v': random.randrange(3)} for x, y in [(14, 21), (34, 22), (28, 30), (20, 31), (5, 32), (43, 33), (12, 6), (36, 7)]]
gente = [
    {'tipo': 'aldeana', 'x': 21, 'y': 18, 'texto': '¡Buenos días! ¿Ya viste la hoguera de la plaza?'},
    {'tipo': 'mago', 'x': 27, 'y': 13.5, 'texto': 'Dicen que este año la academia abre sus puertas a cualquier reino...'},
    {'tipo': 'caballero', 'x': 45, 'y': 17, 'texto': 'Más allá de este camino empieza el reino vecino. Ve con cuidado.'},
]
datos = {'ancho': ANCHO, 'alto': ALTO, 'casilla': T, 'mapa': mapa, 'casas': casas, 'arboles': arboles, 'rocas': rocas,
         'gente': gente, 'hoguera': {'x': 24, 'y': 17}, 'inicio': {'x': 24, 'y': 26}}
os.makedirs(os.path.join(P, 'datos'), exist_ok=True)
json.dump(datos, open(os.path.join(P, 'datos/pueblo.json'), 'w'), ensure_ascii=False, indent=1)
print('suelo', suelo.size)
