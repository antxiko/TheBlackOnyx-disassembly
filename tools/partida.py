#!/usr/bin/env python3
"""El mapa del cartucho, y lo justo para hacer un personaje con las teclas y ponerlo donde se quiera escribiendo en la memoria."""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from maquina import ROM, Maquina  # noqa: E402

NORTE, ESTE, SUR, OESTE = range(4)
DX, DY = (0, 1, 0, -1), (-1, 0, 1, 0)                                       # 4762h
GRUPO, ELLOS = 0xE8DF, 0xE9A7


def muro(p, x, y, lado):
    """0 libre, 1 puerta secreta, 2 muro, 3 puerta (941Bh)."""
    return ROM[0x7000 + 256 * p + 16 * (y & 15) + (x & 15)] >> (6 - 2 * lado) & 3


def casilla(p, x, y):
    """(que casilla es, quien espera) (936Ah)."""
    b = ROM[0x7800 + 256 * p + 16 * (y & 15) + (x & 15)]
    return b & 15, b >> 4


def letreros():
    """{(x, y, hacia): rutina}, de la tabla 785Dh."""
    a, o = 0x385D, {}
    while ROM[a] != 0xFF:
        o[ROM[a], ROM[a + 1], ROM[a + 2]] = ROM[a + 3] | ROM[a + 4] << 8
        a += 5
    return o


def con(*cambios):
    r = bytearray(ROM)
    for a, v in cambios:
        r[a - 0x4000] = v
    return bytes(r)


TIENDAS = (0x8288, 0x8580, 0x8717, 0x8930, 0x8A67, 0x7E5F, 0x7F76, 0x80DE, 0x7A62)
SIN_CINTA = ((0x9D13, 0xC9),)                                               # guarda_una_ficha, un RET: no hay cinta puesta


class Partida:
    def __init__(self, cuantos=1, truco=False, cambios=()):
        m = self.m = Maquina(con(*SIN_CINTA, *cambios))
        self.ve = None
        if truco:
            m.pulsa(*"01234567")                                             # las ocho a la vez, que es lo que mira 4057h
        self.hasta(0x4068)
        m.cuadros(2)
        m.pulsa()
        self.hasta(0x0156)
        self.cuadros(10)
        self.tecla("espacio")
        self.cuadros(40)
        for k in range(cuantos):
            self.personaje(("antxo", "gorri", "lupe", "tana", "beltz")[k], k)
        assert m.mem[0xE8B3] == cuantos, m.mem[0xE8B3]
        m.mem[0xE841] = 0                                                    # que no salga nadie nada mas empezar
        self.tecla("2")
        self.hasta(0x41DC)
        m.mem[0xE841] = 1

    def personaje(self, nombre, k=0):
        """Con las teclas: nombre, cabeza, ropa, y que si."""
        for t in ("1", *nombre, "intro"):
            self.tecla(t, luego=30)
        for t in ("derecha",) * (3 * k) + ("espacio", "abajo", "abajo", "espacio", "intro", "y", "intro", "n"):
            self.tecla(t, luego=20)
        self.cuadros(20)

    def cuadros(self, n):
        for _ in range(n):
            self.m.cuadros(1)
            if self.ve:
                self.ve()

    def hasta(self, *ds, tope=4000):
        for _ in range(tope):
            r = self.m.hasta(*ds, tope=1)
            if r in ds:
                return r
            if self.ve:
                self.ve()
        raise AssertionError("no llega a %s: %04X" % (["%04X" % d for d in ds], self.m.z.pc))

    def tecla(self, t, n=5, luego=7):
        self.m.pulsa(t)
        self.cuadros(n)
        self.m.pulsa()
        self.cuadros(luego)

    def b(self, a):
        return self.m.mem[a]

    def pon(self, x, y, piso, hacia, **v):
        """El grupo, ahi; y que el juego lo dibuje, como al empezar una vuelta (4182h)."""
        m = self.m
        self.hasta(0x41DC)
        m.mem[0xE82D], m.mem[0xE82E], m.mem[0xE82F], m.mem[0xE830] = x, y, piso, hacia
        for k, x in v.items():
            m.mem[int(k[1:], 16)] = x
        m.z.pc = 0x4182
        self.cuadros(25)

    def ficha(self, k, **v):
        """Los numeros del k: vida, destreza, fuerza..."""
        a = GRUPO + 40 * k
        for n, x in v.items():
            d = {"vida": 12, "entera": 13, "destreza": 14, "fuerza": 15, "arma": 16, "defensa": 17, "escudo": 20, "casco": 21, "armadura": 22, "nivel": 27, "experiencia": 28, "frasco": 36}.get(n)
            if n == "oro":
                self.m.mem[a + 32], self.m.mem[a + 33] = x & 255, x >> 8
            else:
                self.m.mem[a + d] = x


def camino(ini=(0, 11, 1)):
    """Lo mas corto desde la salida hasta la joya, con las reglas del programa: adelante (45F4h), subir y bajar (4239h, 4252h), las puertas
    secretas (4666h), los muros falsos (7798h) y los colores (46ECh). Devuelve [(piso, x, y, como sale de ahi)]."""
    from collections import deque
    LT = letreros()

    def vecinos(e):
        p, x, y, negro, orden = e
        sec = any(muro(p, x, y, l) == 1 for l in range(4))
        c, _ = casilla(p, x, y)
        b = 0 if sec else c                                                  # con una puerta secreta al lado, la casilla no cuenta
        if 8 <= b <= 14:
            negro = b == 8
        for l in range(4):
            w = 0 if b == 3 else muro(p, x, y, l)
            if b == 15:
                r = LT.get((x, y, l))
                if r in (0x8C5C, 0x8C6C, 0x8C7C) or r in TIENDAS:            # "aun no se puede"; y las tiendas, que echan atras
                    continue
                w = 0 if r == 0x8C46 else w
            if w == 1:
                k, q = casilla(p, x, y)
                yield (p, q, k, negro, orden), "secreta"
            elif w != 2:
                o = orden
                if p == 6 and w == 3:                                       # los colores, solo al pasar una puerta
                    if negro and orden < 6:
                        continue
                    if orden < 6:
                        o = orden + 1 if c == 9 + orden else 1 if c == 9 else 0
                yield (p, (x + DX[l]) & 15, (y + DY[l]) & 15, negro, o), "anda"
        if b in (1, 4, 6):
            yield ((p - 1) & 7, x, y, negro, orden), "sube"
        if b in (2, 5, 6):
            yield ((p + 1) & 7, x, y, negro, orden), "baja"
    s = ini + (True, 0)
    de, q = {s: None}, deque([s])
    while q:
        e = q.popleft()
        if casilla(*e[:3])[1] == 15 and not any(muro(*e[:3], l) == 1 for l in range(4)):
            o = [(e, "")]
            while de[o[-1][0]]:
                o.append(de[o[-1][0]])
            return [(z[0], z[1], z[2], como) for z, como in o[::-1]]
        for n, como in vecinos(e):
            if n not in de:
                de[n] = (e, como)
                q.append(n)
    return None


SIN_BICHOS = ((0x4E61, 0xC9), (0x4EA3, 0xC9))                               # viene_alguien y monta_el_grupo, un RET


def recorre(p, o, hasta=None):
    """Ese camino, con las teclas: girar, adelante, U y D. Comprueba cada casilla."""
    m = p.m.mem

    def libre():
        """Hasta que espera una tecla de andar; si pide [ANY KEY], la barra."""
        for _ in range(8):
            try:
                return p.hasta(0x41DC, tope=130)
            except AssertionError:
                p.tecla("espacio", 4, 4)
        raise AssertionError("no sigue")
    for (a, b, c, como), (d, e, f, _) in zip(o, o[1:hasta] if hasta else o[1:]):
        libre()
        if como in ("sube", "baja"):
            p.tecla("u" if como == "sube" else "d", 4, 4)
        else:
            k = next(l for l in range(4) if ((b + DX[l]) & 15, (c + DY[l]) & 15) == (e, f) and muro(a, b, c, l) != 1 or como == "secreta" and muro(a, b, c, l) == 1)
            g = (k - m[0xE830]) & 3
            if g:
                p.tecla((None, "derecha", "abajo", "izquierda")[g], 4, 4)
                libre()
            p.tecla("arriba", 4, 4)
        for _ in range(200):
            if (m[0xE82F] & 7, m[0xE82D] & 15, m[0xE82E] & 15) == (d, e, f):
                break
            p.cuadros(1)
        else:
            raise AssertionError("de %s a %s: esta en %s" % ((a, b, c), (d, e, f, como), (m[0xE82F], m[0xE82D], m[0xE82E])))
        p.cuadros(6)
