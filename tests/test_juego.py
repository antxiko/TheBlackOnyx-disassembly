"""El cartucho ejecutado. Hace falta la BIOS de un MSX japones (variable MSX_BIOS)."""
import os
import sys
import unittest

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(RAIZ, "tools"))
import partida as J  # noqa: E402


class Juego(unittest.TestCase):
    def test_el_camino_a_la_joya(self):
        """Los 195 pasos, con las teclas y sin encuentros, hasta que el juego dice que la ha encontrado."""
        o = J.camino()
        self.assertEqual(len(o) - 1, 195)
        p = J.Partida(1, cambios=J.SIN_BICHOS)
        J.recorre(p, o)
        p.cuadros(40)
        m = p.m.mem
        self.assertEqual((m[0xE82F], m[0xE82D], m[0xE82E], m[0xE831], m[0xE83F]), (7, 15, 3, 15, 1))
        nivel = m[0xE8DF + 27]
        p.tecla("intro")
        p.cuadros(120)
        for _ in range(4):
            p.tecla("espacio", luego=40)
        self.assertEqual((m[0xE8DF + 27] - nivel, m[0xE8DF + 37]), (2, 1))

    def test_el_truco(self):
        def prueba(t):
            p = J.Partida(1, truco=t)
            p.m.teclas[2] &= ~(1 | 4 | 8 | 128) & 0xFF
            p.cuadros(40)
            p.m.pulsa()
            return p.b(0xE8DF + 13), p.b(0xE8DF + 15)
        self.assertEqual(prueba(True), (100, 100))
        self.assertLess(max(prueba(False)), 17)

    def test_el_orden_de_los_colores_hace_falta(self):
        """Ante una puerta negra, sin el orden hecho, no se pasa."""
        x, y, l = next((x, y, l) for y in range(16) for x in range(16) for l in range(4) if J.casilla(6, x, y)[0] == 8 and J.muro(6, x, y, l) == 3)

        def pasa(orden):
            p = J.Partida(1, cambios=J.SIN_BICHOS)
            p.pon(x, y, 6, l, xE83F=orden)
            p.cuadros(40)
            p.tecla("arriba")
            p.cuadros(40)
            return (p.b(0xE82D) & 15, p.b(0xE82E) & 15) != (x, y)
        self.assertEqual((pasa(0), pasa(1)), (False, True))


if __name__ == "__main__":
    unittest.main()
