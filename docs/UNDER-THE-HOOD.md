# Under the hood

| | |
|---|---|
| Bytes explained | 32,768, 100% |
| Code | 14,368 bytes |
| Data | 18,400 bytes |
| Instructions | 6,814 |
| Commented | 3,013, 44.2% |
| Routines and labels | 791 |
| sha1 of the dump | `5400c0c929b31a70e76aac676b91d40445f1b427` |

The listing reassembles into **the same cartridge, byte for byte**. Of the comments, 207 are written by hand, on top of the routine names; the rest say which variable, data or routine each thing is. The listing is in Spanish.

## One floor, two sheets

Each floor is two tables of 256 bytes. One holds **the walls: two bits per side**, nothing, black passage, wall or door. In the other, half of each square says what is there and the other half, who is waiting.

Since every square stores its four sides, each wall is written down twice. And they do not always agree: some walls **only exist from one side**.

Black passages make use of the second sheet: there, the two numbers are the square they send you to (`por_la_puerta_secreta`, 0x4666).

## Four squares deep

The view looks four squares ahead and at both sides of each, and draws from near to far. As soon as a wall blocks it, it looks no further (`dibuja_los_muros`, 0x947E).

## Everyone in pieces

The figures are put together from head, clothes or armour, hands, legs, weapon and shield, **eight by eight characters** side by side (`dibuja_uno_ahi`, 0xA07B). That is why they really change when you buy something.

## Japanese, halfway

The texts are stored in katakana. The game turns them into hiragana by itself as it writes, and a loose sign in the middle of the text switches from one to the other (`hiragana`, 0x8D0B).

## Chance on two legs

Chance comes from a count that keeps stirring itself, plus the Z80 register that counts instructions (`azar`, 0x9B42).

## What was checked

- The way to the jewel, step by step, in the game, with the keys. No encounters.
- The fights, the kraken, the people and the cheat, in the running game. Whatever was forced is said in each place.
- We have not played a whole game, fights included.
- Saving and loading on tape: read, not tried.
- It has not been tried on a real MSX.
