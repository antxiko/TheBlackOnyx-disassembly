#!/usr/bin/env python3
"""Todas las imagenes y los sonidos, de una pasada. Cada escena se monta escribiendo en la memoria las variables que dice el listado, y luego
corre el juego. Los bichos se dibujan de las tablas de la ROM. Uso: escenas.py <imagenes> <sonidos> [cuales]"""
import os
import sys

AQUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, AQUI)
import numpy as np  # noqa: E402
import partida as J  # noqa: E402
import psg_sintesis as ps  # noqa: E402
import vdp  # noqa: E402
from maquina import Maquina, imagen  # noqa: E402
from PIL import Image  # noqa: E402

CAR = sys.argv[1] if len(sys.argv) > 1 else "work/web/img"
SON = sys.argv[2] if len(sys.argv) > 2 else "work/web/audio"
CPU = 3579545.0


def gif(t, nombre, corte=None, escala=1, pausa=0):
    ims, cu = [], []
    for c, ix in t:
        im = imagen(ix)
        im = im.crop(corte) if corte else im
        im = im.resize((im.width * escala, im.height * escala), Image.NEAREST) if escala > 1 else im
        if ims and ims[-1].tobytes() == im.tobytes():
            continue
        ims.append(im)
        cu.append(c)
    cu.append(t[-1][0] + 2)
    ms = [10 * max(2, round(b * 100 / 60) - round(a * 100 / 60)) for a, b in zip(cu, cu[1:])]
    ms[-1] += pausa
    p = os.path.join(CAR, nombre + ".gif")
    ims[0].save(p, save_all=True, append_images=ims[1:], duration=ms, loop=0, optimize=False, disposal=1)
    print("%-16s %4d imagenes %5.1f s %5d KB" % (nombre, len(ims), sum(ms) / 1000, os.path.getsize(p) // 1024), flush=True)


def png(m, nombre, corte=None, escala=2):
    im = imagen(m.indices())
    im = im.crop(corte) if corte else im
    im.convert("RGB").resize((im.width * escala, im.height * escala), Image.NEAREST).save(os.path.join(CAR, nombre + ".png"))


def onda(ev, ini, fin):
    """Los registros del PSG, escritos cada uno en su momento, a sonido."""
    reg, cuadros, k = [0] * 16, [], 0
    reg[7] = 0xBF
    paso = CPU / 240
    for q in range(int((fin - ini) / paso) + 1):
        c = {}
        while k < len(ev) and ev[k][0] < ini + (q + 1) * paso:
            if ev[k][1] < 16:
                c[ev[k][1]] = ev[k][2]
            k += 1
        cuadros.append(sorted(c.items()))
    return ps.sintetiza(cuadros, 240, {7: 0xB8})


def graba(m, nombre, corre):
    m.sonidos()
    a, antes = m.reloj, [(m.reloj, r, m.psg[r]) for r in range(14) if r != 13]      # como estaban los registros
    corre()
    o = onda(antes + m.sonidos(), a, m.reloj)
    ps.a_mp3(o, os.path.join(SON, nombre + ".mp3"))
    print("%-16s %5.1f s  maximo %.2f" % (nombre, len(o) / ps.MUESTREO, float(np.abs(o).max())), flush=True)


class Cinta:
    """Lo que se va viendo, de dos en dos cuadros, para un GIF."""
    def __init__(self, m=None, cada=3):
        self.m, self.t, self.cada = m, [], cada

    def __call__(self):
        if self.m and (not self.t or self.m.cuadro - self.t[-1][0] >= self.cada):
            self.t.append((self.m.cuadro, self.m.indices()))


AZUL, CREMA, NEGRA, FONDO = (100, 100, 255), (212, 193, 84), (255, 60, 220), (24, 24, 30)
COLORES = {8: (0, 0, 0), 9: (212, 82, 77), 10: (201, 91, 186), 11: (33, 176, 59), 12: (84, 85, 237), 13: (230, 206, 128), 14: (255, 255, 255)}
MARCA = {1: "sube", 2: "baja", 4: "sube", 5: "baja", 6: "sube y baja"}


def _letrero(r):
    """Lo que dice una rutina de las de 8B18h: el primer texto que ensena."""
    import textos as T
    from maquina import ROM
    a = r - 0x4000
    while ROM[a] != 0x21:
        a += 1
    t = T.limpio(T.texto(ROM[a + 1] | ROM[a + 2] << 8)[0])
    return t[t.index(">") + 1:] if t[0] == "<" else t


TIENDA = {0x8288: "ARMOR", 0x8580: "SHIELDS", 0x8717: "WEAPONS", 0x8930: "HELMS", 0x8A67: "TAILOR", 0x7E5F: "SURGERY", 0x7F76: "EXAM", 0x80DE: "DRUGS", 0x7A62: "BANK"}


def plano(p, c=32, camino=None, nombre=None):
    """Un piso, desde arriba: los muros de la tabla B000h y las casillas de la B800h."""
    from PIL import ImageDraw, ImageFont
    f = ImageFont.load_default(11)
    m = 18
    im = Image.new("RGB", (16 * c + 2 * m, 16 * c + 2 * m), FONDO)
    d = ImageDraw.Draw(im)
    for k in range(16):
        d.text((m + k * c + c // 2, 3), str(k), (150, 150, 150), f, anchor="ma")
        d.text((m - 3, m + k * c + c // 2), str(k), (150, 150, 150), f, anchor="rm")
    for y in range(16):
        for x in range(16):
            a, b = J.casilla(p, x, y)
            w = [J.muro(p, x, y, l) for l in range(4)]
            X, Y = m + x * c, m + y * c
            if 1 not in w:
                if a in COLORES:
                    d.rectangle((X + 3, Y + 3, X + c - 3, Y + c - 3), COLORES[a], (120, 120, 120))
                if b == 1:
                    d.ellipse((X + c - 10, Y + 5, X + c - 6, Y + 9), (230, 80, 70))
                if b == 2:
                    d.text((X + c // 2, Y + c - 3), "kraken", (230, 80, 70), f, anchor="mb")
                if b == 15:
                    d.text((X + c // 2, Y + c // 2), "ONYX", (90, 240, 240), f, anchor="mm")
                if a in (1, 4, 6):
                    d.polygon(((X + 7, Y + 17), (X + 12, Y + 9), (X + 17, Y + 17)), (90, 230, 120) if a == 1 else (170, 170, 170))
                if a in (2, 5, 6):
                    d.polygon(((X + 7, Y + 20), (X + 12, Y + 28), (X + 17, Y + 20)), (90, 230, 120) if a == 2 else (170, 170, 170))
                if a == 3:
                    d.text((X + c // 2, Y + c // 2), "falso", (150, 150, 150), f, anchor="mm")
    for y in range(16):
        for x in range(16):
            X, Y = m + x * c, m + y * c
            for l in range(4):
                w = J.muro(p, x, y, l)
                if not w:
                    continue
                e = {0: (X + 1, Y + 1, X + c - 1, Y + 1), 1: (X + c - 1, Y + 1, X + c - 1, Y + c - 1), 2: (X + 1, Y + c - 1, X + c - 1, Y + c - 1), 3: (X + 1, Y + 1, X + 1, Y + c - 1)}[l]
                d.line(e, {1: NEGRA, 2: AZUL, 3: CREMA}[w], 2)
                if w == 1:
                    u, v = J.casilla(p, x, y)
                    if (v, u) != (x, y):
                        d.text((X + c // 2, Y + c // 2), "%d,%d" % (v, u), NEGRA, f, anchor="mm")
    if p == 0:
        for (x, y, l), r in sorted(J.letreros().items()):
            if r in TIENDA:
                X, Y = m + x * c + c // 2, m + y * c + c // 2
                d.text((X, Y), TIENDA[r], (255, 255, 255), f, anchor="mm")
    if camino:
        q = [(m + x * c + c // 2, m + y * c + c // 2) for _, x, y, _ in camino]
        for (a, b), (x, y), o in zip(q, q[1:], camino):
            if o[3] == "anda" and abs(a - x) <= c and abs(b - y) <= c:
                d.line((a, b, x, y), (255, 120, 40), 4)
            elif o[3] == "anda":                                             # de un borde al otro
                u, v = (x > a) - (x < a), (y > b) - (y < b)
                d.line((a, b, a - u * c // 2, b - v * c // 2), (255, 120, 40), 4)
                d.line((x, y, x + u * c // 2, y + v * c // 2), (255, 120, 40), 4)
        for (x, y), t in ((q[0], (90, 230, 120)), (q[-1], (255, 255, 255))):
            d.ellipse((x - 5, y - 5, x + 5, y + 5), t)
    im.save(os.path.join(CAR, (nombre or "piso-%d" % p) + ".png"), optimize=True)


def mapas():
    plano(0, 48)
    for p in range(1, 8):
        plano(p)
    o = J.camino()
    t = []
    for e in o:
        if not t or t[-1][-1][0] != e[0]:
            t.append([])
        t[-1].append(e)
    for k, q in enumerate(t):
        print("tramo", k, "piso", q[0][0], "casillas", len(q))
        if len(q) > 5:
            plano(q[0][0], 48 if q[0][0] == 0 else 32, q, "camino-%d" % q[0][0])
    print("pasos", len(o) - 1)


def bichos():
    """Los veintiocho que se ven, del cartucho: el grande y el pequeno."""
    from maquina import ROM

    def car(im, a, x, y, e=3):
        for r in range(8):
            p, c = ROM[a + r], ROM[a + 8 + r]
            for b in range(8):
                im.paste(tuple(vdp.PALETA[(c >> 4 if p >> (7 - b) & 1 else c & 15) or 1]), ((x + b) * e, (y + r) * e, (x + b + 1) * e, (y + r + 1) * e))
    for n in range(1, 29):
        t, a = ROM[0x2412 + 3 * (n - 1)], ROM[0x2413 + 3 * (n - 1)] | ROM[0x2414 + 3 * (n - 1)] << 8
        an, al = t >> 4, t & 15
        im = Image.new("RGB", (44 * 3, 44 * 3))
        for c in range(an):
            for f in range(al):
                car(im, a - 0x4000 + 16 * (c * al + f), (44 - 8 * an) // 2 + 8 * c, 42 - 8 * al + 8 * f)
        im.save(os.path.join(CAR, "b-%02d.png" % n))


def _foto(p, nombre, corte=None):
    png(p.m, nombre, corte)


def crear():
    """Un personaje, tecla a tecla."""
    p = J.Partida(0) if False else None
    m = J.Maquina(J.con(*J.SIN_CINTA))
    p = J.Partida.__new__(J.Partida)
    p.m, p.ve = m, None
    p.hasta(0x0156)
    m.cuadros(10)
    png(m, "portada")
    p.tecla("espacio")
    p.cuadros(40)
    png(m, "menu")
    c = p.ve = Cinta(m, 4)
    p.cuadros(20)
    for t in ("1", *"antxo", "intro") + ("derecha",) * 4 + ("abajo", "espacio", "abajo", "derecha", "espacio", "intro", "y"):
        p.tecla(t, luego=22)
    p.cuadros(50)
    gif(c.t, "crear", pausa=800)


def paseo():
    """Los primeros pasos por la ciudad, del camino a la joya."""
    p = J.Partida(3, cambios=J.SIN_BICHOS)
    c = p.ve = Cinta(p.m, 4)
    J.recorre(p, J.camino()[:17])
    p.cuadros(40)
    gif(c.t, "paseo")


def tiendas():
    p = J.Partida(3)
    for k in range(3):
        p.ficha(k, oro=900)
    p.hasta(0x41DC)
    e = p.m.guarda()
    for n, (x, y, d) in (("armor", (1, 11, 0)), ("shields", (1, 13, 2)), ("weapons", (3, 11, 0)), ("helms", (5, 11, 0)), ("tailor", (5, 13, 2)), ("surgery", (5, 0, 1)), ("exam", (5, 1, 1)), ("drugs", (3, 1, 3)), ("bank", (7, 14, 3))):
        p.m.recupera(e)
        p.pon(x, y, 0, d)
        p.cuadros(50)
        png(p.m, "t-" + n, escala=1)
        if n == "weapons":
            c = p.ve = Cinta(p.m, 5)
            p.cuadros(20)
            p.tecla("espacio", luego=40)
            for _ in range(4):
                p.tecla("espacio", luego=30)
            p.tecla("2", luego=40)
            p.tecla("2", luego=60)
            gif(c.t, "comprar", pausa=800)
            p.ve = None


def _viene(n, cuantos=1, **ficha):
    """Un encuentro con ese bicho: en 4E91h, en vez de sortearlo, se pone el numero; y en 4E5Eh, que no falte."""
    p = J.Partida(cuantos, cambios=((0x4E91, 0x3E), (0x4E92, n), (0x4E93, 0), (0x4E5E, 0), (0x4E5F, 0), (0x4E60, 0)))
    for k in range(cuantos):
        p.ficha(k, **ficha)
    x, y = next((x, y) for y in range(16) for x in range(16) if J.casilla(1, x, y) == (0, 1) and 1 not in [J.muro(1, x, y, l) for l in range(4)] and not J.muro(1, x, y, 0))
    p.hasta(0x41DC)
    return p, x, y


def pelea():
    p, x, y = _viene(3, 3, vida=40, entera=40, destreza=30, fuerza=20, arma=5, armadura=2, escudo=2)
    c = p.ve = Cinta(p.m, 6)
    p.pon(x, y, 1, 0)
    for _ in range(400):
        p.cuadros(10)
        if p.m.hasta(0x52DA, 0x5E81, 0x41DC, 0x855B, tope=1):
            pass
        s = p.b(0xE840)
        if s and p.m.z.pc:
            p.tecla("a", luego=10)
            p.tecla("1", luego=10)
        if not s and p.m.cuadro - c.t[0][0] > 900:
            break
    p.cuadros(60)
    print("quedan", p.b(0xE8B4), "experiencia", p.b(0xE8DF + 28), "oro", p.b(0xE8DF + 32) | p.b(0xE8DF + 33) << 8)
    gif(c.t, "pelea")


def hablar():
    p, x, y = _viene(0, 1, vida=30, entera=30)
    for _ in range(12):
        e = p.m.guarda()
        p.pon(x, y, 1, 0)
        c = p.ve = Cinta(p.m, 6)
        for _ in range(900):
            p.cuadros(1)
            if p.m.z.pc in range(0x52DA, 0x5300):
                break
        p.cuadros(60)
        if p.b(0xE840) and not p.b(0xE850) and p.b(0xE8B4) < 5:
            break
        p.ve = None
        p.m.recupera(e)
        p.m.mem[0xE803] = (p.m.mem[0xE803] * 5 + 7) & 255
    p.tecla("t", luego=50)
    p.tecla("j", luego=90)
    print("ya son", p.b(0xE8B3))
    gif(c.t, "hablar", pausa=800)


def colores():
    """Del camino a la joya, el trozo de los seis colores en orden y la puerta negra."""
    o = J.camino()
    p = J.Partida(1, cambios=J.SIN_BICHOS)
    n = max(k for k, e in enumerate(o) if e[0] == 6)
    J.recorre(p, o[:n - 45])
    c = p.ve = Cinta(p.m, 6)
    J.recorre(p, o[n - 46:n + 1])
    p.cuadros(30)
    print("en orden", p.b(0xE83F), "color", p.b(0xE839))
    gif(c.t, "colores")
    p.ve = None
    J.recorre(p, o[n:-4])
    c = p.ve = Cinta(p.m, 5)
    J.recorre(p, o[-5:])
    p.cuadros(40)
    gif(c.t, "joya", pausa=1500)


def sueltas():
    p = J.Partida(1)
    p.pon(3, 9, 0, 3)
    p.cuadros(20)
    png(p.m, "pista")
    p = J.Partida(1, truco=True)
    p.m.teclas[2] &= ~(1 | 4 | 8 | 128) & 0xFF
    p.cuadros(30)
    p.m.pulsa()
    p.cuadros(30)
    print("truco", bytes(p.m.mem[0xE8DF:0xE907]).hex(" "))
    png(p.m, "truco")
    p, x, y = _viene(28, 2, vida=50, entera=50)
    p.pon(x, y, 1, 0)
    for _ in range(900):
        p.cuadros(1)
        if p.m.z.pc in range(0x52DA, 0x5300):
            break
    p.cuadros(60)
    png(p.m, "kraken")
    p, x, y = _viene(26, 1, vida=3, entera=10, destreza=1)
    p.pon(x, y, 1, 0)
    for _ in range(400):
        p.cuadros(10)
        if p.b(0xE840):
            p.tecla("a", luego=10)
            p.tecla("1", luego=10)
        if p.m.z.pc < 0x4000 and p.b(0xE8DF + 12) == 0:
            break
    p.cuadros(200)
    png(p.m, "fin")


def sonidos():
    from maquina import ROM  # noqa: F401
    for nombre, a, n in (("golpe", 0x5287, 40), ("negro", 0x4701, 160)):
        p = J.Partida(1)
        p.hasta(0x41DC)
        m = p.m
        m.z.sp -= 2
        m.pw(m.z.sp, 0x41DC)
        m.z.pc = a
        graba(m, nombre, lambda: p.cuadros(n))


if __name__ == "__main__":
    os.makedirs(CAR, exist_ok=True)
    os.makedirs(SON, exist_ok=True)
    for f in (sys.argv[3:] or ["mapas", "bichos", "crear", "paseo", "tiendas", "pelea", "hablar", "colores", "sueltas", "sonidos"]):
        globals()[f]()
