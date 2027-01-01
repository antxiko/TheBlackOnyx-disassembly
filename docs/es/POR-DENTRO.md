# Por dentro

| | |
|---|---|
| Bytes explicados | 32.768, el 100 % |
| Código | 14.368 bytes |
| Datos | 18.400 bytes |
| Instrucciones | 6.814 |
| Comentadas | 3.013, el 44,2 % |
| Rutinas y etiquetas | 791 |
| sha1 del volcado | `5400c0c929b31a70e76aac676b91d40445f1b427` |

El listado reensambla en **el mismo cartucho, byte a byte**. De los comentarios, 207 están escritos a mano, además de los nombres de las rutinas; el resto dicen qué variable, qué dato o qué rutina es cada cosa.

## Un piso, dos hojas

Cada piso son dos tablas de 256 bytes. En una, **los muros: dos bits por lado**, nada, paso negro, muro o puerta. En la otra, media casilla dice qué hay y la otra media, quién espera.

Como cada casilla guarda sus cuatro lados, un muro está apuntado dos veces. Y no siempre coinciden: hay muros que **solo existen por un lado**.

Los pasos negros aprovechan la segunda hoja: ahí, los dos números son la casilla a la que te mandan (`por_la_puerta_secreta`, 0x4666).

## Cuatro casillas de fondo

La vista mira cuatro casillas adelante y los dos lados de cada una, y dibuja de cerca a lejos. En cuanto un muro tapa, no mira más allá (`dibuja_los_muros`, 0x947E).

## Cada uno, por piezas

Las figuras se montan con cabeza, ropa o armadura, manos, piernas, arma y escudo, **caracteres de ocho por ocho** puestos juntos (`dibuja_uno_ahi`, 0xA07B). Por eso cambian de verdad al comprar algo.

## El japonés, a medias

Los textos están en katakana. Al escribirlos, el juego los pasa a hiragana él solo, y un signo suelto en medio del texto cambia de uno a otro (`hiragana`, 0x8D0B).

## Un azar con dos patas

El azar sale de una cuenta que se va removiendo a sí misma, más el registro del Z80 que cuenta instrucciones (`azar`, 0x9B42).

## Qué se ha comprobado

- El camino hasta la joya, paso a paso, en el juego, con las teclas. Sin encuentros.
- Las peleas, el kraken, la gente y el truco, en el juego en marcha. Lo que se ha forzado se dice en cada sitio.
- No hemos jugado una partida entera, con sus peleas.
- Guardar y cargar en cinta: leído, no probado.
- No está probado en un MSX de verdad.
