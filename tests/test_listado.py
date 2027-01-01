"""Lo que el reensamblado no puede cazar. Sin numpy ni PIL ni BIOS: solo la ROM y el listado."""
import collections
import hashlib
import json
import os
import re
import unittest

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))


def lee(*r):
    with open(os.path.join(RAIZ, *r), encoding="utf-8") as f:
        return f.read()


with open(os.path.join(RAIZ, "blackonyx.rom"), "rb") as _f:
    ROM = _f.read()
ASM, NOTAS = lee("src", "blackonyx.asm"), lee("src", "blackonyx.notes")
INS = [(int(m.group(2), 16), ";" in m.group(3)) for m in re.finditer(r"^\t(?!def[bwms])([^;\n]+?)\s*;([0-9a-f]{4})(.*)$", ASM, re.M)]
DATOS = [(int(a, 16), int(b, 16)) for a, b in re.findall(r"^D 0x([0-9A-F]{4}) 0x([0-9A-F]{4})", NOTAS, re.M)]


class Listado(unittest.TestCase):
    def test_la_rom(self):
        self.assertEqual(hashlib.sha1(ROM).hexdigest(), "5400c0c929b31a70e76aac676b91d40445f1b427")

    def test_cuarenta_por_ciento_comentado(self):
        self.assertGreaterEqual(100 * sum(c for _, c in INS), 40 * len(INS))

    def test_las_llamadas_tienen_nombre(self):
        self.assertLessEqual(set(re.findall(r"call (?:n?[zc],|p[oe]?,|m,)?(L_[0-9A-F]{4})", ASM)), set())

    def test_notas_en_su_sitio(self):
        donde, hay = [int(x, 16) for x in re.findall(r"^C 0x([0-9A-F]{4})", NOTAS, re.M)], {a for a, _ in INS}
        self.assertEqual([hex(d) for d in donde if d not in hay], [])
        self.assertEqual([hex(d) for d, n in collections.Counter(donde).items() if n > 1], [])

    def test_ni_un_byte_sin_explicar(self):
        dueno = bytearray(0x8000)
        for k, a, b in json.loads(lee("work", "blackonyx.trace.json"))["blocks"]:
            if k == "c":
                dueno[a - 0x4000:b - 0x4000] = b"\x01" * (b - a)
        for a, b in DATOS:
            self.assertFalse(any(dueno[a - 0x4000:b - 0x4000]), hex(a))
            dueno[a - 0x4000:b - 0x4000] = b"\x02" * (b - a)
        self.assertEqual(dueno.count(0), 0)

    def test_los_precios(self):
        """Cada articulo: dos bytes de precio y el letrero que lo dice."""
        for a, n in ((0x4268, 2), (0x4328, 5), (0x464A, 3), (0x47BF, 9), (0x49F6, 3)):
            for k in range(n):
                p = ROM[a] | ROM[a + 1] << 8
                z = ROM.index(b"\0", a + 2)
                self.assertIn(b" %d G.P." % p if a < 0x4300 else b"(%d G.P.)" % p, ROM[a + 2:z])
                a = z + 2

    def test_la_joya(self):
        d = ROM[0x7800:0x8000]
        self.assertEqual(d[7 * 256 + 3 * 16 + 15] >> 4, 15)
        self.assertIn(b"YGGDRASIL", ROM)


if __name__ == "__main__":
    unittest.main()
