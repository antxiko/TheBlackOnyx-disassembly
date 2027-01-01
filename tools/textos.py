#!/usr/bin/env python3
"""Los textos del cartucho, como los escribe 8C9Eh: los bytes de 80h para arriba son kana; 5Ch cambia entre hiragana y katakana, y el estado se queda."""
import os

AQUI = os.path.dirname(os.path.abspath(__file__))
with open(os.path.join(AQUI, "..", "blackonyx.rom"), "rb") as _f:
    ROM = _f.read()
K = "ヲァィゥェォャュョッーアイウエオカキクケコサシスセソタチツテトナニヌネノハヒフヘホマミムメモヤユヨラリルレロワン゛゜"


def texto(a, kata=False, fin=0):
    """(texto, direccion de detras, estado)."""
    o, i = "", a - 0x4000
    while ROM[i] != fin:
        c = ROM[i]
        i += 1
        if c == 0x5C:
            kata = not kata
        elif c == 13:
            o += "\n"
        elif 0xA6 <= c <= 0xDF:
            k = K[c - 0xA6]
            o += k if kata or c >= 0xDE or k == "ー" else chr(ord(k) - 0x60)
        elif c == 0xA1:
            o += "。"
        elif 32 <= c < 127:
            o += chr(c)
        else:
            o += "<%02X>" % c
    return o.replace("゛", "゙").replace("゜", "゚"), 0x4000 + i + 1, kata


def limpio(s):
    import unicodedata
    return unicodedata.normalize("NFC", s)


if __name__ == "__main__":
    import sys
    a, b = int(sys.argv[1], 16), int(sys.argv[2], 16)
    while a < b:
        t, z, _ = texto(a)
        print("%04X %s" % (a, repr(limpio(t))))
        a = z
