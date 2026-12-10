"""Recolorea el sprite joven_gorra al diseño de Antonio (#99): gorra y chamarra negras, playera vino, jeans oscuros.

Uso: python herramientas/recolorear_antonio.py assets/personajes/joven_gorra assets/personajes/antonio
"""
import sys, os
from PIL import Image
SRC, DST = sys.argv[1], sys.argv[2]
GRIS = {(40,40,46):(112,38,48),(44,44,52):(124,44,56),(40,40,48):(112,38,48),(34,34,40):(100,34,44),(29,29,35):(92,30,40)}
GORRA = {(40,40,46):(56,58,68),(44,44,52):(66,68,80),(40,40,48):(56,58,68),(34,34,40):(48,50,58),(29,29,35):(40,42,50)}
CHAMARRA = {(98,92,76):(68,66,74),(90,84,70):(58,56,64),(90,84,69):(58,56,64),(76,71,59):(48,47,54),(68,64,53):(40,39,46),(67,63,52):(40,39,46)}
PELO = {(66,46,30):(36,28,24),(54,38,24):(29,23,20),(30,20,12):(15,12,11),(40,26,18):(20,16,14),(36,24,14):(18,14,13),(70,46,30):(38,30,26),(80,58,38):(46,36,31),(60,42,28):(32,25,22)}
JEANS = {(112,138,172):(76,96,132),(91,113,141):(62,80,110),(80,99,123):(54,70,96),(69,85,106):(44,57,80)}
TENIS = {(222,222,222):(74,62,54),(161,161,161):(50,42,37)}
GORRA_BANDA = (222,112,32)
for f in sorted(os.listdir(SRC)):
    if not f.endswith('.png'): continue
    im = Image.open(os.path.join(SRC,f)).convert('RGBA')
    px = im.load()
    for fx in range(0, im.width, 64):
        # centro del cuerpo de este cuadro, en las filas del torso
        xs = [x for y in range(30,40) for x in range(fx,fx+64) if px[x,y][3] > 0]
        cx = sum(xs)/len(xs) if xs else fx+32
        for y in range(64):
            for x in range(fx, fx+64):
                r,g,b,a = px[x,y]
                if a == 0: continue
                c = (r,g,b)
                n = None
                if c == GORRA_BANDA: n = (30,30,36)
                elif c in GRIS:
                    # arriba es la gorra; en el torso, el centro es la playera y los lados las mangas
                    if y < 18: n = GORRA[c]
                    elif abs(x+0.5-cx) <= 3.5: n = GRIS[c]
                    else: n = (c[0]+2, c[1]+1, c[2]+4)
                elif c in CHAMARRA: n = CHAMARRA[c]
                elif c in PELO: n = PELO[c]
                elif c in JEANS: n = JEANS[c]
                elif c in TENIS and y >= 38: n = TENIS[c]
                if n: px[x,y] = n + (a,)
    im.save(os.path.join(DST,f))
    print(f, im.size)
