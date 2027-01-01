#!/usr/bin/env python3
"""EL CONTENIDO de la web de este juego: lo unico que es de este juego. Las cifras las comprueba tests/test_web.py."""

NOMBRE = 'The Black Onyx'
EDITOR = 'ASCII'
ANIO = 1985
REPOSITORIO = 'https://github.com/antxiko/TheBlackOnyx-disassembly'
SHA1 = '5400c0c929b31a70e76aac676b91d40445f1b427'
TAM = 32768
CODIGO = 14368
DATOS = 18400
RUTINAS = 791
INSTRUCCIONES = 6814
COMENTARIOS = 3013


def densidad(idioma):
    """El porcentaje comentado, con la coma o el punto de cada idioma."""
    d = "%.1f" % (100.0 * COMENTARIOS / INSTRUCCIONES)
    return d.replace(".", ",") if idioma == "es" else d


PIE_LEGAL = {'es': '<em>The Black Onyx</em> es un juego de ASCII de 1985 para MSX. Todos los derechos sobre el juego siguen siendo de sus '
       'titulares. Este trabajo es de preservaci&oacute;n, estudio y documentaci&oacute;n, y la imagen del original no se '
       'distribuye.',
 'en': '<em>The Black Onyx</em> is a 1985 ASCII game for the MSX. All rights in the game remain with their holders. This is '
       'preservation, study and documentation work, and the image of the original is not distributed.'}

PORTADA = {'es': {'titulo': 'The Black Onyx - desensamblado comentado',
        'claim': 'Una ciudad, un laberinto debajo y una joya negra. Aqu&iacute; est&aacute;n <b>los ocho pisos dibujados</b>, '
                 '<b>el camino entero hasta la joya</b>, con su acertijo de colores, y un truco para el que hacen falta <b>ocho '
                 'dedos</b>.',
        'ficha': ['<b>ASCII, 1985</b>', '<b>De B.P.S., 1984</b>', '<b>32 KB</b>', '<b>MSX</b>', 'Volcado <b>5400c0c9...</b>'],
        'aviso': '<b>Aqu&iacute; no hay capturas de otro emulador.</b> Cada imagen sale de <b>leer la ROM</b> o de '
                 '<b>ejecutarla</b> en un emulador nuestro.'},
 'en': {'titulo': 'The Black Onyx - commented disassembly',
        'claim': 'A town, a maze beneath it and a black jewel. Here are <b>all eight floors drawn out</b>, <b>the whole way to '
                 'the jewel</b>, colour riddle included, and a cheat that takes <b>eight fingers</b>.',
        'ficha': ['<b>ASCII, 1985</b>', '<b>By B.P.S., 1984</b>', '<b>32 KB</b>', '<b>MSX</b>', 'Dump <b>5400c0c9...</b>'],
        'aviso': '<b>There are no screenshots from another emulator here.</b> Every picture comes from <b>reading the ROM</b> or '
                 '<b>running it</b> on an emulator of ours.'}}

PAGINAS = [[('THE-GAME.html',
   'EL-JUEGO.html',
   'The game',
   'El juego',
   'the town, the fights and the people',
   'la ciudad, las peleas y la gente'),
  ('THE-MAP.html', 'EL-MAPA.html', 'The map', 'El mapa', 'eight floors, square by square', 'ocho pisos, casilla a casilla'),
  ('THE-WAY.html',
   'EL-CAMINO.html',
   'The way to the jewel',
   'El camino a la joya',
   '195 steps and a riddle',
   '195 pasos y un acertijo'),
  ('THE-CREATURES.html',
   'LOS-BICHOS.html',
   'The creatures',
   'Los bichos',
   'twenty-nine, and one you cannot see',
   'veintinueve, y uno que no se ve'),
  ('THE-TEXTS.html', 'LOS-TEXTOS.html', 'The texts', 'Los textos', 'from Japanese', 'del japon&eacute;s'),
  ('THE-SOUND.html', 'EL-SONIDO.html', 'The sound', 'El sonido', 'a single noise', 'un solo ruido')],
 [('SECRETS.html',
   'SECRETOS.html',
   'Secrets',
   'Secretos',
   'the finger cheat and a compass',
   'el truco de los dedos y una br&uacute;jula')],
 [('UNDER-THE-HOOD.html', 'POR-DENTRO.html', 'Under the hood', 'Por dentro', 'walls two bits thick', 'muros de dos bits')]]

VIEJAS = {}

LOGOTIPO = 'rotulo.png'
