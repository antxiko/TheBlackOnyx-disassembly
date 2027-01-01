; ==========================================================================
; The Black Onyx - ROM de 32 KB
; ==========================================================================
; Generado por tools/mkasm.py a partir del trazado de flujo real.
; Los comentarios provienen de tools/../src/*.notes y estan anclados a
; direccion, de modo que sobreviven a un retrazado.
; ==========================================================================

	org 0x04000


; ----------------------------------------------------------------------
; DATOS cabecera: "AB" y la direccion de INIT, 4010h
;   0x4000..0x4010  (16 bytes)
DATA_cabecera:
	defb 041h,042h,010h,040h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 4000  AB.@............

; ======================================================================
; CODIGO 0x4010..0x40ad  (157 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== EL ARRANQUE Y EL MENU =====
; ----------------------------------------------------------------------
inicio:
	ld hl,(0fc4ah)		;4010   ; lo mas alto de la memoria libre: la pila
	ld sp,hl			;4013
	call 00138h		;4014   ; BIOS RSLREG - Reads the primary slot register | en que ranura esta el cartucho
	rrca			;4017
	rrca			;4018
	and 003h		;4019
	ld c,a			;401b
	ld b,000h		;401c
	ld hl,0fcc1h		;401e
	add hl,bc			;4021
	ld c,a			;4022
	ld a,(hl)			;4023
	and 080h		;4024
	or c			;4026
	ld c,a			;4027
	inc hl			;4028
	inc hl			;4029
	inc hl			;402a
	inc hl			;402b
	ld a,(hl)			;402c
	and 00ch		;402d
	or c			;402f
	ld h,080h		;4030
	call 00024h		;4032   ; BIOS ENASLT - Switches to specified slot and page definitively | y su segunda mitad, tambien
	xor a			;4035   ; a cero
	ld (0e857h),a		;4036   ; 1, al encender estaban apretadas las cifras del 0 al 7
	ld (0e858h),a		;4039   ; FFh, katakana; 0, hiragana
	ld (0e83fh),a		;403c   ; 1, han pasado por los seis colores en orden
	ld (0e839h),a		;403f   ; el color que llevan encima
	ld (0e8b3h),a		;4042   ; cuantos son en el grupo
	ld (0f3dbh),a		;4045
	ld a,001h		;4048   ; puede venir alguien
	ld (0e841h),a		;404a   ; 1, puede venir alguien; 0, en casa del medico
	ld a,023h		;404d   ; uno de cada treinta y cinco pasos
	ld (0e842h),a		;404f   ; uno de cada cuantos pasos viene alguien
	ld a,004h		;4052   ; la velocidad de los mensajes
	ld (0e83eh),a		;4054   ; la velocidad de los mensajes
	ld a,0f0h		;4057   ; letras blancas
	ld (0e8a7h),a		;4059   ; el color de las letras
	xor a			;405c   ; la fila de las cifras
	call 00141h		;405d   ; BIOS SNSMAT - Returns the value of the specified line from the keyboard matrix | con las ocho apretadas a la vez, del 0 al 7...
	or a			;4060
	jr nz,portada		;4061
	ld a,001h		;4063   ; ...se permite el truco de la 45ADh
	ld (0e857h),a		;4065   ; 1, al encender estaban apretadas las cifras del 0 al 7
portada:
	call 00041h		;4068   ; BIOS DISSCR - Inhibits the screen display | sin que se vea mientras se dibuja
	call pantalla_en_blanco		;406b   ; SCREEN 2, todo negro
	call dibuja_el_rotulo		;406e   ; The Black Onyx, y las firmas
	call 00044h		;4071   ; BIOS ENASCR - Displays the screen
	call 00156h		;4074   ; BIOS KILBUF - Clears keyboard buffer
	call 0009fh		;4077   ; BIOS CHGET - One character input (waiting) | cualquier tecla
	call empieza_el_azar		;407a
	ld hl,0b800h		;407d   ; lo que hay en cada casilla, a la RAM: se va a cambiar
	ld de,0e000h		;4080   ; quien espera en cada casilla, piso a piso; se va cambiando
	ld bc,00800h		;4083
	ldir		;4086   ; 2048 bytes
otra_vez_el_menu:
	call menu		;4088
	call marcos		;408b   ; las cuatro ventanas
a_la_ciudad:
	ld a,(0e8b3h)		;408e   ; no hay nadie: hay que cargar a alguien
	or a			;4091   ; no hay nadie
	jp nz,empieza_la_partida		;4092
	call borra_lo_de_abajo		;4095   ; limpia el texto y los mensajes
	ld hl,040adh		;4098
	call escribe_un_mensaje		;409b   ; el primer byte es la fila
	call 00156h		;409e   ; BIOS KILBUF - Clears keyboard buffer
	call 0009fh		;40a1   ; BIOS CHGET - One character input (waiting)
	cp 00dh		;40a4   ; RETURN
	jr nz,otra_vez_el_menu		;40a6
	call carga_una_ficha		;40a8   ; la lee de la cinta y la mete en el grupo
	jr a_la_ciudad		;40ab

; ----------------------------------------------------------------------
; DATOS mensaje_40ad: "キャラクタが セーブしてある カセットを よういして ください。 キャラクタを まだ つくってないなら
;   MENU に もどって つくって ください。 カセットの じゅんびは いいですか ? [RET]"
;   0x40ad..0x412f  (130 bytes)
DATA_mensaje_40ad:
	defb 012h,020h,05ch,0b7h,0ach,0d7h,0b8h,0c0h,05ch,0b6h,0deh,020h,05ch,0beh,0b0h,0cch	; 40ad  . \.....\.. \...
	defb 0deh,05ch,0bch,0c3h,0b1h,0d9h,00dh,020h,020h,05ch,0b6h,0beh,0afh,0c4h,05ch,0a6h	; 40bd  .\.....  \....\.
	defb 020h,0d6h,0b3h,0b2h,0bch,0c3h,020h,0b8h,0c0h,0deh,0bbh,0b2h,0a1h,00dh,020h,020h	; 40cd   ..... .......  
	defb 05ch,0b7h,0ach,0d7h,0b8h,0c0h,05ch,0a6h,020h,0cfh,0c0h,0deh,020h,0c2h,0b8h,0afh	; 40dd  \.....\. ... ...
	defb 0c3h,0c5h,0b2h,0c5h,0d7h,00dh,020h,020h,04dh,045h,04eh,055h,020h,0c6h,020h,0d3h	; 40ed  ......  MENU . .
	defb 0c4h,0deh,0afh,0c3h,020h,0c2h,0b8h,0afh,0c3h,020h,0b8h,0c0h,0deh,0bbh,0b2h,0a1h	; 40fd  .... .... ......
	defb 00dh,020h,020h,05ch,0b6h,0beh,0afh,0c4h,05ch,0c9h,020h,0bch,0deh,0adh,0ddh,0cbh	; 410d  .  \....\. .....
	defb 0deh,0cah,020h,0b2h,0b2h,0c3h,0deh,0bdh,0b6h,020h,03fh,020h,05bh,052h,045h,054h	; 411d  .. ...... ? [RET
	defb 05dh,000h	; 412d

; ======================================================================
; CODIGO 0x412f..0x4168  (57 bytes)
; ======================================================================


empieza_la_partida:
	ld a,00fh		;412f
	ld (0f3e9h),a		;4131
	ld hl,00101h		;4134
	ld (0f3eah),hl		;4137
	call 00062h		;413a   ; BIOS CHGCLR - Changes the screen colors
	call colores_de_siempre		;413d   ; los muros, de sus colores
	ld hl,(0e8f6h)		;4140   ; donde se grabo el primero
	ld (0e82dh),hl		;4143   ; la X
	ld hl,(0e8f8h)		;4146   ; las fichas del grupo, de cuarenta bytes
	ld (0e82fh),hl		;4149   ; el piso: 0 la ciudad, 1 a 5 bajo tierra, 6 los colores, 7 la torre
	call pinta_el_grupo		;414c   ; nombres, vidas y figuras
	xor a			;414f   ; a cero
	ld (0e832h),a		;4150   ; que casilla es
	call borra_los_mensajes		;4153   ; cinco filas
	ld hl,04168h		;4156
	call escribe_un_mensaje		;4159   ; el primer byte es la fila
	call un_golpe		;415c   ; el ruido
	call espera_de_lectura		;415f   ; mas larga cuanto mas alto el numero
	call espera_de_lectura		;4162   ; mas larga cuanto mas alto el numero
	jp cambia_de_piso		;4165

; ----------------------------------------------------------------------
; DATOS mensaje_4168: "PREPARE TO DIE!!"
;   0x4168..0x4182  (26 bytes)
DATA_mensaje_4168:
	defb 014h,020h,020h,020h,020h,020h,020h,020h,020h,050h,052h,045h,050h,041h,052h,045h	; 4168  .        PREPARE
	defb 020h,054h,04fh,020h,044h,049h,045h,021h,021h,000h	; 4178   TO DIE!!.

; ======================================================================
; CODIGO 0x4182..0x4295  (275 bytes)
; ======================================================================


una_vuelta:		; otra vuelta: dibuja y espera una tecla
	call dibuja_lo_que_ve		;4182   ; techo, suelo y muros
	xor a			;4185   ; a cero
	ld (0e840h),a		;4186   ; 1, hay pelea
	ld (0e801h),a		;4189   ; 1, aqui se puede subir
	ld (0e802h),a		;418c   ; 1, aqui se puede bajar
	ld (0e84fh),a		;418f   ; 1, ya se ha empezado a pelear
	ld a,(0e833h)		;4192   ; con una puerta secreta al lado, la casilla no cuenta
	or a			;4195   ; no hay puerta secreta al lado
	jr nz,encuentro_al_azar		;4196
	ld a,(0e832h)		;4198   ; algo pasa en esta casilla
	or a			;419b   ; no pasa nada aqui
	call nz,que_pasa_aqui		;419c
	ld a,(0e831h)		;419f   ; o alguien espera en ella
	or a			;41a2   ; no espera nadie
	jr z,encuentro_al_azar		;41a3
	call quien_espera_aqui		;41a5   ; el pozo, la joya o un bicho
	jr mira_el_teclado		;41a8
encuentro_al_azar:
	ld a,(0e841h)		;41aa   ; 1, puede venir alguien; 0, en casa del medico
	or a			;41ad   ; en casa del medico, no
	jr z,mira_el_teclado		;41ae
	ld a,(0e842h)		;41b0   ; uno de cada cuantos pasos viene alguien
	ld c,a			;41b3
	call azar_hasta_C		;41b4   ; A, un azar menor que C
	cp 002h		;41b7   ; dos de esos numeros
	call z,viene_alguien		;41b9   ; un encuentro
mira_el_teclado:
	ld a,(0e840h)		;41bc   ; 1, hay pelea
	or a			;41bf   ; no hay pelea
	jr z,espera_una_tecla		;41c0
	call pelea		;41c2   ; Attack, Run o Talk
	jr una_vuelta		;41c5   ; otra vuelta: dibuja y espera una tecla
espera_una_tecla:
	ld a,006h		;41c7   ; la fila de MAYUSCULAS
	call 00141h		;41c9   ; BIOS SNSMAT - Returns the value of the specified line from the keyboard matrix
	bit 0,a		;41cc   ; apretada, todo mas despacio
	jr z,espera_una_tecla_p1		;41ce
	xor a			;41d0
	call 000d5h		;41d1   ; BIOS GTSTCK - Returns the joystick status
	or a			;41d4
	jr nz,mira_el_teclado		;41d5
	jr que_tecla		;41d7
espera_una_tecla_p1:
	call espera_corta		;41d9   ; un momento
que_tecla:
	ld a,023h		;41dc
	ld (0e842h),a		;41de   ; uno de cada cuantos pasos viene alguien
	call 00156h		;41e1   ; BIOS KILBUF - Clears keyboard buffer
	ld a,005h		;41e4   ; de la S a la Z
	call 00141h		;41e6   ; BIOS SNSMAT - Returns the value of the specified line from the keyboard matrix
	bit 2,a		;41e9   ; U: subir
	jr z,sube_un_piso		;41eb
	bit 1,a		;41ed   ; T: la velocidad de los mensajes
	jp z,velocidad_de_los_mensajes		;41ef
	ld a,003h		;41f2   ; de la C a la J
	call 00141h		;41f4   ; BIOS SNSMAT - Returns the value of the specified line from the keyboard matrix
	bit 1,a		;41f7   ; D: bajar
	jr z,baja_un_piso		;41f9
	bit 5,a		;41fb   ; H: el dinero de cada uno
	jp z,dinero_de_cada_uno		;41fd
	bit 0,a		;4200   ; C: curar
	jp z,curar		;4202
	ld a,004h		;4205   ; de la K a la R
	call 00141h		;4207   ; BIOS SNSMAT - Returns the value of the specified line from the keyboard matrix
	bit 6,a		;420a   ; Q: dejarlo
	jr z,dejarlo		;420c
	ld a,002h		;420e   ; la de la A y la B
	call 00141h		;4210   ; BIOS SNSMAT - Returns the value of the specified line from the keyboard matrix
	bit 6,a		;4213   ; A: otro del grupo, de la cinta
	jp z,uno_mas_al_grupo		;4215
	and 08dh		;4218   ; y cuatro a la vez: el truco
	jp z,el_truco		;421a   ; si al encender estaban apretadas las ocho cifras: todos al maximo
	xor a			;421d
	call 000d5h		;421e   ; BIOS GTSTCK - Returns the joystick status
	bit 0,a		;4221
	jr z,espera_una_tecla_p1		;4223
	srl a		;4225   ; 0 adelante, 1 derecha, 2 media vuelta, 3 izquierda
	ld (0e800h),a		;4227   ; hacia donde quiere ir
	or a			;422a
	jp z,adelante		;422b
	ld b,a			;422e
	ld a,(0e830h)		;422f   ; hacia donde mira: norte, este, sur, oeste
	add a,b			;4232
	ld (0e830h),a		;4233   ; hacia donde mira: norte, este, sur, oeste
otra_vuelta:		; otra vuelta
	jp una_vuelta		;4236   ; otra vuelta: dibuja y espera una tecla
sube_un_piso:
	ld a,(0e801h)		;4239   ; aqui no hay por donde
	or a			;423c   ; no se puede subir
	jr z,otra_vuelta		;423d   ; otra vuelta
	ld a,(0e82fh)		;423f   ; el piso: 0 la ciudad, 1 a 5 bajo tierra, 6 los colores, 7 la torre
	or a			;4242   ; en la ciudad
	call z,quita_y_pone_los_cascos		;4243   ; en la tienda se ven las cabezas; fuera, los cascos
	dec a			;4246   ; de la ciudad se sube a la torre negra
	and 007h		;4247
	call z,quita_y_pone_los_cascos		;4249   ; en la tienda se ven las cabezas; fuera, los cascos
	ld (0e82fh),a		;424c   ; el piso: 0 la ciudad, 1 a 5 bajo tierra, 6 los colores, 7 la torre
	jp cambia_de_piso		;424f
baja_un_piso:
	ld a,(0e802h)		;4252   ; aqui no hay por donde
	or a			;4255   ; no se puede bajar
	jr z,otra_vuelta		;4256   ; otra vuelta
	ld a,(0e82fh)		;4258   ; el piso: 0 la ciudad, 1 a 5 bajo tierra, 6 los colores, 7 la torre
	or a			;425b   ; en la ciudad
	call z,quita_y_pone_los_cascos		;425c   ; en la tienda se ven las cabezas; fuera, los cascos
	inc a			;425f
	and 007h		;4260
	call z,quita_y_pone_los_cascos		;4262   ; en la tienda se ven las cabezas; fuera, los cascos
	ld (0e82fh),a		;4265   ; el piso: 0 la ciudad, 1 a 5 bajo tierra, 6 los colores, 7 la torre
	jp cambia_de_piso		;4268
dejarlo:
	ld a,(0e841h)		;426b   ; en casa del medico, no
	or a			;426e   ; en casa del medico, no
	jp z,otra_vuelta		;426f   ; otra vuelta
	call borra_lo_de_abajo		;4272   ; limpia el texto y los mensajes
	ld hl,042aeh		;4275
	call escribe_un_mensaje		;4278   ; el primer byte es la fila
	call si_o_no		;427b   ; Z, si
	jr nz,sigue_o_no		;427e
	call guarda_a_todos		;4280   ; uno a uno
sigue_o_no:
	call borra_lo_de_abajo		;4283   ; limpia el texto y los mensajes
	ld hl,04295h		;4286
	call escribe_un_mensaje		;4289   ; el primer byte es la fila
	call si_o_no		;428c   ; Z, si
	jp z,otra_vuelta		;428f   ; otra vuelta
	jp inicio		;4292

; ----------------------------------------------------------------------
; DATOS mensaje_4295: "Gameを つづけますか ? [Y/N]"
;   0x4295..0x42ae  (25 bytes)
DATA_mensaje_4295:
	defb 014h,020h,020h,047h,061h,06dh,065h,0a6h,020h,0c2h,0c2h,0deh,0b9h,0cfh,0bdh,0b6h	; 4295  .  Game. .......
	defb 020h,03fh,020h,05bh,059h,02fh,04eh,05dh,000h	; 42a5   ? [Y/N].

; ----------------------------------------------------------------------
; DATOS mensaje_42ae: "ここで セーブ しますか ? [Y/N]"
;   0x42ae..0x42ca  (28 bytes)
DATA_mensaje_42ae:
	defb 014h,020h,020h,0bah,0bah,0c3h,0deh,020h,05ch,0beh,0b0h,0cch,0deh,05ch,020h,0bch	; 42ae  .  .... \....\ .
	defb 0cfh,0bdh,0b6h,020h,03fh,020h,05bh,059h,02fh,04eh,05dh,000h	; 42be  ... ? [Y/N].

; ======================================================================
; CODIGO 0x42ca..0x439a  (208 bytes)
; ======================================================================


curar:
	call borra_lo_de_abajo		;42ca   ; limpia el texto y los mensajes
	ld hl,0439ah		;42cd
	call escribe_un_mensaje		;42d0   ; el primer byte es la fila
	call quien_de_vosotros		;42d3   ; los nombres del grupo, y escoger uno
	or a			;42d6
	jr z,una_pocima_menos_p1		;42d7
	ld (0e804h),a		;42d9   ; cual del grupo
	call ficha_de		;42dc   ; IX, los datos del numero A
	ld a,(ix+024h)		;42df   ; sus pocimas: 0, ni frasco
	cp 002h		;42e2
	jr c,no_tiene_pocima		;42e4
	call borra_lo_de_abajo		;42e6   ; limpia el texto y los mensajes
	ld hl,043d0h		;42e9
	call escribe_un_mensaje		;42ec   ; el primer byte es la fila
	call quien_de_vosotros		;42ef   ; los nombres del grupo, y escoger uno
	or a			;42f2
	jr z,una_pocima_menos_p1		;42f3
	call ficha_de		;42f5   ; IX, los datos del numero A
	call azar		;42f8   ; un byte
	and 007h		;42fb
	add a,005h		;42fd
	add a,(ix+00ch)		;42ff   ; su vida
	ld (ix+00ch),a		;4302   ; su vida
	cp (ix+00dh)		;4305   ; su vida, entera
	jr c,una_pocima_menos		;4308
	ld a,(ix+00dh)		;430a   ; su vida, entera
	ld (ix+00ch),a		;430d   ; su vida
una_pocima_menos:
	ld a,(0e804h)		;4310   ; cual del grupo
	call ficha_de		;4313   ; IX, los datos del numero A
	dec (ix+024h)		;4316   ; sus pocimas: 0, ni frasco
	call pinta_el_grupo		;4319   ; nombres, vidas y figuras
una_pocima_menos_p1:
	jp otra_vuelta		;431c   ; otra vuelta
no_tiene_pocima:
	call borra_lo_de_abajo		;431f   ; limpia el texto y los mensajes
	ld hl,043c1h		;4322
	call escribe_un_mensaje		;4325   ; el primer byte es la fila
	push ix		;4328
	pop hl			;432a
	call escribe_hasta_el_cero_2		;432b   ; lo escribe
	ld hl,043c5h		;432e
	call escribe_hasta_el_cero_2		;4331   ; lo escribe
	call espera_ANY_KEY		;4334   ; pone [ANY KEY] y espera una tecla
	jr una_pocima_menos_p1		;4337
elige_a_uno:		; A, del 1 al 5, o 0 si nadie
	call 00156h		;4339   ; BIOS KILBUF - Clears keyboard buffer
	call 0009fh		;433c   ; BIOS CHGET - One character input (waiting)
	cp 06eh		;433f   ; n
	jr z,a_nadie		;4341
	cp 04eh		;4343   ; N
	jr z,a_nadie		;4345
	cp 031h		;4347   ; "1"
	jr c,elige_a_uno		;4349   ; A, del 1 al 5, o 0 si nadie
	cp 036h		;434b   ; "5"
	jr nc,elige_a_uno		;434d   ; A, del 1 al 5, o 0 si nadie
	sub 030h		;434f   ; de la tecla al numero
	ld b,a			;4351
	ld a,(0e8b3h)		;4352   ; cuantos son en el grupo
	cp b			;4355
	jr c,elige_a_uno		;4356   ; A, del 1 al 5, o 0 si nadie
	ld a,b			;4358
	ret			;4359
a_nadie:
	xor a			;435a
	ret			;435b
quien_de_vosotros:		; los nombres del grupo, y escoger uno
	ld hl,043b7h		;435c
	call escribe_un_mensaje		;435f   ; el primer byte es la fila
	ld a,(0e8b3h)		;4362   ; cuantos son en el grupo
	ld b,a			;4365
quien_de_vosotros_p1:
	push bc			;4366
	ld a,(0e8b3h)		;4367   ; cuantos son en el grupo
	inc a			;436a
	sub b			;436b   ; del primero al ultimo
	push af			;436c
	call ficha_de		;436d   ; IX, los datos del numero A
	ld a,078h		;4370   ; columna 120
	ld (0fcb7h),a		;4372
	ld hl,043bah		;4375
	call escribe_hasta_el_cero_2		;4378   ; lo escribe
	pop af			;437b
	add a,030h		;437c   ; del numero a la tecla
	call escribe_una_letra		;437e   ; una letra, donde toque
	ld hl,043bch		;4381
	call escribe_hasta_el_cero_2		;4384   ; lo escribe
	push ix		;4387
	pop hl			;4389
	call escribe_hasta_el_cero_2		;438a   ; lo escribe
	ld hl,043bfh		;438d
	call escribe_hasta_el_cero_2		;4390   ; lo escribe
	pop bc			;4393
	djnz quien_de_vosotros_p1		;4394
	call elige_a_uno		;4396   ; A, del 1 al 5, o 0 si nadie
	ret			;4399

; ----------------------------------------------------------------------
; DATOS mensaje_439a: "だれの くすり ? [N] nobody"
;   0x439a..0x43b7  (29 bytes)
DATA_mensaje_439a:
	defb 013h,020h,020h,0c0h,0deh,0dah,0c9h,020h,0b8h,0bdh,0d8h,020h,03fh,00dh,00dh,020h	; 439a  .  .... ... ?.. 
	defb 020h,020h,05bh,04eh,05dh,020h,06eh,06fh,062h,06fh,064h,079h,000h	; 43aa    [N] nobody.

; ----------------------------------------------------------------------
; DATOS mensaje_43b7: un texto vacio
;   0x43b7..0x43ba  (3 bytes)
DATA_mensaje_43b7:
	defb 012h,020h,000h	; 43b7

; ----------------------------------------------------------------------
; DATOS mensaje_43ba: "("
;   0x43ba..0x43bc  (2 bytes)
DATA_mensaje_43ba:
	defb 028h,000h	; 43ba

; ----------------------------------------------------------------------
; DATOS mensaje_43bc: ")"
;   0x43bc..0x43bf  (3 bytes)
DATA_mensaje_43bc:
	defb 029h,020h,000h	; 43bc

; ----------------------------------------------------------------------
; DATOS mensaje_43bf: un texto vacio
;   0x43bf..0x43c1  (2 bytes)
DATA_mensaje_43bf:
	defb 00dh,000h	; 43bf

; ----------------------------------------------------------------------
; DATOS mensaje_43c1: un texto vacio
;   0x43c1..0x43c5  (4 bytes)
DATA_mensaje_43c1:
	defb 013h,020h,020h,000h	; 43c1

; ----------------------------------------------------------------------
; DATOS mensaje_43c5: "は もっていません。"
;   0x43c5..0x43d0  (11 bytes)
DATA_mensaje_43c5:
	defb 0cah,020h,0d3h,0afh,0c3h,0b2h,0cfh,0beh,0ddh,0a1h,000h	; 43c5  . .........

; ----------------------------------------------------------------------
; DATOS mensaje_43d0: "だれが つかう ? [N] nobody"
;   0x43d0..0x43ee  (30 bytes)
DATA_mensaje_43d0:
	defb 013h,020h,020h,0c0h,0deh,0dah,0b6h,0deh,020h,0c2h,0b6h,0b3h,020h,03fh,00dh,00dh	; 43d0  .  ..... ... ?..
	defb 020h,020h,020h,05bh,04eh,05dh,020h,06eh,06fh,062h,06fh,064h,079h,000h	; 43e0     [N] nobody.

; ======================================================================
; CODIGO 0x43ee..0x441b  (45 bytes)
; ======================================================================


velocidad_de_los_mensajes:
	call borra_lo_de_abajo		;43ee   ; limpia el texto y los mensajes
	ld hl,0441bh		;43f1
	call escribe_un_mensaje		;43f4   ; el primer byte es la fila
	ld a,(0e83eh)		;43f7   ; la velocidad de los mensajes
	add a,030h		;43fa   ; del numero a la tecla
	call escribe_una_letra		;43fc   ; una letra, donde toque
	ld hl,0444ah		;43ff
	call escribe_hasta_el_cero_2		;4402   ; lo escribe
	call 00156h		;4405   ; BIOS KILBUF - Clears keyboard buffer
velocidad_de_los_mensajes_p1:
	call 0009fh		;4408   ; BIOS CHGET - One character input (waiting)
	cp 03ah		;440b   ; ¿":"?
	jr nc,velocidad_de_los_mensajes_p1		;440d
	cp 030h		;440f   ; ¿"0"?
	jr c,velocidad_de_los_mensajes_p1		;4411
	sub 030h		;4413   ; de la tecla al numero
	ld (0e83eh),a		;4415   ; la velocidad de los mensajes
	jp otra_vuelta		;4418   ; otra vuelta

; ----------------------------------------------------------------------
; DATOS mensaje_441b: "メッセージの ひょうじ じかんを どれくらいに しますか [0-("
;   0x441b..0x444a  (47 bytes)
DATA_mensaje_441b:
	defb 013h,020h,020h,05ch,0d2h,0afh,0beh,0b0h,0bch,0deh,05ch,0c9h,020h,0cbh,0aeh,0b3h	; 441b  .  \......\. ...
	defb 0bch,0deh,020h,0bch,0deh,0b6h,0ddh,0a6h,00dh,00dh,020h,020h,020h,0c4h,0deh,0dah	; 442b  .. .......   ...
	defb 0b8h,0d7h,0b2h,0c6h,020h,0bch,0cfh,0bdh,0b6h,020h,05bh,030h,02dh,028h,000h	; 443b  .... .... [0-(.

; ----------------------------------------------------------------------
; DATOS mensaje_444a: ")-9] ?"
;   0x444a..0x4451  (7 bytes)
DATA_mensaje_444a:
	defb 029h,02dh,039h,05dh,020h,03fh,000h	; 444a

; ======================================================================
; CODIGO 0x4451..0x44fc  (171 bytes)
; ======================================================================


espera_de_lectura:		; mas larga cuanto mas alto el numero
	ld a,(0e83eh)		;4451   ; la velocidad de los mensajes
	add a,a			;4454   ; por 2
	ld b,a			;4455
	inc b			;4456
una_espera:
	ld hl,02000h		;4457
una_espera_p1:
	dec hl			;445a
	ld a,h			;445b   ; hasta que HL llega a cero
	or l			;445c
	jr nz,una_espera_p1		;445d
	djnz una_espera		;445f
	ret			;4461
dinero_de_cada_uno:
	call borra_lo_de_abajo		;4462   ; limpia el texto y los mensajes
	ld hl,044fch		;4465
	call escribe_un_mensaje		;4468   ; el primer byte es la fila
	ld a,(0e8b3h)		;446b   ; cuantos son en el grupo
	ld b,a			;446e
	ld c,001h		;446f
dinero_de_cada_uno_p1:
	push bc			;4471
	ld a,c			;4472
	call ficha_de		;4473   ; IX, los datos del numero A
	push ix		;4476
	pop hl			;4478
	call escribe_hasta_el_cero_2		;4479   ; lo escribe
	ld a,070h		;447c   ; columna 112
	ld (0fcb7h),a		;447e
	call escribe_su_dinero		;4481   ; en cinco cifras
	ld hl,04506h		;4484
	call escribe_hasta_el_cero_2		;4487   ; lo escribe
	pop bc			;448a
	inc c			;448b
	djnz dinero_de_cada_uno_p1		;448c
	call espera_con_ANY		;448e
	jp otra_vuelta		;4491   ; otra vuelta
escribe_su_dinero:		; en cinco cifras
	ld c,(ix+020h)		;4494   ; su dinero, byte bajo
	ld b,(ix+021h)		;4497   ; su dinero, byte alto
escribe_su_dinero_p1:
	ld l,c			;449a
	ld h,b			;449b
	ld de,02710h		;449c   ; diez mil
	or a			;449f   ; sin acarreo, para restar
	sbc hl,de		;44a0
	jr c,escribe_su_dinero_p2		;44a2
	ld c,l			;44a4
	ld b,h			;44a5
	ld a,031h		;44a6
	call escribe_una_letra		;44a8   ; una letra, donde toque
	ld a,001h		;44ab
	jr escribe_su_dinero_p3		;44ad
escribe_su_dinero_p2:
	ld a,020h		;44af
	call escribe_una_letra		;44b1   ; una letra, donde toque
	xor a			;44b4
escribe_su_dinero_p3:
	call a_cifras		;44b5   ; BC, a cuatro cifras; con acarreo, si pasa de diez mil
	ld c,a			;44b8
	ld a,d			;44b9
	call cifra_sin_ceros		;44ba   ; los de delante, en blanco
	ld a,e			;44bd
	call cifra_sin_ceros		;44be   ; los de delante, en blanco
	ld a,h			;44c1
	call cifra_sin_ceros		;44c2   ; los de delante, en blanco
	ld a,l			;44c5
	call escribe_una_letra		;44c6   ; una letra, donde toque
	ld hl,04500h		;44c9
	call escribe_hasta_el_cero_2		;44cc   ; lo escribe
	ret			;44cf
cifra_sin_ceros:		; los de delante, en blanco
	ld b,a			;44d0
	cp 030h		;44d1   ; "0"
	jr nz,cifra_sin_ceros_p1		;44d3
	ld a,c			;44d5
	or a			;44d6
	jr nz,cifra_sin_ceros_p2		;44d7
	ld b,020h		;44d9   ; en blanco
	jr cifra_sin_ceros_p2		;44db
cifra_sin_ceros_p1:
	ld c,001h		;44dd
cifra_sin_ceros_p2:
	ld a,b			;44df
	call escribe_una_letra		;44e0   ; una letra, donde toque
	ret			;44e3
espera_con_ANY:
	call 00156h		;44e4   ; BIOS KILBUF - Clears keyboard buffer
	ld hl,0450bh		;44e7
	call escribe_un_mensaje		;44ea   ; el primer byte es la fila
	ld a,0c8h		;44ed   ; columna 200
	ld (0fcb7h),a		;44ef
	ld hl,0450eh		;44f2
	call escribe_hasta_el_cero_2		;44f5   ; lo escribe
	call 0009fh		;44f8   ; BIOS CHGET - One character input (waiting)
	ret			;44fb

; ----------------------------------------------------------------------
; DATOS mensaje_44fc: un texto vacio
;   0x44fc..0x4500  (4 bytes)
DATA_mensaje_44fc:
	defb 012h,020h,020h,000h	; 44fc

; ----------------------------------------------------------------------
; DATOS mensaje_4500: "G.P."
;   0x4500..0x4506  (6 bytes)
DATA_mensaje_4500:
	defb 020h,047h,02eh,050h,02eh,000h	; 4500

; ----------------------------------------------------------------------
; DATOS mensaje_4506: un texto vacio
;   0x4506..0x450b  (5 bytes)
DATA_mensaje_4506:
	defb 00dh,020h,020h,020h,000h	; 4506

; ----------------------------------------------------------------------
; DATOS mensaje_450b: un texto vacio
;   0x450b..0x450e  (3 bytes)
DATA_mensaje_450b:
	defb 016h,020h,000h	; 450b

; ----------------------------------------------------------------------
; DATOS mensaje_450e: "[ANY]"
;   0x450e..0x4514  (6 bytes)
DATA_mensaje_450e:
	defb 05bh,041h,04eh,059h,05dh,000h	; 450e

; ======================================================================
; CODIGO 0x4514..0x456b  (87 bytes)
; ======================================================================


a_cifras:		; BC, a cuatro cifras; con acarreo, si pasa de diez mil
	push bc			;4514
	push af			;4515
	ld hl,0d8f0h		;4516   ; menos diez mil
	add hl,bc			;4519   ; acarreo: no cabe en cuatro cifras
	jr c,suma_potencias_p7		;451a
	ld hl,00000h		;451c
	ld de,0456bh		;451f
suma_potencias:
	ld a,c			;4522
suma_potencias_p1:
	or a			;4523   ; ya no quedan bits
	jr nz,suma_potencias_p2		;4524
	or b			;4526
	jr z,suma_potencias_p4		;4527
	ld b,000h		;4529
	ld de,0457bh		;452b
suma_potencias_p2:
	rra			;452e   ; el bit mas bajo
	jr nc,suma_potencias_p3		;452f
	ld c,a			;4531
	ld a,(de)			;4532
	add a,l			;4533
	daa			;4534   ; en decimal
	ld l,a			;4535
	inc de			;4536
	ld a,(de)			;4537
	adc a,h			;4538
	daa			;4539   ; en decimal
	ld h,a			;453a
	inc de			;453b
	jr suma_potencias		;453c
suma_potencias_p3:
	inc de			;453e
	inc de			;453f
	jr suma_potencias_p1		;4540
suma_potencias_p4:
	ld b,002h		;4542
suma_potencias_p5:
	ld a,h			;4544
	push hl			;4545
	and 0f0h		;4546
	rra			;4548   ; la cifra alta, abajo
	rra			;4549
	rra			;454a
	rra			;454b
	or 0f0h		;454c   ; y a letra: 30h y la cifra
	and 03fh		;454e
	ld d,a			;4550
	pop hl			;4551
	ld a,h			;4552
	and 00fh		;4553
	or 0f0h		;4555
	and 03fh		;4557
	ld e,a			;4559   ; la otra
	dec b			;455a
	jr z,suma_potencias_p6		;455b
	push de			;455d
	ld h,l			;455e
	jr suma_potencias_p5		;455f
suma_potencias_p6:
	ex de,hl			;4561
	pop de			;4562
	pop af			;4563
	pop bc			;4564
	and a			;4565   ; sin acarreo: ha cabido
	ret			;4566
suma_potencias_p7:
	pop af			;4567
	pop bc			;4568
	scf			;4569
	ret			;456a

; ----------------------------------------------------------------------
; DATOS potencias_de_dos: En decimal: 1, 2, 4... para pasar un numero a cifras
;   0x456b..0x4587  (28 bytes)
DATA_potencias_de_dos:
	defb 001h,000h,002h,000h,004h,000h,008h,000h,016h,000h,032h,000h,064h,000h,028h,001h	; 456b  ..........2.d.(.
	defb 056h,002h,012h,005h,024h,010h,048h,020h,096h,040h,092h,081h	; 457b  V...$.H .@..

; ======================================================================
; CODIGO 0x4587..0x463d  (182 bytes)
; ======================================================================


uno_mas_al_grupo:
	ld a,(0e8b3h)		;4587   ; cuantos son en el grupo
	cp 005h		;458a   ; ya son cinco
	jp z,otra_vuelta		;458c   ; otra vuelta
	call borra_lo_de_abajo		;458f   ; limpia el texto y los mensajes
	ld hl,0a30eh		;4592
	call escribe_un_mensaje		;4595   ; el primer byte es la fila
	call espera_RETURN		;4598   ; Z, si era RETURN
	jp nz,otra_vuelta		;459b   ; otra vuelta
	call carga_una_ficha		;459e   ; la lee de la cinta y la mete en el grupo
	jp otra_vuelta		;45a1   ; otra vuelta
espera_RETURN:		; Z, si era RETURN
	call 00156h		;45a4   ; BIOS KILBUF - Clears keyboard buffer
	call 0009fh		;45a7   ; BIOS CHGET - One character input (waiting)
	cp 00dh		;45aa
	ret			;45ac
el_truco:		; si al encender estaban apretadas las ocho cifras: todos al maximo
	ld a,(0e857h)		;45ad   ; sin eso, nada
	or a			;45b0   ; sin truco
	jp z,otra_vuelta		;45b1   ; otra vuelta
	ld a,(0e8b3h)		;45b4   ; cuantos son en el grupo
uno_al_maximo:
	push af			;45b7
	call ficha_de		;45b8   ; IX, los datos del numero A
	ld (ix+01ch),0b3h		;45bb   ; a un punto de subir de nivel
	ld (ix+00fh),064h		;45bf   ; cien de fuerza
	ld (ix+00dh),064h		;45c3   ; cien de vida
	ld (ix+00ch),064h		;45c7   ; su vida
	ld (ix+010h),009h		;45cb   ; el hacha de guerra
	ld (ix+012h),017h		;45cf   ; su cabeza
	ld (ix+016h),005h		;45d3   ; la mejor armadura
	ld (ix+014h),003h		;45d7   ; su escudo
	ld (ix+020h),098h		;45db   ; quince mil monedas
	ld (ix+021h),03ah		;45df   ; su dinero, byte alto
	ld (ix+00eh),064h		;45e3   ; cien de destreza
	pop af			;45e7
	dec a			;45e8
	jr nz,uno_al_maximo		;45e9
	call dibuja_al_grupo		;45eb   ; las figuras, como van vestidas ahora
	call suma_la_defensa		;45ee   ; casco, escudo y dos veces la armadura
	jp otra_vuelta		;45f1   ; otra vuelta

; ----------------------------------------------------------------------
; ===== ANDAR =====
; ----------------------------------------------------------------------
adelante:
	ld a,(0e834h)		;45f4   ; lo que tiene delante: 0 nada, 1 puerta secreta, 2 muro, 3 puerta
	cp 001h		;45f7   ; puerta secreta: lleva a otro sitio
	jr z,$+109		;45f9
	cp 002h		;45fb   ; un muro
	jr z,no_se_puede		;45fd
	ld a,(0e834h)		;45ff   ; lo que tiene delante: 0 nada, 1 puerta secreta, 2 muro, 3 puerta
	or a			;4602   ; tiene el paso libre
	jr z,anda_y_ya		;4603
	ld a,00ah		;4605
	ld (0e842h),a		;4607   ; uno de cada cuantos pasos viene alguien
	ld a,(0e82fh)		;460a   ; el piso: 0 la ciudad, 1 a 5 bajo tierra, 6 los colores, 7 la torre
	cp 006h		;460d   ; en el laberinto de colores...
	jr nz,anda_y_ya		;460f
	ld a,(0e839h)		;4611   ; ...hay que llevar el negro encima
	or a			;4614   ; lleva el negro
	jr z,con_el_negro		;4615
anda:
	call un_paso		;4617   ; X e Y, una casilla adelante
	jr $+99		;461a
anda_y_ya:
	call un_paso		;461c   ; X e Y, una casilla adelante
	jp una_vuelta		;461f   ; otra vuelta: dibuja y espera una tecla
con_el_negro:
	ld a,(0e83fh)		;4622   ; y haber pasado por los seis colores en orden
	or a			;4625   ; aun no los ha pasado en orden
	jr nz,anda		;4626
no_se_puede:
	call borra_lo_de_abajo		;4628   ; limpia el texto y los mensajes
	call un_golpe		;462b   ; el ruido
	ld hl,0463dh		;462e
	call letrero_en_el_dibujo		;4631   ; centrado, dentro de la vista
	call espera_corta		;4634   ; un momento
	call espera_de_lectura		;4637   ; mas larga cuanto mas alto el numero
	jp una_vuelta		;463a   ; otra vuelta: dibuja y espera una tecla

; ----------------------------------------------------------------------
; DATOS mensaje_463d: "すすめません!!"
;   0x463d..0x4647  (10 bytes)
DATA_mensaje_463d:
	defb 00eh,0bdh,0bdh,0d2h,0cfh,0beh,0ddh,021h,021h,000h	; 463d  .......!!.

; ======================================================================
; CODIGO 0x4647..0x4675  (46 bytes)
; ======================================================================


un_paso:		; X e Y, una casilla adelante
	ld hl,04762h		;4647
	ld a,(0e830h)		;464a   ; hacia donde mira: norte, este, sur, oeste
	ld c,a			;464d
	ld b,000h		;464e
	add hl,bc			;4650
	ld c,(hl)			;4651
	ld a,(0e82dh)		;4652   ; la X
	add a,c			;4655
	ld (0e82dh),a		;4656   ; la X
	ld bc,00004h		;4659
	add hl,bc			;465c
	ld c,(hl)			;465d
	ld a,(0e82eh)		;465e   ; la Y
	add a,c			;4661
	ld (0e82eh),a		;4662   ; la Y
	ret			;4665
por_la_puerta_secreta:		; la casilla dice a donde
	ld a,(0e831h)		;4666   ; quien espera en esta casilla
	ld (0e82dh),a		;4669   ; la X
	ld a,(0e832h)		;466c   ; que casilla es
	ld (0e82eh),a		;466f   ; la Y
	jp una_vuelta		;4672   ; otra vuelta: dibuja y espera una tecla

; ----------------------------------------------------------------------
; DATOS cuantas_clases_de_bicho: Por piso: entre cuantas se sortea
;   0x4675..0x467d  (8 bytes)
DATA_cuantas_clases_de_bicho:
	defb 002h,008h,009h,009h,009h,009h,009h,004h	; 4675  ........

; ======================================================================
; CODIGO 0x467d..0x46dd  (96 bytes)
; ======================================================================


cambia_de_piso:
	ld a,(0e82fh)		;467d   ; el piso: 0 la ciudad, 1 a 5 bajo tierra, 6 los colores, 7 la torre
	ld e,a			;4680
	ld d,000h		;4681
	ld hl,04675h		;4683
	add hl,de			;4686   ; el que toca
	ld a,(hl)			;4687
	ld (0e844h),a		;4688   ; entre cuantas clases de bicho se sortea
	ld a,(0e82fh)		;468b   ; el piso: 0 la ciudad, 1 a 5 bajo tierra, 6 los colores, 7 la torre
	cp 006h		;468e   ; el laberinto de colores
	jr z,piso_de_los_colores		;4690
	call colores_de_siempre		;4692   ; los muros, de sus colores
	jp una_vuelta		;4695   ; otra vuelta: dibuja y espera una tecla
piso_de_los_colores:
	ld hl,0e8ach		;4698   ; los seis ultimos colores por los que han pasado
	ld de,0e8adh		;469b   ; los seis ultimos colores por los que han pasado
	ld bc,00005h		;469e   ; los cinco ultimos, uno mas atras
	lddr		;46a1
	ld a,(0e832h)		;46a3   ; que casilla es
	sub 007h		;46a6   ; y el de ahora
	ld (0e8a8h),a		;46a8   ; los seis ultimos colores por los que han pasado
	ld a,(0e832h)		;46ab   ; que casilla es
	cp 009h		;46ae   ; es un color
	jr c,piso_de_los_colores_p1		;46b0
	call borra_lo_de_abajo		;46b2   ; limpia el texto y los mensajes
	ld hl,046ddh		;46b5
	call escribe_un_mensaje		;46b8   ; el primer byte es la fila
	ld hl,(0e83ch)		;46bb   ; el nombre del color
	call escribe_hasta_el_cero_2		;46be   ; lo escribe
	call un_golpe		;46c1   ; el ruido
	call espera_ANY_KEY		;46c4   ; pone [ANY KEY] y espera una tecla
piso_de_los_colores_p1:
	call mira_el_orden		;46c7   ; si los seis ultimos son los buenos, del reves
	ld a,(0e839h)		;46ca   ; el color que llevan encima
	ld (0e835h),a		;46cd   ; el color de los muros de frente
	ld a,(0e83ah)		;46d0   ; el color de los muros de lado, en el laberinto
	ld (0e837h),a		;46d3   ; el color de los muros de lado
	xor a			;46d6   ; a cero
	ld (0e838h),a		;46d7   ; el color de las puertas
	jp una_vuelta		;46da   ; otra vuelta: dibuja y espera una tecla

; ----------------------------------------------------------------------
; DATOS mensaje_46dd: "かべの いろは"
;   0x46dd..0x46ec  (15 bytes)
DATA_mensaje_46dd:
	defb 014h,020h,020h,020h,020h,0b6h,0cdh,0deh,0c9h,020h,0b2h,0dbh,0cah,020h,000h	; 46dd  .    .... ... .

; ======================================================================
; CODIGO 0x46ec..0x471b  (47 bytes)
; ======================================================================


mira_el_orden:		; si los seis ultimos son los buenos, del reves
	ld b,006h		;46ec   ; rojo, morado, verde, azul, amarillo y blanco
	ld hl,0e8a8h		;46ee   ; los seis ultimos colores por los que han pasado
mira_el_orden_p1:
	ld a,(hl)			;46f1   ; los seis ultimos colores por los que han pasado
	dec a			;46f2
	cp b			;46f3
	ret nz			;46f4
	inc hl			;46f5
	djnz mira_el_orden_p1		;46f6
	ld a,001h		;46f8   ; ya puede pasar
	ld (0e83fh),a		;46fa   ; 1, han pasado por los seis colores en orden
	call suena_mucho		;46fd   ; treinta golpes
	ret			;4700
suena_mucho:		; treinta golpes
	ld b,01eh		;4701   ; 30 veces
suena_mucho_p1:
	push bc			;4703
	call un_golpe		;4704   ; el ruido
	ld b,000h		;4707   ; 0 veces
suena_mucho_p2:
	djnz suena_mucho_p2		;4709
	pop bc			;470b
	djnz suena_mucho_p1		;470c
	ret			;470e
colores_de_siempre:		; los muros, de sus colores
	ld hl,0471bh		;470f
	ld de,0e835h		;4712   ; el color de los muros de frente
	ld bc,00004h		;4715
	ldir		;4718   ; 4 bytes
	ret			;471a

; ----------------------------------------------------------------------
; DATOS colores_de_los_muros: Muro, puerta secreta, lados y puerta
;   0x471b..0x471f  (4 bytes)
DATA_colores_de_los_muros:
	defb 050h,010h,070h,0a0h	; 471b

; ======================================================================
; CODIGO 0x471f..0x4762  (67 bytes)
; ======================================================================


letrero_en_el_dibujo:		; centrado, dentro de la vista
	ld b,(hl)			;471f
	inc hl			;4720
	push hl			;4721
	ld c,000h		;4722
letrero_en_el_dibujo_p1:
	ld a,(hl)			;4724
	or a			;4725
	jr z,letrero_en_el_dibujo_p2		;4726
	ld a,008h		;4728   ; ocho puntos por letra
	add a,c			;472a
	ld c,a			;472b
	inc c			;472c
	inc hl			;472d
	jr letrero_en_el_dibujo_p1		;472e
letrero_en_el_dibujo_p2:
	srl c		;4730   ; entre 2
	ld a,c			;4732
	or 007h		;4733
	inc a			;4735
	ld c,a			;4736
	ld a,0c8h		;4737
	sub c			;4739
	ld (0fcb7h),a		;473a
	ld a,b			;473d
	rlca			;473e   ; los bits altos, abajo
	rlca			;473f
	rlca			;4740
	ld (0fcb9h),a		;4741
	call 000c6h		;4744   ; BIOS POSIT - Moves cursor to the specified position
	pop hl			;4747
	call escribe_hasta_el_cero		;4748
	ret			;474b
escribe_hasta_el_cero:
	ld a,(hl)			;474c
	or a			;474d
	ret z			;474e
	call escribe_una_letra		;474f   ; una letra, donde toque
	inc hl			;4752
	jr escribe_hasta_el_cero		;4753
espera_corta:		; un momento
	push af			;4755
	push hl			;4756
	ld hl,01000h		;4757
espera_corta_p1:
	dec hl			;475a
	ld a,h			;475b   ; hasta cero
	or l			;475c
	jr nz,espera_corta_p1		;475d
	pop hl			;475f
	pop af			;4760
	ret			;4761

; ----------------------------------------------------------------------
; DATOS a_donde_mira: Cuanto suma a la X y a la Y cada direccion: norte, este,
;   sur y oeste
;   0x4762..0x476a  (8 bytes)
DATA_a_donde_mira:
	defb 000h,001h,000h,00fh,00fh,000h,001h,000h	; 4762  ........

; ======================================================================
; CODIGO 0x476a..0x4826  (188 bytes)
; ======================================================================


ensena_el_sitio:		; escribe X, Y, Z, D y T: no lo llama nadie
	push af			;476a
	push bc			;476b
	push de			;476c
	push hl			;476d
	ld a,020h		;476e   ; columna 32
	ld (0fcb7h),a		;4770
	xor a			;4773
	ld (0fcb9h),a		;4774
	ld a,058h		;4777   ; "X"
	call escribe_una_letra		;4779   ; una letra, donde toque
	call dos_puntos		;477c   ; escribe ":"
	ld a,(0e82dh)		;477f   ; la X
	call escribe_en_hexadecimal		;4782   ; solo para el que ensena el sitio, que no lo llama nadie
	call un_hueco		;4785   ; escribe un espacio
	ld a,059h		;4788   ; "Y"
	call escribe_una_letra		;478a   ; una letra, donde toque
	call dos_puntos		;478d   ; escribe ":"
	ld a,(0e82eh)		;4790   ; la Y
	call escribe_en_hexadecimal		;4793   ; solo para el que ensena el sitio, que no lo llama nadie
	call un_hueco		;4796   ; escribe un espacio
	ld a,05ah		;4799   ; "Z": el piso
	call escribe_una_letra		;479b   ; una letra, donde toque
	call dos_puntos		;479e   ; escribe ":"
	ld a,(0e82fh)		;47a1   ; el piso: 0 la ciudad, 1 a 5 bajo tierra, 6 los colores, 7 la torre
	call escribe_en_hexadecimal		;47a4   ; solo para el que ensena el sitio, que no lo llama nadie
	call un_hueco		;47a7   ; escribe un espacio
	ld a,044h		;47aa   ; "D": hacia donde mira
	call escribe_una_letra		;47ac   ; una letra, donde toque
	call dos_puntos		;47af   ; escribe ":"
	ld a,(0e830h)		;47b2   ; hacia donde mira: norte, este, sur, oeste
	call escribe_en_hexadecimal		;47b5   ; solo para el que ensena el sitio, que no lo llama nadie
	call un_hueco		;47b8   ; escribe un espacio
	ld a,054h		;47bb   ; "T": que casilla es
	call escribe_una_letra		;47bd   ; una letra, donde toque
	call dos_puntos		;47c0   ; escribe ":"
	ld a,(0e831h)		;47c3   ; quien espera en esta casilla
	call escribe_en_hexadecimal		;47c6   ; solo para el que ensena el sitio, que no lo llama nadie
	pop hl			;47c9
	pop de			;47ca
	pop bc			;47cb
	pop af			;47cc
	ret			;47cd
dos_puntos:		; escribe ":"
	ld a,03ah		;47ce
	call escribe_una_letra		;47d0   ; una letra, donde toque
	ret			;47d3
un_hueco:		; escribe un espacio
	ld a,020h		;47d4
	call escribe_una_letra		;47d6   ; una letra, donde toque
	ret			;47d9
dibuja_el_rotulo:		; The Black Onyx, y las firmas
	ld hl,(0f3cbh)		;47da   ; la tabla de los dibujos de los caracteres
	ld de,00728h		;47dd   ; fila 7, punto 40
	add hl,de			;47e0
	push hl			;47e1
	ld de,00018h		;47e2
	add hl,de			;47e5
	ex de,hl			;47e6
	ld hl,0485dh		;47e7
	ld bc,00502h		;47ea
	call pinta_un_dibujo		;47ed   ; B columnas de C caracteres
	pop hl			;47f0
	push hl			;47f1
	ld de,00300h		;47f2   ; tres filas mas abajo
	add hl,de			;47f5
	ex de,hl			;47f6
	ld hl,048fdh		;47f7
	ld bc,00b03h		;47fa
	call pinta_un_dibujo		;47fd   ; B columnas de C caracteres
	pop hl			;4800
	push hl			;4801
	ld de,00158h		;4802   ; fila 1, punto 88
	add hl,de			;4805
	ex de,hl			;4806
	ld hl,04b0dh		;4807
	ld bc,00406h		;480a
	call pinta_un_dibujo		;480d   ; B columnas de C caracteres
	pop hl			;4810
	ld de,00378h		;4811   ; fila 3, punto 120
	add hl,de			;4814
	ex de,hl			;4815
	ld hl,04c8dh		;4816
	ld bc,00703h		;4819
	call pinta_un_dibujo		;481c   ; B columnas de C caracteres
	ld hl,04826h		;481f
	call escribe_un_mensaje		;4822   ; el primer byte es la fila
	ret			;4825

; ----------------------------------------------------------------------
; DATOS mensaje_4826: "(c) 1984 B.P.S. (c) 1985 ASCII Corporation"
;   0x4826..0x485d  (55 bytes)
DATA_mensaje_4826:
	defb 012h,020h,020h,020h,020h,020h,020h,020h,028h,063h,029h,020h,031h,039h,038h,034h	; 4826  .       (c) 1984
	defb 020h,042h,02eh,050h,02eh,053h,02eh,00dh,00dh,020h,020h,020h,028h,063h,029h,020h	; 4836   B.P.S...   (c) 
	defb 031h,039h,038h,035h,020h,041h,053h,043h,049h,049h,020h,043h,06fh,072h,070h,06fh	; 4846  1985 ASCII Corpo
	defb 072h,061h,074h,069h,06fh,06eh,000h	; 4856

; ----------------------------------------------------------------------
; DATOS rotulo_The: Cinco caracteres por dos
;   0x485d..0x48fd  (160 bytes)
DATA_rotulo_The:
	defb 07fh,000h,063h,031h,011h,021h,001h,001h,071h,057h,071h,071h,031h,031h,031h,031h	; 485d  ..c1.!..qWqq1111
	defb 001h,001h,001h,001h,001h,001h,003h,007h,0a1h,0a1h,091h,091h,081h,081h,061h,061h	; 486d  ..............aa
	defb 0feh,000h,0c6h,08ch,088h,084h,080h,080h,071h,057h,071h,071h,031h,031h,031h,031h	; 487d  ........qWqq1111
	defb 080h,080h,080h,080h,080h,080h,0c0h,0e0h,0a1h,0a1h,091h,091h,081h,081h,061h,061h	; 488d  ..............aa
	defb 0f0h,060h,060h,060h,060h,060h,06eh,073h,071h,071h,071h,031h,031h,031h,031h,031h	; 489d  .`````nsqqq11111
	defb 061h,061h,061h,061h,061h,061h,061h,0f3h,0a1h,0a1h,091h,091h,081h,081h,061h,061h	; 48ad  aaaaaaa.......aa
	defb 000h,000h,000h,000h,000h,000h,007h,08ch,001h,001h,001h,001h,001h,051h,031h,031h	; 48bd  .............Q11
	defb 098h,098h,099h,09ah,09ah,09ch,08fh,0c7h,0a1h,0a1h,091h,091h,081h,081h,061h,061h	; 48cd  ..............aa
	defb 000h,000h,000h,000h,000h,000h,0c0h,0e0h,001h,001h,001h,001h,001h,001h,031h,031h	; 48dd  ..............11
	defb 060h,0c0h,000h,000h,020h,060h,0e0h,0c0h,0a1h,0a1h,001h,001h,081h,081h,061h,061h	; 48ed  `... `........aa

; ----------------------------------------------------------------------
; DATOS rotulo_Black: Once por tres
;   0x48fd..0x4b0d  (528 bytes)
DATA_rotulo_Black:
	defb 07fh,0deh,0dch,06ch,010h,00ch,013h,01ch,071h,071h,071h,071h,071h,071h,071h,031h	; 48fd  ...l....qqqqqqq1
	defb 01ch,01ch,01ch,01ch,01ch,01ch,01ch,01ch,031h,031h,031h,0a1h,0a1h,0a1h,091h,091h	; 490d  ........111.....
	defb 01ch,01ch,01ch,01ch,01eh,03fh,07fh,07fh,091h,081h,081h,081h,061h,061h,061h,061h	; 491d  .....?......aaaa
	defb 0f8h,01ch,00eh,00eh,00eh,00eh,00ch,0d8h,071h,071h,071h,071h,071h,071h,071h,031h	; 492d  ........qqqqqqq1
	defb 070h,038h,01ch,00eh,00eh,007h,007h,007h,031h,031h,031h,0a1h,0a1h,0a1h,091h,091h	; 493d  p8......111.....
	defb 007h,007h,007h,00fh,01eh,0feh,0fch,0f0h,091h,081h,081h,081h,061h,061h,061h,061h	; 494d  ............aaaa
	defb 03fh,01fh,00eh,00eh,00eh,00eh,00eh,00eh,071h,071h,071h,071h,071h,071h,071h,031h	; 495d  ?.......qqqqqqq1
	defb 00eh,00eh,00eh,00eh,00eh,00eh,00eh,00eh,031h,031h,031h,0a1h,0a1h,0a1h,091h,091h	; 496d  ........111.....
	defb 00eh,00fh,01fh,03ch,070h,0c1h,09fh,070h,091h,081h,081h,081h,061h,061h,061h,061h	; 497d  ...<p..p....aaaa
	defb 080h,000h,000h,000h,000h,000h,000h,000h,071h,001h,001h,001h,001h,001h,001h,001h	; 498d  ........q.......
	defb 000h,000h,010h,018h,038h,030h,010h,010h,001h,001h,031h,0a1h,0a1h,0a1h,091h,091h	; 499d  ....80....1.....
	defb 008h,008h,084h,006h,01eh,0ffh,0ffh,078h,091h,081h,081h,081h,061h,061h,061h,061h	; 49ad  .......x....aaaa
	defb 01fh,03dh,019h,00bh,002h,006h,004h,00ch,071h,071h,071h,071h,071h,071h,071h,031h	; 49bd  .=......qqqqqqq1
	defb 008h,009h,01bh,016h,01ch,038h,030h,020h,031h,031h,031h,0a1h,0a1h,0a1h,091h,091h	; 49cd  .....80 111.....
	defb 060h,060h,060h,070h,07ch,07ch,03ch,038h,091h,081h,081h,081h,061h,061h,061h,061h	; 49dd  ```p||<8....aaaa
	defb 0feh,0ffh,03bh,036h,02ch,018h,034h,06ch,071h,071h,071h,071h,071h,071h,071h,031h	; 49ed  ..;6,.4lqqqqqqq1
	defb 0dch,09ch,00eh,00eh,00eh,00eh,007h,007h,031h,031h,031h,0a1h,0a1h,0a1h,091h,091h	; 49fd  ........111.....
	defb 007h,007h,003h,003h,003h,003h,007h,007h,091h,081h,081h,081h,061h,061h,061h,061h	; 4a0d  ............aaaa
	defb 000h,003h,006h,00ch,00dh,019h,018h,030h,001h,071h,071h,071h,071h,071h,071h,031h	; 4a1d  .......0.qqqqqq1
	defb 030h,030h,030h,030h,030h,030h,030h,038h,031h,031h,031h,0a1h,0a1h,0a1h,091h,091h	; 4a2d  00000008111.....
	defb 038h,01ch,09eh,08fh,08fh,0c7h,0e3h,0e0h,091h,081h,081h,081h,061h,061h,061h,061h	; 4a3d  8...........aaaa
	defb 0fch,087h,003h,0c3h,0a7h,03fh,01fh,00eh,071h,071h,071h,071h,071h,071h,071h,031h	; 4a4d  .....?..qqqqqqq1
	defb 000h,000h,000h,000h,000h,000h,000h,000h,001h,001h,001h,001h,001h,001h,001h,001h	; 4a5d  ................
	defb 000h,000h,001h,003h,0cfh,0ffh,0feh,0fch,001h,001h,061h,061h,061h,061h,061h,061h	; 4a6d  ..........aaaaaa
	defb 01fh,03fh,037h,0b7h,093h,08ch,003h,004h,071h,071h,071h,071h,071h,071h,071h,031h	; 4a7d  .?7.....qqqqqqq1
	defb 007h,007h,007h,007h,007h,007h,007h,007h,031h,031h,031h,0a1h,0a1h,0a1h,091h,091h	; 4a8d  ........111.....
	defb 007h,087h,087h,087h,007h,00fh,01fh,01fh,091h,081h,081h,081h,061h,061h,061h,061h	; 4a9d  ............aaaa
	defb 0c3h,0c1h,081h,001h,003h,006h,00ch,0f0h,071h,071h,071h,071h,071h,071h,071h,031h	; 4aad  ........qqqqqqq1
	defb 030h,018h,00ch,00eh,00eh,00eh,007h,007h,031h,031h,031h,0a1h,0a1h,0a1h,091h,091h	; 4abd  0.......111.....
	defb 007h,007h,003h,003h,003h,083h,0c3h,0c1h,091h,081h,061h,061h,061h,061h,061h,061h	; 4acd  ..........aaaaaa
	defb 0e0h,0c0h,0c0h,080h,000h,000h,000h,000h,071h,071h,071h,071h,001h,001h,001h,001h	; 4add  ........qqqq....
	defb 000h,000h,000h,000h,000h,000h,000h,000h,001h,001h,001h,001h,001h,001h,0a1h,0a1h	; 4aed  ................
	defb 000h,000h,080h,080h,080h,0c0h,0e0h,0e0h,061h,061h,081h,081h,061h,061h,061h,061h	; 4afd  ........aa..aaaa

; ----------------------------------------------------------------------
; DATOS rotulo_O: Cuatro por seis
;   0x4b0d..0x4c8d  (384 bytes)
DATA_rotulo_O:
	defb 000h,000h,000h,000h,000h,001h,003h,007h,001h,001h,001h,001h,051h,051h,051h,051h	; 4b0d  ............QQQQ
	defb 006h,00ch,00ch,018h,018h,030h,030h,030h,051h,051h,051h,051h,051h,051h,051h,051h	; 4b1d  .....000QQQQQQQQ
	defb 030h,060h,060h,060h,040h,060h,040h,061h,051h,051h,051h,051h,051h,051h,051h,051h	; 4b2d  0```@`@aQQQQQQQQ
	defb 040h,061h,040h,061h,040h,041h,060h,021h,051h,051h,051h,051h,051h,051h,051h,051h	; 4b3d  @a@a@A`!QQQQQQQQ
	defb 020h,020h,031h,010h,018h,008h,00ch,004h,051h,051h,051h,051h,051h,051h,051h,051h	; 4b4d    1.....QQQQQQQQ
	defb 004h,002h,001h,000h,000h,000h,000h,000h,051h,051h,051h,051h,001h,001h,001h,001h	; 4b5d  ........QQQQ....
	defb 003h,00fh,03fh,078h,0e0h,0c0h,080h,000h,051h,051h,051h,051h,051h,051h,051h,051h	; 4b6d  ..?x....QQQQQQQQ
	defb 000h,000h,000h,000h,000h,000h,000h,001h,051h,051h,051h,051h,051h,001h,001h,071h	; 4b7d  ........QQQQQ..q
	defb 0ffh,0eah,0ffh,0aah,0fdh,0aah,0f5h,0aah,017h,017h,017h,017h,017h,017h,017h,017h	; 4b8d  ................
	defb 0f5h,0aah,0d4h,0a8h,0d0h,0a8h,0d0h,0a8h,017h,017h,017h,017h,017h,017h,017h,017h	; 4b9d  ................
	defb 0d0h,0a8h,0f4h,0aah,0f5h,0aah,0ffh,0eah,017h,017h,017h,017h,017h,017h,017h,017h	; 4bad  ................
	defb 000h,001h,000h,080h,040h,030h,00ch,003h,051h,071h,051h,051h,051h,051h,051h,051h	; 4bbd  ....@0..QqQQQQQQ
	defb 0e0h,0f8h,0feh,00fh,003h,001h,000h,000h,051h,051h,051h,051h,051h,051h,051h,001h	; 4bcd  ........QQQQQQQ.
	defb 000h,000h,000h,000h,000h,000h,000h,040h,001h,001h,001h,001h,001h,001h,001h,071h	; 4bdd  .......@.......q
	defb 0ffh,0abh,0ffh,0aah,05fh,0aah,057h,0aah,017h,017h,017h,017h,017h,017h,017h,017h	; 4bed  ...._.W.........
	defb 057h,02ah,015h,00ah,005h,00ah,005h,00ah,017h,017h,017h,017h,017h,017h,017h,017h	; 4bfd  W*..............
	defb 005h,00ah,017h,02ah,057h,0aah,07fh,0abh,017h,017h,017h,017h,017h,017h,017h,017h	; 4c0d  ...*W...........
	defb 000h,040h,000h,000h,001h,006h,018h,0e0h,051h,071h,051h,051h,051h,051h,051h,051h	; 4c1d  .@......QqQQQQQQ
	defb 000h,000h,000h,000h,080h,0c0h,0e0h,070h,001h,001h,001h,001h,051h,051h,051h,051h	; 4c2d  .......p....QQQQ
	defb 030h,018h,018h,00ch,00ch,006h,006h,006h,051h,051h,051h,051h,051h,051h,051h,051h	; 4c3d  0.......QQQQQQQQ
	defb 002h,003h,001h,001h,001h,001h,001h,041h,051h,051h,051h,051h,051h,051h,051h,051h	; 4c4d  .......AQQQQQQQQ
	defb 001h,041h,001h,041h,001h,041h,001h,042h,051h,051h,051h,051h,051h,051h,051h,051h	; 4c5d  .A.A.A.BQQQQQQQQ
	defb 002h,002h,042h,004h,004h,008h,008h,010h,051h,051h,051h,051h,051h,051h,051h,051h	; 4c6d  ..B.....QQQQQQQQ
	defb 010h,020h,040h,080h,000h,000h,000h,000h,051h,051h,051h,051h,051h,001h,001h,001h	; 4c7d  . @.....QQQQQ...

; ----------------------------------------------------------------------
; DATOS rotulo_nyx: Siete por tres
;   0x4c8d..0x4ddd  (336 bytes)
DATA_rotulo_nyx:
	defb 03fh,07fh,06eh,06eh,026h,018h,006h,00bh,071h,071h,071h,071h,071h,071h,071h,031h	; 4c8d  ?.nn&...qqqqqqq1
	defb 00eh,00eh,00eh,00eh,00eh,00eh,00eh,00eh,031h,031h,031h,0a1h,0a1h,0a1h,091h,091h	; 4c9d  ........111.....
	defb 00eh,00eh,00eh,00eh,00eh,01fh,03fh,03fh,091h,081h,081h,081h,061h,061h,061h,061h	; 4cad  ......??....aaaa
	defb 0ffh,00fh,007h,003h,003h,001h,001h,001h,071h,071h,071h,071h,071h,071h,071h,071h	; 4cbd  ........qqqqqqqq
	defb 0c1h,061h,063h,0c3h,003h,003h,007h,006h,031h,031h,031h,0a1h,0a1h,0a1h,091h,091h	; 4ccd  .ac.....111.....
	defb 006h,006h,004h,004h,004h,007h,087h,083h,091h,081h,081h,081h,061h,061h,061h,061h	; 4cdd  ............aaaa
	defb 01fh,0b8h,093h,0c7h,0cfh,0c7h,0c7h,0c3h,071h,071h,071h,071h,071h,071h,071h,031h	; 4ced  ........qqqqqqq1
	defb 0c1h,0c0h,0c0h,080h,080h,000h,000h,000h,031h,031h,031h,0a1h,0a1h,0a1h,001h,001h	; 4cfd  ........111.....
	defb 000h,000h,000h,000h,0e0h,0f0h,0f0h,090h,001h,001h,001h,001h,061h,061h,061h,061h	; 4d0d  ............aaaa
	defb 0f0h,0e3h,09ch,060h,000h,080h,0c0h,0e0h,071h,071h,071h,071h,071h,071h,071h,031h	; 4d1d  ...`....qqqqqqq1
	defb 0f0h,0f9h,07fh,03eh,01eh,00eh,00eh,00eh,031h,031h,031h,0a1h,0a1h,0a1h,091h,091h	; 4d2d  ...>....111.....
	defb 00eh,00eh,00eh,00eh,00eh,01fh,03fh,03fh,091h,081h,081h,081h,061h,061h,061h,061h	; 4d3d  ......??....aaaa
	defb 0f1h,0fbh,079h,038h,030h,030h,060h,060h,071h,071h,071h,071h,071h,071h,071h,031h	; 4d4d  ..y800``qqqqqqq1
	defb 0c0h,080h,000h,000h,000h,000h,000h,000h,031h,031h,001h,001h,001h,001h,001h,001h	; 4d5d  ........11......
	defb 000h,000h,000h,001h,001h,001h,081h,080h,001h,001h,061h,061h,061h,061h,061h,061h	; 4d6d  ..........aaaaaa
	defb 0ffh,08eh,038h,0f3h,0fch,070h,038h,03ch,071h,071h,071h,071h,071h,071h,071h,031h	; 4d7d  ..8..p8<qqqqqqq1
	defb 01ch,00eh,00fh,007h,007h,00fh,019h,030h,031h,031h,031h,0a1h,0a1h,0a1h,091h,091h	; 4d8d  .......0111.....
	defb 060h,0c0h,0c0h,0c0h,0f0h,0f8h,0fch,0fch,091h,081h,081h,081h,061h,061h,061h,061h	; 4d9d  `...........aaaa
	defb 00eh,03fh,0ffh,007h,006h,00ch,018h,030h,071h,071h,071h,071h,071h,071h,071h,031h	; 4dad  .?.....0qqqqqqq1
	defb 060h,0c0h,080h,000h,080h,0c0h,0c0h,0e0h,031h,031h,031h,0a1h,0a1h,0a1h,091h,091h	; 4dbd  `.......111.....
	defb 0f0h,070h,038h,03ch,01ch,03eh,07fh,07fh,091h,081h,081h,081h,061h,061h,061h,061h	; 4dcd  .p8<.>......aaaa

; ======================================================================
; CODIGO 0x4ddd..0x522f  (1106 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== LOS ENCUENTROS =====
; ----------------------------------------------------------------------
azar_hasta_C:		; A, un azar menor que C
	push de			;4ddd
	push hl			;4dde
	push bc			;4ddf
	call azar		;4de0   ; un byte
	pop bc			;4de3
	push bc			;4de4
	ld e,c			;4de5
	call multiplica		;4de6   ; HL, A por E
	ld a,h			;4de9
	pop bc			;4dea
	pop hl			;4deb
	pop de			;4dec
	ret			;4ded
azar_mas_C:		; A, un azar menor que C, mas C
	call azar_hasta_C		;4dee   ; A, un azar menor que C
	add a,c			;4df1
	ret			;4df2
quien_espera_aqui:		; el pozo, la joya o un bicho
	ld a,(0e832h)		;4df3   ; que casilla es
	ld hl,(0e82bh)		;4df6   ; donde esta en el mapa
	ld de,03000h		;4df9
	add hl,de			;4dfc
	ld (hl),a			;4dfd
	ld a,(0e831h)		;4dfe   ; quien espera en esta casilla
	cp 002h		;4e01   ; el kraken
	jp z,el_kraken		;4e03
	cp 00fh		;4e06   ; la torre negra
	jr nz,bicho_fijo		;4e08
	ld a,(0e8b3h)		;4e0a   ; cuantos son en el grupo
	ld b,a			;4e0d
mira_si_ya_lo_vio:
	push bc			;4e0e
	ld a,(0e8b3h)		;4e0f   ; cuantos son en el grupo
	inc a			;4e12
	sub b			;4e13   ; del primero al ultimo
	call ficha_de		;4e14   ; IX, los datos del numero A
	pop bc			;4e17
	ld a,(ix+025h)		;4e18   ; 1, ya ha visto la joya
	or a			;4e1b
	jp nz,no_hay_nadie		;4e1c
	djnz mira_si_ya_lo_vio		;4e1f
	call suena_mucho		;4e21   ; treinta golpes
	call borra_lo_de_abajo		;4e24   ; limpia el texto y los mensajes
	ld hl,05effh		;4e27
	call escribe_un_mensaje		;4e2a   ; el primer byte es la fila
	call 00156h		;4e2d   ; BIOS KILBUF - Clears keyboard buffer
espera_a_que_lo_lea:
	call 0009fh		;4e30   ; BIOS CHGET - One character input (waiting)
	cp 00dh		;4e33
	jr nz,espera_a_que_lo_lea		;4e35
	ld a,(0e8b3h)		;4e37   ; cuantos son en el grupo
	ld b,a			;4e3a
premio_de_la_joya:		; dos niveles mas para cada uno, una sola vez
	push bc			;4e3b
	ld a,(0e8b3h)		;4e3c   ; cuantos son en el grupo
	inc a			;4e3f
	sub b			;4e40   ; del primero al ultimo
	call ficha_de		;4e41   ; IX, los datos del numero A
	ld (ix+025h),001h		;4e44   ; 1, ya ha visto la joya
	inc (ix+01bh)		;4e48   ; su nivel
	call sube_de_nivel		;4e4b   ; hasta 8 de vida y de destreza, y hasta 4 de fuerza
	pop bc			;4e4e
	djnz premio_de_la_joya		;4e4f
	call borra_los_mensajes		;4e51   ; cinco filas
	jp no_hay_nadie		;4e54
bicho_fijo:
	ld c,064h		;4e57   ; del 0 al 99
	call azar_hasta_C		;4e59   ; A, un azar menor que C
	cp 01eh		;4e5c   ; treinta de cada cien veces, no esta
	jp c,no_hay_nadie		;4e5e
viene_alguien:		; un encuentro
	xor a			;4e61   ; a cero
	ld (0e847h),a		;4e62   ; por que asalto va
	call dos_golpes		;4e65   ; dos ruidos
	ld hl,05eebh		;4e68
	call escribe_un_mensaje		;4e6b   ; el primer byte es la fila
	call espera_de_lectura		;4e6e   ; mas larga cuanto mas alto el numero
	call borra_lo_de_abajo		;4e71   ; limpia el texto y los mensajes
	ld c,065h		;4e74   ; del 0 al 100
	call azar_hasta_C		;4e76   ; A, un azar menor que C
	ld c,a			;4e79
	ld d,000h		;4e7a
	ld a,(0e844h)		;4e7c   ; entre cuantas clases de bicho se sortea
	inc a			;4e7f
	ld b,a			;4e80
cual_viene:
	ld a,(0e844h)		;4e81   ; entre cuantas clases de bicho se sortea
	inc a			;4e84
	sub b			;4e85   ; del primero al ultimo
	ld e,a			;4e86
	call cuanto_sale		;4e87
	add a,d			;4e8a
	ld d,a			;4e8b
	cp c			;4e8c
	jr nc,cuantos_vienen		;4e8d
	djnz cual_viene		;4e8f
cuantos_vienen:
	call que_bicho_es		;4e91   ; el que toque, segun el piso
	ld (0e8b6h),a		;4e94   ; que bicho es; 0, gente
	or a			;4e97
	jp z,viene_gente		;4e98   ; uno o mas, con su nombre
	call cuantos_mas		;4e9b
	ld c,a			;4e9e
	inc c			;4e9f
	call azar_mas_C		;4ea0   ; A, un azar menor que C, mas C
monta_el_grupo:
	ld (0e8b4h),a		;4ea3   ; cuantos son ellos
	cp 006h		;4ea6   ; cinco a la vista, como mucho
	jr c,monta_el_grupo_p1		;4ea8
	ld a,005h		;4eaa
monta_el_grupo_p1:
	ld (0e8b5h),a		;4eac   ; cuantos de ellos se ven
	call nombre_del_bicho		;4eaf
	ld a,005h		;4eb2
	call dato_del_bicho		;4eb4   ; el numero A de los siete
	ld (0e845h),a		;4eb7   ; lo faciles que son de asustar
	ld a,006h		;4eba
	call dato_del_bicho		;4ebc   ; el numero A de los siete
	ld (0e846h),a		;4ebf   ; lo que llevan: 0 nada, 1 oro, 2 y armas, 3 todo, 4 el manto
	ld a,(0e8b4h)		;4ec2   ; cuantos son ellos
	ld b,a			;4ec5
nombra_a_uno:
	push bc			;4ec6
	ld a,(0e8b4h)		;4ec7   ; cuantos son ellos
	add a,006h		;4eca
	sub b			;4ecc   ; las fichas de ellos empiezan en la seis
	call ficha_de		;4ecd   ; IX, los datos del numero A
	ld hl,(0e8a5h)		;4ed0   ; el nombre del bicho
nombra_a_uno_p1:
	ld a,(hl)			;4ed3
	or a			;4ed4
	jr z,nombra_a_uno_p2		;4ed5
	ld (ix+000h),a		;4ed7   ; su nombre
	inc ix		;4eda
	inc hl			;4edc
	jr nombra_a_uno_p1		;4edd
nombra_a_uno_p2:
	ld (ix+000h),020h		;4edf   ; su nombre
	pop bc			;4ee3
	ld a,(0e8b4h)		;4ee4   ; cuantos son ellos
	cp 001h		;4ee7   ; es uno solo
	jr z,nombra_a_uno_p3		;4ee9
	add a,041h		;4eeb   ; A, B, C...
	sub b			;4eed
	inc ix		;4eee
	ld (ix+000h),a		;4ef0   ; su nombre
nombra_a_uno_p3:
	inc ix		;4ef3
	ld (ix+000h),000h		;4ef5   ; su nombre
	djnz nombra_a_uno		;4ef9
	ld hl,00000h		;4efb
	ld (0e848h),hl		;4efe   ; la vida de todos ellos, al empezar
	ld a,(0e8b4h)		;4f01   ; cuantos son ellos
	ld b,a			;4f04
numeros_de_uno:		; vida, destreza, fuerza, arma y defensa, al azar
	push bc			;4f05
	ld a,(0e8b4h)		;4f06   ; cuantos son ellos
	add a,006h		;4f09
	sub b			;4f0b   ; las fichas de ellos empiezan en la seis
	call ficha_de		;4f0c   ; IX, los datos del numero A
	ld a,000h		;4f0f
	call dato_del_bicho		;4f11   ; el numero A de los siete
	ld c,a			;4f14
	call azar_mas_C		;4f15   ; A, un azar menor que C, mas C
	inc a			;4f18
	ld (ix+00dh),a		;4f19   ; su vida, entera
	ld (ix+00ch),a		;4f1c   ; su vida
	ld e,a			;4f1f
	ld d,000h		;4f20
	ld hl,(0e848h)		;4f22   ; la vida de todos ellos, al empezar
	add hl,de			;4f25
	ld (0e848h),hl		;4f26   ; la vida de todos ellos, al empezar
	ld a,001h		;4f29
	call dato_del_bicho		;4f2b   ; el numero A de los siete
	ld c,a			;4f2e
	call azar_mas_C		;4f2f   ; A, un azar menor que C, mas C
	inc a			;4f32
	ld (ix+00eh),a		;4f33   ; su destreza
	ld a,002h		;4f36
	call dato_del_bicho		;4f38   ; el numero A de los siete
	ld c,a			;4f3b
	call azar_mas_C		;4f3c   ; A, un azar menor que C, mas C
	inc a			;4f3f
	ld (ix+00fh),a		;4f40   ; su fuerza
	ld a,003h		;4f43
	call dato_del_bicho		;4f45   ; el numero A de los siete
	ld (ix+010h),a		;4f48   ; su arma
	ld a,004h		;4f4b
	call dato_del_bicho		;4f4d   ; el numero A de los siete
	ld (ix+011h),a		;4f50   ; su defensa
	pop bc			;4f53
	djnz numeros_de_uno		;4f54
	ld hl,(0e848h)		;4f56   ; la vida de todos ellos, al empezar
	ld (0e84ah),hl		;4f59   ; la vida que les queda
empieza_la_pelea:
	call pinta_a_los_enemigos		;4f5c
	ld hl,00000h		;4f5f
	ld (0e84ch),hl		;4f62   ; la vida de los tuyos
	ld a,(0e8b3h)		;4f65   ; cuantos son en el grupo
	ld b,a			;4f68
suma_la_vida_de_los_tuyos:
	push bc			;4f69
	ld a,(0e8b3h)		;4f6a   ; cuantos son en el grupo
	inc a			;4f6d
	sub b			;4f6e   ; del primero al ultimo
	call ficha_de		;4f6f   ; IX, los datos del numero A
	ld e,(ix+00ch)		;4f72   ; su vida
	ld d,000h		;4f75
	ld hl,(0e84ch)		;4f77   ; la vida de los tuyos
	add hl,de			;4f7a
	ld (0e84ch),hl		;4f7b   ; la vida de los tuyos
	pop bc			;4f7e
	djnz suma_la_vida_de_los_tuyos		;4f7f
	ld a,001h		;4f81
	ld (0e840h),a		;4f83   ; 1, hay pelea
no_hay_nadie:
	ret			;4f86
viene_gente:		; uno o mas, con su nombre
	ld a,001h		;4f87
	ld (0e8b4h),a		;4f89   ; cuantos son ellos
	ld a,003h		;4f8c
	ld (0e846h),a		;4f8e   ; lo que llevan: 0 nada, 1 oro, 2 y armas, 3 todo, 4 el manto
	call azar		;4f91   ; un byte
	and 002h		;4f94
	ld (0e850h),a		;4f96   ; distinto de cero, no quieren hablar
uno_mas:
	call azar		;4f99   ; un byte
	and 002h		;4f9c
	or a			;4f9e
	jr z,uno_mas_p1		;4f9f
	ld a,(0e8b4h)		;4fa1   ; cuantos son ellos
	inc a			;4fa4
	ld (0e8b4h),a		;4fa5   ; cuantos son ellos
	cp 005h		;4fa8
	jr nz,uno_mas		;4faa
uno_mas_p1:
	ld a,(0e8b4h)		;4fac   ; cuantos son ellos
	ld (0e8b5h),a		;4faf   ; cuantos de ellos se ven
	ld b,a			;4fb2
inventa_a_una_persona:		; nombre, cabeza, ropa, nivel y numeros
	push bc			;4fb3
	ld a,(0e8b4h)		;4fb4   ; cuantos son ellos
	add a,006h		;4fb7
	sub b			;4fb9   ; las fichas de ellos empiezan en la seis
	call ficha_de		;4fba   ; IX, los datos del numero A
	push ix		;4fbd
	pop hl			;4fbf
	ld b,028h		;4fc0   ; cuarenta bytes
inventa_a_una_persona_p1:
	ld (hl),000h		;4fc2
	inc hl			;4fc4
	djnz inventa_a_una_persona_p1		;4fc5
	call inventa_un_nombre		;4fc7   ; de dos a cuatro silabas
	ld c,003h		;4fca   ; del 0 al 2
	call azar_hasta_C		;4fcc   ; A, un azar menor que C
	ld c,a			;4fcf
	ld a,(0e82fh)		;4fd0   ; el piso: 0 la ciudad, 1 a 5 bajo tierra, 6 los colores, 7 la torre
	inc a			;4fd3
	sub c			;4fd4
	jr c,inventa_a_una_persona_p2		;4fd5
	jr z,inventa_a_una_persona_p2		;4fd7
	jr inventa_a_una_persona_p3		;4fd9
inventa_a_una_persona_p2:
	ld a,001h		;4fdb
inventa_a_una_persona_p3:
	ld (ix+01bh),a		;4fdd   ; su nivel
	ld c,096h		;4fe0   ; del 0 al 149
	call azar_hasta_C		;4fe2   ; A, un azar menor que C
	ld (ix+01ch),a		;4fe5   ; su experiencia
	ld c,03ch		;4fe8   ; del 0 al 59
	call azar_hasta_C		;4fea   ; A, un azar menor que C
	ld (ix+020h),a		;4fed   ; su dinero, byte bajo
	ld c,032h		;4ff0   ; del 0 al 49
	call azar_hasta_C		;4ff2   ; A, un azar menor que C
	ld e,a			;4ff5
	ld a,(ix+01bh)		;4ff6   ; su nivel
	call multiplica		;4ff9   ; HL, A por E
	ld e,(ix+020h)		;4ffc   ; su dinero, byte bajo
	ld d,000h		;4fff
	add hl,de			;5001
	ld (ix+020h),l		;5002   ; su dinero, byte bajo
	ld (ix+021h),h		;5005   ; su dinero, byte alto
	ld c,009h		;5008
	ld a,(0e82fh)		;500a   ; el piso: 0 la ciudad, 1 a 5 bajo tierra, 6 los colores, 7 la torre
	inc a			;500d
	ld b,a			;500e
	push bc			;500f
	call suma_de_azares		;5010   ; B veces un azar hasta C
	inc a			;5013
	ld (ix+00dh),a		;5014   ; su vida, entera
	ld (ix+00ch),a		;5017   ; su vida
	pop bc			;501a
	push bc			;501b
	call suma_de_azares		;501c   ; B veces un azar hasta C
	inc a			;501f
	ld (ix+00eh),a		;5020   ; su destreza
	pop bc			;5023
	ld c,005h		;5024
	call suma_de_azares		;5026   ; B veces un azar hasta C
	inc a			;5029
	ld (ix+00fh),a		;502a   ; su fuerza
	xor a			;502d
	ld (ix+010h),a		;502e   ; su arma
	ld (ix+011h),a		;5031   ; su defensa
	ld c,014h		;5034   ; del 0 al 19
	call azar_hasta_C		;5036   ; A, un azar menor que C
	ld (ix+012h),a		;5039   ; su cabeza
	ld (ix+015h),a		;503c   ; su casco
	ld c,006h		;503f   ; del 0 al 5
	call azar_hasta_C		;5041   ; A, un azar menor que C
	or a			;5044
	jr nz,inventa_a_una_persona_p4		;5045
	ld c,005h		;5047   ; del 0 al 4
	call azar_hasta_C		;5049   ; A, un azar menor que C
	inc a			;504c
	ld (ix+016h),a		;504d   ; su armadura
	jr inventa_a_una_persona_p5		;5050
inventa_a_una_persona_p4:
	xor a			;5052
	ld (ix+016h),a		;5053   ; su armadura
	ld c,00ah		;5056   ; del 0 al 9
	call azar_hasta_C		;5058   ; A, un azar menor que C
	ld (ix+013h),a		;505b   ; su ropa
inventa_a_una_persona_p5:
	xor a			;505e
	ld (ix+014h),a		;505f   ; su escudo
	pop bc			;5062
	dec b			;5063
	jp nz,inventa_a_una_persona		;5064   ; nombre, cabeza, ropa, nivel y numeros
	ld a,005h		;5067
	ld (0e845h),a		;5069   ; lo faciles que son de asustar
	ld c,014h		;506c   ; del 0 al 19
	call azar_hasta_C		;506e   ; A, un azar menor que C
	or a			;5071
	jr z,suma_la_vida_de_ellos		;5072
	ld a,(0e82fh)		;5074   ; el piso: 0 la ciudad, 1 a 5 bajo tierra, 6 los colores, 7 la torre
	or a			;5077   ; en la ciudad
	jr nz,gente_armada		;5078
suma_la_vida_de_ellos:
	ld hl,00000h		;507a
	ld (0e848h),hl		;507d   ; la vida de todos ellos, al empezar
	ld a,(0e8b4h)		;5080   ; cuantos son ellos
	ld b,a			;5083
suma_la_vida_de_ellos_p1:
	push bc			;5084
	ld a,(0e8b4h)		;5085   ; cuantos son ellos
	add a,006h		;5088
	sub b			;508a   ; las fichas de ellos empiezan en la seis
	call ficha_de		;508b   ; IX, los datos del numero A
	ld a,(ix+00dh)		;508e   ; su vida, entera
	ld e,a			;5091
	ld d,000h		;5092
	ld hl,(0e848h)		;5094   ; la vida de todos ellos, al empezar
	add hl,de			;5097
	ld (0e848h),hl		;5098   ; la vida de todos ellos, al empezar
	pop bc			;509b
	djnz suma_la_vida_de_ellos_p1		;509c
	ld a,001h		;509e
	ld (0e840h),a		;50a0   ; 1, hay pelea
	ld hl,(0e848h)		;50a3   ; la vida de todos ellos, al empezar
	ld (0e84ah),hl		;50a6   ; la vida que les queda
	jp empieza_la_pelea		;50a9
gente_armada:
	ld a,(0e8b4h)		;50ac   ; cuantos son ellos
	ld b,a			;50af
arma_a_uno:		; arma, escudo, casco y armadura, segun su nivel
	push bc			;50b0
	ld a,(0e8b4h)		;50b1   ; cuantos son ellos
	add a,006h		;50b4
	sub b			;50b6   ; las fichas de ellos empiezan en la seis
	call ficha_de		;50b7   ; IX, los datos del numero A
	ld c,009h		;50ba   ; del 0 al 8
	call azar_hasta_C		;50bc   ; A, un azar menor que C
	add a,(ix+00eh)		;50bf   ; su destreza
	ld (ix+00eh),a		;50c2   ; su destreza
	call azar_hasta_C		;50c5   ; A, un azar menor que C
	add a,(ix+00fh)		;50c8   ; su fuerza
	ld (ix+00fh),a		;50cb   ; su fuerza
	ld c,003h		;50ce   ; del 0 al 2
	call azar_hasta_C		;50d0   ; A, un azar menor que C
	ld c,a			;50d3
	ld a,003h		;50d4
	sub c			;50d6
	add a,(ix+01bh)		;50d7   ; su nivel
	cp 00ah		;50da
	jr c,arma_a_uno_p1		;50dc
	ld a,009h		;50de
arma_a_uno_p1:
	ld (ix+010h),a		;50e0   ; su arma
	cp 006h		;50e3   ; lanza
	jr z,arma_a_uno_p3		;50e5
	cp 008h		;50e7   ; mandoble
	jr z,arma_a_uno_p3		;50e9
	cp 009h		;50eb   ; o hacha: sin escudo
	jr z,arma_a_uno_p3		;50ed
	ld a,002h		;50ef
	add a,(ix+01bh)		;50f1   ; su nivel
	ld c,a			;50f4
	call azar_hasta_C		;50f5   ; A, un azar menor que C
	cp 004h		;50f8
	jr c,arma_a_uno_p2		;50fa
	ld a,003h		;50fc
arma_a_uno_p2:
	ld (ix+014h),a		;50fe   ; su escudo
	add a,(ix+011h)		;5101   ; su defensa
	ld (ix+011h),a		;5104   ; su defensa
arma_a_uno_p3:
	ld a,(ix+01bh)		;5107   ; su nivel
	ld c,a			;510a
	call azar_hasta_C		;510b   ; A, un azar menor que C
	ld l,a			;510e
	ld h,000h		;510f
	ld a,003h		;5111
	call divide		;5113   ; C, HL entre A
	cp 004h		;5116
	jr c,arma_a_uno_p4		;5118
	ld a,003h		;511a
arma_a_uno_p4:
	or a			;511c
	jr z,arma_a_uno_p5		;511d
	add a,014h		;511f
arma_a_uno_p5:
	ld (ix+015h),a		;5121   ; su casco
	ld c,004h		;5124   ; del 0 al 3
	call azar_hasta_C		;5126   ; A, un azar menor que C
	ld c,a			;5129
	ld a,(ix+01bh)		;512a   ; su nivel
	inc a			;512d
	sub c			;512e
	jr nc,arma_a_uno_p6		;512f
	ld a,000h		;5131   ; ¿es cero?
arma_a_uno_p6:
	cp 006h		;5133
	jr c,arma_a_uno_p7		;5135
	ld a,005h		;5137
arma_a_uno_p7:
	add a,a			;5139   ; por 2
	add a,(ix+011h)		;513a   ; su defensa
	ld (ix+011h),a		;513d   ; su defensa
	srl a		;5140   ; entre 2
	cp 006h		;5142
	jr c,arma_a_uno_p8		;5144
	ld a,005h		;5146
arma_a_uno_p8:
	ld (ix+016h),a		;5148   ; su armadura
	pop bc			;514b
	dec b			;514c
	jp nz,arma_a_uno		;514d   ; arma, escudo, casco y armadura, segun su nivel
	ld a,00ah		;5150
	ld (0e845h),a		;5152   ; lo faciles que son de asustar
	ld c,014h		;5155   ; del 0 al 19
	call azar_hasta_C		;5157   ; A, un azar menor que C
	or a			;515a
	jr z,arma_a_uno_p9		;515b
	jp suma_la_vida_de_ellos		;515d
arma_a_uno_p9:
	ld c,004h		;5160   ; del 0 al 3
	call azar_hasta_C		;5162   ; A, un azar menor que C
	or a			;5165
	jr nz,gente_hostil		;5166
	ld a,(0e8b4h)		;5168   ; cuantos son ellos
	ld b,a			;516b
mas_fuertes:
	push bc			;516c
	ld a,(0e8b4h)		;516d   ; cuantos son ellos
	add a,006h		;5170
	sub b			;5172   ; las fichas de ellos empiezan en la seis
	call ficha_de		;5173   ; IX, los datos del numero A
	ld a,(ix+00eh)		;5176   ; su destreza
	call un_poco_mas		;5179   ; por doce y entre diez
	ld (ix+00eh),a		;517c   ; su destreza
	ld a,(ix+00fh)		;517f   ; su fuerza
	call un_poco_mas		;5182   ; por doce y entre diez
	ld (ix+00eh),a		;5185   ; su destreza
	pop bc			;5188
	djnz mas_fuertes		;5189
	ld a,005h		;518b
	ld (0e845h),a		;518d   ; lo faciles que son de asustar
	jp suma_la_vida_de_ellos		;5190
gente_hostil:
	ld a,(0e8b4h)		;5193   ; cuantos son ellos
	ld b,a			;5196
mas_debiles:
	push bc			;5197
	ld a,(0e8b4h)		;5198   ; cuantos son ellos
	add a,006h		;519b
	sub b			;519d   ; las fichas de ellos empiezan en la seis
	call ficha_de		;519e   ; IX, los datos del numero A
	ld a,(ix+00eh)		;51a1   ; su destreza
	ld e,009h		;51a4
	call multiplica		;51a6   ; HL, A por E
	ld a,00ah		;51a9
	call divide		;51ab   ; C, HL entre A
	ld a,c			;51ae
	ld (ix+00eh),a		;51af   ; su destreza
	ld a,(ix+00fh)		;51b2   ; su fuerza
	call un_poco_mas		;51b5   ; por doce y entre diez
	ld (ix+00fh),a		;51b8   ; su fuerza
	pop bc			;51bb
	djnz mas_debiles		;51bc
	xor a			;51be   ; a cero
	ld (0e845h),a		;51bf   ; lo faciles que son de asustar
	ld a,001h		;51c2
	ld (0e850h),a		;51c4   ; distinto de cero, no quieren hablar
	jp suma_la_vida_de_ellos		;51c7
un_poco_mas:		; por doce y entre diez
	ld e,00ch		;51ca
	call multiplica		;51cc   ; HL, A por E
	ld a,00ah		;51cf
	call divide		;51d1   ; C, HL entre A
	ld a,c			;51d4
	ret			;51d5
inventa_un_nombre:		; de dos a cuatro silabas
	ld hl,0e8b7h		;51d6   ; una ficha suelta: la que se hace, se carga o se guarda
	ld c,003h		;51d9   ; una de cada tres, acabado en "son"
	call azar_hasta_C		;51db   ; A, un azar menor que C
	add a,002h		;51de
	ld b,a			;51e0
otra_silaba:
	call una_consonante		;51e1   ; una de veintiuna
	call una_vocal		;51e4   ; a, i, u, e, o
	djnz otra_silaba		;51e7
	ld c,003h		;51e9   ; del 0 al 2
	call azar_hasta_C		;51eb   ; A, un azar menor que C
	or a			;51ee
	call z,acaba_en_son		;51ef   ; le pone "son"
	xor a			;51f2
	ld (hl),a			;51f3
	push ix		;51f4
	ld hl,0e8b7h		;51f6   ; una ficha suelta: la que se hace, se carga o se guarda
	ld a,(hl)			;51f9   ; una ficha suelta: la que se hace, se carga o se guarda
	sub 020h		;51fa   ; la primera, mayuscula
	ld (ix+000h),a		;51fc   ; su nombre
	inc hl			;51ff
	inc ix		;5200
otra_silaba_p1:
	ld a,(hl)			;5202
	ld (ix+000h),a		;5203   ; su nombre
	inc hl			;5206
	inc ix		;5207
	or a			;5209
	jr nz,otra_silaba_p1		;520a
	pop ix		;520c
	ret			;520e
acaba_en_son:		; le pone "son"
	dec hl			;520f
	ld a,073h		;5210   ; "s"
	ld (hl),a			;5212
	inc hl			;5213
	ld a,06fh		;5214   ; "o"
	ld (hl),a			;5216
	inc hl			;5217
	ld a,06eh		;5218   ; "n"
	ld (hl),a			;521a
	inc hl			;521b
	ret			;521c
una_vocal:		; a, i, u, e, o
	push hl			;521d
	ld c,005h		;521e   ; del 0 al 4
	call azar_hasta_C		;5220   ; A, un azar menor que C
	ld e,a			;5223
	ld d,000h		;5224
	ld hl,0522fh		;5226
	add hl,de			;5229   ; el que toca
	ld a,(hl)			;522a
	pop hl			;522b
	ld (hl),a			;522c
	inc hl			;522d
	ret			;522e

; ----------------------------------------------------------------------
; DATOS vocales: Para inventar nombres
;   0x522f..0x5235  (6 bytes)
DATA_vocales:
	defb 061h,069h,075h,065h,06fh,000h	; 522f

; ======================================================================
; CODIGO 0x5235..0x5247  (18 bytes)
; ======================================================================


una_consonante:		; una de veintiuna
	push hl			;5235
	ld c,015h		;5236   ; del 0 al 20
	call azar_hasta_C		;5238   ; A, un azar menor que C
	ld e,a			;523b
	ld d,000h		;523c
	ld hl,05247h		;523e
	add hl,de			;5241   ; el que toca
	ld a,(hl)			;5242
	pop hl			;5243
	ld (hl),a			;5244
	inc hl			;5245
	ret			;5246

; ----------------------------------------------------------------------
; DATOS consonantes: Para inventar nombres
;   0x5247..0x525c  (21 bytes)
DATA_consonantes:
	defb 071h,077h,072h,074h,079h,070h,073h,064h,066h,067h,068h,06ah,06bh,06ch,07ah,078h	; 5247  qwrtypsdfghjklzx
	defb 063h,076h,062h,06eh,06dh	; 5257

; ======================================================================
; CODIGO 0x525c..0x5352  (246 bytes)
; ======================================================================


suma_de_azares:		; B veces un azar hasta C
	ld d,000h		;525c
suma_de_azares_p1:
	call azar_hasta_C		;525e   ; A, un azar menor que C
	add a,d			;5261
	ld d,a			;5262
	djnz suma_de_azares_p1		;5263
	ret			;5265
el_kraken:
	ld a,01ch		;5266
	ld (0e8b6h),a		;5268   ; que bicho es; 0, gente
	ld a,001h		;526b
	jp monta_el_grupo		;526d
dos_golpes:		; dos ruidos
	push af			;5270
	push bc			;5271
	push de			;5272
	push hl			;5273
	call un_golpe		;5274   ; el ruido
	ld hl,00b00h		;5277
dos_golpes_p1:
	dec hl			;527a
	ld a,h			;527b
	or l			;527c
	jr nz,dos_golpes_p1		;527d
	call un_golpe		;527f   ; el ruido
	pop hl			;5282
	pop de			;5283
	pop bc			;5284
	pop af			;5285
	ret			;5286
un_golpe:		; el ruido
	ld a,000h		;5287   ; tono de la voz A, parte fina
	ld e,055h		;5289
	call 00093h		;528b   ; BIOS WRTPSG - Writes data to PSG-register
	ld a,001h		;528e   ; tono de la voz A, parte gruesa
	ld e,000h		;5290
	call 00093h		;5292   ; BIOS WRTPSG - Writes data to PSG-register
	ld a,007h		;5295   ; que voces suenan, y cual lleva ruido
	ld e,0beh		;5297
	call 00093h		;5299   ; BIOS WRTPSG - Writes data to PSG-register
	ld a,008h		;529c   ; volumen de la voz A
	ld e,00fh		;529e
	call 00093h		;52a0   ; BIOS WRTPSG - Writes data to PSG-register
	ld a,00dh		;52a3   ; forma de la envolvente
	ld e,00ah		;52a5
	call 00093h		;52a7   ; BIOS WRTPSG - Writes data to PSG-register
	ld hl,00900h		;52aa
un_golpe_p1:
	dec hl			;52ad
	ld a,l			;52ae
	or h			;52af
	jr nz,un_golpe_p1		;52b0
	ld a,007h		;52b2   ; que voces suenan, y cual lleva ruido
	ld e,0bfh		;52b4
	call 00093h		;52b6   ; BIOS WRTPSG - Writes data to PSG-register
	ret			;52b9

; ----------------------------------------------------------------------
; ===== LA PELEA =====
; ----------------------------------------------------------------------
pelea:		; Attack, Run o Talk
	ld a,(0e8b3h)		;52ba   ; cuantos son en el grupo
	ld b,a			;52bd
	ld a,(0e8b4h)		;52be   ; cuantos son ellos
	add a,b			;52c1
	ld (0e84eh),a		;52c2   ; cuantos son entre todos
	ld a,(0e8b4h)		;52c5   ; cuantos son ellos
	add a,005h		;52c8
	ld (0e851h),a		;52ca   ; cuantos son ellos, mas cinco
	xor a			;52cd   ; a cero
	ld (0e852h),a		;52ce   ; 1, los tuyos no pegan en este asalto
	call borra_los_mensajes		;52d1   ; cinco filas
	ld hl,05eaeh		;52d4
	call escribe_un_mensaje		;52d7   ; el primer byte es la fila
que_hace:
	call 00156h		;52da   ; BIOS KILBUF - Clears keyboard buffer
	call 0009fh		;52dd   ; BIOS CHGET - One character input (waiting)
	cp 041h		;52e0   ; A
	jp z,un_asalto		;52e2   ; otro asalto
	cp 061h		;52e5   ; ¿"a"?
	jp z,un_asalto		;52e7   ; otro asalto
	cp 054h		;52ea   ; T
	jp z,hablar		;52ec   ; solo con gente, y si no se ha empezado a pelear
	cp 074h		;52ef   ; ¿"t"?
	jp z,hablar		;52f1   ; solo con gente, y si no se ha empezado a pelear
	cp 052h		;52f4   ; R
	jp z,huir		;52f6   ; hacia un lado al azar
	cp 072h		;52f9   ; ¿"r"?
	jp z,huir		;52fb   ; hacia un lado al azar
	jr que_hace		;52fe
hablar:		; solo con gente, y si no se ha empezado a pelear
	ld a,(0e84fh)		;5300   ; 1, ya se ha empezado a pelear
	ld b,a			;5303
	ld a,(0e850h)		;5304   ; estos no quieren hablar
	add a,b			;5307
	ld b,a			;5308
	ld a,(0e8b6h)		;5309   ; que bicho es; 0, gente
	add a,b			;530c
	or a			;530d
	jp nz,pierde_el_turno		;530e
	call borra_los_mensajes		;5311   ; cinco filas
	ld a,(0e8b4h)		;5314   ; cuantos son ellos
	ld b,a			;5317
	ld a,(0e8b3h)		;5318   ; cuantos son en el grupo
	add a,b			;531b
	cp 006h		;531c   ; no caben en el grupo
	jr c,que_le_dice		;531e
	ld hl,05352h		;5320
	call escribe_un_mensaje		;5323   ; el primer byte es la fila
	call espera_ANY_KEY		;5326   ; pone [ANY KEY] y espera una tecla
	ret			;5329
que_le_dice:
	ld hl,0536eh		;532a
	call escribe_un_mensaje		;532d   ; el primer byte es la fila
	call 00156h		;5330   ; BIOS KILBUF - Clears keyboard buffer
tecla_de_hablar:
	call 0009fh		;5333   ; BIOS CHGET - One character input (waiting)
	cp 04ah		;5336   ; J: que vengan
	jp z,se_unen		;5338   ; sus datos, detras de los tuyos
	cp 06ah		;533b   ; ¿"j"?
	jp z,se_unen		;533d   ; sus datos, detras de los tuyos
	cp 047h		;5340   ; G: adios
	ret z			;5342
	cp 067h		;5343   ; ¿"g"?
	ret z			;5345
	cp 059h		;5346   ; Y: la bolsa o la vida
	jp z,un_asalto		;5348   ; otro asalto
	cp 079h		;534b   ; ¿"y"?
	jp z,un_asalto		;534d   ; otro asalto
	jr tecla_de_hablar		;5350

; ----------------------------------------------------------------------
; DATOS mensaje_5352: "ONYXを めざして がんばりましょう!!"
;   0x5352..0x536e  (28 bytes)
DATA_mensaje_5352:
	defb 014h,020h,020h,04fh,04eh,059h,058h,0a6h,020h,0d2h,0bbh,0deh,0bch,0c3h,020h,0b6h	; 5352  .  ONYX. ..... .
	defb 0deh,0ddh,0cah,0deh,0d8h,0cfh,0bch,0aeh,0b3h,021h,021h,000h	; 5362  .........!!.

; ----------------------------------------------------------------------
; DATOS mensaje_536e: "なにを はなしかけますか ? [J] Join us. [G] Good luck & goodbye.
;   [Y] Your money or your life."
;   0x536e..0x53ca  (92 bytes)
DATA_mensaje_536e:
	defb 012h,020h,020h,0c5h,0c6h,0a6h,020h,0cah,0c5h,0bch,0b6h,0b9h,0cfh,0bdh,0b6h,020h	; 536e  .  ... ........ 
	defb 03fh,00dh,00dh,020h,020h,05bh,04ah,05dh,020h,04ah,06fh,069h,06eh,020h,075h,073h	; 537e  ?..  [J] Join us
	defb 02eh,00dh,020h,020h,05bh,047h,05dh,020h,047h,06fh,06fh,064h,020h,06ch,075h,063h	; 538e  ..  [G] Good luc
	defb 06bh,020h,026h,020h,067h,06fh,06fh,064h,062h,079h,065h,02eh,00dh,020h,020h,05bh	; 539e  k & goodbye..  [
	defb 059h,05dh,020h,059h,06fh,075h,072h,020h,06dh,06fh,06eh,065h,079h,020h,06fh,072h	; 53ae  Y] Your money or
	defb 020h,079h,06fh,075h,072h,020h,06ch,069h,066h,065h,02eh,000h	; 53be   your life..

; ======================================================================
; CODIGO 0x53ca..0x5430  (102 bytes)
; ======================================================================


se_unen:		; sus datos, detras de los tuyos
	ld a,(0e8b3h)		;53ca   ; cuantos son en el grupo
	inc a			;53cd
	call ficha_de		;53ce   ; IX, los datos del numero A
	push ix		;53d1
	ld a,006h		;53d3
	call ficha_de		;53d5   ; IX, los datos del numero A
	push ix		;53d8
	ld hl,00000h		;53da
	ld de,00028h		;53dd
	ld a,(0e8b4h)		;53e0   ; cuantos son ellos
se_unen_p1:
	add hl,de			;53e3
	dec a			;53e4
	jr nz,se_unen_p1		;53e5
	ld c,l			;53e7
	ld b,h			;53e8
	pop hl			;53e9
	pop de			;53ea
	ldir		;53eb
	ld a,(0e8b3h)		;53ed   ; cuantos son en el grupo
	ld b,a			;53f0
	ld a,(0e8b4h)		;53f1   ; cuantos son ellos
	add a,b			;53f4
	ld (0e8b3h),a		;53f5   ; cuantos son en el grupo
	call pinta_el_grupo		;53f8   ; nombres, vidas y figuras
	ret			;53fb
huir:		; hacia un lado al azar
	call borra_los_mensajes		;53fc   ; cinco filas
	ld c,003h		;53ff   ; del 0 al 2
	call azar_hasta_C		;5401   ; A, un azar menor que C
	ld (0e830h),a		;5404   ; hacia donde mira: norte, este, sur, oeste
	call mira_alrededor		;5407
	ld a,(0e833h)		;540a   ; 1, hay una puerta secreta al lado
	or a			;540d   ; no hay puerta secreta al lado
	call z,que_pasa_aqui		;540e
	ld a,(0e834h)		;5411   ; lo que tiene delante: 0 nada, 1 puerta secreta, 2 muro, 3 puerta
	or a			;5414   ; tiene el paso libre
	jr nz,$+84		;5415
	ld c,014h		;5417   ; una de cada veinte veces, no
	call azar_hasta_C		;5419   ; A, un azar menor que C
	cp 002h		;541c
	jr z,$+75		;541e
	ld hl,05430h		;5420
	call escribe_un_mensaje		;5423   ; el primer byte es la fila
	call espera_de_lectura		;5426   ; mas larga cuanto mas alto el numero
	call un_paso		;5429   ; X e Y, una casilla adelante
	call borra_lo_de_abajo		;542c   ; limpia el texto y los mensajes
	ret			;542f

; ----------------------------------------------------------------------
; DATOS mensaje_5430: "つぎも うまく にげれるとは かぎりませんよ..."
;   0x5430..0x5456  (38 bytes)
DATA_mensaje_5430:
	defb 013h,020h,020h,020h,0c2h,0b7h,0deh,0d3h,020h,0b3h,0cfh,0b8h,020h,0c6h,0b9h,0deh	; 5430  .   .... ... ...
	defb 0dah,0d9h,0c4h,0cah,00dh,00dh,020h,020h,020h,020h,0b6h,0b7h,0deh,0d8h,0cfh,0beh	; 5440  ......    ......
	defb 0ddh,0d6h,02eh,02eh,02eh,000h	; 5450

; ----------------------------------------------------------------------
; DATOS mensaje_5456: "しまった! にげられない!"
;   0x5456..0x5469  (19 bytes)
DATA_mensaje_5456:
	defb 014h,020h,020h,020h,0bch,0cfh,0afh,0c0h,021h,020h,0c6h,0b9h,0deh,0d7h,0dah,0c5h	; 5456  .   ....! ......
	defb 0b2h,021h,000h	; 5466

; ======================================================================
; CODIGO 0x5469..0x54ac  (67 bytes)
; ======================================================================


no_puede_huir:
	call dos_golpes		;5469   ; dos ruidos
	ld hl,05456h		;546c
	call escribe_un_mensaje		;546f   ; el primer byte es la fila
	call espera_de_lectura		;5472   ; mas larga cuanto mas alto el numero
pierde_el_turno:
	ld a,001h		;5475
	ld (0e852h),a		;5477   ; 1, los tuyos no pegan en este asalto
un_asalto:		; otro asalto
	call borra_los_mensajes		;547a   ; cinco filas
	ld a,(0e847h)		;547d   ; por que asalto va
	inc a			;5480
	ld (0e847h),a		;5481   ; por que asalto va
	cp 00ah		;5484   ; a los diez asaltos, o...
	jr z,se_van		;5486
	ld hl,(0e84ch)		;5488   ; la vida de los tuyos
	ld a,014h		;548b   ; ...si quedan pocos y los tuyos son mas fuertes
	call divide		;548d   ; C, HL entre A
	ld e,c			;5490
	ld a,(0e845h)		;5491   ; lo faciles que son de asustar
	call multiplica		;5494   ; HL, A por E
	ex de,hl			;5497
	ld hl,(0e84ah)		;5498   ; la vida que les queda
	or a			;549b   ; sin acarreo, para restar
	sbc hl,de		;549c
	jr nc,$+31		;549e
se_van:
	ld hl,054ach		;54a0
	call escribe_un_mensaje		;54a3   ; el primer byte es la fila
	call espera_de_lectura		;54a6   ; mas larga cuanto mas alto el numero
	jp fin_de_la_pelea		;54a9

; ----------------------------------------------------------------------
; DATOS mensaje_54ac: "にげて いった..."
;   0x54ac..0x54bd  (17 bytes)
DATA_mensaje_54ac:
	defb 014h,020h,020h,020h,020h,0c6h,0b9h,0deh,0c3h,020h,0b2h,0afh,0c0h,02eh,02eh,02eh	; 54ac  .    .... ......
	defb 000h	; 54bc

; ======================================================================
; CODIGO 0x54bd..0x56a9  (492 bytes)
; ======================================================================


reparte_los_golpes:
	ld hl,05e9ah		;54bd
	call escribe_un_mensaje		;54c0   ; el primer byte es la fila
	call espera_de_lectura		;54c3   ; mas larga cuanto mas alto el numero
	ld hl,0e85ch		;54c6   ; a quien pega cada uno, o su destreza
	ld b,005h		;54c9   ; 5 veces
	xor a			;54cb
reparte_los_golpes_p1:
	ld (hl),a			;54cc   ; a quien pega cada uno, o su destreza
	inc hl			;54cd
	djnz reparte_los_golpes_p1		;54ce
	ld hl,0e85ch		;54d0   ; a quien pega cada uno, o su destreza
	ld a,(0e8b3h)		;54d3   ; cuantos son en el grupo
	ld b,a			;54d6
apunta_la_destreza_tuya:
	push bc			;54d7
	push hl			;54d8
	ld a,(0e8b3h)		;54d9   ; cuantos son en el grupo
	inc a			;54dc
	sub b			;54dd   ; del primero al ultimo
	call ficha_de		;54de   ; IX, los datos del numero A
	ld a,(ix+00eh)		;54e1   ; su destreza
	pop hl			;54e4
	ld (hl),a			;54e5
	inc hl			;54e6
	pop bc			;54e7
	djnz apunta_la_destreza_tuya		;54e8
	ld hl,0e861h		;54ea   ; a quien pega cada uno, o su destreza
	ld a,(0e8b4h)		;54ed   ; cuantos son ellos
	ld b,a			;54f0
apunta_la_de_ellos:
	push bc			;54f1
	push hl			;54f2
	ld a,(0e8b4h)		;54f3   ; cuantos son ellos
	add a,006h		;54f6
	sub b			;54f8   ; las fichas de ellos empiezan en la seis
	call ficha_de		;54f9   ; IX, los datos del numero A
	ld a,(ix+00eh)		;54fc   ; su destreza
	pop hl			;54ff
	ld (hl),a			;5500
	inc hl			;5501
	pop bc			;5502
	djnz apunta_la_de_ellos		;5503
	ld a,(0e84eh)		;5505   ; cuantos son entre todos
	ld b,a			;5508
orden_de_golpear:		; el mas diestro, primero
	push bc			;5509
	xor a			;550a   ; a cero
	ld (0e853h),a		;550b   ; la destreza mas alta
	ld a,(0e851h)		;550e   ; cuantos son ellos, mas cinco
	ld b,a			;5511
busca_el_mayor:
	ld a,(0e851h)		;5512   ; cuantos son ellos, mas cinco
	sub b			;5515
	call lee_a_quien_pega		;5516   ; A, a quien pega el numero A
	ld c,a			;5519
	ld a,(0e853h)		;551a   ; la destreza mas alta
	cp c			;551d
	jr nc,busca_el_mayor_p1		;551e
	ld a,(0e851h)		;5520   ; cuantos son ellos, mas cinco
	sub b			;5523
	ld (0e854h),a		;5524   ; de quien es
	ld a,c			;5527
busca_el_mayor_p1:
	ld (0e853h),a		;5528   ; la destreza mas alta
	djnz busca_el_mayor		;552b
	ld a,(0e854h)		;552d   ; de quien es
	ld c,a			;5530
	xor a			;5531
	call apunta_a_quien_pega		;5532   ; A, a quien pega el numero C
	pop bc			;5535
	ld a,(0e84eh)		;5536   ; cuantos son entre todos
	sub b			;5539
	ld e,a			;553a
	ld d,000h		;553b
	ld hl,0e87fh		;553d   ; en que orden pegan
	add hl,de			;5540   ; el de ese
	ld a,(0e854h)		;5541   ; de quien es
	ld (hl),a			;5544   ; en que orden pegan
	djnz orden_de_golpear		;5545
	ld a,(0e8b4h)		;5547   ; cuantos son ellos
	ld b,a			;554a
a_quien_pega_cada_bicho:
	ld a,(0e8b3h)		;554b   ; cuantos son en el grupo
	ld c,a			;554e
	call azar_hasta_C		;554f   ; A, un azar menor que C
	ld hl,0e85ch		;5552   ; a quien pega cada uno, o su destreza
	ld e,b			;5555
	ld d,000h		;5556
	add hl,de			;5558
	inc hl			;5559
	inc hl			;555a
	inc hl			;555b
	inc hl			;555c
	ld (hl),a			;555d
	djnz a_quien_pega_cada_bicho		;555e
	ld b,005h		;5560   ; 5 veces
	ld hl,0e85ch		;5562   ; a quien pega cada uno, o su destreza
	ld a,0ffh		;5565   ; FFh: si
a_quien_pega_cada_bicho_p1:
	ld (hl),a			;5567   ; a quien pega cada uno, o su destreza
	inc hl			;5568
	djnz a_quien_pega_cada_bicho_p1		;5569
	call borra_los_mensajes		;556b   ; cinco filas
	ld a,(0e852h)		;556e   ; 1, los tuyos no pegan en este asalto
	or a			;5571   ; este asalto no pegan
	jp nz,golpean_todos		;5572
	ld a,(0e8b4h)		;5575   ; cuantos son ellos
	cp 001h		;5578   ; es uno solo
	jr nz,pregunta_a_quien		;557a
	ld a,(0e8b3h)		;557c   ; cuantos son en el grupo
	ld b,a			;557f
	ld a,005h		;5580
	ld hl,0e85ch		;5582   ; a quien pega cada uno, o su destreza
a_por_el_unico:
	ld (hl),a			;5585   ; a quien pega cada uno, o su destreza
	inc hl			;5586
	djnz a_por_el_unico		;5587
	jr golpean_todos		;5589
pregunta_a_quien:
	ld a,(0e8b3h)		;558b   ; cuantos son en el grupo
	ld b,a			;558e
pregunta_a_uno:
	push bc			;558f
	call borra_los_mensajes		;5590   ; cinco filas
	ld hl,05e18h		;5593
	call escribe_un_mensaje		;5596   ; el primer byte es la fila
	pop bc			;5599
	push bc			;559a
	ld a,(0e8b3h)		;559b   ; cuantos son en el grupo
	inc a			;559e
	sub b			;559f   ; del primero al ultimo
	call ficha_de		;55a0   ; IX, los datos del numero A
	push ix		;55a3
	pop hl			;55a5
	call escribe_hasta_el_cero_2		;55a6   ; lo escribe
	ld hl,05e36h		;55a9
	call escribe_hasta_el_cero_2		;55ac   ; lo escribe
	call lista_de_enemigos		;55af
	call elige_enemigo		;55b2
	pop bc			;55b5
	push bc			;55b6
	push af			;55b7
	ld a,(0e8b3h)		;55b8   ; cuantos son en el grupo
	sub b			;55bb
	ld c,a			;55bc
	pop af			;55bd
	add a,004h		;55be
	call apunta_a_quien_pega		;55c0   ; A, a quien pega el numero C
	pop bc			;55c3
	djnz pregunta_a_uno		;55c4
golpean_todos:
	ld a,(0e84eh)		;55c6   ; cuantos son entre todos
	ld b,a			;55c9
golpea_uno:
	push bc			;55ca
	ld a,(0e84eh)		;55cb   ; cuantos son entre todos
	sub b			;55ce
	call lee_el_orden		;55cf   ; A, quien pega en ese turno
	cp 028h		;55d2
	jr nc,golpea_uno_p1		;55d4
	ld (0e856h),a		;55d6   ; quien pega
	call lee_a_quien_pega		;55d9   ; A, a quien pega el numero A
	cp 028h		;55dc
	jr nc,golpea_uno_p1		;55de
	ld (0e855h),a		;55e0   ; a quien le pegan
	call un_golpe_de_espada		;55e3   ; uno pega a otro
golpea_uno_p1:
	pop bc			;55e6
	ld a,(0e8b4h)		;55e7   ; cuantos son ellos
	or a			;55ea   ; ya no queda ninguno
	jr z,fin_de_la_pelea		;55eb
	djnz golpea_uno		;55ed
	ld a,0f0h		;55ef   ; blanco
	ld (0e8a7h),a		;55f1   ; el color de las letras
	ld a,001h		;55f4
	ld (0e84fh),a		;55f6   ; 1, ya se ha empezado a pelear
	jp pelea		;55f9   ; Attack, Run o Talk
fin_de_la_pelea:
	call borra_el_dibujo		;55fc   ; diez filas de doce caracteres
	call borra_lo_de_abajo		;55ff   ; limpia el texto y los mensajes
	ld a,(0e8b3h)		;5602   ; cuantos son en el grupo
	ld b,a			;5605
reparte_la_experiencia:
	push bc			;5606
	ld a,(0e8b3h)		;5607   ; cuantos son en el grupo
	inc a			;560a
	sub b			;560b   ; del primero al ultimo
	call ficha_de		;560c   ; IX, los datos del numero A
	ld hl,(0e848h)		;560f   ; la vida de todos ellos, al empezar
	ld de,(0e84ah)		;5612   ; la vida que les queda
	or a			;5616   ; sin acarreo, para restar
	sbc hl,de		;5617
	push hl			;5619
	ld a,(ix+01bh)		;561a   ; su nivel
	cp 007h		;561d   ; cada nivel cuesta el doble, hasta el septimo
	jr c,reparte_la_experiencia_p1		;561f
	ld a,007h		;5621
reparte_la_experiencia_p1:
	ld b,001h		;5623
reparte_la_experiencia_p2:
	sla b		;5625
	dec a			;5627
	jr nz,reparte_la_experiencia_p2		;5628
	ld a,b			;562a
	pop hl			;562b
	call divide		;562c   ; C, HL entre A
	ld a,c			;562f
	add a,(ix+01ch)		;5630   ; su experiencia
	jr c,reparte_la_experiencia_p4		;5633
	ld (ix+01ch),a		;5635   ; su experiencia
	cp 0b4h		;5638   ; ciento ochenta: un nivel
	call nc,sube_de_nivel		;563a   ; hasta 8 de vida y de destreza, y hasta 4 de fuerza
reparte_la_experiencia_p3:
	pop bc			;563d
	djnz reparte_la_experiencia		;563e
	jp el_manto_magico		;5640   ; solo lo lleva el bicho 29
reparte_la_experiencia_p4:
	call sube_de_nivel		;5643   ; hasta 8 de vida y de destreza, y hasta 4 de fuerza
	jr reparte_la_experiencia_p3		;5646
sube_de_nivel:		; hasta 8 de vida y de destreza, y hasta 4 de fuerza
	call borra_los_mensajes		;5648   ; cinco filas
	ld c,008h		;564b   ; del 0 al 7
	call azar_hasta_C		;564d   ; A, un azar menor que C
	inc a			;5650
	push af			;5651
	add a,(ix+00ch)		;5652   ; su vida
	ld (ix+00ch),a		;5655   ; su vida
	pop af			;5658
	add a,(ix+00dh)		;5659   ; su vida, entera
	ld (ix+00dh),a		;565c   ; su vida, entera
	ld c,008h		;565f   ; del 0 al 7
	call azar_hasta_C		;5661   ; A, un azar menor que C
	inc a			;5664
	add a,(ix+00eh)		;5665   ; su destreza
	ld (ix+00eh),a		;5668   ; su destreza
	ld c,004h		;566b   ; del 0 al 3
	call azar_hasta_C		;566d   ; A, un azar menor que C
	inc a			;5670
	add a,(ix+00fh)		;5671   ; su fuerza
	ld (ix+00fh),a		;5674   ; su fuerza
	inc (ix+01bh)		;5677   ; su nivel
	xor a			;567a
	ld (ix+01ch),a		;567b   ; su experiencia
	call dos_golpes		;567e   ; dos ruidos
	ld hl,056a9h		;5681
	call escribe_un_mensaje		;5684   ; el primer byte es la fila
	push ix		;5687
	pop hl			;5689
	call escribe_hasta_el_cero_2		;568a   ; lo escribe
	ld hl,056c9h		;568d
	call escribe_hasta_el_cero_2		;5690   ; lo escribe
	ld a,(ix+01bh)		;5693   ; su nivel
	call numero_de_un_byte		;5696
	ld hl,056d2h		;5699
	call escribe_hasta_el_cero_2		;569c   ; lo escribe
	call borra_los_nombres		;569f   ; las diez filas de los nombres
	call pinta_el_grupo		;56a2   ; nombres, vidas y figuras
	call espera_ANY_KEY		;56a5   ; pone [ANY KEY] y espera una tecla
	ret			;56a8

; ----------------------------------------------------------------------
; DATOS mensaje_56a9: "*** CONGRATULATIONS ***"
;   0x56a9..0x56c9  (32 bytes)
DATA_mensaje_56a9:
	defb 012h,020h,020h,020h,02ah,02ah,02ah,020h,043h,04fh,04eh,047h,052h,041h,054h,055h	; 56a9  .   *** CONGRATU
	defb 04ch,041h,054h,049h,04fh,04eh,053h,020h,02ah,02ah,02ah,00dh,00dh,020h,020h,000h	; 56b9  LATIONS ***..  .

; ----------------------------------------------------------------------
; DATOS mensaje_56c9: "は レベル"
;   0x56c9..0x56d2  (9 bytes)
DATA_mensaje_56c9:
	defb 0cah,020h,05ch,0dah,0cdh,0deh,0d9h,05ch,000h	; 56c9  . \....\.

; ----------------------------------------------------------------------
; DATOS mensaje_56d2: "に なりました。"
;   0x56d2..0x56db  (9 bytes)
DATA_mensaje_56d2:
	defb 0c6h,020h,0c5h,0d8h,0cfh,0bch,0c0h,0a1h,000h	; 56d2  . .......

; ======================================================================
; CODIGO 0x56db..0x5724  (73 bytes)
; ======================================================================


el_manto_magico:		; solo lo lleva el bicho 29
	call borra_los_mensajes		;56db   ; cinco filas
	ld a,(0e846h)		;56de   ; lo que llevan: 0 nada, 1 oro, 2 y armas, 3 todo, 4 el manto
	cp 004h		;56e1   ; el manto
	jp nz,reparte_el_oro		;56e3
	call un_golpe		;56e6   ; el ruido
	ld hl,05724h		;56e9
	call escribe_un_mensaje		;56ec   ; el primer byte es la fila
	call espera_ANY_KEY		;56ef   ; pone [ANY KEY] y espera una tecla
	call borra_los_mensajes		;56f2   ; cinco filas
	call quien_se_lo_pone		;56f5   ; A, quien
	or a			;56f8
	jp z,reparte_el_oro		;56f9
	call ficha_de		;56fc   ; IX, los datos del numero A
	ld (ix+016h),006h		;56ff   ; no se le ve el cuerpo
	ld (ix+015h),018h		;5703   ; su casco
	ld c,00ah		;5707   ; del 0 al 9
	call azar_hasta_C		;5709   ; A, un azar menor que C
	inc a			;570c
	add a,(ix+023h)		;570d   ; lo buena que es su armadura
	ld (ix+023h),a		;5710   ; lo buena que es su armadura
	ld (ix+011h),010h		;5713   ; su defensa
	jp vuelve_de_la_pelea		;5717   ; se acabo
quien_se_lo_pone:		; A, quien
	ld hl,0573fh		;571a
	call escribe_un_mensaje		;571d   ; el primer byte es la fila
	call quien_de_vosotros		;5720   ; los nombres del grupo, y escoger uno
	ret			;5723

; ----------------------------------------------------------------------
; DATOS mensaje_5724: "てきは まほうの マントを きていた!!"
;   0x5724..0x573f  (27 bytes)
DATA_mensaje_5724:
	defb 013h,020h,020h,020h,0c3h,0b7h,0cah,020h,0cfh,0ceh,0b3h,0c9h,020h,05ch,0cfh,0ddh	; 5724  .   ... .... \..
	defb 0c4h,05ch,0a6h,020h,0b7h,0c3h,0b2h,0c0h,021h,021h,000h	; 5734  .\. ....!!.

; ----------------------------------------------------------------------
; DATOS mensaje_573f: "だれが これを つかう? [N] Nobody"
;   0x573f..0x5767  (40 bytes)
DATA_mensaje_573f:
	defb 012h,020h,020h,020h,0c0h,0deh,0dah,0b6h,0deh,00dh,00dh,020h,020h,020h,020h,0bah	; 573f  .   .......    .
	defb 0dah,0a6h,020h,0c2h,0b6h,0b3h,03fh,00dh,00dh,020h,020h,020h,020h,05bh,04eh,05dh	; 574f  .. ...?..    [N]
	defb 020h,04eh,06fh,062h,06fh,064h,079h,000h	; 575f   Nobody.

; ======================================================================
; CODIGO 0x5767..0x582a  (195 bytes)
; ======================================================================


reparte_el_oro:
	ld a,(0e82fh)		;5767   ; el piso: 0 la ciudad, 1 a 5 bajo tierra, 6 los colores, 7 la torre
	or a			;576a   ; en la ciudad
	jp z,vuelve_de_la_pelea		;576b   ; se acabo
	ld a,(0e831h)		;576e   ; quien espera en esta casilla
	or a			;5771   ; no espera nadie
	jp z,vuelve_de_la_pelea		;5772   ; se acabo
	ld a,(0e846h)		;5775   ; lo que llevan: 0 nada, 1 oro, 2 y armas, 3 todo, 4 el manto
	or a			;5778   ; no llevan nada
	jp z,vuelve_de_la_pelea		;5779   ; se acabo
	cp 003h		;577c
	jp z,lleva_un_arma		;577e
	ld a,(0e82fh)		;5781   ; el piso: 0 la ciudad, 1 a 5 bajo tierra, 6 los colores, 7 la torre
	ld b,001h		;5784
reparte_el_oro_p1:
	or a			;5786   ; en la ciudad
	jr z,reparte_el_oro_p2		;5787
	sla b		;5789
	dec a			;578b
	jr reparte_el_oro_p1		;578c
reparte_el_oro_p2:
	ld c,b			;578e
	call azar_mas_C		;578f   ; A, un azar menor que C, mas C
	inc a			;5792
	push af			;5793
	ld l,010h		;5794
	ld h,000h		;5796
	ld a,(0e8b3h)		;5798   ; cuantos son en el grupo
	call divide		;579b   ; C, HL entre A
	call azar_mas_C		;579e   ; A, un azar menor que C, mas C
	ld e,a			;57a1
	pop af			;57a2
	call multiplica		;57a3   ; HL, A por E
	ld (0e8b7h),hl		;57a6   ; una ficha suelta: la que se hace, se carga o se guarda
	ld a,h			;57a9
	or l			;57aa
	jp z,lleva_un_arma		;57ab
	call borra_los_mensajes		;57ae   ; cinco filas
	ld hl,0582ah		;57b1
	call escribe_un_mensaje		;57b4   ; el primer byte es la fila
	ld bc,(0e8b7h)		;57b7   ; una ficha suelta: la que se hace, se carga o se guarda
	call escribe_un_numero		;57bb   ; BC, sin ceros delante
	ld a,(0e8b3h)		;57be   ; cuantos son en el grupo
	cp 001h		;57c1   ; es el unico
	jr nz,reparte_el_oro_p3		;57c3
	ld hl,0584bh		;57c5
	jr reparte_el_oro_p4		;57c8
reparte_el_oro_p3:
	ld hl,0585eh		;57ca
reparte_el_oro_p4:
	call escribe_hasta_el_cero_2		;57cd   ; lo escribe
	call espera_ANY_KEY		;57d0   ; pone [ANY KEY] y espera una tecla
	ld a,(0e8b3h)		;57d3   ; cuantos son en el grupo
	ld b,a			;57d6
oro_de_uno:
	push bc			;57d7
	ld a,(0e8b3h)		;57d8   ; cuantos son en el grupo
	inc a			;57db
	sub b			;57dc   ; del primero al ultimo
	call ficha_de		;57dd   ; IX, los datos del numero A
	ld l,(ix+020h)		;57e0   ; su dinero, byte bajo
	ld h,(ix+021h)		;57e3   ; su dinero, byte alto
	ld de,(0e8b7h)		;57e6   ; una ficha suelta: la que se hace, se carga o se guarda
	add hl,de			;57ea
	push hl			;57eb
	ld de,03a98h		;57ec   ; quince mil es lo mas
	or a			;57ef   ; sin acarreo, para restar
	sbc hl,de		;57f0
	jr c,le_cabe		;57f2
	pop hl			;57f4
	call borra_los_mensajes		;57f5   ; cinco filas
	ld hl,0582ah		;57f8
	call escribe_un_mensaje		;57fb   ; el primer byte es la fila
	push ix		;57fe
	pop hl			;5800
	call escribe_hasta_el_cero_2		;5801   ; lo escribe
	ld hl,0582fh		;5804
	call escribe_hasta_el_cero_2		;5807   ; lo escribe
	call espera_de_lectura		;580a   ; mas larga cuanto mas alto el numero
	call espera_de_lectura		;580d   ; mas larga cuanto mas alto el numero
	ld hl,03a98h		;5810
	jr le_cabe_p1		;5813
le_cabe:
	pop hl			;5815
le_cabe_p1:
	ld (ix+020h),l		;5816   ; su dinero, byte bajo
	ld (ix+021h),h		;5819   ; su dinero, byte alto
	pop bc			;581c
	djnz oro_de_uno		;581d
	ld a,(0e846h)		;581f   ; lo que llevan: 0 nada, 1 oro, 2 y armas, 3 todo, 4 el manto
	cp 001h		;5822   ; solo oro
	jp z,vuelve_de_la_pelea		;5824   ; se acabo
	jp lleva_un_arma		;5827

; ----------------------------------------------------------------------
; DATOS mensaje_582a: un texto vacio
;   0x582a..0x582f  (5 bytes)
DATA_mensaje_582a:
	defb 013h,020h,020h,020h,000h	; 582a

; ----------------------------------------------------------------------
; DATOS mensaje_582f: "は これいじょう goldを もてません。"
;   0x582f..0x584b  (28 bytes)
DATA_mensaje_582f:
	defb 0cah,020h,0bah,0dah,0b2h,0bch,0deh,0aeh,0b3h,00dh,00dh,020h,020h,020h,020h,067h	; 582f  . .........    g
	defb 06fh,06ch,064h,0a6h,020h,0d3h,0c3h,0cfh,0beh,0ddh,0a1h,000h	; 583f  old. .......

; ----------------------------------------------------------------------
; DATOS mensaje_584b: "G.P.の goldを みつけた!"
;   0x584b..0x585e  (19 bytes)
DATA_mensaje_584b:
	defb 020h,047h,02eh,050h,02eh,0c9h,020h,067h,06fh,06ch,064h,0a6h,020h,0d0h,0c2h,0b9h	; 584b   G.P.. gold. ...
	defb 0c0h,021h,000h	; 585b

; ----------------------------------------------------------------------
; DATOS mensaje_585e: "G.P.ずつの goldを みつけた!"
;   0x585e..0x5874  (22 bytes)
DATA_mensaje_585e:
	defb 020h,047h,02eh,050h,02eh,0bdh,0deh,0c2h,0c9h,020h,067h,06fh,06ch,064h,0a6h,020h	; 585e   G.P..... gold. 
	defb 0d0h,0c2h,0b9h,0c0h,021h,000h	; 586e

; ======================================================================
; CODIGO 0x5874..0x58ed  (121 bytes)
; ======================================================================


lleva_un_arma:
	ld c,064h		;5874   ; del 0 al 99
	call azar_hasta_C		;5876   ; A, un azar menor que C
	ld c,a			;5879
	ld a,(0e82fh)		;587a   ; el piso: 0 la ciudad, 1 a 5 bajo tierra, 6 los colores, 7 la torre
	add a,a			;587d   ; por 2
	ld b,a			;587e
	ld a,(0e82fh)		;587f   ; el piso: 0 la ciudad, 1 a 5 bajo tierra, 6 los colores, 7 la torre
	add a,b			;5882
	cp c			;5883
	jp c,lleva_una_armadura		;5884   ; solo del cuarto piso para abajo
	call un_golpe		;5887   ; el ruido
	call borra_los_mensajes		;588a   ; cinco filas
	ld a,(0e82fh)		;588d   ; el piso: 0 la ciudad, 1 a 5 bajo tierra, 6 los colores, 7 la torre
	add a,002h		;5890
	ld (0e806h),a		;5892   ; que articulo
	ld de,058edh		;5895   ; fila 7, columna 13
	call busca_el_nombre		;5898   ; DE, el numero A de la lista
	push de			;589b
	ld hl,05932h		;589c
	call escribe_un_mensaje		;589f   ; el primer byte es la fila
	pop hl			;58a2
	call escribe_hasta_el_cero_2		;58a3   ; lo escribe
	ld hl,0593eh		;58a6
	call escribe_hasta_el_cero_2		;58a9   ; lo escribe
	call espera_ANY_KEY		;58ac   ; pone [ANY KEY] y espera una tecla
quien_la_quiere:
	call borra_los_mensajes		;58af   ; cinco filas
	call quien_se_lo_pone		;58b2   ; A, quien
	ld (0e805h),a		;58b5   ; quien se lo queda
	or a			;58b8
	jp z,vuelve_de_la_pelea		;58b9   ; se acabo
	call lleva_escudo		;58bc   ; Z, si el arma es de dos manos y lo lleva
	jr nz,se_la_queda		;58bf
	call deja_el_escudo		;58c1   ; pregunta si lo deja; Z, si
	jr nz,quien_la_quiere		;58c4
se_la_queda:
	ld a,(0e805h)		;58c6   ; quien se lo queda
	call ficha_de		;58c9   ; IX, los datos del numero A
	ld a,(0e806h)		;58cc   ; que articulo
	ld (ix+010h),a		;58cf   ; su arma
	ld a,(0e82fh)		;58d2   ; el piso: 0 la ciudad, 1 a 5 bajo tierra, 6 los colores, 7 la torre
	add a,a			;58d5   ; por 2
	ld c,a			;58d6
	call azar_hasta_C		;58d7   ; A, un azar menor que C
	inc a			;58da
	ld (ix+022h),a		;58db   ; lo buena que es su arma
	jp lleva_una_armadura		;58de   ; solo del cuarto piso para abajo
busca_el_nombre:		; DE, el numero A de la lista
	dec a			;58e1
	or a			;58e2
	ret z			;58e3
	ld b,a			;58e4
busca_el_nombre_p1:
	ld a,(de)			;58e5
	inc de			;58e6
	or a			;58e7
	jr nz,busca_el_nombre_p1		;58e8
	ld a,b			;58ea
	jr busca_el_nombre		;58eb   ; DE, el numero A de la lista

; ----------------------------------------------------------------------
; DATOS nombres_de_las_armas: Nueve
;   0x58ed..0x5932  (69 bytes)
DATA_nombres_de_las_armas:
	defb 04bh,06eh,069h,066h,065h,000h,043h,06ch,075h,062h,000h,04dh,061h,063h,065h,000h	; 58ed  Knife.Club.Mace.
	defb 053h,068h,06fh,072h,074h,020h,073h,077h,06fh,072h,064h,000h,041h,078h,065h,000h	; 58fd  Short sword.Axe.
	defb 053h,070h,065h,061h,072h,000h,042h,072h,06fh,061h,064h,073h,077h,06fh,072h,064h	; 590d  Spear.Broadsword
	defb 000h,043h,06ch,061h,079h,06dh,06fh,072h,065h,000h,042h,061h,074h,074h,06ch,065h	; 591d  .Claymore.Battle
	defb 020h,061h,078h,065h,000h	; 592d

; ----------------------------------------------------------------------
; DATOS mensaje_5932: "すばらしい"
;   0x5932..0x593e  (12 bytes)
DATA_mensaje_5932:
	defb 013h,020h,020h,020h,0bdh,0cah,0deh,0d7h,0bch,0b2h,020h,000h	; 5932  .   ...... .

; ----------------------------------------------------------------------
; DATOS mensaje_593e: "を みつけた!"
;   0x593e..0x5946  (8 bytes)
DATA_mensaje_593e:
	defb 0a6h,020h,0d0h,0c2h,0b9h,0c0h,021h,000h	; 593e  . ....!.

; ======================================================================
; CODIGO 0x5946..0x59b1  (107 bytes)
; ======================================================================


lleva_una_armadura:		; solo del cuarto piso para abajo
	ld c,064h		;5946   ; del 0 al 99
	call azar_hasta_C		;5948   ; A, un azar menor que C
	ld c,a			;594b
	ld a,(0e82fh)		;594c   ; el piso: 0 la ciudad, 1 a 5 bajo tierra, 6 los colores, 7 la torre
	add a,a			;594f   ; por 2
	ld b,a			;5950
	ld a,(0e82fh)		;5951   ; el piso: 0 la ciudad, 1 a 5 bajo tierra, 6 los colores, 7 la torre
	add a,b			;5954
	cp c			;5955
	jp c,vuelve_de_la_pelea		;5956   ; se acabo
	ld a,(0e82fh)		;5959   ; el piso: 0 la ciudad, 1 a 5 bajo tierra, 6 los colores, 7 la torre
	cp 004h		;595c   ; del cuarto para abajo
	jp c,vuelve_de_la_pelea		;595e   ; se acabo
	call un_golpe		;5961   ; el ruido
	call borra_los_mensajes		;5964   ; cinco filas
	ld a,(0e82fh)		;5967   ; el piso: 0 la ciudad, 1 a 5 bajo tierra, 6 los colores, 7 la torre
	dec a			;596a
	dec a			;596b
	ld (0e806h),a		;596c   ; que articulo
	ld de,059b1h		;596f   ; fila 13, columna 17
	call busca_el_nombre		;5972   ; DE, el numero A de la lista
	push de			;5975
	ld hl,05932h		;5976
	call escribe_un_mensaje		;5979   ; el primer byte es la fila
	pop hl			;597c
	call escribe_hasta_el_cero_2		;597d   ; lo escribe
	ld hl,0593eh		;5980
	call escribe_hasta_el_cero_2		;5983   ; lo escribe
	call espera_ANY_KEY		;5986   ; pone [ANY KEY] y espera una tecla
	call borra_los_mensajes		;5989   ; cinco filas
	call quien_se_lo_pone		;598c   ; A, quien
	ld (0e805h),a		;598f   ; quien se lo queda
	or a			;5992
	jp z,vuelve_de_la_pelea		;5993   ; se acabo
	call ficha_de		;5996   ; IX, los datos del numero A
	ld a,(0e806h)		;5999   ; que articulo
	ld (ix+016h),a		;599c   ; su armadura
	call suma_la_defensa		;599f   ; casco, escudo y dos veces la armadura
	ld a,(0e82fh)		;59a2   ; el piso: 0 la ciudad, 1 a 5 bajo tierra, 6 los colores, 7 la torre
	add a,a			;59a5   ; por 2
	ld c,a			;59a6
	call azar_hasta_C		;59a7   ; A, un azar menor que C
	inc a			;59aa
	ld (ix+023h),a		;59ab   ; lo buena que es su armadura
	jp vuelve_de_la_pelea		;59ae   ; se acabo

; ----------------------------------------------------------------------
; DATOS nombres_de_las_armaduras: Cinco
;   0x59b1..0x59de  (45 bytes)
DATA_nombres_de_las_armaduras:
	defb 04ch,065h,061h,074h,068h,065h,072h,000h,048h,061h,075h,062h,065h,072h,06bh,000h	; 59b1  Leather.Hauberk.
	defb 048h,061h,06ch,066h,020h,070h,06ch,061h,074h,065h,000h,046h,075h,06ch,06ch,020h	; 59c1  Half plate.Full 
	defb 070h,06ch,061h,074h,065h,000h,054h,061h,062h,061h,072h,064h,000h	; 59d1  plate.Tabard.

; ======================================================================
; CODIGO 0x59de..0x5d4b  (877 bytes)
; ======================================================================


vuelve_de_la_pelea:		; se acabo
	call suma_la_defensa		;59de   ; casco, escudo y dos veces la armadura
	call pinta_el_grupo		;59e1   ; nombres, vidas y figuras
	ret			;59e4
un_golpe_de_espada:		; uno pega a otro
	call borra_los_mensajes		;59e5   ; cinco filas
	call es_de_los_tuyos		;59e8   ; NZ, si pega uno de los tuyos
	jr z,un_golpe_de_espada_p1		;59eb
	ld a,0f0h		;59ed   ; blanco
	jr un_golpe_de_espada_p2		;59ef
un_golpe_de_espada_p1:
	ld a,090h		;59f1   ; rojo
un_golpe_de_espada_p2:
	ld (0e8a7h),a		;59f3   ; el color de las letras
	ld a,(0e855h)		;59f6   ; a quien le pegan
	inc a			;59f9
	call ficha_de		;59fa   ; IX, los datos del numero A
	push ix		;59fd
	pop iy		;59ff
	ld a,(0e856h)		;5a01   ; quien pega
	inc a			;5a04
	call ficha_de		;5a05   ; IX, los datos del numero A
	ld c,064h		;5a08   ; del 0 al 99
	call azar_hasta_C		;5a0a   ; A, un azar menor que C
	inc a			;5a0d
	ld (0e8a2h),a		;5a0e   ; un azar del 1 al 100
	ld a,(0e856h)		;5a11   ; quien pega
	cp 005h		;5a14   ; es uno de ellos
	jr nc,acierta_o_no		;5a16   ; su destreza por setenta, contra la del otro por un azar
	sub (ix+023h)		;5a18   ; lo buena que es su armadura
acierta_o_no:		; su destreza por setenta, contra la del otro por un azar
	ld a,(ix+00eh)		;5a1b   ; su destreza
	ld e,046h		;5a1e   ; setenta
	call multiplica		;5a20   ; HL, A por E
	push hl			;5a23
	ld e,(iy+00eh)		;5a24   ; su destreza
	ld a,(0e8a2h)		;5a27   ; un azar del 1 al 100
	call multiplica		;5a2a   ; HL, A por E
	pop de			;5a2d
	or a			;5a2e   ; sin acarreo, para restar
	sbc hl,de		;5a2f
	jr c,cuanto_le_quita		;5a31   ; arma por azar, por fuerza, entre setenta
	ld hl,05d4bh		;5a33
	call escribe_un_mensaje		;5a36   ; el primer byte es la fila
	call nombre_del_otro		;5a39
	ld hl,05d50h		;5a3c
	call escribe_hasta_el_cero_2		;5a3f   ; lo escribe
	call nombre_del_que_pega		;5a42
	ld hl,05d5ah		;5a45
	call escribe_hasta_el_cero_2		;5a48   ; lo escribe
	jp tiempo_para_leer		;5a4b
cuanto_le_quita:		; arma por azar, por fuerza, entre setenta
	ld c,005h		;5a4e   ; del 0 al 4
	call azar_hasta_C		;5a50   ; A, un azar menor que C
	add a,005h		;5a53
	ld e,(ix+010h)		;5a55   ; su arma
	call multiplica		;5a58   ; HL, A por E
	ld e,l			;5a5b
	ld a,(ix+00fh)		;5a5c   ; su fuerza
	call multiplica		;5a5f   ; HL, A por E
	ld a,046h		;5a62
	call divide		;5a64   ; C, HL entre A
	inc c			;5a67
	ld a,c			;5a68
	ld (0e8a4h),a		;5a69   ; lo que le quitaria sin defensa
	ld a,(0e8a2h)		;5a6c   ; un azar del 1 al 100
	cp 002h		;5a6f   ; uno de cada cien: golpe bueno
	jr nc,menos_la_defensa		;5a71
	ld hl,05d97h		;5a73
	call escribe_un_mensaje		;5a76   ; el primer byte es la fila
	ld a,(0e8a4h)		;5a79   ; lo que le quitaria sin defensa
	ld e,003h		;5a7c   ; vez y media
	call multiplica		;5a7e   ; HL, A por E
	ld a,002h		;5a81
	call divide		;5a83   ; C, HL entre A
	ld a,c			;5a86
	ld (0e8a4h),a		;5a87   ; lo que le quitaria sin defensa
menos_la_defensa:
	ld a,(0e8a4h)		;5a8a   ; lo que le quitaria sin defensa
	sub (iy+011h)		;5a8d   ; su defensa
	jr nc,menos_la_defensa_p1		;5a90
	xor a			;5a92   ; a cero
menos_la_defensa_p1:
	ld (0e8a3h),a		;5a93   ; lo que le quita
	call es_de_los_tuyos		;5a96   ; NZ, si pega uno de los tuyos
	jr z,menos_la_defensa_p2		;5a99
	ld a,(0e8a3h)		;5a9b   ; lo que le quita
	add a,(ix+022h)		;5a9e   ; lo buena que es su arma
	ld (0e8a3h),a		;5aa1   ; lo que le quita
	jr menos_la_defensa_p3		;5aa4
menos_la_defensa_p2:
	ld a,(0e8a3h)		;5aa6   ; lo que le quita
	sub (iy+023h)		;5aa9   ; lo buena que es su armadura
	ld (0e8a3h),a		;5aac   ; lo que le quita
	jr nc,menos_la_defensa_p3		;5aaf
	xor a			;5ab1   ; a cero
	ld (0e8a3h),a		;5ab2   ; lo que le quita
menos_la_defensa_p3:
	ld a,(0e8a3h)		;5ab5   ; lo que le quita
	or a			;5ab8   ; no le ha hecho nada
	jr nz,le_da		;5ab9
	ld hl,05d4bh		;5abb
	call escribe_un_mensaje		;5abe   ; el primer byte es la fila
	call nombre_del_otro		;5ac1
	ld hl,05d50h		;5ac4
	call escribe_hasta_el_cero_2		;5ac7   ; lo escribe
	call nombre_del_que_pega		;5aca
	ld hl,05d62h		;5acd
	call escribe_hasta_el_cero_2		;5ad0   ; lo escribe
	jp tiempo_para_leer		;5ad3
le_da:
	call un_golpe		;5ad6   ; el ruido
	ld a,(0e8a3h)		;5ad9   ; lo que le quita
	ld c,a			;5adc
	ld a,(iy+00ch)		;5add   ; su vida
	sub c			;5ae0
	jr nc,le_da_p1		;5ae1
	xor a			;5ae3
le_da_p1:
	ld (iy+00ch),a		;5ae4   ; su vida
	call es_de_los_tuyos		;5ae7   ; NZ, si pega uno de los tuyos
	jr z,le_da_p3		;5aea
	ld hl,(0e84ah)		;5aec   ; la vida que les queda
	ld a,(0e8a3h)		;5aef   ; lo que le quita
	ld e,a			;5af2
	ld d,000h		;5af3
	or a			;5af5   ; no le ha hecho nada
	sbc hl,de		;5af6
	jr nc,le_da_p2		;5af8
	ld hl,00001h		;5afa
le_da_p2:
	ld (0e84ah),hl		;5afd   ; la vida que les queda
	jr el_Wraith		;5b00   ; baja tambien la vida maxima
le_da_p3:
	ld hl,(0e84ch)		;5b02   ; la vida de los tuyos
	ld a,(0e8a3h)		;5b05   ; lo que le quita
	ld e,a			;5b08
	ld d,000h		;5b09
	or a			;5b0b   ; no le ha hecho nada
	sbc hl,de		;5b0c
	jr nc,le_da_p4		;5b0e
	ld hl,00001h		;5b10
le_da_p4:
	ld (0e84ch),hl		;5b13   ; la vida de los tuyos
el_Wraith:		; baja tambien la vida maxima
	ld a,(0e8b6h)		;5b16   ; que bicho es; 0, gente
	cp 018h		;5b19   ; solo el bicho 24
	jr nz,sigue_en_pie		;5b1b
	ld a,(0e8a3h)		;5b1d   ; lo que le quita
	ld c,a			;5b20
	ld a,(iy+00dh)		;5b21   ; su vida, entera
	sub c			;5b24
	jr nc,el_Wraith_p1		;5b25
	ld a,001h		;5b27
el_Wraith_p1:
	ld (iy+00dh),a		;5b29   ; su vida, entera
	ld a,(0e8a7h)		;5b2c   ; el color de las letras
	push af			;5b2f
	ld a,0f0h		;5b30   ; blanco
	ld (0e8a7h),a		;5b32   ; el color de las letras
	call es_de_los_tuyos		;5b35   ; NZ, si pega uno de los tuyos
	call z,borra_los_nombres		;5b38   ; las diez filas de los nombres
	call pinta_el_grupo		;5b3b   ; nombres, vidas y figuras
	call pinta_a_los_enemigos		;5b3e
	pop af			;5b41
	ld (0e8a7h),a		;5b42   ; el color de las letras
sigue_en_pie:
	ld a,(iy+00ch)		;5b45   ; su vida
	or a			;5b48
	jr z,cae		;5b49
	ld hl,05d4bh		;5b4b
	call escribe_un_mensaje		;5b4e   ; el primer byte es la fila
	call nombre_del_que_pega		;5b51
	ld hl,05d89h		;5b54
	call escribe_hasta_el_cero_2		;5b57   ; lo escribe
	call nombre_del_otro		;5b5a
	ld hl,05d6ch		;5b5d
	call escribe_hasta_el_cero_2		;5b60   ; lo escribe
	ld a,(0e8a3h)		;5b63   ; lo que le quita
	call escribe_un_numero		;5b66   ; BC, sin ceros delante
	ld hl,05d76h		;5b69
	call escribe_hasta_el_cero_2		;5b6c   ; lo escribe
	ld a,0f0h		;5b6f   ; blanco
	ld (0e8a7h),a		;5b71   ; el color de las letras
	call pinta_el_grupo		;5b74   ; nombres, vidas y figuras
	call es_de_los_tuyos		;5b77   ; NZ, si pega uno de los tuyos
	jp z,tiempo_para_leer		;5b7a
	call pinta_sus_vidas		;5b7d
	jp tiempo_para_leer		;5b80
cae:
	ld hl,05d4bh		;5b83
	call escribe_un_mensaje		;5b86   ; el primer byte es la fila
	call nombre_del_que_pega		;5b89
	ld hl,05d50h		;5b8c
	call escribe_hasta_el_cero_2		;5b8f   ; lo escribe
	call nombre_del_otro		;5b92
	ld hl,05d8eh		;5b95
	call escribe_hasta_el_cero_2		;5b98   ; lo escribe
	ld hl,00300h		;5b9b
cae_p1:
	dec hl			;5b9e
	ld a,h			;5b9f
	or l			;5ba0
	jr nz,cae_p1		;5ba1
	call un_golpe		;5ba3   ; el ruido
	call es_de_los_tuyos		;5ba6   ; NZ, si pega uno de los tuyos
	jr nz,cae_uno_de_ellos		;5ba9
	ld a,(0e8b3h)		;5bab   ; cuantos son en el grupo
	dec a			;5bae
	jr z,cae_uno_de_los_tuyos		;5baf
	ld a,005h		;5bb1
	ld (0e859h),a		;5bb3   ; desde cual se corrige
	ld a,(0e8b4h)		;5bb6   ; cuantos son ellos
	add a,004h		;5bb9
	ld (0e85ah),a		;5bbb   ; hasta cual
	ld a,(0e8b3h)		;5bbe   ; cuantos son en el grupo
	dec a			;5bc1
	dec a			;5bc2
	ld (0e85bh),a		;5bc3   ; hasta cual se corre
	call borra_de_los_blancos		;5bc6   ; y corre los numeros
	call borra_del_orden		;5bc9
cae_uno_de_los_tuyos:
	ld a,(0e855h)		;5bcc   ; a quien le pegan
	inc a			;5bcf
	call quita_a_uno		;5bd0   ; los de detras, un sitio adelante
	jr cae_uno_de_ellos_p2		;5bd3
cae_uno_de_ellos:
	ld a,(0e8b4h)		;5bd5   ; cuantos son ellos
	dec a			;5bd8
	ld (0e8b4h),a		;5bd9   ; cuantos son ellos
	cp 006h		;5bdc
	jr c,cae_uno_de_ellos_p1		;5bde
	ld a,005h		;5be0
cae_uno_de_ellos_p1:
	ld (0e8b5h),a		;5be2   ; cuantos de ellos se ven
	or a			;5be5
	jr z,cae_uno_de_ellos_p2		;5be6
	xor a			;5be8   ; a cero
	ld (0e859h),a		;5be9   ; desde cual se corrige
	ld a,(0e8b3h)		;5bec   ; cuantos son en el grupo
	dec a			;5bef
	ld (0e85ah),a		;5bf0   ; hasta cual
	ld a,(0e8b4h)		;5bf3   ; cuantos son ellos
	add a,003h		;5bf6
	ld (0e85bh),a		;5bf8   ; hasta cual se corre
	call borra_de_los_blancos		;5bfb   ; y corre los numeros
	call borra_del_orden		;5bfe
	call corre_los_datos		;5c01   ; los de detras, un sitio adelante
cae_uno_de_ellos_p2:
	ld a,0f0h		;5c04   ; blanco
	ld (0e8a7h),a		;5c06   ; el color de las letras
	call pinta_el_grupo		;5c09   ; nombres, vidas y figuras
	call pinta_a_los_enemigos		;5c0c
tiempo_para_leer:
	ld b,002h		;5c0f   ; 2 veces
tiempo_para_leer_p1:
	push bc			;5c11
	call espera_de_lectura		;5c12   ; mas larga cuanto mas alto el numero
	pop bc			;5c15
	djnz tiempo_para_leer_p1		;5c16
	ret			;5c18
borra_de_los_blancos:		; y corre los numeros
	ld a,(0e859h)		;5c19   ; desde cual se corrige
	ld b,a			;5c1c
borra_de_los_blancos_p1:
	push bc			;5c1d
	ld a,b			;5c1e
	call lee_a_quien_pega		;5c1f   ; A, a quien pega el numero A
	ld c,a			;5c22
	ld a,(0e855h)		;5c23   ; a quien le pegan
	cp c			;5c26
	call z,apunta_que_no_hay		;5c27
	cp c			;5c2a
	call c,uno_menos		;5c2b
	pop bc			;5c2e
	inc b			;5c2f
	ld a,(0e85ah)		;5c30   ; hasta cual
	cp b			;5c33
	jr nc,borra_de_los_blancos_p1		;5c34
	ld a,(0e855h)		;5c36   ; a quien le pegan
	ld b,a			;5c39
borra_de_los_blancos_p2:
	push bc			;5c3a
	ld a,b			;5c3b
	inc a			;5c3c
	call lee_a_quien_pega		;5c3d   ; A, a quien pega el numero A
	ld c,b			;5c40
	call apunta_a_quien_pega		;5c41   ; A, a quien pega el numero C
	pop bc			;5c44
	inc b			;5c45
	ld a,(0e85bh)		;5c46   ; hasta cual se corre
	cp b			;5c49
	jr nc,borra_de_los_blancos_p2		;5c4a
	ret			;5c4c
apunta_que_no_hay:
	push af			;5c4d
	push bc			;5c4e
	ld c,b			;5c4f
	ld a,0ffh		;5c50
	call apunta_a_quien_pega		;5c52   ; A, a quien pega el numero C
	pop bc			;5c55
	pop af			;5c56
	ret			;5c57
uno_menos:
	push af			;5c58
	push bc			;5c59
	ld a,c			;5c5a
	dec a			;5c5b
	ld c,b			;5c5c
	call apunta_a_quien_pega		;5c5d   ; A, a quien pega el numero C
	pop bc			;5c60
	pop af			;5c61
	ret			;5c62
borra_del_orden:
	ld b,000h		;5c63
borra_del_orden_p1:
	push bc			;5c65
	ld a,b			;5c66
	call lee_el_orden		;5c67   ; A, quien pega en ese turno
	ld c,a			;5c6a
	ld a,(0e855h)		;5c6b   ; a quien le pegan
	cp c			;5c6e
	call z,apunta_que_no_pega		;5c6f
	cp 005h		;5c72
	jr c,borra_del_orden_p2		;5c74
	cp c			;5c76
	call c,uno_menos_en_el_orden		;5c77
borra_del_orden_p2:
	cp 005h		;5c7a   ; es uno de ellos
	jr nc,borra_del_orden_p3		;5c7c
	ld e,a			;5c7e
	ld a,004h		;5c7f
	cp c			;5c81
	ld a,e			;5c82
	jr c,borra_del_orden_p3		;5c83
	cp c			;5c85
	call c,uno_menos_en_el_orden		;5c86
borra_del_orden_p3:
	pop bc			;5c89
	inc b			;5c8a
	ld a,(0e851h)		;5c8b   ; cuantos son ellos, mas cinco
	dec a			;5c8e
	cp b			;5c8f
	jr nc,borra_del_orden_p1		;5c90
	ret			;5c92
apunta_que_no_pega:
	push af			;5c93
	push bc			;5c94
	ld c,b			;5c95
	ld a,0ffh		;5c96
	call apunta_el_orden		;5c98   ; A, quien pega en el turno C
	pop bc			;5c9b
	pop af			;5c9c
	ret			;5c9d
uno_menos_en_el_orden:
	push af			;5c9e
	push bc			;5c9f
	ld a,c			;5ca0
	dec a			;5ca1
	ld c,b			;5ca2
	call apunta_el_orden		;5ca3   ; A, quien pega en el turno C
	pop bc			;5ca6
	pop af			;5ca7
	ret			;5ca8
corre_los_datos:		; los de detras, un sitio adelante
	ld a,(0e855h)		;5ca9   ; a quien le pegan
	ld b,a			;5cac
	ld a,(0e851h)		;5cad   ; cuantos son ellos, mas cinco
	dec a			;5cb0
	cp b			;5cb1
	ret z			;5cb2
	ld a,(0e855h)		;5cb3   ; a quien le pegan
	ld b,a			;5cb6
	ld a,(0e851h)		;5cb7   ; cuantos son ellos, mas cinco
	dec a			;5cba
	sub b			;5cbb
	ld b,a			;5cbc
	ld a,(0e855h)		;5cbd   ; a quien le pegan
	inc a			;5cc0
corre_los_datos_p1:
	push bc			;5cc1
	push af			;5cc2
	call ficha_de		;5cc3   ; IX, los datos del numero A
	push ix		;5cc6
	pop iy		;5cc8
	pop af			;5cca
	push af			;5ccb
	inc a			;5ccc
	push af			;5ccd
	call ficha_de		;5cce   ; IX, los datos del numero A
	ld a,(ix+00ch)		;5cd1   ; su vida
	ld (iy+00ch),a		;5cd4   ; su vida
	ld a,(ix+00dh)		;5cd7   ; su vida, entera
	ld (iy+00dh),a		;5cda   ; su vida, entera
	ld a,(ix+00eh)		;5cdd   ; su destreza
	ld (iy+00eh),a		;5ce0   ; su destreza
	ld a,(ix+00fh)		;5ce3   ; su fuerza
	ld (iy+00fh),a		;5ce6   ; su fuerza
	ld a,(ix+010h)		;5ce9   ; su arma
	ld (iy+010h),a		;5cec   ; su arma
	ld a,(ix+011h)		;5cef   ; su defensa
	ld (iy+011h),a		;5cf2   ; su defensa
	pop af			;5cf5
	cp 00bh		;5cf6
	jr nc,corre_los_datos_p2		;5cf8
	ld a,(ix+012h)		;5cfa   ; su cabeza
	ld (iy+012h),a		;5cfd   ; su cabeza
	ld a,(ix+015h)		;5d00   ; su casco
	ld (iy+015h),a		;5d03   ; su casco
	ld a,(ix+013h)		;5d06   ; su ropa
	ld (iy+013h),a		;5d09   ; su ropa
	ld a,(ix+016h)		;5d0c   ; su armadura
	ld (iy+016h),a		;5d0f   ; su armadura
corre_los_datos_p2:
	push ix		;5d12
	pop hl			;5d14
	push iy		;5d15
	pop de			;5d17
	ld bc,0000ch		;5d18   ; y el nombre
	ldir		;5d1b   ; 12 bytes
	pop af			;5d1d
	inc a			;5d1e
	pop bc			;5d1f
	djnz corre_los_datos_p1		;5d20
	ret			;5d22
lee_a_quien_pega:		; A, a quien pega el numero A
	push hl			;5d23
	push de			;5d24
	ld hl,0e85ch		;5d25   ; a quien pega cada uno, o su destreza
lee_a_quien_pega_p1:
	ld e,a			;5d28
	ld d,000h		;5d29
	add hl,de			;5d2b
	ld a,(hl)			;5d2c   ; a quien pega cada uno, o su destreza
	pop de			;5d2d
	pop hl			;5d2e
	ret			;5d2f
lee_el_orden:		; A, quien pega en ese turno
	push hl			;5d30
	push de			;5d31
	ld hl,0e87fh		;5d32   ; en que orden pegan
	jr lee_a_quien_pega_p1		;5d35
apunta_a_quien_pega:		; A, a quien pega el numero C
	push hl			;5d37
	push de			;5d38
	ld hl,0e85ch		;5d39   ; a quien pega cada uno, o su destreza
apunta_a_quien_pega_p1:
	ld e,c			;5d3c
	ld d,000h		;5d3d
	add hl,de			;5d3f
	ld (hl),a			;5d40   ; a quien pega cada uno, o su destreza
	pop de			;5d41
	pop hl			;5d42
	ret			;5d43
apunta_el_orden:		; A, quien pega en el turno C
	push hl			;5d44
	push de			;5d45
	ld hl,0e87fh		;5d46   ; en que orden pegan
	jr apunta_a_quien_pega_p1		;5d49

; ----------------------------------------------------------------------
; DATOS mensaje_5d4b: un texto vacio
;   0x5d4b..0x5d50  (5 bytes)
DATA_mensaje_5d4b:
	defb 013h,020h,020h,020h,000h	; 5d4b

; ----------------------------------------------------------------------
; DATOS mensaje_5d50: "が"
;   0x5d50..0x5d5a  (10 bytes)
DATA_mensaje_5d50:
	defb 020h,0b6h,0deh,00dh,00dh,020h,020h,020h,020h,000h	; 5d50   ....    .

; ----------------------------------------------------------------------
; DATOS mensaje_5d5a: "を よけた。"
;   0x5d5a..0x5d62  (8 bytes)
DATA_mensaje_5d5a:
	defb 020h,0a6h,020h,0d6h,0b9h,0c0h,0a1h,000h	; 5d5a   . .....

; ----------------------------------------------------------------------
; DATOS mensaje_5d62: "を うけとめた。"
;   0x5d62..0x5d6c  (10 bytes)
DATA_mensaje_5d62:
	defb 020h,0a6h,020h,0b3h,0b9h,0c4h,0d2h,0c0h,0a1h,000h	; 5d62   . .......

; ----------------------------------------------------------------------
; DATOS mensaje_5d6c: "に"
;   0x5d6c..0x5d76  (10 bytes)
DATA_mensaje_5d6c:
	defb 020h,0c6h,020h,00dh,00dh,020h,020h,020h,020h,000h	; 5d6c   . ..    .

; ----------------------------------------------------------------------
; DATOS mensaje_5d76: "の ダメージを あたえた!"
;   0x5d76..0x5d89  (19 bytes)
DATA_mensaje_5d76:
	defb 020h,0c9h,020h,05ch,0c0h,0deh,0d2h,0b0h,0bch,0deh,05ch,0a6h,020h,0b1h,0c0h,0b4h	; 5d76   . \......\. ...
	defb 0c0h,021h,000h	; 5d86

; ----------------------------------------------------------------------
; DATOS mensaje_5d89: "が"
;   0x5d89..0x5d8e  (5 bytes)
DATA_mensaje_5d89:
	defb 020h,0b6h,0deh,020h,000h	; 5d89

; ----------------------------------------------------------------------
; DATOS mensaje_5d8e: "を しとめた!"
;   0x5d8e..0x5d97  (9 bytes)
DATA_mensaje_5d8e:
	defb 020h,0a6h,020h,0bch,0c4h,0d2h,0c0h,021h,000h	; 5d8e   . ....!.

; ----------------------------------------------------------------------
; DATOS mensaje_5d97: "*** GOOD SHOT!! ***"
;   0x5d97..0x5db2  (27 bytes)
DATA_mensaje_5d97:
	defb 012h,020h,020h,020h,020h,020h,020h,02ah,02ah,02ah,020h,047h,04fh,04fh,044h,020h	; 5d97  .      *** GOOD 
	defb 053h,048h,04fh,054h,021h,021h,020h,02ah,02ah,02ah,000h	; 5da7  SHOT!! ***.

; ======================================================================
; CODIGO 0x5db2..0x5e18  (102 bytes)
; ======================================================================


pinta_a_los_enemigos:
	ld a,(0e8b5h)		;5db2   ; cuantos de ellos se ven
	or a			;5db5   ; no se ve a ninguno
	jr nz,pinta_a_los_enemigos_p1		;5db6
	call borra_el_dibujo		;5db8   ; diez filas de doce caracteres
	call borra_el_texto		;5dbb
	ret			;5dbe
pinta_a_los_enemigos_p1:
	call dibuja_a_los_enemigos		;5dbf
	ld hl,05f55h		;5dc2
	call escribe_un_mensaje		;5dc5   ; el primer byte es la fila
	ld a,(0e8b5h)		;5dc8   ; cuantos de ellos se ven
	ld b,a			;5dcb
nombre_y_vida_de_uno:
	push bc			;5dcc
	ld a,(0e8b5h)		;5dcd   ; cuantos de ellos se ven
	add a,006h		;5dd0
	sub b			;5dd2   ; las fichas de ellos empiezan en la seis
	call ficha_de		;5dd3   ; IX, los datos del numero A
	ld a,090h		;5dd6   ; columna 144
	ld (0fcb7h),a		;5dd8
	push ix		;5ddb
	pop hl			;5ddd
	call escribe_hasta_el_cero_2		;5dde   ; lo escribe
	ld hl,05f58h		;5de1
	call escribe_hasta_el_cero_2		;5de4   ; lo escribe
	pop bc			;5de7
	push bc			;5de8
	call barra_de_vida_del_enemigo		;5de9
	pop bc			;5dec
	djnz nombre_y_vida_de_uno		;5ded
	ret			;5def
pinta_sus_vidas:
	ld a,(0e8b5h)		;5df0   ; cuantos de ellos se ven
	ld b,a			;5df3
pinta_sus_vidas_p1:
	push bc			;5df4
	call barra_de_vida_del_enemigo		;5df5
	pop bc			;5df8
	djnz pinta_sus_vidas_p1		;5df9
	ret			;5dfb
es_de_los_tuyos:		; NZ, si pega uno de los tuyos
	ld a,(0e856h)		;5dfc   ; quien pega
	cp 005h		;5dff   ; es uno de ellos
	jr nc,es_de_los_tuyos_p1		;5e01
	ld a,001h		;5e03
	jr es_de_los_tuyos_p2		;5e05
es_de_los_tuyos_p1:
	xor a			;5e07
es_de_los_tuyos_p2:
	or a			;5e08
	ret			;5e09
nombre_del_que_pega:
	push ix		;5e0a
	pop hl			;5e0c
	call escribe_hasta_el_cero_2		;5e0d   ; lo escribe
	ret			;5e10
nombre_del_otro:
	push iy		;5e11
	pop hl			;5e13
	call escribe_hasta_el_cero_2		;5e14   ; lo escribe
	ret			;5e17

; ----------------------------------------------------------------------
; DATOS mensaje_5e18: "どれを こうげきしますか"
;   0x5e18..0x5e36  (30 bytes)
DATA_mensaje_5e18:
	defb 012h,020h,020h,020h,0c4h,0deh,0dah,0a6h,00dh,00dh,020h,020h,020h,020h,0bah,0b3h	; 5e18  .   ......    ..
	defb 0b9h,0deh,0b7h,0bch,0cfh,0bdh,0b6h,00dh,00dh,020h,020h,020h,020h,000h	; 5e28  .........    .

; ----------------------------------------------------------------------
; DATOS mensaje_5e36: "?"
;   0x5e36..0x5e39  (3 bytes)
DATA_mensaje_5e36:
	defb 020h,03fh,000h	; 5e36

; ======================================================================
; CODIGO 0x5e39..0x5e78  (63 bytes)
; ======================================================================


lista_de_enemigos:
	ld hl,05e78h		;5e39
	call escribe_un_mensaje		;5e3c   ; el primer byte es la fila
	ld a,(0e8b5h)		;5e3f   ; cuantos de ellos se ven
	ld b,a			;5e42
lista_de_enemigos_p1:
	push bc			;5e43
	ld a,(0e8b5h)		;5e44   ; cuantos de ellos se ven
	add a,006h		;5e47
	sub b			;5e49   ; las fichas de ellos empiezan en la seis
	push af			;5e4a
	call ficha_de		;5e4b   ; IX, los datos del numero A
	ld a,080h		;5e4e   ; columna 128
	ld (0fcb7h),a		;5e50
	ld hl,05e7bh		;5e53
	call escribe_hasta_el_cero_2		;5e56   ; lo escribe
	pop af			;5e59
	ld b,005h		;5e5a   ; 5 veces
	sub b			;5e5c
	add a,030h		;5e5d   ; del numero a la tecla
	call escribe_una_letra		;5e5f   ; una letra, donde toque
	ld hl,05e7dh		;5e62
	call escribe_hasta_el_cero_2		;5e65   ; lo escribe
	push ix		;5e68
	pop hl			;5e6a
	call escribe_hasta_el_cero_2		;5e6b   ; lo escribe
	ld hl,05e7fh		;5e6e
	call escribe_hasta_el_cero_2		;5e71   ; lo escribe
	pop bc			;5e74
	djnz lista_de_enemigos_p1		;5e75
	ret			;5e77

; ----------------------------------------------------------------------
; DATOS mensaje_5e78: un texto vacio
;   0x5e78..0x5e7b  (3 bytes)
DATA_mensaje_5e78:
	defb 012h,020h,000h	; 5e78

; ----------------------------------------------------------------------
; DATOS mensaje_5e7b: "("
;   0x5e7b..0x5e7d  (2 bytes)
DATA_mensaje_5e7b:
	defb 028h,000h	; 5e7b

; ----------------------------------------------------------------------
; DATOS mensaje_5e7d: ")"
;   0x5e7d..0x5e7f  (2 bytes)
DATA_mensaje_5e7d:
	defb 029h,000h	; 5e7d

; ----------------------------------------------------------------------
; DATOS mensaje_5e7f: un texto vacio
;   0x5e7f..0x5e81  (2 bytes)
DATA_mensaje_5e7f:
	defb 00dh,000h	; 5e7f

; ======================================================================
; CODIGO 0x5e81..0x5e9a  (25 bytes)
; ======================================================================


elige_enemigo:
	call 00156h		;5e81   ; BIOS KILBUF - Clears keyboard buffer
	call 0009fh		;5e84   ; BIOS CHGET - One character input (waiting)
	cp 031h		;5e87   ; ¿"1"?
	jr c,elige_enemigo		;5e89
	cp 036h		;5e8b   ; ¿"6"?
	jr nc,elige_enemigo		;5e8d
	sub 030h		;5e8f   ; de la tecla al numero
	ld c,a			;5e91
	ld a,(0e8b4h)		;5e92   ; cuantos son ellos
	cp c			;5e95
	jr c,elige_enemigo		;5e96
	ld a,c			;5e98
	ret			;5e99

; ----------------------------------------------------------------------
; DATOS mensaje_5e9a: "*** BATTLE ***"
;   0x5e9a..0x5eae  (20 bytes)
DATA_mensaje_5e9a:
	defb 014h,020h,020h,020h,020h,02ah,02ah,02ah,020h,042h,041h,054h,054h,04ch,045h,020h	; 5e9a  .    *** BATTLE 
	defb 02ah,02ah,02ah,000h	; 5eaa

; ----------------------------------------------------------------------
; DATOS mensaje_5eae: "どうしますか ? [A] Attack [R] Run [T] Talk"
;   0x5eae..0x5eeb  (61 bytes)
DATA_mensaje_5eae:
	defb 012h,020h,020h,020h,0c4h,0deh,0b3h,0bch,0cfh,0bdh,0b6h,020h,03fh,00dh,00dh,020h	; 5eae  .   ....... ?.. 
	defb 020h,020h,020h,020h,020h,05bh,041h,05dh,020h,041h,074h,074h,061h,063h,06bh,00dh	; 5ebe       [A] Attack.
	defb 020h,020h,020h,020h,020h,020h,05bh,052h,05dh,020h,052h,075h,06eh,00dh,020h,020h	; 5ece        [R] Run.  
	defb 020h,020h,020h,020h,05bh,054h,05dh,020h,054h,061h,06ch,06bh,000h	; 5ede      [T] Talk.

; ----------------------------------------------------------------------
; DATOS mensaje_5eeb: "なにか ちかづいてきた !!"
;   0x5eeb..0x5eff  (20 bytes)
DATA_mensaje_5eeb:
	defb 014h,020h,020h,020h,0c5h,0c6h,0b6h,020h,0c1h,0b6h,0c2h,0deh,0b2h,0c3h,0b7h,0c0h	; 5eeb  .   ... ........
	defb 020h,021h,021h,000h	; 5efb

; ----------------------------------------------------------------------
; DATOS mensaje_5eff: "ONYX を はっけんしました !! Keyword は YGGDRASIL です。 [RETURN]"
;   0x5eff..0x5f55  (86 bytes)
DATA_mensaje_5eff:
	defb 012h,020h,020h,020h,020h,04fh,04eh,059h,058h,020h,0a6h,020h,0cah,0afh,0b9h,0ddh	; 5eff  .    ONYX . ....
	defb 0bch,0cfh,0bch,0c0h,020h,021h,021h,00dh,00dh,020h,020h,020h,020h,020h,04bh,065h	; 5f0f  .... !!..     Ke
	defb 079h,077h,06fh,072h,064h,020h,0cah,020h,059h,047h,047h,044h,052h,041h,053h,049h	; 5f1f  yword . YGGDRASI
	defb 04ch,020h,0c3h,0deh,0bdh,0a1h,00dh,00dh,020h,020h,020h,020h,020h,020h,020h,020h	; 5f2f  L ......        
	defb 020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,05bh,052h,045h	; 5f3f               [RE
	defb 054h,055h,052h,04eh,05dh,000h	; 5f4f

; ----------------------------------------------------------------------
; DATOS mensaje_5f55: un texto vacio
;   0x5f55..0x5f58  (3 bytes)
DATA_mensaje_5f55:
	defb 001h,020h,000h	; 5f55

; ----------------------------------------------------------------------
; DATOS mensaje_5f58: un texto vacio
;   0x5f58..0x5f5b  (3 bytes)
DATA_mensaje_5f58:
	defb 00dh,00dh,000h	; 5f58

; ======================================================================
; CODIGO 0x5f5b..0x5f82  (39 bytes)
; ======================================================================


que_bicho_es:		; el que toque, segun el piso
	push hl			;5f5b
	ld hl,05f82h		;5f5c
lee_la_tabla_del_piso:
	push bc			;5f5f
	push de			;5f60
	ld a,(0e82fh)		;5f61   ; el piso: 0 la ciudad, 1 a 5 bajo tierra, 6 los colores, 7 la torre
	ld bc,0000ah		;5f64
lee_la_tabla_del_piso_p1:
	or a			;5f67   ; en la ciudad
	jr z,lee_la_tabla_del_piso_p2		;5f68
	add hl,bc			;5f6a
	dec a			;5f6b
	jr lee_la_tabla_del_piso_p1		;5f6c
lee_la_tabla_del_piso_p2:
	ld d,000h		;5f6e
	add hl,de			;5f70   ; y el que ha tocado
	ld a,(hl)			;5f71
	pop de			;5f72
	pop bc			;5f73
	pop hl			;5f74
	ret			;5f75
cuanto_sale:
	push hl			;5f76
	ld hl,05fd2h		;5f77
	jr lee_la_tabla_del_piso		;5f7a
cuantos_mas:
	push hl			;5f7c
	ld hl,06022h		;5f7d
	jr lee_la_tabla_del_piso		;5f80

; ----------------------------------------------------------------------
; DATOS que_bichos_hay: Por piso, diez: el 0 es gente, y el resto, el numero
;   del bicho
;   0x5f82..0x5fd2  (80 bytes)
DATA_que_bichos_hay:
	defb 000h,002h,008h,000h,000h,000h,000h,000h,000h,000h,000h,001h,002h,003h,004h,005h	; 5f82  ................
	defb 006h,007h,008h,000h,000h,001h,002h,003h,005h,006h,007h,009h,00ah,00bh,000h,009h	; 5f92  ................
	defb 00ah,00bh,00ch,00dh,00eh,00fh,010h,011h,000h,00bh,00ch,00dh,00eh,00fh,010h,011h	; 5fa2  ................
	defb 012h,013h,000h,00fh,010h,011h,012h,013h,014h,015h,016h,01dh,000h,012h,013h,014h	; 5fb2  ................
	defb 015h,016h,017h,018h,01bh,01dh,000h,018h,019h,01ah,01dh,01dh,000h,000h,000h,000h	; 5fc2  ................

; ----------------------------------------------------------------------
; DATOS cuanto_salen: Por piso, los mismos diez: tantas veces de cada cien
;   0x5fd2..0x6022  (80 bytes)
DATA_cuanto_salen:
	defb 062h,001h,001h,000h,000h,000h,000h,000h,000h,000h,014h,00ah,00ch,007h,005h,014h	; 5fd2  b...............
	defb 008h,00ah,008h,000h,00ah,00ah,00ah,00ah,00fh,00ah,00dh,007h,007h,008h,00ah,00ah	; 5fe2  ................
	defb 00ah,00fh,007h,004h,014h,006h,003h,00fh,00ah,004h,00ah,014h,005h,00ah,00fh,008h	; 5ff2  ................
	defb 008h,00ah,00ah,00ah,00fh,011h,00fh,00ah,005h,00eh,003h,001h,00ah,014h,013h,00ah	; 6002  ................
	defb 017h,005h,006h,001h,005h,001h,008h,00ah,01eh,032h,002h,000h,000h,000h,000h,000h	; 6012  .........2......

; ----------------------------------------------------------------------
; DATOS cuantos_juntos: Por piso, los mismos diez: cuantos mas pueden venir
;   0x6022..0x6072  (80 bytes)
DATA_cuantos_juntos:
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,002h,004h,000h,00ah,004h	; 6022  ................
	defb 002h,003h,003h,000h,000h,003h,007h,002h,00ah,007h,008h,001h,001h,000h,000h,004h	; 6032  ................
	defb 003h,002h,001h,000h,000h,000h,000h,000h,000h,005h,003h,002h,001h,001h,001h,001h	; 6042  ................
	defb 000h,000h,000h,002h,003h,003h,002h,001h,001h,000h,000h,000h,000h,004h,002h,003h	; 6052  ................
	defb 002h,001h,002h,000h,003h,000h,000h,002h,002h,001h,001h,000h,000h,000h,000h,000h	; 6062  ................

; ======================================================================
; CODIGO 0x6072..0x608b  (25 bytes)
; ======================================================================


dato_del_bicho:		; el numero A de los siete
	push af			;6072
	ld a,(0e8b6h)		;6073   ; que bicho es; 0, gente
	dec a			;6076
	ld hl,0608bh		;6077
	ld de,00007h		;607a
dato_del_bicho_p1:
	or a			;607d
	jr z,dato_del_bicho_p2		;607e
	add hl,de			;6080
	dec a			;6081
	jr dato_del_bicho_p1		;6082
dato_del_bicho_p2:
	pop af			;6084
	ld e,a			;6085
	ld d,000h		;6086
	add hl,de			;6088
	ld a,(hl)			;6089   ; el que se pide
	ret			;608a

; ----------------------------------------------------------------------
; DATOS como_es_cada_bicho: Veintinueve, de siete numeros: vida, destreza,
;   fuerza, arma, defensa, lo que se escapa y lo que lleva
;   0x608b..0x6156  (203 bytes)
DATA_como_es_cada_bicho:
	defb 006h,005h,004h,006h,000h,005h,001h,006h,005h,005h,003h,000h,014h,000h,00ah,00ah	; 608b  ................
	defb 006h,003h,001h,003h,000h,001h,00ch,003h,001h,000h,002h,000h,002h,006h,003h,004h	; 609b  ................
	defb 000h,008h,001h,003h,005h,004h,005h,001h,000h,002h,004h,005h,003h,006h,001h,007h	; 60ab  ................
	defb 002h,004h,003h,007h,003h,000h,000h,000h,006h,007h,00ah,004h,001h,000h,000h,008h	; 60bb  ................
	defb 00ah,00ah,005h,002h,007h,001h,00fh,005h,008h,005h,000h,001h,000h,00ah,008h,00ah	; 60cb  ................
	defb 006h,001h,000h,001h,00fh,00ah,00ah,009h,005h,002h,002h,014h,00ch,00eh,008h,007h	; 60db  ................
	defb 001h,003h,014h,014h,010h,004h,003h,004h,001h,014h,00eh,00dh,008h,000h,001h,000h	; 60eb  ................
	defb 00fh,019h,00bh,005h,003h,005h,001h,016h,016h,014h,005h,002h,008h,002h,019h,014h	; 60fb  ................
	defb 00ch,00ah,003h,004h,001h,014h,014h,014h,005h,014h,002h,000h,01eh,019h,032h,003h	; 610b  ..............2.
	defb 00ah,001h,001h,023h,01eh,01ch,006h,00fh,000h,002h,028h,019h,019h,007h,005h,001h	; 611b  ...#......(.....
	defb 003h,014h,014h,014h,004h,006h,000h,002h,028h,023h,014h,00ah,00ch,001h,003h,050h	; 612b  ........(#.....P
	defb 014h,096h,003h,005h,001h,001h,01eh,014h,01eh,006h,00ah,001h,001h,05ah,019h,064h	; 613b  .............Z.d
	defb 002h,005h,001h,003h,01eh,023h,028h,005h,005h,001h,004h	; 614b  .....#(....

; ======================================================================
; CODIGO 0x6156..0x616d  (23 bytes)
; ======================================================================


nombre_del_bicho:
	push hl			;6156
	ld a,(0e8b6h)		;6157   ; que bicho es; 0, gente
	ld b,a			;615a
	ld hl,0616dh		;615b
nombre_del_bicho_p1:
	dec b			;615e
	jr z,nombre_del_bicho_p3		;615f
nombre_del_bicho_p2:
	ld a,(hl)			;6161
	inc hl			;6162
	or a			;6163
	jr nz,nombre_del_bicho_p2		;6164
	jr nombre_del_bicho_p1		;6166
nombre_del_bicho_p3:
	ld (0e8a5h),hl		;6168   ; el nombre del bicho
	pop hl			;616b
	ret			;616c

; ----------------------------------------------------------------------
; DATOS nombres_de_los_bichos: Veintinueve
;   0x616d..0x621e  (177 bytes)
DATA_nombres_de_los_bichos:
	defb 041h,07ah,074h,065h,063h,000h,057h,06fh,06ch,066h,000h,04ch,069h,06fh,06eh,000h	; 616d  Aztec.Wolf.Lion.
	defb 042h,061h,074h,000h,04bh,06fh,062h,06fh,06ch,064h,000h,053h,06bh,065h,06ch,065h	; 617d  Bat.Kobold.Skele
	defb 074h,000h,047h,06fh,062h,06ch,069h,06eh,000h,05ah,06fh,06dh,062h,069h,065h,000h	; 618d  t.Goblin.Zombie.
	defb 04dh,075h,06dh,06dh,079h,000h,04fh,072h,063h,000h,053h,06ch,069h,06dh,065h,000h	; 619d  Mummy.Orc.Slime.
	defb 047h,068h,06fh,075h,06ch,000h,04fh,067h,072h,065h,000h,043h,06fh,062h,072h,061h	; 61ad  Ghoul.Ogre.Cobra
	defb 000h,056h,061h,06dh,070h,069h,072h,000h,042h,06ch,061h,061h,062h,000h,053h,070h	; 61bd  .Vampir.Blaab.Sp
	defb 069h,064h,065h,072h,000h,057h,069h,072h,06bh,065h,074h,000h,048h,06fh,062h,067h	; 61cd  ider.Wirket.Hobg
	defb 06fh,062h,000h,047h,068h,06fh,073h,074h,000h,044h,065h,06dh,06fh,06eh,000h,042h	; 61dd  ob.Ghost.Demon.B
	defb 065h,061h,073h,074h,000h,054h,072h,06fh,06ch,06ch,000h,057h,072h,061h,069h,074h	; 61ed  east.Troll.Wrait
	defb 068h,000h,054h,061h,075h,072h,075h,073h,000h,047h,069h,061h,06eh,074h,000h,04dh	; 61fd  h.Taurus.Giant.M
	defb 069h,065h,072h,000h,04bh,072h,061h,06bh,065h,06eh,000h,048h,069h,064h,065h,072h	; 620d  ier.Kraken.Hider
	defb 000h	; 621d

; ======================================================================
; CODIGO 0x621e..0x62a5  (135 bytes)
; ======================================================================


barra_de_vida_del_enemigo:
	ld a,001h		;621e
	ld (0e843h),a		;6220   ; que mitad de la barra
	push bc			;6223
	ld hl,(0f3cbh)		;6224   ; la tabla de los dibujos de los caracteres
	ld a,(0e8b5h)		;6227   ; cuantos de ellos se ven
	inc a			;622a
	sub b			;622b   ; del primero al ultimo
	ld b,a			;622c
	ld de,00200h		;622d
barra_de_vida_del_enemigo_p1:
	add hl,de			;6230
	djnz barra_de_vida_del_enemigo_p1		;6231
	push af			;6233
	add a,005h		;6234
	call barra_de_vida		;6236   ; la que tiene, sobre la que puede tener
	pop af			;6239
	call sprite_de_la_barra		;623a
	pop bc			;623d
	ret			;623e
sprite_de_la_barra:
	push bc			;623f
	push hl			;6240
	dec a			;6241
	push af			;6242
	ld hl,(0f3cdh)		;6243   ; la tabla de los sprites
	ld de,00014h		;6246   ; los sprites de ellos, del cinco en adelante
	add hl,de			;6249
	ld c,a			;624a
	ld b,a			;624b
	ld a,010h		;624c   ; cada uno, dieciseis lineas mas abajo
	ld d,010h		;624e
	inc b			;6250
sprite_de_la_barra_p1:
	dec b			;6251
	jr z,sprite_de_la_barra_p2		;6252
	inc hl			;6254
	inc hl			;6255
	inc hl			;6256
	inc hl			;6257
	add a,d			;6258   ; otros cuatro bytes, y otra linea
	jr sprite_de_la_barra_p1		;6259
sprite_de_la_barra_p2:
	call 0004dh		;625b   ; BIOS WRTVRM - Writes data in VRAM
	inc hl			;625e
	ld a,(ix+00dh)		;625f   ; su vida, entera
	cp 058h		;6262
	jr c,sprite_de_la_barra_p3		;6264
	ld a,058h		;6266
sprite_de_la_barra_p3:
	add a,090h		;6268   ; a la derecha
	call 0004dh		;626a   ; BIOS WRTVRM - Writes data in VRAM
	inc hl			;626d
	ld a,c			;626e
	add a,005h		;626f
	call 0004dh		;6271   ; BIOS WRTVRM - Writes data in VRAM
	inc hl			;6274
	ld a,001h		;6275   ; negro
	call 0004dh		;6277   ; BIOS WRTVRM - Writes data in VRAM
	pop af			;627a
	ld hl,(0f3cfh)		;627b   ; los dibujos de los sprites
	ld de,00028h		;627e
	add hl,de			;6281
	ld de,00008h		;6282
sprite_de_la_barra_p4:
	or a			;6285
	jr z,sprite_de_la_barra_p5		;6286
	add hl,de			;6288
	dec a			;6289
	jr sprite_de_la_barra_p4		;628a
sprite_de_la_barra_p5:
	ex de,hl			;628c
	ld hl,062a5h		;628d
	ld bc,00008h		;6290
	call 0005ch		;6293   ; BIOS LDIRVM - Block transfers to VRAM from memory
	ld hl,(0f3cdh)		;6296   ; la tabla de los sprites
	ld de,00028h		;6299   ; cuarenta bytes: la ficha siguiente
	add hl,de			;629c
	ld a,0d0h		;629d
	call 0004dh		;629f   ; BIOS WRTVRM - Writes data in VRAM
	pop hl			;62a2
	pop bc			;62a3
	ret			;62a4

; ----------------------------------------------------------------------
; DATOS raya_de_la_vida_1: El sprite que tapa la barra
;   0x62a5..0x62ad  (8 bytes)
DATA_raya_de_la_vida_1:
	defb 0ffh,0ffh,0ffh,0ffh,000h,000h,000h,000h	; 62a5  ........

; ======================================================================
; CODIGO 0x62ad..0x6412  (357 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== LOS DIBUJOS DE LA PELEA =====
; ----------------------------------------------------------------------
dibuja_a_los_enemigos:
	call borra_el_dibujo		;62ad   ; diez filas de doce caracteres
	call borra_el_texto		;62b0
	ld a,(0e8b6h)		;62b3   ; que bicho es; 0, gente
	cp 01dh		;62b6   ; el 29 no se ve
	ret z			;62b8
	call dibuja_al_primero		;62b9   ; en grande
	call dibuja_a_los_de_detras		;62bc   ; en pequeno
	ret			;62bf
dibuja_al_primero:		; en grande
	ld a,(0e8b6h)		;62c0   ; que bicho es; 0, gente
	or a			;62c3   ; es gente
	jp z,dibuja_a_una_persona		;62c4   ; con su cabeza y su ropa
	dec a			;62c7
	ld hl,06412h		;62c8
	ld d,a			;62cb
	add a,a			;62cc   ; por 2
	add a,d			;62cd
	ld e,a			;62ce
	ld d,000h		;62cf
	add hl,de			;62d1
	ld a,(hl)			;62d2
	and 0f0h		;62d3
	rrca			;62d5
	rrca			;62d6
	rrca			;62d7
	rrca			;62d8
	ld b,a			;62d9
	ld a,(hl)			;62da
	and 00fh		;62db
	ld c,a			;62dd
	ld a,(hl)			;62de
	inc hl			;62df
	ld e,(hl)			;62e0
	inc hl			;62e1
	ld d,(hl)			;62e2
	ex de,hl			;62e3
	call segun_lo_que_mide		;62e4   ; para centrarlo
	ret			;62e7
dibuja_a_una_persona:		; con su cabeza y su ropa
	ld a,006h		;62e8
	ld (0e8b1h),a		;62ea   ; cual se dibuja, o en que fila esta la flecha
	ld hl,(0f3cbh)		;62ed   ; la tabla de los dibujos de los caracteres
	ld de,00da0h		;62f0   ; fila 13, punto 160
	add hl,de			;62f3
	call dibuja_la_cabeza		;62f4   ; o el casco
	call dibuja_el_cuerpo		;62f7   ; ropa o armadura
	call dibuja_las_manos		;62fa   ; arma y escudo
	ret			;62fd
segun_lo_que_mide:		; para centrarlo
	push hl			;62fe
	cp 021h		;62ff   ; dos de ancho
	jr z,segun_lo_que_mide_p1		;6301
	cp 023h		;6303
	jr z,segun_lo_que_mide_p1		;6305
	cp 032h		;6307   ; tres
	jr z,segun_lo_que_mide_p2		;6309
	cp 031h		;630b
	jr z,segun_lo_que_mide_p2		;630d
	cp 022h		;630f
	jr z,segun_lo_que_mide_p2		;6311
	cp 033h		;6313
	jr z,segun_lo_que_mide_p1		;6315
	cp 034h		;6317
	jr z,segun_lo_que_mide_p1		;6319
	cp 044h		;631b   ; los grandes
	jr z,segun_lo_que_mide_p3		;631d
	ld de,00000h		;631f
	jr segun_lo_que_mide_p4		;6322
segun_lo_que_mide_p1:
	ld de,00108h		;6324
	jr segun_lo_que_mide_p4		;6327
segun_lo_que_mide_p2:
	ld de,00208h		;6329
	jr segun_lo_que_mide_p4		;632c
segun_lo_que_mide_p3:
	ld de,00100h		;632e
segun_lo_que_mide_p4:
	push de			;6331
	ld de,00c90h		;6332   ; fila 12, punto 144
	ld hl,(0f3cbh)		;6335   ; la tabla de los dibujos de los caracteres
	add hl,de			;6338
	pop de			;6339
	ld hl,00c90h		;633a
	add hl,de			;633d
	ex de,hl			;633e
	pop hl			;633f
	call pinta_un_dibujo		;6340   ; B columnas de C caracteres
	ret			;6343
pinta_un_dibujo:		; B columnas de C caracteres
	push bc			;6344
	push de			;6345
pinta_un_dibujo_p1:
	push bc			;6346
	call pinta_un_caracter		;6347   ; forma y color
	ld bc,00100h		;634a   ; una fila mas abajo
	ex de,hl			;634d
	add hl,bc			;634e
	ex de,hl			;634f
	ld bc,00010h		;6350   ; dieciseis bytes por caracter
	add hl,bc			;6353
	pop bc			;6354
	dec c			;6355
	jr nz,pinta_un_dibujo_p1		;6356
	pop de			;6358
	push hl			;6359
	ld hl,00008h		;635a
	add hl,de			;635d
	ex de,hl			;635e
	pop hl			;635f
	pop bc			;6360
	djnz pinta_un_dibujo		;6361
	ret			;6363
dibuja_a_los_de_detras:		; en pequeno
	ld a,(0e8b4h)		;6364   ; cuantos son ellos
	dec a			;6367
	ret z			;6368
	ld l,a			;6369
	ld h,000h		;636a
	ld a,006h		;636c
	call divide		;636e   ; C, HL entre A
	ld b,a			;6371
	ld a,(0e8b6h)		;6372   ; que bicho es; 0, gente
	ld l,a			;6375
	ld h,000h		;6376
	add hl,hl			;6378   ; por 16
	add hl,hl			;6379
	add hl,hl			;637a
	add hl,hl			;637b
	push bc			;637c
	ld bc,06466h		;637d
	add hl,bc			;6380
	ex de,hl			;6381
	ld hl,(0f3cbh)		;6382   ; la tabla de los dibujos de los caracteres
	ld bc,00cb8h		;6385
	add hl,bc			;6388
	ex de,hl			;6389
	pop bc			;638a
	push hl			;638b
	push de			;638c
	push bc			;638d
	ld a,c			;638e
	or a			;638f
	jr z,dibuja_a_los_de_detras_p1		;6390
	ld b,006h		;6392
	call pinta_en_pequeno		;6394   ; de un caracter de ancho
dibuja_a_los_de_detras_p1:
	pop bc			;6397
	pop de			;6398
	push bc			;6399
	ex de,hl			;639a
	ld de,00100h		;639b
dibuja_a_los_de_detras_p2:
	ld a,c			;639e
	or a			;639f
	jr z,dibuja_a_los_de_detras_p3		;63a0
	add hl,de			;63a2   ; por cada fila
	dec c			;63a3
	jr dibuja_a_los_de_detras_p2		;63a4
dibuja_a_los_de_detras_p3:
	ex de,hl			;63a6
	pop bc			;63a7
	pop hl			;63a8
	ld a,b			;63a9
	or a			;63aa
	ret z			;63ab
	ld c,001h		;63ac
	call pinta_en_pequeno		;63ae   ; de un caracter de ancho
	ret			;63b1
pinta_en_pequeno:		; de un caracter de ancho
	push bc			;63b2
	push de			;63b3
pinta_en_pequeno_p1:
	push bc			;63b4
	call pinta_un_caracter		;63b5   ; forma y color
	ld bc,00100h		;63b8   ; una fila mas abajo
	ex de,hl			;63bb
	add hl,bc			;63bc
	ex de,hl			;63bd
	pop bc			;63be
	dec c			;63bf
	jr nz,pinta_en_pequeno_p1		;63c0
	pop de			;63c2
	push hl			;63c3
	ld hl,00008h		;63c4
	add hl,de			;63c7
	ex de,hl			;63c8
	pop hl			;63c9
	pop bc			;63ca
	djnz pinta_en_pequeno		;63cb
	ret			;63cd
multiplica:		; HL, A por E
	push bc			;63ce
	ld b,008h		;63cf   ; ocho bits
	ld d,000h		;63d1
	ld hl,00000h		;63d3
multiplica_p1:
	sla a		;63d6   ; con ese bit, suma
	jr nc,multiplica_p2		;63d8
	add hl,de			;63da
multiplica_p2:
	dec b			;63db
	jr z,multiplica_p3		;63dc
	sla l		;63de   ; HL por 2
	rl h		;63e0
	jr multiplica_p1		;63e2
multiplica_p3:
	pop bc			;63e4
	ret			;63e5
divide:		; C, HL entre A
	push de			;63e6
	ld e,a			;63e7
	ld a,h			;63e8
	ld h,e			;63e9
	ld bc,00900h		;63ea   ; nueve vueltas
divide_p1:
	ld e,a			;63ed
	sub h			;63ee
	jr c,divide_p2		;63ef
	ld e,a			;63f1
divide_p2:
	ccf			;63f2
	rl c		;63f3
	ld a,e			;63f5
	bit 7,a		;63f6
	jr nz,divide_p5		;63f8
	and 07fh		;63fa
	sla l		;63fc   ; HL por 2
	rl a		;63fe
	djnz divide_p1		;6400
divide_p3:
	ld a,e			;6402
	pop de			;6403
	ret			;6404
divide_p4:
	ld e,a			;6405
	sub h			;6406
	or a			;6407
	jr divide_p2		;6408
divide_p5:
	and 07fh		;640a
	sla a		;640c
	djnz divide_p4		;640e
	jr divide_p3		;6410

; ----------------------------------------------------------------------
; DATOS dibujo_de_cada_bicho: Veintiocho: cuanto mide y donde esta
;   0x6412..0x6466  (84 bytes)
DATA_dibujo_de_cada_bicho:
	defb 023h,036h,066h,032h,096h,066h,032h,0f6h,066h,031h,056h,067h,022h,086h,067h,033h	; 6412  #6f2.f2.f1Vg".g3
	defb 0c6h,067h,033h,056h,068h,033h,0e6h,068h,023h,076h,069h,023h,0d6h,069h,021h,036h	; 6422  .g3Vh3.h#vi#.i!6
	defb 06ah,023h,056h,06ah,033h,0b6h,06ah,033h,046h,06bh,032h,0d6h,06bh,032h,036h,06ch	; 6432  j#Vj3.j3Fk2.k26l
	defb 032h,096h,06ch,032h,0f6h,06ch,034h,056h,06dh,033h,016h,06eh,044h,0a6h,06eh,044h	; 6442  2.l2.l4Vm3.nD.nD
	defb 0a6h,06fh,034h,0a6h,070h,044h,066h,071h,044h,066h,072h,055h,066h,073h,034h,0f6h	; 6452  .o4.pDfqDfrUfs4.
	defb 074h,055h,0b6h,075h	; 6462

; ----------------------------------------------------------------------
; DATOS dibujo_pequeno_sin_usar: El del bicho 0, que no existe
;   0x6466..0x6476  (16 bytes)
DATA_dibujo_pequeno_sin_usar:
	defb 01ch,01ch,008h,03eh,05dh,05dh,0ebh,036h,051h,0b1h,091h,081h,091h,081h,01bh,0b1h	; 6466  ...>]].6Q.......

; ----------------------------------------------------------------------
; DATOS dibujos_pequenos: Los que van detras del primero, de dieciseis bytes
;   0x6476..0x6636  (448 bytes)
DATA_dibujos_pequenos:
	defb 00ch,08ch,044h,02eh,015h,004h,00ah,00ah,0a1h,081h,0a1h,081h,081h,0a1h,081h,0a1h	; 6476  ..D.............
	defb 0a0h,0ech,0afh,0eeh,05eh,037h,055h,055h,051h,051h,041h,041h,041h,041h,051h,041h	; 6486  ....^7UUQQAAAAQA
	defb 0a8h,0f8h,057h,0f6h,06eh,017h,055h,055h,091h,0a1h,0a1h,091h,0a1h,0a1h,091h,0a1h	; 6496  ..W.n.UU........
	defb 03ch,0e7h,099h,008h,000h,000h,000h,000h,041h,048h,041h,001h,001h,001h,001h,001h	; 64a6  <.......AHA.....
	defb 054h,05ch,048h,05eh,0fdh,05ch,012h,036h,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h	; 64b6  T\H^.\.6........
	defb 05ch,05ch,05bh,0efh,04bh,01ch,014h,036h,0e1h,0e1h,0e1h,0e1h,0e1h,0e1h,0e1h,0e1h	; 64c6  \\[.K..6........
	defb 0d4h,094h,048h,05eh,06dh,04ch,04ah,05ah,0c1h,081h,0c1h,051h,0c1h,0c1h,051h,0c1h	; 64d6  ..H^mLJZ...Q..Q.
	defb 018h,099h,042h,03ch,018h,018h,024h,066h,051h,051h,051h,041h,041h,041h,051h,051h	; 64e6  ..B<..$fQQQAAAQQ
	defb 038h,0bah,092h,07ch,038h,028h,028h,06ch,0e1h,0e1h,0e1h,0e1h,0e1h,0e1h,0e1h,0e1h	; 64f6  8..|8((l........
	defb 01ch,01ch,06fh,092h,0f8h,06ch,014h,036h,0d1h,091h,0d1h,01dh,07dh,0d1h,091h,0d1h	; 6506  ..o..l.6....}...
	defb 000h,000h,05ah,03ch,024h,07eh,0a5h,000h,001h,0c1h,0c1h,0c1h,0ach,0c1h,0c1h,001h	; 6516  ..Z<$~..........
	defb 05ch,05ch,048h,05eh,0edh,05dh,014h,014h,071h,081h,071h,071h,081h,071h,081h,071h	; 6526  \\H^.]..q.qq.q.q
	defb 08ch,0dch,08eh,09ch,09ch,09eh,0b6h,0b6h,0b1h,0b1h,0b1h,08bh,08bh,0b1h,0b1h,0b1h	; 6536  ................
	defb 038h,06ch,038h,010h,010h,054h,092h,06ch,071h,071h,071h,071h,071h,071h,071h,071h	; 6546  8l8..T.lqqqqqqqq
	defb 024h,024h,07eh,07eh,018h,0c3h,081h,081h,041h,041h,041h,041h,084h,041h,041h,041h	; 6556  $$~~....AAAA.AAA
	defb 036h,0a4h,0ffh,042h,0dbh,07eh,0a5h,06ch,0c1h,0c1h,0c1h,0c1h,0cah,0c1h,0c1h,0c1h	; 6566  6..B.~.l........
	defb 010h,028h,0aah,054h,038h,054h,028h,0aah,051h,041h,041h,041h,041h,041h,061h,041h	; 6576  .(.T8T(.QAAAAAaA
	defb 0a2h,0e9h,05dh,0eeh,05eh,02dh,055h,0adh,0a1h,0a1h,0b1h,0a1h,0a1h,0a1h,0a1h,0a1h	; 6586  ..].^-U.........
	defb 02ah,014h,06bh,055h,0ffh,0dch,036h,036h,0c1h,081h,0c1h,0c1h,081h,0c1h,0c1h,0c1h	; 6596  *.kU..66........
	defb 018h,03ch,0dbh,0e7h,0bdh,038h,03eh,019h,0e1h,0e1h,0e1h,0e1h,0e1h,0e1h,0e1h,0e1h	; 65a6  .<...8>.........
	defb 0aah,09ch,0aah,0b7h,0fdh,0b7h,036h,077h,061h,061h,061h,061h,061h,061h,061h,061h	; 65b6  ......6waaaaaaaa
	defb 024h,024h,066h,07eh,099h,0a5h,0bdh,0a5h,0a1h,071h,071h,071h,075h,071h,071h,0a1h	; 65c6  $$f~.....qqquqq.
	defb 018h,018h,03eh,05dh,09ah,0a4h,042h,0a5h,081h,071h,071h,071h,081h,071h,071h,071h	; 65d6  ..>]..B..qqq.qqq
	defb 018h,024h,0e7h,0dbh,099h,0bdh,03ch,07eh,041h,041h,048h,041h,041h,041h,041h,041h	; 65e6  .$....<~AAHAAAAA
	defb 063h,0c1h,01ch,03fh,0abh,083h,0b6h,03fh,0e1h,014h,041h,04eh,041h,048h,041h,04eh	; 65f6  c..?...?..ANAHAN
	defb 03ch,024h,024h,03ch,03ch,093h,024h,024h,051h,06ah,06ah,06ah,06ah,01ah,01ah,01ah	; 6606  <$$<<.$$Qjjjj...
	defb 081h,066h,018h,024h,0a5h,018h,042h,0e7h,071h,071h,041h,041h,041h,084h,041h,041h	; 6616  .f.$..B.qqAAA.AA
	defb 0a1h,0aah,09dh,05dh,0ebh,0ddh,035h,0d6h,0c1h,0c1h,0c1h,0c1h,01ah,0c1h,0c1h,0c1h	; 6626  ...]..5.........

; ----------------------------------------------------------------------
; DATOS dibujos_de_los_bichos: Veintiocho, del lobo al kraken: ocho bytes de
;   forma y ocho de color por caracter
;   0x6636..0x7746  (4368 bytes)
DATA_dibujos_de_los_bichos:
	defb 000h,000h,000h,000h,000h,000h,0c0h,060h,001h,001h,001h,071h,071h,071h,071h,071h	; 6636  .......`...qqqqq
	defb 030h,018h,00ch,006h,003h,001h,000h,000h,071h,0c1h,0c1h,0c1h,0c1h,0c1h,001h,001h	; 6646  0.......q.......
	defb 000h,000h,000h,000h,000h,000h,000h,000h,001h,001h,001h,001h,001h,001h,001h,001h	; 6656  ................
	defb 044h,028h,092h,038h,07ch,02ch,054h,00ch,0f1h,0f1h,0f1h,081h,081h,081h,0e1h,081h	; 6666  D(.8|,T.........
	defb 038h,018h,03ch,07eh,0dfh,09dh,0ffh,07ch,081h,0a1h,081h,081h,0a1h,081h,081h,0c1h	; 6676  8.<~...|........
	defb 03ch,024h,024h,046h,022h,022h,022h,0e7h,081h,081h,081h,081h,081h,081h,081h,0a1h	; 6686  <$$F""".........
	defb 024h,05ah,07eh,0dbh,0e7h,066h,07eh,024h,041h,041h,041h,049h,045h,041h,041h,0e1h	; 6696  $Z~..f~$AAAIEAA.
	defb 018h,018h,018h,030h,051h,000h,000h,000h,061h,081h,041h,041h,051h,051h,051h,051h	; 66a6  ...0Q...a.AAQQQQ
	defb 000h,0f0h,00fh,07fh,07fh,000h,000h,0cfh,041h,051h,054h,041h,041h,054h,054h,041h	; 66b6  ........AQTAATTA
	defb 0e6h,066h,066h,0ech,054h,000h,000h,000h,041h,041h,041h,041h,051h,001h,001h,001h	; 66c6  .ff.T...AAAAQ...
	defb 000h,000h,080h,0e0h,0b0h,0d8h,0c8h,0c0h,001h,001h,041h,041h,041h,041h,041h,041h	; 66d6  ..........AAAAAA
	defb 0c0h,060h,060h,060h,0a0h,000h,000h,000h,041h,041h,041h,041h,051h,001h,001h,001h	; 66e6  .```....AAAAQ...
	defb 008h,059h,0ffh,058h,081h,0bdh,066h,066h,091h,091h,091h,0a9h,09ah,0a1h,01ah,0a9h	; 66f6  .Y.X..ff........
	defb 024h,098h,098h,03dh,02ah,00ch,039h,073h,0a9h,019h,019h,091h,091h,0a1h,091h,0a1h	; 6706  $..=*.9s........
	defb 000h,0c0h,0f0h,0fch,01fh,03fh,07fh,07fh,0a1h,0a1h,0a1h,0a1h,0a9h,0a9h,0a9h,0a9h	; 6716  .....?..........
	defb 03fh,0ffh,0e6h,0e7h,063h,0e3h,0c3h,087h,0a9h,0a9h,0a9h,0a1h,0a1h,0a1h,091h,0a1h	; 6726  ?...c...........
	defb 000h,000h,000h,000h,000h,080h,0e2h,0feh,001h,001h,0a1h,0a1h,0a1h,0a1h,0a1h,0a1h	; 6736  ................
	defb 0deh,0cch,0e0h,060h,070h,0b8h,0b8h,038h,0a1h,0a1h,0a1h,0a1h,0a1h,0a1h,091h,0a1h	; 6746  ...`p..8........
	defb 000h,001h,003h,007h,00eh,01ah,028h,020h,001h,041h,041h,041h,041h,041h,041h,041h	; 6756  ......( .AAAAAAA
	defb 082h,083h,0bbh,0d7h,028h,010h,000h,000h,041h,041h,041h,048h,0e1h,041h,041h,041h	; 6766  ....(...AAAH.AAA
	defb 000h,000h,080h,0c0h,0e0h,0b0h,028h,008h,0a1h,0a1h,041h,041h,041h,041h,041h,041h	; 6776  ......(...AAAAAA
	defb 000h,000h,004h,004h,004h,004h,004h,004h,001h,001h,051h,051h,051h,051h,051h,051h	; 6786  ..........QQQQQQ
	defb 00eh,007h,004h,000h,000h,000h,000h,000h,061h,0c1h,061h,0c1h,001h,001h,001h,001h	; 6796  ........a.a.....
	defb 082h,0bah,054h,06ch,028h,010h,07ch,0bah,061h,0c1h,0c1h,0c1h,081h,0c1h,0c1h,031h	; 67a6  ..Tl(.|.a......1
	defb 046h,039h,0c3h,02ah,049h,044h,024h,0ech,01ch,031h,01ch,031h,0c1h,031h,0c1h,031h	; 67b6  F9.*ID$..1.1.1.1
	defb 000h,000h,000h,000h,002h,002h,002h,002h,001h,001h,001h,001h,051h,051h,051h,051h	; 67c6  ............QQQQ
	defb 002h,002h,002h,002h,007h,003h,002h,000h,051h,051h,051h,051h,061h,0e1h,061h,0e1h	; 67d6  ........QQQQa.a.
	defb 000h,000h,000h,000h,000h,000h,000h,000h,001h,001h,001h,001h,001h,001h,001h,001h	; 67e6  ................
	defb 007h,00fh,017h,012h,00dh,00fh,00ah,000h,0e1h,0e1h,0e1h,0e1h,0e1h,0e1h,0e1h,0e1h	; 67f6  ................
	defb 01fh,032h,02fh,052h,04fh,082h,007h,007h,0e1h,0e1h,0e1h,0e1h,0e1h,0e1h,0e1h,0e1h	; 6806  .2/RO...........
	defb 005h,004h,008h,008h,008h,008h,008h,018h,0e1h,0e1h,0e1h,0e1h,0e1h,0e1h,0e1h,0e1h	; 6816  ................
	defb 080h,0c0h,060h,060h,0c0h,080h,080h,000h,0e1h,0e1h,0e1h,0e1h,0e1h,0e1h,0e1h,0f1h	; 6826  ..``............
	defb 080h,040h,0fch,084h,0b4h,0b4h,084h,0fch,0f1h,0f1h,051h,051h,051h,051h,051h,051h	; 6836  .@........QQQQQQ
	defb 000h,080h,080h,080h,040h,040h,040h,0c0h,0e1h,0e1h,0e1h,0e1h,0e1h,0e1h,0e1h,0e1h	; 6846  ....@@@.........
	defb 001h,001h,00fh,00fh,00fh,00dh,009h,001h,061h,061h,051h,051h,051h,051h,051h,061h	; 6856  ........aaQQQQQa
	defb 001h,003h,003h,001h,001h,001h,001h,001h,061h,0c1h,0c1h,061h,061h,061h,061h,061h	; 6866  ........a..aaaaa
	defb 001h,001h,001h,001h,000h,000h,000h,000h,061h,061h,061h,061h,0c1h,0c1h,0c1h,0c1h	; 6876  ........aaaa....
	defb 024h,01fh,00ah,01fh,00eh,015h,00eh,01fh,0c1h,0c1h,081h,0c1h,051h,0c1h,0c1h,051h	; 6886  $...........Q..Q
	defb 07fh,0eah,0dfh,01fh,01fh,015h,01fh,03bh,0c1h,0c5h,0c1h,0c1h,0c1h,051h,0c1h,0c1h	; 6896  .......;.....Q..
	defb 031h,031h,071h,071h,000h,000h,000h,000h,0c1h,0c1h,051h,0c1h,0c1h,0c1h,0c1h,0c1h	; 68a6  11qq......Q.....
	defb 080h,000h,000h,000h,000h,000h,000h,000h,0c1h,001h,001h,001h,001h,0c1h,001h,001h	; 68b6  ................
	defb 080h,0c0h,060h,060h,030h,030h,020h,080h,0c1h,0c1h,0c1h,0c1h,051h,0c1h,0c1h,0c1h	; 68c6  ..``00 .....Q...
	defb 080h,080h,0c0h,0c0h,000h,000h,000h,000h,0c1h,0c1h,051h,0c1h,001h,001h,001h,001h	; 68d6  ..........Q.....
	defb 000h,000h,001h,000h,000h,014h,02ch,01ch,001h,001h,041h,001h,071h,071h,071h,071h	; 68e6  ......,...A.qqqq
	defb 00ch,006h,005h,003h,001h,000h,000h,000h,071h,071h,071h,071h,071h,071h,001h,001h	; 68f6  ........qqqqqq..
	defb 000h,000h,000h,000h,000h,000h,000h,000h,001h,001h,001h,071h,071h,001h,001h,051h	; 6906  ...........qq..Q
	defb 0a9h,07eh,03ch,05ah,07eh,024h,024h,018h,041h,041h,074h,071h,074h,071h,074h,071h	; 6916  .~<Z~$$.AAtqtqtq
	defb 03ch,010h,005h,0a0h,081h,03ah,02eh,03ah,0e1h,01eh,01eh,01eh,07eh,0e1h,0e1h,0e1h	; 6926  <....:.:....~...
	defb 07fh,077h,0a3h,042h,0c1h,061h,061h,0e3h,0e1h,071h,071h,071h,071h,071h,071h,071h	; 6936  .w.B.aa..qqqqqqq
	defb 000h,000h,080h,000h,000h,028h,034h,018h,001h,041h,041h,041h,071h,071h,071h,071h	; 6946  .....(4..AAAqqqq
	defb 030h,060h,0e0h,040h,080h,000h,000h,000h,071h,071h,071h,071h,071h,071h,001h,001h	; 6956  0`.@....qqqqqq..
	defb 000h,000h,000h,080h,080h,000h,080h,080h,001h,001h,001h,071h,071h,071h,071h,071h	; 6966  ...........qqqqq
	defb 001h,003h,003h,036h,073h,063h,061h,07bh,0e1h,0e1h,0e1h,0e1h,0e1h,0e1h,0e1h,0e1h	; 6976  ...6sca{........
	defb 07fh,05fh,01fh,013h,013h,007h,003h,007h,0e1h,0e1h,0e1h,0e1h,0e1h,0e1h,0e1h,0e1h	; 6986  ._..............
	defb 007h,006h,00eh,00eh,00dh,00dh,00ch,01ch,0e1h,0e1h,0e1h,0e1h,0e1h,0e1h,0e1h,0e1h	; 6996  ................
	defb 0c0h,0e0h,0e0h,036h,0e7h,0e3h,0c3h,0efh,0e1h,0e1h,0e1h,0e1h,0e1h,0e1h,0e1h,0e1h	; 69a6  ...6............
	defb 0feh,0feh,0fah,0e8h,0e8h,0e0h,0e0h,0f8h,0e1h,0e1h,0e1h,0e1h,0e1h,0e1h,0e1h,0e1h	; 69b6  ................
	defb 070h,030h,038h,038h,018h,018h,018h,01ch,0e1h,0e1h,0e1h,0e1h,0e1h,0e1h,0e1h,0e1h	; 69c6  p088............
	defb 001h,00bh,004h,006h,003h,002h,005h,07fh,0d1h,0d1h,0d1h,0d1h,0d1h,0a1h,0d1h,051h	; 69d6  ...............Q
	defb 041h,05dh,055h,055h,055h,0ffh,07fh,02ah,051h,051h,051h,051h,051h,075h,071h,051h	; 69e6  A]UUU..*QQQQQuqQ
	defb 014h,008h,007h,007h,007h,003h,007h,004h,051h,051h,0d1h,0d1h,0d1h,081h,0d1h,0d1h	; 69f6  ........QQ......
	defb 0c0h,0e8h,090h,0b0h,0e0h,0a0h,050h,0c0h,0d1h,0d1h,0d1h,0d1h,0d1h,0a1h,0d1h,0d1h	; 6a06  ......P.........
	defb 038h,0feh,0ffh,037h,0cfh,000h,001h,0c0h,0d1h,0d1h,0d1h,0d1h,0d1h,09dh,01dh,0d1h	; 6a16  8..7............
	defb 03ch,0fch,0beh,09eh,09eh,00ch,09eh,092h,0d1h,0d1h,0d1h,0d1h,0d1h,081h,0d1h,0d1h	; 6a26  <...............
	defb 001h,087h,06fh,039h,0fdh,03fh,067h,08ch,0c1h,0c1h,0c1h,0c1h,0c9h,0c1h,0c1h,0c1h	; 6a36  ..o9.?g.........
	defb 080h,0e1h,0f6h,09ch,0bfh,0fch,0e6h,031h,0c1h,0c1h,0c1h,0c1h,0c9h,0c1h,0c1h,0c1h	; 6a46  .......1........
	defb 000h,000h,001h,000h,001h,004h,004h,004h,081h,081h,041h,081h,041h,081h,031h,081h	; 6a56  ..........A.A.1.
	defb 004h,004h,004h,004h,00eh,007h,004h,000h,031h,081h,031h,081h,0c1h,071h,081h,081h	; 6a66  ........1.1..q..
	defb 000h,000h,000h,000h,000h,000h,000h,001h,021h,001h,001h,001h,001h,001h,001h,071h	; 6a76  ........!......q
	defb 092h,054h,0c7h,054h,07ch,054h,028h,010h,041h,041h,047h,071h,074h,081h,071h,071h	; 6a86  .T.T|T(.AAGqt.qq
	defb 038h,054h,0aah,092h,0a9h,039h,029h,038h,061h,071h,071h,081h,071h,041h,071h,071h	; 6a96  8T...9)8aqq.qAqq
	defb 068h,048h,088h,084h,084h,084h,084h,08ch,071h,071h,071h,081h,071h,071h,081h,071h	; 6aa6  hH......qqq.qq.q
	defb 008h,02ah,049h,07fh,049h,02ah,008h,008h,051h,051h,051h,051h,051h,051h,061h,061h	; 6ab6  .*I.I*..QQQQQQaa
	defb 01bh,03dh,035h,02dh,035h,018h,008h,008h,0b1h,0b1h,0b1h,0b1h,0b1h,0b1h,061h,061h	; 6ac6  .=5-5.........aa
	defb 008h,008h,008h,008h,008h,008h,008h,008h,061h,061h,061h,061h,061h,061h,061h,061h	; 6ad6  ........aaaaaaaa
	defb 002h,007h,00dh,015h,012h,06fh,0f0h,0f7h,0b1h,0b1h,0b1h,0b1h,0b1h,0b1h,0b1h,0b1h	; 6ae6  .....o..........
	defb 0b7h,087h,03fh,07fh,000h,000h,080h,01fh,0b1h,01bh,08bh,08bh,018h,018h,0b8h,08bh	; 6af6  ..?.............
	defb 007h,0fbh,05ah,06bh,039h,079h,0e9h,0e9h,08bh,0b1h,0b1h,0b1h,0b1h,0d1h,0b1h,0b1h	; 6b06  ..Zk9y..........
	defb 000h,000h,080h,040h,040h,0b8h,07ch,06ch,0b1h,0b1h,0b1h,0b1h,0b1h,0b1h,0b1h,0b1h	; 6b16  ...@@.|l........
	defb 074h,0b4h,0b4h,034h,06ch,07ch,038h,070h,0b1h,0b1h,0b1h,0b1h,0b1h,0b1h,0b1h,0b1h	; 6b26  t..4l|8p........
	defb 080h,0e0h,0e0h,040h,0c0h,0e0h,070h,070h,081h,0b1h,0b1h,0b1h,0b1h,0d1h,0b1h,0b1h	; 6b36  ...@..pp........
	defb 000h,000h,001h,003h,003h,003h,003h,001h,001h,001h,021h,071h,021h,071h,021h,071h	; 6b46  ..........!q!q!q
	defb 001h,000h,000h,000h,000h,000h,000h,000h,071h,071h,071h,071h,051h,051h,051h,001h	; 6b56  ........qqqqQQQ.
	defb 000h,001h,007h,00fh,00eh,00fh,007h,003h,001h,021h,071h,021h,071h,021h,071h,0c1h	; 6b66  .........!q!q!q.
	defb 038h,054h,0abh,038h,0efh,010h,0d7h,07dh,021h,071h,026h,067h,026h,067h,026h,071h	; 6b76  8T.8...}!q&g&g&q
	defb 06dh,055h,0d6h,0abh,06ch,028h,029h,02bh,021h,017h,021h,017h,021h,071h,071h,021h	; 6b86  mU..l()+!.!.!qq!
	defb 028h,0abh,0abh,0bbh,03ch,0bfh,0dfh,0cfh,071h,021h,071h,021h,071h,021h,071h,0c1h	; 6b96  (...<...q!q!q!q.
	defb 000h,000h,000h,080h,080h,080h,080h,000h,001h,071h,031h,071h,021h,071h,021h,071h	; 6ba6  .........q1q!q!q
	defb 000h,000h,000h,000h,000h,040h,080h,080h,071h,071h,051h,051h,051h,071h,071h,021h	; 6bb6  .....@..qqQQQqq!
	defb 000h,080h,0e0h,0f0h,0f0h,0f0h,0e0h,080h,071h,021h,071h,021h,071h,021h,071h,0c1h	; 6bc6  ........q!q!q!q.
	defb 000h,001h,003h,005h,00fh,017h,01fh,02dh,001h,041h,041h,041h,041h,041h,041h,041h	; 6bd6  .......-.AAAAAAA
	defb 039h,059h,068h,048h,0c0h,080h,080h,080h,041h,041h,041h,041h,041h,041h,041h,041h	; 6be6  9YhH....AAAAAAAA
	defb 0c3h,081h,081h,0c3h,0ffh,0ffh,0a5h,024h,041h,041h,041h,041h,041h,041h,041h,081h	; 6bf6  .......$AAAAAAA.
	defb 000h,000h,000h,000h,000h,000h,000h,000h,081h,001h,001h,001h,001h,001h,001h,001h	; 6c06  ................
	defb 000h,080h,0c0h,0a0h,0f0h,0e8h,0f8h,0b4h,001h,041h,041h,041h,041h,041h,041h,041h	; 6c16  .........AAAAAAA
	defb 09ch,09ah,016h,012h,003h,003h,001h,001h,041h,041h,041h,041h,041h,041h,041h,041h	; 6c26  ........AAAAAAAA
	defb 003h,016h,033h,039h,09fh,0c6h,07dh,03dh,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h	; 6c36  ..39..}=........
	defb 08bh,0ffh,07bh,036h,04dh,039h,007h,000h,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h	; 6c46  ..{6M9..........
	defb 036h,063h,077h,0ffh,018h,0e7h,0bdh,042h,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h,0a1h	; 6c56  6cw....B........
	defb 066h,0dbh,0ffh,0ffh,0dah,09bh,03bh,061h,0a1h,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h	; 6c66  f.....;a........
	defb 000h,020h,094h,0b2h,0e2h,07eh,0bch,0b1h,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h	; 6c76  . ...~..........
	defb 0dbh,0ffh,0b6h,0d9h,0deh,06ch,030h,0c0h,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h	; 6c86  .....l0.........
	defb 000h,000h,000h,008h,009h,005h,005h,002h,001h,001h,001h,061h,041h,041h,041h,041h	; 6c96  ...........aAAAA
	defb 001h,000h,001h,002h,004h,004h,008h,008h,041h,001h,041h,041h,041h,041h,061h,041h	; 6ca6  ........A.AAAAaA
	defb 010h,010h,082h,028h,06dh,011h,06dh,0aah,051h,051h,061h,041h,041h,041h,041h,041h	; 6cb6  ...(m.m.QQaAAAAA
	defb 055h,0bah,055h,028h,082h,082h,082h,044h,041h,041h,041h,081h,041h,041h,041h,061h	; 6cc6  U.U(...DAAA.AAAa
	defb 000h,000h,000h,020h,020h,040h,040h,080h,001h,001h,001h,061h,041h,041h,041h,041h	; 6cd6  ...  @@....aAAAA
	defb 000h,000h,000h,080h,040h,040h,020h,020h,001h,001h,001h,041h,041h,041h,061h,041h	; 6ce6  ....@@  ...AAAaA
	defb 080h,080h,0c9h,0ffh,05dh,049h,07fh,02ah,0a1h,0a1h,0a1h,0a1h,0a1h,0a1h,0a1h,0f1h	; 6cf6  ....]I.*........
	defb 000h,014h,01dh,001h,007h,01ch,031h,052h,0f1h,0f1h,0a1h,0a1h,0a1h,0a1h,0a1h,0a1h	; 6d06  ......1R........
	defb 088h,09ch,0b6h,0b5h,06dh,06dh,06bh,06ah,0a1h,0a1h,0a1h,0a1h,0a1h,0a1h,0a1h,0a1h	; 6d16  ....mmkj........
	defb 0dah,0d7h,0bdh,0d8h,018h,070h,0e0h,0a0h,0a1h,0a1h,0a1h,0a1h,0a1h,0a1h,0a1h,0a1h	; 6d26  .....p..........
	defb 01ch,006h,003h,001h,0c3h,07fh,056h,0d4h,0a1h,0a1h,0a1h,0a1h,0a1h,0a1h,0a1h,0a1h	; 6d36  ......V.........
	defb 0b4h,0ach,0dch,0cch,0c6h,062h,033h,055h,0a1h,0a1h,0a1h,0a1h,0a1h,0a1h,0a1h,0a1h	; 6d46  .....b3U........
	defb 000h,000h,000h,000h,000h,000h,006h,00fh,0c1h,0c1h,0c1h,0c1h,001h,081h,0c1h,0c1h	; 6d56  ................
	defb 01bh,017h,016h,016h,01ah,00fh,00bh,0f8h,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h,01ch	; 6d66  ................
	defb 0c3h,018h,0bdh,07eh,03ch,001h,007h,003h,087h,071h,071h,071h,071h,0c1h,0c1h,0c1h	; 6d76  ...~<....qqqq...
	defb 007h,007h,00fh,00dh,000h,000h,000h,000h,0c1h,051h,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h	; 6d86  .........Q......
	defb 09ch,0beh,022h,036h,07fh,055h,03eh,02ah,0c1h,0c1h,01ch,08ch,0c1h,0f1h,061h,0f1h	; 6d96  .."6.U>*......a.
	defb 0ddh,0e3h,0beh,0f7h,02ah,077h,0beh,0c1h,0c1h,0c1h,0c1h,0c1h,01ch,0c1h,0c1h,0c1h	; 6da6  ....*w..........
	defb 070h,00eh,091h,09fh,0f7h,0a3h,0a3h,041h,0c8h,01ch,01ch,0c1h,0c1h,0c1h,0c1h,0c1h	; 6db6  p......A........
	defb 041h,03eh,01ch,063h,000h,000h,000h,000h,0c1h,015h,01ch,0c1h,0c1h,0c1h,0c1h,0c1h	; 6dc6  A>.c............
	defb 080h,080h,080h,080h,000h,000h,070h,078h,0c1h,0c1h,0c1h,0c1h,001h,001h,0c1h,0c1h	; 6dd6  ......px........
	defb 0ech,0f4h,0b4h,0b4h,0ach,078h,0e8h,0d0h,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h	; 6de6  .....x..........
	defb 00fh,05fh,0c0h,020h,0f0h,0d0h,0d0h,0a0h,08ch,01ch,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h	; 6df6  ._. ............
	defb 0d0h,0f0h,0f8h,058h,000h,000h,000h,000h,0c1h,051h,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h	; 6e06  ...X.....Q......
	defb 000h,000h,000h,000h,031h,07fh,0ffh,0ffh,001h,001h,0e1h,0e1h,0e1h,0e1h,0e1h,0e1h	; 6e16  ....1...........
	defb 0ffh,0ffh,0efh,0eeh,04ch,044h,044h,000h,0e1h,0e1h,0e1h,0e1h,0e1h,0e1h,0e1h,001h	; 6e26  ....LDD.........
	defb 000h,000h,000h,000h,000h,000h,000h,000h,001h,001h,001h,001h,001h,001h,001h,001h	; 6e36  ................
	defb 03ch,07eh,0ffh,0ffh,0beh,09ch,0c9h,0ffh,0e1h,0e1h,0e1h,0e1h,0e1h,0e1h,0e1h,0e1h	; 6e46  <~..............
	defb 0d5h,080h,0c1h,0d5h,0ffh,0ffh,0ffh,0feh,0e1h,0e1h,0e1h,0e1h,0e1h,0e1h,0e1h,0e1h	; 6e56  ................
	defb 0ffh,07fh,07fh,03fh,01fh,007h,000h,000h,0e1h,0e1h,0e1h,0e1h,0e1h,0e1h,0e1h,001h	; 6e66  ...?............
	defb 000h,000h,000h,000h,084h,0ceh,0feh,0ffh,001h,001h,001h,0e1h,0e1h,0e1h,0e1h,0e1h	; 6e76  ................
	defb 0ffh,0ffh,0ffh,0bbh,0bbh,011h,011h,001h,0e1h,0e1h,0e1h,0e1h,0e1h,0e1h,0e1h,0e1h	; 6e86  ................
	defb 060h,0f0h,0f8h,0f8h,0fch,08ch,004h,004h,0e1h,0e1h,0e1h,0e1h,0e1h,0e1h,0e1h,0e1h	; 6e96  `...............
	defb 01ch,032h,03eh,079h,07fh,079h,07fh,079h,091h,0a1h,091h,0a1h,091h,0a1h,091h,0a1h	; 6ea6  .2>y.y.y........
	defb 03eh,032h,03eh,014h,01ch,014h,01ch,01eh,091h,0a1h,091h,0a1h,091h,0a1h,091h,061h	; 6eb6  >2>............a
	defb 039h,03fh,039h,03fh,039h,01eh,000h,000h,061h,061h,061h,061h,061h,061h,001h,001h	; 6ec6  9?9?9...aaaaaa..
	defb 000h,000h,000h,000h,000h,000h,000h,000h,001h,001h,001h,001h,001h,001h,001h,001h	; 6ed6  ................
	defb 0fdh,0fdh,0fch,0feh,0feh,0feh,0fah,0e2h,016h,016h,016h,016h,016h,016h,016h,016h	; 6ee6  ................
	defb 0c3h,081h,081h,021h,041h,040h,041h,022h,016h,016h,016h,016h,016h,016h,016h,016h	; 6ef6  ...!A@A"........
	defb 000h,004h,008h,00ah,011h,0e0h,0dch,0a2h,066h,016h,016h,016h,016h,016h,016h,016h	; 6f06  ........f.......
	defb 080h,0a2h,0dch,0c1h,02ah,0c1h,0aah,055h,016h,016h,016h,016h,0d1h,016h,016h,0e1h	; 6f16  ....*..U........
	defb 0efh,0efh,0eeh,0eeh,044h,000h,0c6h,06ch,016h,016h,016h,016h,016h,0a6h,036h,036h	; 6f26  ....D..l......66
	defb 011h,001h,055h,07dh,055h,082h,045h,038h,016h,016h,016h,016h,016h,016h,016h,016h	; 6f36  ..U}U.E8........
	defb 010h,010h,011h,0aah,002h,093h,045h,038h,016h,016h,016h,016h,016h,016h,016h,016h	; 6f46  ......E8........
	defb 07ch,0feh,0feh,0ffh,0ffh,0ffh,0feh,0feh,016h,016h,016h,016h,01dh,016h,016h,01eh	; 6f56  |...............
	defb 07fh,07fh,07fh,0ffh,0ffh,0ffh,0bfh,08fh,016h,016h,016h,016h,016h,016h,016h,016h	; 6f66  ................
	defb 007h,013h,009h,005h,004h,004h,024h,0aah,016h,016h,016h,016h,016h,016h,016h,016h	; 6f76  ......$.........
	defb 040h,044h,005h,049h,0a3h,057h,0afh,0f7h,016h,016h,016h,016h,016h,016h,016h,016h	; 6f86  @D.I.W..........
	defb 003h,08bh,073h,007h,0a8h,007h,0abh,054h,016h,016h,016h,016h,0d1h,016h,016h,0e1h	; 6f96  ..s....T........
	defb 003h,005h,001h,003h,003h,005h,005h,00bh,0a1h,0a1h,051h,071h,051h,071h,051h,071h	; 6fa6  ..........QqQqQq
	defb 00bh,015h,015h,02bh,02bh,055h,055h,0aah,051h,071h,051h,071h,051h,071h,051h,071h	; 6fb6  ...++UU.QqQqQqQq
	defb 0aah,0aah,0aah,0abh,0a0h,0a0h,0a0h,0a2h,051h,071h,051h,071h,051h,071h,051h,071h	; 6fc6  ........QqQqQqQq
	defb 0a1h,080h,080h,080h,080h,080h,080h,080h,051h,071h,051h,071h,051h,071h,051h,071h	; 6fd6  ........QqQqQqQq
	defb 000h,000h,000h,000h,000h,000h,000h,000h,001h,001h,001h,001h,001h,001h,071h,071h	; 6fe6  ..............qq
	defb 000h,000h,002h,004h,004h,004h,004h,085h,071h,071h,0a1h,0a1h,0a1h,0a1h,0a1h,071h	; 6ff6  ........qq.....q
	defb 087h,0cbh,0e9h,030h,02ah,00ah,014h,01bh,071h,071h,071h,0a7h,071h,0a1h,071h,071h	; 7006  ...0*...qqq.q.qq
	defb 02ch,0c0h,05ah,057h,05ch,05ch,05ch,0aah,071h,0a7h,071h,071h,071h,071h,0a1h,0a1h	; 7016  ,.ZW\\\.q.qqqq..
	defb 000h,000h,000h,000h,000h,000h,000h,000h,001h,001h,001h,001h,001h,001h,071h,071h	; 7026  ..............qq
	defb 000h,000h,040h,020h,020h,020h,020h,0a1h,071h,071h,0a1h,0a1h,0a1h,0a1h,0a1h,071h	; 7036  ..@    .qq.....q
	defb 0e1h,0d3h,097h,00ch,054h,050h,028h,0d8h,071h,071h,071h,0a7h,071h,0a1h,071h,071h	; 7046  ....TP(.qqq.q.qq
	defb 034h,0fch,05ah,0eah,03ah,03ah,03ah,055h,071h,07ah,071h,071h,071h,071h,0a1h,0a1h	; 7056  4.Z.:::Uqzqqqq..
	defb 0c0h,0a0h,080h,0c0h,0c0h,0a0h,0a0h,0d0h,0a1h,0a1h,051h,071h,051h,071h,051h,071h	; 7066  ..........QqQqQq
	defb 0d0h,0a8h,0a8h,0d4h,0d4h,0aah,0aah,055h,051h,071h,051h,071h,051h,071h,051h,071h	; 7076  .......UQqQqQqQq
	defb 055h,055h,055h,055h,005h,005h,005h,045h,051h,071h,051h,071h,051h,071h,051h,071h	; 7086  UUUU...EQqQqQqQq
	defb 085h,001h,001h,001h,001h,001h,001h,001h,051h,071h,051h,071h,051h,071h,051h,071h	; 7096  ........QqQqQqQq
	defb 001h,000h,005h,003h,002h,002h,002h,002h,061h,001h,061h,0c1h,061h,0c1h,061h,0c1h	; 70a6  ........a.a.a.a.
	defb 010h,02ah,056h,0aeh,05fh,037h,06bh,051h,061h,0c1h,071h,071h,071h,071h,071h,071h	; 70b6  .*V._7kQa.qqqqqq
	defb 0e1h,0c0h,0c1h,0c3h,0c7h,0f2h,0cbh,0a2h,071h,071h,071h,071h,071h,071h,071h,071h	; 70c6  ........qqqqqqqq
	defb 094h,040h,018h,038h,01dh,03eh,06ah,0dbh,071h,071h,071h,071h,071h,071h,071h,071h	; 70d6  .@.8.>j.qqqqqqqq
	defb 045h,0aah,045h,083h,0bah,092h,0feh,0aah,061h,0c1h,06ch,0c7h,071h,071h,071h,071h	; 70e6  E.E.....a.l.qqqq
	defb 082h,082h,0aah,07ch,0bah,045h,0bbh,06ch,071h,071h,071h,071h,071h,071h,071h,067h	; 70f6  ...|.E.lqqqqqqqg
	defb 06dh,0efh,0b8h,0d3h,074h,0d1h,082h,004h,071h,071h,071h,071h,071h,071h,071h,071h	; 7106  m...t...qqqqqqqq
	defb 001h,000h,000h,000h,000h,000h,000h,000h,071h,071h,071h,001h,001h,001h,001h,001h	; 7116  ........qqq.....
	defb 000h,000h,040h,080h,080h,080h,080h,090h,001h,061h,061h,061h,0c1h,061h,0c1h,061h	; 7126  ..@......aaa.a.a
	defb 024h,0cah,0f4h,0d9h,0f6h,09fh,087h,08dh,021h,071h,071h,071h,071h,071h,071h,071h	; 7136  $.......!qqqqqqq
	defb 09ah,034h,078h,0e0h,0c0h,040h,040h,0a0h,071h,071h,071h,071h,071h,071h,071h,071h	; 7146  .4x..@@.qqqqqqqq
	defb 030h,050h,068h,03ah,01ch,03ch,06ah,0dbh,071h,071h,071h,071h,071h,071h,071h,071h	; 7156  0Ph:.<j.qqqqqqqq
	defb 004h,015h,004h,00ah,004h,015h,004h,00ah,0a1h,091h,0a1h,0a1h,0a1h,091h,0a1h,0a1h	; 7166  ................
	defb 004h,004h,004h,00eh,00eh,00eh,004h,004h,0a1h,061h,051h,051h,051h,051h,051h,061h	; 7176  .........aQQQQQa
	defb 000h,000h,000h,000h,000h,000h,000h,000h,001h,001h,001h,001h,001h,001h,001h,001h	; 7186  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,001h,001h,001h,001h,001h,001h,001h,001h	; 7196  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,001h,0a1h,001h,0a1h,001h,041h,041h,041h	; 71a6  .............AAA
	defb 001h,003h,0c3h,0f7h,0feh,0feh,0b4h,0dfh,041h,041h,041h,041h,041h,041h,041h,041h	; 71b6  ........AAAAAAAA
	defb 0bdh,0f4h,0d8h,088h,088h,080h,001h,001h,041h,041h,041h,041h,041h,041h,041h,041h	; 71c6  ........AAAAAAAA
	defb 001h,002h,002h,003h,004h,006h,00fh,009h,041h,041h,041h,041h,041h,041h,041h,041h	; 71d6  ........AAAAAAAA
	defb 000h,000h,018h,042h,081h,081h,024h,081h,001h,001h,041h,041h,041h,041h,081h,041h	; 71e6  ...B..$...AAAA.A
	defb 081h,0c3h,0c3h,0e7h,0a7h,0adh,0deh,0b7h,041h,041h,041h,041h,041h,041h,041h,041h	; 71f6  ........AAAAAAAA
	defb 0bdh,0b4h,09ch,0d4h,0ach,0ech,074h,0b2h,041h,041h,041h,041h,041h,041h,041h,041h	; 7206  ......t.AAAAAAAA
	defb 04ah,0aeh,0bah,0a7h,069h,0cch,0a2h,02ah,041h,041h,041h,041h,041h,041h,041h,041h	; 7216  J...i..*AAAAAAAA
	defb 000h,000h,000h,000h,000h,000h,000h,000h,001h,001h,001h,001h,001h,001h,041h,041h	; 7226  ..............AA
	defb 000h,080h,080h,033h,00dh,016h,05ah,096h,041h,041h,041h,014h,014h,014h,014h,014h	; 7236  ...3..Z.AAA.....
	defb 0e5h,0b2h,0d2h,0dah,0cch,08ch,08ch,004h,041h,041h,041h,041h,041h,041h,041h,041h	; 7246  ........AAAAAAAA
	defb 004h,004h,004h,000h,000h,080h,080h,040h,041h,041h,041h,001h,041h,041h,041h,041h	; 7256  .......@AAA.AAAA
	defb 000h,000h,000h,000h,000h,000h,000h,000h,001h,061h,061h,061h,061h,061h,061h,061h	; 7266  .........aaaaaaa
	defb 000h,000h,000h,000h,0ffh,0ffh,054h,0a8h,071h,071h,071h,071h,0efh,075h,051h,051h	; 7276  ......T.qqqq.uQQ
	defb 050h,0a0h,0e0h,0a0h,0a0h,0e0h,0a0h,050h,051h,051h,051h,079h,046h,051h,051h,051h	; 7286  P......PQQQyFQQQ
	defb 0a8h,054h,0ffh,0ffh,000h,000h,000h,000h,051h,051h,075h,0efh,071h,071h,071h,071h	; 7296  .T......QQu.qqqq
	defb 01fh,038h,03fh,01fh,007h,006h,01eh,036h,0e1h,0e1h,0e1h,0e1h,0e1h,041h,041h,041h	; 72a6  .8?....6.....AAA
	defb 06fh,05fh,0ffh,0fbh,0e0h,0fbh,0ddh,092h,041h,041h,041h,041h,0e4h,041h,041h,014h	; 72b6  o_......AAAA.AA.
	defb 082h,029h,07dh,027h,007h,002h,07bh,0f8h,014h,041h,041h,094h,064h,014h,041h,014h	; 72c6  .)}'..{..AA.d.A.
	defb 03fh,0c8h,0c5h,0e0h,01fh,01fh,03bh,03bh,041h,014h,014h,0e4h,041h,051h,051h,0d1h	; 72d6  ?.....;;A...AQQ.
	defb 000h,0ffh,07eh,0ffh,081h,03ch,042h,026h,001h,014h,04eh,041h,014h,041h,0f4h,014h	; 72e6  ..~..<B&..NA.A..
	defb 07eh,024h,0c3h,024h,042h,042h,0dbh,018h,040h,0e1h,018h,0e1h,014h,014h,041h,014h	; 72f6  ~$.$BB..@.....A.
	defb 081h,018h,05ah,0ffh,0ffh,0ffh,0bdh,0e7h,014h,014h,041h,096h,064h,041h,041h,041h	; 7306  ..Z.......A.dAAA
	defb 0c3h,0c3h,081h,081h,081h,081h,081h,081h,041h,041h,041h,041h,041h,051h,051h,0d1h	; 7316  ........AAAAAQQ.
	defb 0f8h,01ch,0fch,0f8h,0e0h,060h,078h,06ch,0e1h,0e1h,0e1h,0e1h,0e1h,041h,041h,041h	; 7326  .....`xl.....AAA
	defb 0f6h,0fah,0ffh,0fbh,0ddh,0ddh,0ddh,0dbh,041h,041h,041h,041h,041h,041h,041h,041h	; 7336  ........AAAAAAAA
	defb 0dfh,0b7h,07ah,0dah,0beh,07ch,0b8h,0c0h,041h,041h,041h,041h,041h,041h,041h,041h	; 7346  ..z..|..AAAAAAAA
	defb 0fch,0ech,05ch,0f8h,0f8h,0f8h,0fch,0dch,041h,041h,041h,041h,041h,051h,051h,0d1h	; 7356  ..\.....AAAAAQQ.
	defb 0fdh,000h,000h,000h,000h,0ffh,003h,00eh,001h,0a1h,0a1h,0a1h,0a1h,016h,061h,0a1h	; 7366  ..............a.
	defb 01ch,03dh,065h,053h,0f1h,0edh,0ebh,09eh,0a1h,0a1h,0a1h,0a1h,0a1h,0a1h,0a1h,0a1h	; 7376  .=eS............
	defb 0fch,0dch,05ch,05ch,06ch,07fh,03fh,03eh,0a1h,0a1h,0a1h,0a1h,0a1h,0a1h,0a1h,0a1h	; 7386  ..\\l.?>........
	defb 03fh,02ah,015h,000h,000h,000h,000h,000h,0a1h,0a1h,0a1h,0a1h,0a1h,0a1h,0a1h,0a1h	; 7396  ?*..............
	defb 000h,000h,000h,000h,000h,001h,001h,001h,0a1h,0a1h,0a1h,0a1h,0a1h,0a1h,0a1h,061h	; 73a6  ...............a
	defb 002h,005h,002h,005h,00fh,001h,001h,021h,041h,041h,041h,041h,061h,0a6h,0a6h,046h	; 73b6  .......!AAAAa..F
	defb 081h,093h,085h,091h,082h,022h,091h,0c0h,046h,046h,046h,046h,046h,046h,016h,016h	; 73c6  ....."..FFFFFF..
	defb 0d8h,0c7h,0d8h,0c7h,080h,080h,07fh,0ffh,016h,016h,016h,016h,016h,016h,06ah,06ah	; 73d6  ..............jj
	defb 0efh,04dh,0cdh,036h,076h,05bh,067h,07fh,06ah,06ah,06ah,0a6h,0a6h,0a1h,0a1h,0a1h	; 73e6  .M.6v[g.jjj.....
	defb 0fah,0fah,0feh,0feh,0aah,057h,057h,0ffh,0a1h,0a1h,0a1h,061h,0a1h,0a1h,0a1h,061h	; 73f6  .....WW....a...a
	defb 0a5h,0bdh,0e7h,000h,03ch,066h,018h,0c3h,041h,041h,04ah,04ah,01ah,01ah,081h,0a1h	; 7406  ....<f..AAJJ....
	defb 0ffh,0a5h,07eh,05ah,081h,0c3h,07eh,052h,0a1h,0a1h,01ah,01ah,04ah,04ah,046h,046h	; 7416  ..~Z..~R....JJFF
	defb 05ah,091h,00ch,008h,0c7h,0b1h,0eeh,0efh,046h,016h,016h,016h,061h,061h,061h,061h	; 7426  Z.......F...aaaa
	defb 060h,000h,048h,04ch,021h,003h,007h,00fh,016h,016h,016h,016h,061h,0a1h,0a1h,0a1h	; 7436  `.HL!.......a...
	defb 01fh,03eh,07dh,0fah,0d5h,06ah,034h,018h,0a1h,0a1h,0a1h,0a6h,0a1h,0a1h,0a1h,0a1h	; 7446  .>}..j4.........
	defb 040h,0a0h,040h,0a0h,0f0h,07fh,080h,084h,041h,041h,041h,041h,061h,06ah,0a6h,046h	; 7456  @.@.....AAAAaj.F
	defb 081h,0c9h,0a1h,089h,0beh,0bbh,081h,003h,046h,046h,046h,046h,064h,064h,046h,016h	; 7466  ........FFFFddF.
	defb 01bh,0e3h,01bh,0e1h,0fch,0f8h,0fbh,003h,016h,016h,016h,016h,06ah,06ah,06ah,0a6h	; 7476  ............jjj.
	defb 0f8h,0f1h,03dh,07ah,0f4h,0ech,0dah,0b6h,06ah,06ah,0a1h,0a1h,0a1h,0a1h,0a1h,0a1h	; 7486  ..=z....jj......
	defb 06fh,0afh,05fh,080h,055h,0eah,0eah,0ffh,0a1h,0a1h,0a1h,0a6h,0a1h,0a1h,0a1h,061h	; 7496  o._.U..........a
	defb 07dh,000h,000h,000h,000h,000h,0c0h,070h,001h,0a1h,0a1h,0a1h,0a1h,0a1h,061h,0a1h	; 74a6  }......p......a.
	defb 0d8h,0e4h,0fah,0fah,0bdh,0ddh,0f7h,07fh,0a1h,0a1h,0a1h,0a1h,0a1h,0a1h,0a1h,0a1h	; 74b6  ................
	defb 07fh,07ah,07ah,0f4h,0cch,0f8h,078h,0b0h,0a1h,0a1h,0a1h,0a1h,0a1h,0a1h,0a1h,0a1h	; 74c6  .zz...x.........
	defb 0b0h,0b0h,060h,000h,000h,000h,000h,000h,0a1h,0a1h,0a1h,061h,0a1h,0a1h,001h,001h	; 74d6  ..`........a....
	defb 000h,000h,000h,000h,000h,080h,080h,080h,0a1h,0a1h,0a1h,0a1h,0a1h,0a1h,0a1h,061h	; 74e6  ...............a
	defb 080h,040h,020h,020h,010h,010h,010h,01eh,071h,071h,071h,071h,071h,071h,071h,071h	; 74f6  .@  ....qqqqqqqq
	defb 001h,001h,002h,004h,004h,008h,088h,0c8h,071h,041h,041h,041h,041h,041h,041h,041h	; 7506  ........qAAAAAAA
	defb 0f8h,0b8h,099h,0b8h,0b4h,093h,050h,020h,041h,041h,041h,041h,041h,041h,041h,041h	; 7516  ......P AAAAAAAA
	defb 012h,00eh,010h,028h,038h,054h,054h,092h,041h,041h,041h,041h,041h,041h,041h,041h	; 7526  ...(8TT.AAAAAAAA
	defb 000h,000h,000h,000h,000h,000h,000h,07ch,001h,001h,001h,001h,001h,001h,001h,041h	; 7536  .......|.......A
	defb 0feh,0abh,0aah,06ch,06ch,028h,028h,038h,047h,041h,041h,041h,041h,041h,041h,041h	; 7546  ...ll((8GAAAAAAA
	defb 010h,010h,012h,010h,010h,039h,0aah,055h,041h,041h,041h,041h,041h,048h,081h,018h	; 7556  .....9.UAAAAAH..
	defb 082h,082h,044h,000h,000h,000h,000h,000h,061h,061h,081h,061h,061h,001h,001h,001h	; 7566  ..D.....aa.aa...
	defb 002h,004h,008h,008h,010h,010h,010h,0f0h,071h,071h,071h,071h,071h,071h,071h,071h	; 7576  ........qqqqqqqq
	defb 000h,080h,080h,040h,040h,020h,020h,020h,071h,041h,041h,041h,041h,041h,041h,041h	; 7586  ...@@   qAAAAAAA
	defb 03ch,03eh,033h,039h,04ah,084h,008h,090h,041h,041h,041h,041h,041h,041h,041h,041h	; 7596  <>39J...AAAAAAAA
	defb 0e8h,008h,008h,014h,01ch,02ah,02ah,049h,041h,041h,041h,041h,041h,041h,041h,041h	; 75a6  .....**IAAAAAAAA
	defb 001h,000h,000h,018h,028h,064h,0e0h,0c0h,0d1h,0f1h,001h,0c1h,0d1h,0c1h,0c1h,0c1h	; 75b6  ....(d..........
	defb 0c0h,0c1h,0c3h,0c3h,0a0h,0e3h,0fbh,07fh,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h,0cdh,0cdh	; 75c6  ................
	defb 05dh,037h,019h,001h,028h,07ch,0feh,0cbh,0c1h,0c1h,0c1h,0c1h,0d1h,0c1h,0c1h,0c1h	; 75d6  ]7..(|..........
	defb 0c7h,0c2h,061h,030h,018h,00ch,004h,002h,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h,0d1h,0c1h	; 75e6  ..a0............
	defb 022h,070h,0d8h,08ch,08ch,00fh,007h,003h,0d1h,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h,0d1h	; 75f6  "p..............
	defb 0c0h,070h,018h,018h,018h,030h,060h,0e0h,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h	; 7606  .p...0`.........
	defb 0c0h,040h,0c0h,000h,0f0h,0d8h,0f4h,0fch,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h	; 7616  .@..............
	defb 0fah,03fh,0dfh,0efh,0b5h,0fdh,05dh,02fh,0c1h,0cdh,0cdh,0cdh,0c1h,0c1h,0c1h,0c1h	; 7626  .?....]/........
	defb 0ffh,0fbh,0afh,07dh,054h,00eh,01fh,03bh,0c1h,0c1h,0c1h,0cdh,0d1h,0c1h,0c1h,0c1h	; 7636  ...}T..;........
	defb 035h,02bh,071h,060h,0e0h,0c0h,080h,000h,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h,001h	; 7646  5+q`............
	defb 001h,007h,01ch,038h,070h,073h,0efh,0dfh,0d1h,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h	; 7656  ...8ps..........
	defb 0bfh,07fh,07fh,0ffh,0ffh,0ffh,0ffh,0ffh,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h	; 7666  ................
	defb 07fh,099h,066h,099h,066h,066h,018h,0ffh,0c1h,0c1h,0c1h,0c1h,0a1h,0a1h,0c1h,0c1h	; 7676  ..f.ff..........
	defb 0ffh,0f7h,077h,0f7h,0f5h,0d3h,0f3h,0b2h,0c1h,0cdh,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h	; 7686  ..w.............
	defb 0e1h,041h,080h,000h,006h,003h,001h,000h,0c1h,0c1h,0d1h,0c1h,0c1h,0c1h,0c1h,0c1h	; 7696  .A..............
	defb 0c0h,000h,000h,000h,000h,0f0h,0fch,0feh,0c1h,0c1h,0c1h,0f1h,0c1h,0c1h,0c1h,0c1h	; 76a6  ................
	defb 0ffh,0ffh,0ffh,0feh,0feh,0feh,0feh,0fdh,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h	; 76b6  ................
	defb 0fdh,0fbh,0f6h,07dh,0b2h,0aeh,0aeh,0bch,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h	; 76c6  ...}............
	defb 0fdh,0bdh,09bh,083h,0c6h,0cfh,0fdh,001h,0c1h,0cdh,0c1h,0c1h,0c1h,0c1h,0c1h,0dch	; 76d6  ................
	defb 0fah,054h,0f8h,050h,003h,08fh,0fch,028h,0c1h,0c1h,0c1h,0d1h,0c1h,0c1h,0c1h,0d1h	; 76e6  .T.P...(........
	defb 002h,00ch,018h,030h,030h,030h,038h,014h,0d1h,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h	; 76f6  ...0008.........
	defb 01ah,00eh,08fh,08dh,08fh,08dh,09fh,0bah,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h	; 7706  ................
	defb 07eh,06ch,0f8h,0c0h,0b8h,07ch,0ech,0beh,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h	; 7716  ~l...|..........
	defb 0e6h,0d3h,053h,0b9h,0bdh,02ch,016h,00eh,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h	; 7726  ..S..,..........
	defb 007h,007h,007h,005h,0ceh,0fah,07ch,028h,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h,0d1h	; 7736  ......|(........

; ======================================================================
; CODIGO 0x7746..0x7754  (14 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== LO QUE PASA EN UNA CASILLA =====
; ----------------------------------------------------------------------
que_pasa_aqui:
	ld hl,07754h		;7746
	ld d,000h		;7749
	sla a		;774b   ; dos bytes cada una
	ld e,a			;774d
	add hl,de			;774e
	ld e,(hl)			;774f
	inc hl			;7750
	ld d,(hl)			;7751
	ex de,hl			;7752
	jp (hl)			;7753   ; y a ella

; ----------------------------------------------------------------------
; DATOS que_hace_cada_casilla: Dieciseis rutinas
;   0x7754..0x7774  (32 bytes)
DATA_que_hace_cada_casilla:
	defb 0dch,077h,074h,077h,086h,077h,098h,077h,09dh,077h,0afh,077h,0c1h,077h,0dch,077h	; 7754  .wtw.w.w.w.w.w.w
	defb 0ddh,077h,0e7h,077h,0f1h,077h,0fdh,077h,009h,078h,013h,078h,01eh,078h,030h,078h	; 7764  .w.w.w.w.x.x.x0x

; ======================================================================
; CODIGO 0x7774..0x77e4  (112 bytes)
; ======================================================================


escalera_arriba:
	ld hl,08f43h		;7774   ; "うえに あがる"
	call letrero_en_el_dibujo		;7777   ; centrado, dentro de la vista
	ld hl,08f4eh		;777a   ; "かいだんが ある!"
	call letrero_en_el_dibujo		;777d   ; centrado, dentro de la vista
	ld a,001h		;7780
	ld (0e801h),a		;7782   ; 1, aqui se puede subir
	ret			;7785
escalera_abajo:
	ld hl,08f5bh		;7786   ; "したに おりる"
	call letrero_en_el_dibujo		;7789   ; centrado, dentro de la vista
	ld hl,08f65h		;778c   ; "かいだんが ある!"
	call letrero_en_el_dibujo		;778f   ; centrado, dentro de la vista
	ld a,001h		;7792
	ld (0e802h),a		;7794   ; 1, aqui se puede bajar
	ret			;7797
muro_falso:		; se pasa como si nada
	xor a			;7798   ; a cero
	ld (0e834h),a		;7799   ; lo que tiene delante: 0 nada, 1 puerta secreta, 2 muro, 3 puerta
	ret			;779c
agujero_en_el_techo:
	ld hl,08f72h		;779d   ; "てんじょうに"
	call letrero_en_el_dibujo		;77a0   ; centrado, dentro de la vista
	ld hl,08f7ch		;77a3   ; "ぬけあなが ある!"
	call letrero_en_el_dibujo		;77a6   ; centrado, dentro de la vista
	ld a,001h		;77a9
	ld (0e801h),a		;77ab   ; 1, aqui se puede subir
	ret			;77ae
agujero_en_el_suelo:
	ld hl,08f88h		;77af   ; "じめんに"
	call letrero_en_el_dibujo		;77b2   ; centrado, dentro de la vista
	ld hl,08f90h		;77b5   ; "ぬけあなが ある!"
	call letrero_en_el_dibujo		;77b8   ; centrado, dentro de la vista
	ld a,001h		;77bb
	ld (0e802h),a		;77bd   ; 1, aqui se puede bajar
	ret			;77c0
agujeros_en_los_dos:
	ld hl,08f9ch		;77c1   ; "てんじょうと"
	call letrero_en_el_dibujo		;77c4   ; centrado, dentro de la vista
	ld hl,08fa6h		;77c7   ; "じめんに"
	call letrero_en_el_dibujo		;77ca   ; centrado, dentro de la vista
	ld hl,08faeh		;77cd   ; "ぬけあなが ある!"
	call letrero_en_el_dibujo		;77d0   ; centrado, dentro de la vista
	ld a,001h		;77d3
	ld (0e801h),a		;77d5   ; 1, aqui se puede subir
	ld (0e802h),a		;77d8   ; 1, aqui se puede bajar
	ret			;77db
nada:
	ret			;77dc
color_negro:
	ld hl,077e4h		;77dd
	ld a,000h		;77e0
	jr $+65		;77e2

; ----------------------------------------------------------------------
; DATOS mensaje_77e4: "くろ"
;   0x77e4..0x77e7  (3 bytes)
DATA_mensaje_77e4:
	defb 0b8h,0dbh,000h	; 77e4

; ======================================================================
; CODIGO 0x77e7..0x77ee  (7 bytes)
; ======================================================================


color_rojo:
	ld hl,077eeh		;77e7
	ld a,090h		;77ea
	jr $+55		;77ec

; ----------------------------------------------------------------------
; DATOS mensaje_77ee: "あか"
;   0x77ee..0x77f1  (3 bytes)
DATA_mensaje_77ee:
	defb 0b1h,0b6h,000h	; 77ee

; ======================================================================
; CODIGO 0x77f1..0x77f8  (7 bytes)
; ======================================================================


color_morado:
	ld hl,077f8h		;77f1
	ld a,0d0h		;77f4
	jr $+45		;77f6

; ----------------------------------------------------------------------
; DATOS mensaje_77f8: "むらさき"
;   0x77f8..0x77fd  (5 bytes)
DATA_mensaje_77f8:
	defb 0d1h,0d7h,0bbh,0b7h,000h	; 77f8

; ======================================================================
; CODIGO 0x77fd..0x7804  (7 bytes)
; ======================================================================


color_verde:
	ld hl,07804h		;77fd
	ld a,020h		;7800
	jr $+33		;7802

; ----------------------------------------------------------------------
; DATOS mensaje_7804: "みどり"
;   0x7804..0x7809  (5 bytes)
DATA_mensaje_7804:
	defb 0d0h,0c4h,0deh,0d8h,000h	; 7804

; ======================================================================
; CODIGO 0x7809..0x7810  (7 bytes)
; ======================================================================


color_azul:
	ld hl,07810h		;7809
	ld a,070h		;780c
	jr $+21		;780e

; ----------------------------------------------------------------------
; DATOS mensaje_7810: "あお"
;   0x7810..0x7813  (3 bytes)
DATA_mensaje_7810:
	defb 0b1h,0b5h,000h	; 7810

; ======================================================================
; CODIGO 0x7813..0x781a  (7 bytes)
; ======================================================================


color_amarillo:
	ld hl,0781ah		;7813
	ld a,0a0h		;7816
	jr $+11		;7818

; ----------------------------------------------------------------------
; DATOS mensaje_781a: "きいろ"
;   0x781a..0x781e  (4 bytes)
DATA_mensaje_781a:
	defb 0b7h,0b2h,0dbh,000h	; 781a

; ======================================================================
; CODIGO 0x781e..0x782d  (15 bytes)
; ======================================================================


color_blanco:
	ld hl,0782dh		;781e
	ld a,0f0h		;7821
pone_el_color:		; el color que llevan
	ld (0e83ch),hl		;7823   ; el nombre del color
	ld (0e839h),a		;7826   ; el color que llevan encima
	ld (0e83ah),a		;7829   ; el color de los muros de lado, en el laberinto
	ret			;782c

; ----------------------------------------------------------------------
; DATOS mensaje_782d: "しろ"
;   0x782d..0x7830  (3 bytes)
DATA_mensaje_782d:
	defb 0bch,0dbh,000h	; 782d

; ======================================================================
; CODIGO 0x7830..0x785c  (44 bytes)
; ======================================================================


mira_los_letreros:
	ld hl,0785dh		;7830
compara_el_sitio:		; X, Y y hacia donde mira
	ld a,(0e82dh)		;7833   ; la X
	cp (hl)			;7836
	jr nz,compara_el_sitio_p2		;7837
	ld a,(0e82eh)		;7839   ; la Y
	inc hl			;783c
	cp (hl)			;783d
	jr nz,compara_el_sitio_p3		;783e
	ld a,(0e830h)		;7840   ; y hacia donde mira
	inc hl			;7843
	ld e,(hl)			;7844
	inc e			;7845
	jr z,compara_el_sitio_p1		;7846
	cp (hl)			;7848
	jr nz,compara_el_sitio_p4		;7849
compara_el_sitio_p1:
	inc hl			;784b
	ld e,(hl)			;784c
	inc hl			;784d
	ld d,(hl)			;784e   ; la rutina de ese sitio
	ex de,hl			;784f
	jp (hl)			;7850
compara_el_sitio_p2:
	inc hl			;7851
compara_el_sitio_p3:
	inc hl			;7852
compara_el_sitio_p4:
	inc hl			;7853
	inc hl			;7854
	inc hl			;7855
	ld a,(hl)			;7856
	cp 0ffh		;7857
	ret z			;7859
	jr compara_el_sitio		;785a   ; X, Y y hacia donde mira

; ----------------------------------------------------------------------
; DATOS ret_suelto: Un RET al que no llega nadie
;   0x785c..0x785d  (1 bytes)
DATA_ret_suelto:
	defb 0c9h	; 785c

; ----------------------------------------------------------------------
; DATOS sitios_con_letrero: Ciento una: X, Y, hacia donde se mira y que
;   rutina. FFh, se acabo
;   0x785d..0x7a57  (506 bytes)
DATA_sitios_con_letrero:
	defb 00bh,000h,002h,018h,08bh,00ah,000h,002h,018h,08bh,00bh,000h,001h,01fh,08bh,00ah	; 785d  ................
	defb 000h,001h,01fh,08bh,00bh,000h,003h,026h,08bh,00ah,000h,003h,026h,08bh,003h,000h	; 786d  .......&....&...
	defb 001h,02dh,08bh,00eh,000h,001h,03bh,08bh,00eh,00fh,001h,03bh,08bh,00eh,000h,003h	; 787d  .-....;....;....
	defb 042h,08bh,00eh,00fh,003h,042h,08bh,00dh,004h,002h,034h,08bh,00eh,004h,002h,034h	; 788d  B....B....4....4
	defb 08bh,00eh,000h,000h,049h,08bh,00eh,00fh,000h,049h,08bh,002h,000h,003h,049h,08bh	; 789d  ....I....I....I.
	defb 002h,00fh,003h,049h,08bh,00eh,000h,002h,050h,08bh,00eh,00fh,002h,050h,08bh,002h	; 78ad  ...I....P....P..
	defb 000h,001h,050h,08bh,002h,00fh,001h,050h,08bh,00bh,009h,000h,057h,08bh,00bh,007h	; 78bd  ..P....P....W...
	defb 002h,057h,08bh,00ah,008h,001h,057h,08bh,00ch,008h,003h,057h,08bh,00ch,009h,001h	; 78cd  .W....W....W....
	defb 064h,08bh,00dh,009h,003h,064h,08bh,00ah,004h,000h,06bh,08bh,00bh,004h,000h,06bh	; 78dd  d....d....k....k
	defb 08bh,009h,004h,003h,072h,08bh,00bh,00eh,000h,080h,08bh,00eh,007h,001h,08dh,08bh	; 78ed  ....r...........
	defb 00eh,008h,001h,08dh,08bh,00fh,007h,003h,094h,08bh,00fh,008h,003h,094h,08bh,004h	; 78fd  ................
	defb 000h,003h,094h,08bh,001h,002h,001h,094h,08bh,007h,00ah,001h,094h,08bh,007h,00ch	; 790d  ................
	defb 001h,094h,08bh,002h,006h,000h,094h,08bh,00fh,007h,002h,09bh,08bh,00fh,008h,002h	; 791d  ................
	defb 09bh,08bh,004h,000h,002h,09bh,08bh,00fh,007h,000h,0a2h,08bh,00fh,008h,000h,0a2h	; 792d  ................
	defb 08bh,004h,000h,000h,0a2h,08bh,000h,006h,001h,0a9h,08bh,000h,007h,001h,0b0h,08bh	; 793d  ................
	defb 000h,008h,001h,0b7h,08bh,000h,009h,001h,0beh,08bh,002h,002h,003h,0c5h,08bh,000h	; 794d  ................
	defb 003h,001h,0cch,08bh,000h,003h,003h,0e1h,08bh,000h,004h,001h,0d3h,08bh,000h,004h	; 795d  ................
	defb 003h,0dah,08bh,001h,00ch,000h,0e8h,08bh,001h,00ch,002h,0efh,08bh,003h,00ch,000h	; 796d  ................
	defb 0f6h,08bh,005h,00ch,000h,0fdh,08bh,005h,00ch,002h,004h,08ch,008h,00eh,003h,00bh	; 797d  ................
	defb 08ch,008h,00ch,003h,012h,08ch,008h,00ah,003h,020h,08ch,004h,000h,001h,027h,08ch	; 798d  ......... ....'.
	defb 004h,001h,001h,031h,08ch,004h,001h,003h,038h,08ch,004h,001h,002h,03fh,08ch,002h	; 799d  ...1....8....?..
	defb 005h,002h,019h,08ch,00ah,00ch,003h,046h,08ch,005h,004h,0ffh,079h,08bh,005h,005h	; 79ad  .......F....y...
	defb 0ffh,079h,08bh,006h,005h,0ffh,079h,08bh,006h,004h,0ffh,079h,08bh,006h,003h,0ffh	; 79bd  .y....y....y....
	defb 079h,08bh,006h,002h,0ffh,079h,08bh,006h,001h,0ffh,079h,08bh,006h,000h,0ffh,079h	; 79cd  y....y....y....y
	defb 08bh,007h,002h,0ffh,079h,08bh,007h,003h,0ffh,079h,08bh,007h,004h,0ffh,079h,08bh	; 79dd  ....y....y....y.
	defb 007h,005h,0ffh,079h,08bh,008h,002h,0ffh,079h,08bh,009h,002h,0ffh,079h,08bh,009h	; 79ed  ...y....y....y..
	defb 001h,0ffh,079h,08bh,00bh,001h,002h,05ch,08ch,00ah,001h,002h,05ch,08ch,00bh,003h	; 79fd  ..y....\....\...
	defb 000h,06ch,08ch,00ah,003h,000h,06ch,08ch,00dh,005h,002h,07ch,08ch,00eh,005h,002h	; 7a0d  .l....l....|....
	defb 07ch,08ch,003h,009h,003h,04bh,08ch,001h,00bh,000h,088h,082h,001h,00dh,002h,080h	; 7a1d  |....K..........
	defb 085h,003h,00bh,000h,017h,087h,005h,00bh,000h,030h,089h,005h,00dh,002h,067h,08ah	; 7a2d  .........0....g.
	defb 005h,000h,001h,05fh,07eh,005h,001h,001h,076h,07fh,003h,001h,003h,0deh,080h,007h	; 7a3d  ..._~...v.......
	defb 00eh,003h,062h,07ah,003h,000h,0ffh,057h,07ah,0ffh	; 7a4d  ..bz...Wz.

; ======================================================================
; CODIGO 0x7a57..0x7c38  (481 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== EL BANCO =====
; ----------------------------------------------------------------------
sale_del_medico_a_la_calle:
	ld a,001h		;7a57
	ld (0e841h),a		;7a59   ; 1, puede venir alguien; 0, en casa del medico
	ret			;7a5c
entra_en_casa_del_medico:		; ahi no puede venir nadie
	xor a			;7a5d   ; a cero
	ld (0e841h),a		;7a5e   ; 1, puede venir alguien; 0, en casa del medico
	ret			;7a61
banco:		; el banco
	call borra_lo_de_abajo		;7a62   ; limpia el texto y los mensajes
	xor a			;7a65
	call ficha_de		;7a66   ; IX, los datos del numero A
	ld (ix+012h),012h		;7a69   ; su cabeza
	ld (ix+013h),007h		;7a6d   ; su ropa
	call dibuja_al_tendero		;7a71   ; el tendero, sin nada en las manos
	call pinta_al_tendero		;7a74   ; el tendero, con lo que tenga puesto
	ld hl,07c38h		;7a77
	call escribe_un_mensaje		;7a7a   ; el primer byte es la fila
	call espera_ANY_KEY		;7a7d   ; pone [ANY KEY] y espera una tecla
a_quien_atiende:
	call borra_los_mensajes		;7a80   ; cinco filas
	ld hl,07c74h		;7a83
	call escribe_un_mensaje		;7a86   ; el primer byte es la fila
a_quien_atiende_p1:
	call quien_de_vosotros		;7a89   ; los nombres del grupo, y escoger uno
	or a			;7a8c
	jp z,sale_de_la_tienda		;7a8d   ; a la calle
	cp 0ffh		;7a90
	jr z,a_quien_atiende_p1		;7a92
	ld (0e804h),a		;7a94   ; cual del grupo
ingresar_o_sacar:
	call borra_los_mensajes		;7a97   ; cinco filas
	ld hl,07c9ch		;7a9a
	call escribe_un_mensaje		;7a9d   ; el primer byte es la fila
ingresar_o_sacar_p1:
	call 00156h		;7aa0   ; BIOS KILBUF - Clears keyboard buffer
	call 0009fh		;7aa3   ; BIOS CHGET - One character input (waiting)
	cp 06ch		;7aa6   ; L: otro
	jr z,a_quien_atiende		;7aa8
	cp 04ch		;7aaa   ; ¿"L"?
	jr z,a_quien_atiende		;7aac
	cp 064h		;7aae   ; D: ingresar
	jr z,ingresar		;7ab0
	cp 044h		;7ab2   ; ¿"D"?
	jr z,ingresar		;7ab4
	cp 077h		;7ab6   ; W: sacar
	jp z,sacar		;7ab8
	cp 057h		;7abb   ; ¿"W"?
	jp z,sacar		;7abd
	jr ingresar_o_sacar_p1		;7ac0
ingresar:
	call borra_los_mensajes		;7ac2   ; cinco filas
	ld hl,07ccbh		;7ac5
	call escribe_un_mensaje		;7ac8   ; el primer byte es la fila
	ld a,(0e804h)		;7acb   ; cual del grupo
	call ficha_de		;7ace   ; IX, los datos del numero A
	push ix		;7ad1
	pop hl			;7ad3
	call escribe_hasta_el_cero_2		;7ad4   ; lo escribe
	ld hl,07ccfh		;7ad7
	call escribe_hasta_el_cero_2		;7ada   ; lo escribe
	call escribe_su_dinero		;7add   ; en cinco cifras
	ld hl,07cdch		;7ae0
	call escribe_hasta_el_cero_2		;7ae3   ; lo escribe
	call teclea_un_numero		;7ae6   ; hasta cinco cifras; Z, si ninguna
	jp z,ingresar_o_sacar		;7ae9
	call cuenta_el_dinero		;7aec   ; HL, lo que le quedaria
	jr c,ingresar		;7aef
	call pasa_de_quince_mil		;7af1   ; acarreo, si pasa
	jr c,ingresar		;7af4
	ld l,(ix+020h)		;7af6   ; su dinero, byte bajo
	ld h,(ix+021h)		;7af9   ; su dinero, byte alto
	ld de,(0e807h)		;7afc   ; el precio, o el numero tecleado
	or a			;7b00   ; sin acarreo, para restar
	sbc hl,de		;7b01
	ld (ix+020h),l		;7b03   ; su dinero, byte bajo
	ld (ix+021h),h		;7b06   ; su dinero, byte alto
	call pasa_de_diez_mil		;7b09
	jr nc,suma_al_banco		;7b0c
	inc (ix+01fh)		;7b0e   ; lo del banco, de diez mil en diez mil
	call menos_diez_mil		;7b11
suma_al_banco:
	ld hl,(0e807h)		;7b14   ; el precio, o el numero tecleado
	ld d,(ix+01eh)		;7b17   ; lo del banco, byte alto
	ld e,(ix+01dh)		;7b1a   ; lo del banco, byte bajo
	add hl,de			;7b1d
	ld (0e807h),hl		;7b1e   ; el precio, o el numero tecleado
suma_al_banco_p1:
	call pasa_de_diez_mil		;7b21
	jr nc,suma_al_banco_p2		;7b24
	inc (ix+01fh)		;7b26   ; lo del banco, de diez mil en diez mil
	call menos_diez_mil		;7b29
	jr suma_al_banco_p1		;7b2c
suma_al_banco_p2:
	ld hl,(0e807h)		;7b2e   ; el precio, o el numero tecleado
	ld (ix+01dh),l		;7b31   ; lo del banco, byte bajo
	ld (ix+01eh),h		;7b34   ; lo del banco, byte alto
	jp ingresar_o_sacar		;7b37
sacar:
	call borra_los_mensajes		;7b3a   ; cinco filas
	ld hl,07ccbh		;7b3d
	call escribe_un_mensaje		;7b40   ; el primer byte es la fila
	ld a,(0e804h)		;7b43   ; cual del grupo
	call ficha_de		;7b46   ; IX, los datos del numero A
	push ix		;7b49
	pop hl			;7b4b
	call escribe_hasta_el_cero_2		;7b4c   ; lo escribe
	ld hl,07cf8h		;7b4f
	call escribe_hasta_el_cero_2		;7b52   ; lo escribe
	ld c,(ix+01dh)		;7b55   ; lo del banco, byte bajo
	ld b,(ix+01eh)		;7b58   ; lo del banco, byte alto
	ld a,(ix+01fh)		;7b5b   ; lo del banco, de diez mil en diez mil
	or a			;7b5e
	jr nz,sacar_p1		;7b5f
	call escribe_su_dinero_p1		;7b61
	jr cuanto_saca		;7b64
sacar_p1:
	push bc			;7b66
	ld b,000h		;7b67
	ld c,a			;7b69
	call escribe_un_numero		;7b6a   ; BC, sin ceros delante
	pop bc			;7b6d
	call diez_miles		;7b6e
cuanto_saca:
	ld hl,07d04h		;7b71
	call escribe_hasta_el_cero_2		;7b74   ; lo escribe
	call teclea_un_numero		;7b77   ; hasta cinco cifras; Z, si ninguna
	jp z,ingresar_o_sacar		;7b7a
	ld hl,(0e807h)		;7b7d   ; el precio, o el numero tecleado
	ld (0e8b7h),hl		;7b80   ; una ficha suelta: la que se hace, se carga o se guarda
	ld l,(ix+020h)		;7b83   ; su dinero, byte bajo
	ld h,(ix+021h)		;7b86   ; su dinero, byte alto
	ld de,(0e807h)		;7b89   ; el precio, o el numero tecleado
	add hl,de			;7b8d
	ld de,03a99h		;7b8e
	or a			;7b91   ; sin acarreo, para restar
	sbc hl,de		;7b92
	jr nc,sacar		;7b94
	call pasa_de_quince_mil		;7b96   ; acarreo, si pasa
	jr c,sacar		;7b99
	ld hl,(0e807h)		;7b9b   ; el precio, o el numero tecleado
	ld de,02710h		;7b9e
	or a			;7ba1   ; sin acarreo, para restar
	sbc hl,de		;7ba2
	jr c,cuanto_saca_p1		;7ba4
	ld a,(ix+01fh)		;7ba6   ; lo del banco, de diez mil en diez mil
	or a			;7ba9
	jr z,sacar		;7baa
	dec (ix+01fh)		;7bac   ; lo del banco, de diez mil en diez mil
	ld (0e807h),hl		;7baf   ; el precio, o el numero tecleado
cuanto_saca_p1:
	ld l,(ix+01dh)		;7bb2   ; lo del banco, byte bajo
	ld h,(ix+01eh)		;7bb5   ; lo del banco, byte alto
	ld de,(0e807h)		;7bb8   ; el precio, o el numero tecleado
	or a			;7bbc   ; sin acarreo, para restar
	sbc hl,de		;7bbd
	jr nc,resta_del_banco		;7bbf
	ld a,(ix+01fh)		;7bc1   ; lo del banco, de diez mil en diez mil
	or a			;7bc4
	jp z,sacar		;7bc5
	dec (ix+01fh)		;7bc8   ; lo del banco, de diez mil en diez mil
	ld l,(ix+01dh)		;7bcb   ; lo del banco, byte bajo
	ld h,(ix+01eh)		;7bce   ; lo del banco, byte alto
	ld de,02710h		;7bd1
	add hl,de			;7bd4
	ld de,(0e807h)		;7bd5   ; el precio, o el numero tecleado
	or a			;7bd9   ; sin acarreo, para restar
	sbc hl,de		;7bda
resta_del_banco:
	ld (ix+01dh),l		;7bdc   ; lo del banco, byte bajo
	ld (ix+01eh),h		;7bdf   ; lo del banco, byte alto
	ld hl,(0e8b7h)		;7be2   ; una ficha suelta: la que se hace, se carga o se guarda
	ld e,(ix+020h)		;7be5   ; su dinero, byte bajo
	ld d,(ix+021h)		;7be8   ; su dinero, byte alto
	add hl,de			;7beb
	ld (ix+020h),l		;7bec   ; su dinero, byte bajo
	ld (ix+021h),h		;7bef   ; su dinero, byte alto
	jp ingresar_o_sacar		;7bf2
diez_miles:
	ld a,001h		;7bf5
	call cifras_de_BC		;7bf7
	call escribe_una_letra		;7bfa   ; una letra, donde toque
	ld hl,07d21h		;7bfd
	call escribe_hasta_el_cero_2		;7c00   ; lo escribe
	ret			;7c03
escribe_un_numero:		; BC, sin ceros delante
	xor a			;7c04
	call cifras_de_BC		;7c05
	call una_cifra		;7c08   ; una cifra; los ceros de delante, no
	ret			;7c0b
cifras_de_BC:
	call a_cifras		;7c0c   ; BC, a cuatro cifras; con acarreo, si pasa de diez mil
	ld c,a			;7c0f
	ld a,d			;7c10
	call una_cifra		;7c11   ; una cifra; los ceros de delante, no
	ld a,e			;7c14
	call una_cifra		;7c15   ; una cifra; los ceros de delante, no
	ld a,h			;7c18
	call una_cifra		;7c19   ; una cifra; los ceros de delante, no
	ld a,l			;7c1c
	ret			;7c1d
una_cifra:		; una cifra; los ceros de delante, no
	ld b,a			;7c1e
	cp 030h		;7c1f   ; "0"
	jr nz,una_cifra_p1		;7c21
	ld a,c			;7c23
	or a			;7c24
	jr nz,una_cifra_p2		;7c25
	ld b,020h		;7c27   ; en blanco
	jr una_cifra_p2		;7c29
una_cifra_p1:
	ld c,001h		;7c2b
una_cifra_p2:
	ld a,b			;7c2d
	cp 020h		;7c2e
	ret z			;7c30
	call escribe_una_letra		;7c31   ; una letra, donde toque
	ret			;7c34
sale_de_la_tienda:		; a la calle
	jp sale_a_la_calle		;7c35   ; un paso atras, sin girarse

; ----------------------------------------------------------------------
; DATOS mensaje_7c38: "いらっしゃいませ。 わたしは とう ぎんこうの すいとうがかりの Tyr Pendragonです。"
;   0x7c38..0x7c74  (60 bytes)
DATA_mensaje_7c38:
	defb 012h,020h,020h,0b2h,0d7h,0afh,0bch,0ach,0b2h,0cfh,0beh,0a1h,020h,0dch,0c0h,0bch	; 7c38  .  ......... ...
	defb 0cah,020h,0c4h,0b3h,020h,0b7h,0deh,0ddh,0bah,0b3h,0c9h,00dh,00dh,020h,020h,020h	; 7c48  . .. ........   
	defb 0bdh,0b2h,0c4h,0b3h,0b6h,0deh,0b6h,0d8h,0c9h,020h,054h,079h,072h,020h,050h,065h	; 7c58  ......... Tyr Pe
	defb 06eh,064h,072h,061h,067h,06fh,06eh,0c3h,0deh,0bdh,0a1h,000h	; 7c68  ndragon.....

; ----------------------------------------------------------------------
; DATOS mensaje_7c74: "どなたを おてつだい しましょうか ? [N] Nobody"
;   0x7c74..0x7c9c  (40 bytes)
DATA_mensaje_7c74:
	defb 012h,020h,0c4h,0deh,0c5h,0c0h,0a6h,020h,0b5h,0c3h,0c2h,0c0h,0deh,0b2h,00dh,020h	; 7c74  . ..... ....... 
	defb 020h,0bch,0cfh,0bch,0aeh,0b3h,0b6h,020h,03fh,00dh,00dh,020h,020h,05bh,04eh,05dh	; 7c84   ...... ?..  [N]
	defb 020h,04eh,06fh,062h,06fh,064h,079h,000h	; 7c94   Nobody.

; ----------------------------------------------------------------------
; DATOS mensaje_7c9c: "[D] Deposit [W] Withdraw [L] Leave"
;   0x7c9c..0x7ccb  (47 bytes)
DATA_mensaje_7c9c:
	defb 013h,020h,020h,020h,05bh,044h,05dh,020h,044h,065h,070h,06fh,073h,069h,074h,00dh	; 7c9c  .   [D] Deposit.
	defb 020h,020h,020h,020h,05bh,057h,05dh,020h,057h,069h,074h,068h,064h,072h,061h,077h	; 7cac      [W] Withdraw
	defb 00dh,020h,020h,020h,020h,05bh,04ch,05dh,020h,04ch,065h,061h,076h,065h,000h	; 7cbc  .    [L] Leave.

; ----------------------------------------------------------------------
; DATOS mensaje_7ccb: un texto vacio
;   0x7ccb..0x7ccf  (4 bytes)
DATA_mensaje_7ccb:
	defb 012h,020h,020h,000h	; 7ccb

; ----------------------------------------------------------------------
; DATOS mensaje_7ccf: "おてもちは"
;   0x7ccf..0x7cdc  (13 bytes)
DATA_mensaje_7ccf:
	defb 0a4h,020h,0b5h,0c3h,0d3h,0c1h,0cah,00dh,00dh,020h,020h,020h,000h	; 7ccf  . .......   .

; ----------------------------------------------------------------------
; DATOS mensaje_7cdc: "です。 おいくら ごにゅうきんで ?"
;   0x7cdc..0x7cf8  (28 bytes)
DATA_mensaje_7cdc:
	defb 020h,0c3h,0deh,0bdh,0a1h,00dh,00dh,020h,020h,020h,0b5h,0b2h,0b8h,0d7h,020h,0bah	; 7cdc   ......   .... .
	defb 0deh,0c6h,0adh,0b3h,0b7h,0ddh,0c3h,0deh,020h,03fh,020h,000h	; 7cec  ........ ? .

; ----------------------------------------------------------------------
; DATOS mensaje_7cf8: "の よきんは"
;   0x7cf8..0x7d04  (12 bytes)
DATA_mensaje_7cf8:
	defb 0c9h,020h,0d6h,0b7h,0ddh,0cah,00dh,00dh,020h,020h,020h,000h	; 7cf8  . ......   .

; ----------------------------------------------------------------------
; DATOS mensaje_7d04: "です。 おいくら おひきだしですか ?"
;   0x7d04..0x7d21  (29 bytes)
DATA_mensaje_7d04:
	defb 020h,0c3h,0deh,0bdh,0a1h,00dh,00dh,020h,020h,020h,0b5h,0b2h,0b8h,0d7h,020h,0b5h	; 7d04   ......   .... .
	defb 0cbh,0b7h,0c0h,0deh,0bch,0c3h,0deh,0bdh,0b6h,020h,03fh,020h,000h	; 7d14  ......... ? .

; ----------------------------------------------------------------------
; DATOS mensaje_7d21: "G.P."
;   0x7d21..0x7d27  (6 bytes)
DATA_mensaje_7d21:
	defb 020h,047h,02eh,050h,02eh,000h	; 7d21

; ======================================================================
; CODIGO 0x7d27..0x7f1e  (503 bytes)
; ======================================================================


pasa_de_quince_mil:		; acarreo, si pasa
	ld hl,03a98h		;7d27
	ld de,(0e807h)		;7d2a   ; el precio, o el numero tecleado
	or a			;7d2e   ; sin acarreo, para restar
	sbc hl,de		;7d2f
	ret			;7d31
pasa_de_diez_mil:
	ld hl,0270fh		;7d32
	ld de,(0e807h)		;7d35   ; el precio, o el numero tecleado
	or a			;7d39   ; sin acarreo, para restar
	sbc hl,de		;7d3a
	ret			;7d3c
menos_diez_mil:
	ld hl,(0e807h)		;7d3d   ; el precio, o el numero tecleado
	ld de,02710h		;7d40
	or a			;7d43   ; sin acarreo, para restar
	sbc hl,de		;7d44
	ld (0e807h),hl		;7d46   ; el precio, o el numero tecleado
	ret			;7d49
escribe_en_hexadecimal:		; solo para el que ensena el sitio, que no lo llama nadie
	push af			;7d4a
	push af			;7d4b
	rrca			;7d4c   ; la cifra alta
	rrca			;7d4d
	rrca			;7d4e
	rrca			;7d4f
	call un_digito_hexadecimal		;7d50   ; y la baja
	pop af			;7d53
	call un_digito_hexadecimal		;7d54
	pop af			;7d57
	ret			;7d58
un_digito_hexadecimal:
	and 00fh		;7d59
	add a,090h		;7d5b
	daa			;7d5d   ; en decimal
	adc a,040h		;7d5e
	daa			;7d60   ; en decimal
	call escribe_una_letra		;7d61   ; una letra, donde toque
	ret			;7d64
teclea_un_numero:		; hasta cinco cifras; Z, si ninguna
	ld hl,0e8b7h		;7d65   ; una ficha suelta: la que se hace, se carga o se guarda
	xor a			;7d68   ; a cero
	ld (0e8aeh),a		;7d69   ; cuantas letras o cifras lleva
teclea_un_numero_p1:
	push hl			;7d6c
	call 00156h		;7d6d   ; BIOS KILBUF - Clears keyboard buffer
	call 0009fh		;7d70   ; BIOS CHGET - One character input (waiting)
	pop hl			;7d73
	cp 00dh		;7d74   ; RETURN
	jr z,cifras_a_numero		;7d76
	cp 008h		;7d78   ; borrar
	jr z,borra_una_cifra		;7d7a
	cp 07fh		;7d7c
	jr z,borra_una_cifra		;7d7e
	cp 01dh		;7d80
	jr z,borra_una_cifra		;7d82
	cp 030h		;7d84   ; ¿"0"?
	jr c,teclea_un_numero_p1		;7d86
	cp 03ah		;7d88   ; ¿":"?
	jr nc,teclea_un_numero_p1		;7d8a
	call escribe_una_letra		;7d8c   ; una letra, donde toque
	sub 030h		;7d8f   ; de la tecla al numero
	ld (hl),a			;7d91
	inc hl			;7d92
	ld a,(0e8aeh)		;7d93   ; cuantas letras o cifras lleva
	inc a			;7d96
	ld (0e8aeh),a		;7d97   ; cuantas letras o cifras lleva
	cp 005h		;7d9a
	jr nz,teclea_un_numero_p1		;7d9c
teclea_un_numero_p2:
	call 0009fh		;7d9e   ; BIOS CHGET - One character input (waiting)
	cp 00dh		;7da1
	jr z,cifras_a_numero		;7da3
	cp 008h		;7da5
	jr z,borra_una_cifra		;7da7
	cp 01dh		;7da9
	jr z,borra_una_cifra		;7dab
	cp 07fh		;7dad
	jr nz,teclea_un_numero_p2		;7daf
borra_una_cifra:
	ld a,(0e8aeh)		;7db1   ; cuantas letras o cifras lleva
	or a			;7db4   ; no ha escrito nada
	jr z,teclea_un_numero_p1		;7db5
	dec a			;7db7
	ld (0e8aeh),a		;7db8   ; cuantas letras o cifras lleva
	push hl			;7dbb
	call borra_una_letra		;7dbc
	pop hl			;7dbf
	dec hl			;7dc0
	jr teclea_un_numero_p1		;7dc1
cifras_a_numero:
	ld a,(0e8aeh)		;7dc3   ; cuantas letras o cifras lleva
	or a			;7dc6   ; no ha escrito nada
	ret z			;7dc7
	dec hl			;7dc8
	ld bc,00000h		;7dc9
	ld c,(hl)			;7dcc
	dec a			;7dcd
	ld (0e8aeh),a		;7dce   ; cuantas letras o cifras lleva
	jr z,cifras_a_numero_p1		;7dd1
	dec hl			;7dd3
	ld a,(hl)			;7dd4
	rrca			;7dd5
	rrca			;7dd6
	rrca			;7dd7
	rrca			;7dd8
	or c			;7dd9
	ld c,a			;7dda
	ld a,(0e8aeh)		;7ddb   ; cuantas letras o cifras lleva
	dec a			;7dde
	jr z,cifras_a_numero_p1		;7ddf
	dec hl			;7de1
	ld b,(hl)			;7de2
	dec a			;7de3
	ld (0e8aeh),a		;7de4   ; cuantas letras o cifras lleva
	jr z,cifras_a_numero_p1		;7de7
	dec hl			;7de9
	ld a,(hl)			;7dea
	rrca			;7deb
	rrca			;7dec
	rrca			;7ded
	rrca			;7dee
	or b			;7def
	ld b,a			;7df0
	ld a,(0e8aeh)		;7df1   ; cuantas letras o cifras lleva
	dec a			;7df4
	jr z,cifras_a_numero_p1		;7df5
	dec hl			;7df7
	ld a,(hl)			;7df8
	cp 001h		;7df9
	jr z,cifras_a_numero_p2		;7dfb
	ld hl,0ffffh		;7dfd
	ld (0e807h),hl		;7e00   ; el precio, o el numero tecleado
	ld a,001h		;7e03
	or a			;7e05
	ret			;7e06
cifras_a_numero_p1:
	call decimal_a_binario		;7e07
	ld (0e807h),hl		;7e0a   ; el precio, o el numero tecleado
	ld a,001h		;7e0d
	or a			;7e0f
	ret			;7e10
cifras_a_numero_p2:
	call decimal_a_binario		;7e11
	ld de,02710h		;7e14
	add hl,de			;7e17
	ld (0e807h),hl		;7e18   ; el precio, o el numero tecleado
	ld a,001h		;7e1b
	or a			;7e1d
	ret			;7e1e
decimal_a_binario:
	push bc			;7e1f
	push de			;7e20
	push af			;7e21
	ld hl,00000h		;7e22
	ld a,002h		;7e25   ; dos bytes
	scf			;7e27
decimal_a_binario_p1:
	push af			;7e28
	ld a,b			;7e29
	jr nc,decimal_a_binario_p2		;7e2a
	rrca			;7e2c   ; la cifra alta, abajo
	rrca			;7e2d
	rrca			;7e2e
	rrca			;7e2f
decimal_a_binario_p2:
	and 00fh		;7e30   ; una cifra
	jr nz,decimal_a_binario_p3		;7e32
	or h			;7e34
	or l			;7e35
	jr z,decimal_a_binario_p5		;7e36
	xor a			;7e38
	jr decimal_a_binario_p4		;7e39
decimal_a_binario_p3:
	cp 00ah		;7e3b
	jr nc,decimal_a_binario_p6		;7e3d
decimal_a_binario_p4:
	ld d,h			;7e3f
	ld e,l			;7e40
	add hl,hl			;7e41   ; HL por diez, mas la cifra
	add hl,hl			;7e42
	add hl,de			;7e43
	add hl,hl			;7e44   ; por 2
	add a,l			;7e45
	ld l,a			;7e46
	ld a,h			;7e47
	adc a,000h		;7e48
	ld h,a			;7e4a
decimal_a_binario_p5:
	pop af			;7e4b
	ccf			;7e4c   ; una cifra y la otra
	jr nc,decimal_a_binario_p1		;7e4d
	ld b,c			;7e4f   ; el otro byte
	dec a			;7e50
	jr nz,decimal_a_binario_p1		;7e51
	pop af			;7e53
	scf			;7e54
	ccf			;7e55
	pop de			;7e56
	pop bc			;7e57
	ret			;7e58
decimal_a_binario_p6:
	pop af			;7e59
	pop af			;7e5a
	scf			;7e5b   ; no era una cifra
	pop de			;7e5c
	pop bc			;7e5d
	ret			;7e5e

; ----------------------------------------------------------------------
; ===== LOS MEDICOS =====
; ----------------------------------------------------------------------
cirujano:		; cura, a tanto el punto
	call borra_lo_de_abajo		;7e5f   ; limpia el texto y los mensajes
	xor a			;7e62
	call ficha_de		;7e63   ; IX, los datos del numero A
	ld (ix+012h),00eh		;7e66   ; su cabeza
	call dibuja_al_tendero		;7e6a   ; el tendero, sin nada en las manos
	ld (ix+016h),007h		;7e6d   ; su armadura
	call pinta_al_tendero		;7e71   ; el tendero, con lo que tenga puesto
	ld hl,07f1eh		;7e74
	call escribe_un_mensaje		;7e77   ; el primer byte es la fila
	call espera_ANY_KEY		;7e7a   ; pone [ANY KEY] y espera una tecla
	call dinero_a_la_vista		;7e7d   ; el dinero de cada uno, en la vista
	ld a,(0e8b3h)		;7e80   ; cuantos son en el grupo
	ld b,a			;7e83
cura_a_uno:
	push bc			;7e84
	ld a,(0e8b3h)		;7e85   ; cuantos son en el grupo
	inc a			;7e88
	sub b			;7e89   ; del primero al ultimo
	ld (0e804h),a		;7e8a   ; cual del grupo
	call ficha_de		;7e8d   ; IX, los datos del numero A
	ld a,(ix+020h)		;7e90   ; su dinero, byte bajo
	or (ix+021h)		;7e93   ; su dinero, byte alto
	jr z,cura_a_uno_p2		;7e96
	ld a,(ix+00dh)		;7e98   ; su vida, entera
	sub (ix+00ch)		;7e9b   ; su vida
	jr z,cura_a_uno_p2		;7e9e
	ld (0e8b1h),a		;7ea0   ; cual se dibuja, o en que fila esta la flecha
	ld e,a			;7ea3
	ld d,000h		;7ea4
	ld a,(ix+01bh)		;7ea6   ; cada punto cuesta su nivel, mas uno
	inc a			;7ea9
	ld b,a			;7eaa
	ld hl,00000h		;7eab
cura_a_uno_p1:
	add hl,de			;7eae
	djnz cura_a_uno_p1		;7eaf
	ld (0e807h),hl		;7eb1   ; el precio, o el numero tecleado
	call lo_que_pueda_pagar		;7eb4
	call borra_los_mensajes		;7eb7   ; cinco filas
	ld hl,07f4eh		;7eba
	call escribe_un_mensaje		;7ebd   ; el primer byte es la fila
	push ix		;7ec0
	pop hl			;7ec2
	call escribe_hasta_el_cero_2		;7ec3   ; lo escribe
	ld hl,07f51h		;7ec6
	call escribe_hasta_el_cero_2		;7ec9   ; lo escribe
	ld bc,(0e807h)		;7ecc   ; el precio, o el numero tecleado
	call escribe_su_dinero_p1		;7ed0
	ld hl,07f5ah		;7ed3
	call escribe_hasta_el_cero_2		;7ed6   ; lo escribe
	call si_o_no		;7ed9   ; Z, si
	jr nz,cura_a_uno_p2		;7edc
	ld a,(0e8b1h)		;7ede   ; cual se dibuja, o en que fila esta la flecha
	add a,(ix+00ch)		;7ee1   ; su vida
	ld (ix+00ch),a		;7ee4   ; su vida
	call paga		;7ee7   ; le quita el precio y ensena lo que queda
	call pinta_el_grupo		;7eea   ; nombres, vidas y figuras
	call dinero_a_la_vista		;7eed   ; el dinero de cada uno, en la vista
cura_a_uno_p2:
	pop bc			;7ef0
	djnz cura_a_uno		;7ef1
	jp sale_a_la_calle		;7ef3   ; un paso atras, sin girarse
lo_que_pueda_pagar:
	ld l,(ix+020h)		;7ef6   ; su dinero, byte bajo
	ld h,(ix+021h)		;7ef9   ; su dinero, byte alto
	ld de,(0e807h)		;7efc   ; el precio, o el numero tecleado
	or a			;7f00   ; sin acarreo, para restar
	sbc hl,de		;7f01
	ret nc			;7f03
	ld l,(ix+020h)		;7f04   ; su dinero, byte bajo
	ld h,(ix+021h)		;7f07   ; su dinero, byte alto
	ld (0e807h),hl		;7f0a   ; el precio, o el numero tecleado
	ld e,(ix+01bh)		;7f0d   ; su nivel
	inc e			;7f10
	ld d,000h		;7f11
	xor a			;7f13
lo_que_pueda_pagar_p1:
	inc a			;7f14
	or a			;7f15   ; sin acarreo, para restar
	sbc hl,de		;7f16
	jr nc,lo_que_pueda_pagar_p1		;7f18
	ld (0e8b1h),a		;7f1a   ; cual se dibuja, o en que fila esta la flecha
	ret			;7f1d

; ----------------------------------------------------------------------
; DATOS mensaje_7f1e: "わたしは Slea<A4>いしゃです。 どれどれ しんさつして あげましょう。"
;   0x7f1e..0x7f4e  (48 bytes)
DATA_mensaje_7f1e:
	defb 012h,020h,020h,0dch,0c0h,0bch,0cah,020h,053h,06ch,065h,061h,0a4h,0b2h,0bch,0ach	; 7f1e  .  .... Slea....
	defb 0c3h,0deh,0bdh,0a1h,00dh,00dh,020h,020h,020h,0c4h,0deh,0dah,0c4h,0deh,0dah,020h	; 7f2e  ......   ...... 
	defb 0bch,0ddh,0bbh,0c2h,0bch,0c3h,020h,0b1h,0b9h,0deh,0cfh,0bch,0aeh,0b3h,0a1h,000h	; 7f3e  ...... .........

; ----------------------------------------------------------------------
; DATOS mensaje_7f4e: un texto vacio
;   0x7f4e..0x7f51  (3 bytes)
DATA_mensaje_7f4e:
	defb 013h,020h,000h	; 7f4e

; ----------------------------------------------------------------------
; DATOS mensaje_7f51: "ちりょうには"
;   0x7f51..0x7f5a  (9 bytes)
DATA_mensaje_7f51:
	defb 020h,0c1h,0d8h,0aeh,0b3h,0c6h,0cah,020h,000h	; 7f51   ...... .

; ----------------------------------------------------------------------
; DATOS mensaje_7f5a: "かかりますが よろしいですか? [Y/N]"
;   0x7f5a..0x7f76  (28 bytes)
DATA_mensaje_7f5a:
	defb 00dh,00dh,020h,020h,0b6h,0b6h,0d8h,0cfh,0bdh,0b6h,0deh,020h,0d6h,0dbh,0bch,0b2h	; 7f5a  ..  ....... ....
	defb 0c3h,0deh,0bdh,0b6h,03fh,020h,05bh,059h,02fh,04eh,05dh,000h	; 7f6a  ....? [Y/N].

; ======================================================================
; CODIGO 0x7f76..0x8041  (203 bytes)
; ======================================================================


examen:		; Slea dice los numeros, que no se ven en otro sitio
	call borra_lo_de_abajo		;7f76   ; limpia el texto y los mensajes
	xor a			;7f79
	call ficha_de		;7f7a   ; IX, los datos del numero A
	ld (ix+012h),00dh		;7f7d   ; su cabeza
	call dibuja_al_tendero		;7f81   ; el tendero, sin nada en las manos
	ld (ix+016h),007h		;7f84   ; su armadura
	call pinta_al_tendero		;7f88   ; el tendero, con lo que tenga puesto
	ld hl,08041h		;7f8b   ; "わたしは Slea という いしゃです。"
	call escribe_un_mensaje		;7f8e   ; el primer byte es la fila
	call espera_ANY_KEY		;7f91   ; pone [ANY KEY] y espera una tecla
	call borra_los_mensajes		;7f94   ; cinco filas
	call dinero_a_la_vista		;7f97   ; el dinero de cada uno, en la vista
	ld a,(0e8b3h)		;7f9a   ; cuantos son en el grupo
	ld b,a			;7f9d
examen_p1:
	ld hl,0805ah		;7f9e   ; "だれを みて あげましょうか? [L] Leave"
	call escribe_un_mensaje		;7fa1   ; el primer byte es la fila
examen_p2:
	call elige_comprador		;7fa4   ; A, del 1 al 5; 6 se va; FFh, otra cosa
	cp 006h		;7fa7
	jr z,sale_del_examen		;7fa9
	cp 0ffh		;7fab
	jr z,examen_p2		;7fad
	ld (0e804h),a		;7faf   ; cual del grupo
	call borra_los_mensajes		;7fb2   ; cinco filas
	ld a,(0e804h)		;7fb5   ; cual del grupo
	call ficha_de		;7fb8   ; IX, los datos del numero A
	ld a,(ix+01bh)		;7fbb   ; su nivel
	ld l,a			;7fbe
	ld h,000h		;7fbf
	add hl,hl			;7fc1   ; dieciseis monedas por nivel
	add hl,hl			;7fc2
	add hl,hl			;7fc3
	add hl,hl			;7fc4
	ld (0e807h),hl		;7fc5   ; el precio, o el numero tecleado
	ld hl,0807dh		;7fc8   ; un texto vacio
	call escribe_un_mensaje		;7fcb   ; el primer byte es la fila
	push ix		;7fce
	pop hl			;7fd0
	call escribe_hasta_el_cero_2		;7fd1   ; lo escribe
	ld hl,08081h		;7fd4   ; "けんさには"
	call escribe_hasta_el_cero_2		;7fd7   ; lo escribe
	ld bc,(0e807h)		;7fda   ; el precio, o el numero tecleado
	call escribe_su_dinero_p1		;7fde
	ld hl,08088h		;7fe1   ; "ひつようですが よろしいですか ? [Y/N]"
	call escribe_hasta_el_cero_2		;7fe4   ; lo escribe
	call si_o_no		;7fe7   ; Z, si
	jr nz,otro_examen		;7fea
	call borra_los_mensajes		;7fec   ; cinco filas
	call cuenta_el_dinero		;7fef   ; HL, lo que le quedaria
	jr c,sin_dinero		;7ff2   ; no le llega
	ld hl,080a8h		;7ff4   ; "LVL ="
	ld a,(ix+01bh)		;7ff7   ; su nivel
	call letrero_y_numero		;7ffa
	ld hl,080b2h		;7ffd   ; "LIFE="
	ld a,(ix+00dh)		;8000   ; su vida, entera
	call letrero_y_numero		;8003
	ld hl,080bch		;8006   ; "STR ="
	ld a,(ix+00fh)		;8009   ; su fuerza
	call letrero_y_numero		;800c
	ld hl,080c6h		;800f   ; "DEX ="
	ld a,(ix+00eh)		;8012   ; su destreza
	call letrero_y_numero		;8015
	call paga		;8018   ; le quita el precio y ensena lo que queda
	call espera_ANY_KEY		;801b   ; pone [ANY KEY] y espera una tecla
otro_examen:
	call borra_los_mensajes		;801e   ; cinco filas
	jp examen_p1		;8021
sale_del_examen:
	jp sale_a_la_calle		;8024   ; un paso atras, sin girarse
sin_dinero:		; no le llega
	call borra_los_mensajes		;8027   ; cinco filas
	ld hl,08439h		;802a   ; un texto vacio
	call escribe_un_mensaje		;802d   ; el primer byte es la fila
	push ix		;8030
	pop hl			;8032
	call escribe_hasta_el_cero_2		;8033   ; lo escribe
	ld hl,0843dh		;8036   ; "さん おかねが たりません。"
	call escribe_hasta_el_cero_2		;8039   ; lo escribe
	call espera_ANY_KEY		;803c   ; pone [ANY KEY] y espera una tecla
	jr otro_examen		;803f

; ----------------------------------------------------------------------
; DATOS mensaje_8041: "わたしは Slea という いしゃです。"
;   0x8041..0x805a  (25 bytes)
DATA_mensaje_8041:
	defb 013h,020h,020h,0dch,0c0h,0bch,0cah,020h,053h,06ch,065h,061h,020h,0c4h,0b2h,0b3h	; 8041  .  .... Slea ...
	defb 020h,0b2h,0bch,0ach,0c3h,0deh,0bdh,0a1h,000h	; 8051   ........

; ----------------------------------------------------------------------
; DATOS mensaje_805a: "だれを みて あげましょうか? [L] Leave"
;   0x805a..0x807d  (35 bytes)
DATA_mensaje_805a:
	defb 013h,020h,020h,0c0h,0deh,0dah,0a6h,020h,0d0h,0c3h,020h,0b1h,0b9h,0deh,0cfh,0bch	; 805a  .  .... .. .....
	defb 0aeh,0b3h,0b6h,03fh,00dh,00dh,020h,020h,020h,05bh,04ch,05dh,020h,04ch,065h,061h	; 806a  ...?..   [L] Lea
	defb 076h,065h,000h	; 807a

; ----------------------------------------------------------------------
; DATOS mensaje_807d: un texto vacio
;   0x807d..0x8081  (4 bytes)
DATA_mensaje_807d:
	defb 013h,020h,020h,000h	; 807d

; ----------------------------------------------------------------------
; DATOS mensaje_8081: "けんさには"
;   0x8081..0x8088  (7 bytes)
DATA_mensaje_8081:
	defb 020h,0b9h,0ddh,0bbh,0c6h,0cah,000h	; 8081

; ----------------------------------------------------------------------
; DATOS mensaje_8088: "ひつようですが よろしいですか ? [Y/N]"
;   0x8088..0x80a8  (32 bytes)
DATA_mensaje_8088:
	defb 00dh,00dh,020h,020h,020h,0cbh,0c2h,0d6h,0b3h,0c3h,0deh,0bdh,0b6h,0deh,020h,0d6h	; 8088  ..   ......... .
	defb 0dbh,0bch,0b2h,0c3h,0deh,0bdh,0b6h,020h,03fh,020h,05bh,059h,02fh,04eh,05dh,000h	; 8098  ....... ? [Y/N].

; ----------------------------------------------------------------------
; DATOS mensaje_80a8: "LVL ="
;   0x80a8..0x80b2  (10 bytes)
DATA_mensaje_80a8:
	defb 013h,020h,020h,020h,04ch,056h,04ch,020h,03dh,000h	; 80a8  .   LVL =.

; ----------------------------------------------------------------------
; DATOS mensaje_80b2: "LIFE="
;   0x80b2..0x80bc  (10 bytes)
DATA_mensaje_80b2:
	defb 014h,020h,020h,020h,04ch,049h,046h,045h,03dh,000h	; 80b2  .   LIFE=.

; ----------------------------------------------------------------------
; DATOS mensaje_80bc: "STR ="
;   0x80bc..0x80c6  (10 bytes)
DATA_mensaje_80bc:
	defb 015h,020h,020h,020h,053h,054h,052h,020h,03dh,000h	; 80bc  .   STR =.

; ----------------------------------------------------------------------
; DATOS mensaje_80c6: "DEX ="
;   0x80c6..0x80d0  (10 bytes)
DATA_mensaje_80c6:
	defb 016h,020h,020h,020h,044h,045h,058h,020h,03dh,000h	; 80c6  .   DEX =.

; ======================================================================
; CODIGO 0x80d0..0x81ed  (285 bytes)
; ======================================================================


letrero_y_numero:
	push af			;80d0
	call escribe_un_mensaje		;80d1   ; el primer byte es la fila
	pop af			;80d4
numero_de_un_byte:
	push bc			;80d5
	ld c,a			;80d6
	ld b,000h		;80d7
	call escribe_un_numero		;80d9   ; BC, sin ceros delante
	pop bc			;80dc
	ret			;80dd
botica:		; Pandora: frascos y pocimas
	call borra_lo_de_abajo		;80de   ; limpia el texto y los mensajes
	xor a			;80e1
	call ficha_de		;80e2   ; IX, los datos del numero A
	ld (ix+012h),000h		;80e5   ; su cabeza
	call dibuja_al_tendero		;80e9   ; el tendero, sin nada en las manos
	ld (ix+016h),007h		;80ec   ; su armadura
	call pinta_al_tendero		;80f0   ; el tendero, con lo que tenga puesto
	ld hl,081edh		;80f3   ; "いらっしゃいませ。 わたし Pandora やくざいしよ。 くすりと その ようきを おいてます。"
	call saluda		;80f6   ; el saludo, y espera
botica_p1:
	ld b,002h		;80f9
un_articulo_de_botica:		; sigue ensenando
	push bc			;80fb
	ld a,b			;80fc
	ld (0e806h),a		;80fd   ; que articulo
	call borra_el_mostrador		;8100   ; limpia el nombre del articulo
	ld hl,083d1h		;8103   ; un texto vacio
	call escribe_un_mensaje		;8106   ; el primer byte es la fila
	ld de,08268h		;8109   ; articulos de la botica
	pop bc			;810c
	push bc			;810d
	ld a,b			;810e
	call busca_el_articulo		;810f   ; DE, el numero A de la lista
	ld a,(de)			;8112
	ld (0e807h),a		;8113   ; el precio, o el numero tecleado
	inc de			;8116
	ld a,(de)			;8117
	ld (0e808h),a		;8118   ; el precio, o el numero tecleado
	inc de			;811b
	ex de,hl			;811c
	call escribe_hasta_el_cero_2		;811d   ; lo escribe
	ld hl,083d4h		;8120   ; "です。 どなたが おかいに なりますか ?"
	call escribe_hasta_el_cero_2		;8123   ; lo escribe
	call elige_comprador		;8126   ; A, del 1 al 5; 6 se va; FFh, otra cosa
	pop bc			;8129
	cp 006h		;812a
	jp z,compra_la_pocima_p4		;812c
	cp 0ffh		;812f
	jr nz,un_articulo_de_botica_p1		;8131
	djnz un_articulo_de_botica		;8133
	jr botica_p1		;8135
un_articulo_de_botica_p1:
	ld (0e804h),a		;8137   ; cual del grupo
	call le_llega		;813a   ; acarreo, si no tiene bastante
	jr c,un_articulo_de_botica		;813d   ; sigue ensenando
	call quien_lo_va_a_llevar		;813f   ; A, quien se lo pone
	ld a,(0e805h)		;8142   ; quien se lo queda
	cp 006h		;8145
	jp z,compra_la_pocima_p4		;8147
	cp 0ffh		;814a
	jr z,un_articulo_de_botica		;814c   ; sigue ensenando
	call ficha_de		;814e   ; IX, los datos del numero A
	ld a,(0e806h)		;8151   ; que articulo
	cp 001h		;8154
	jr z,compra_la_pocima		;8156
	ld a,(ix+024h)		;8158   ; sin frasco no hay pocima
	or a			;815b
	jr z,compra_el_frasco		;815c
	push bc			;815e
	call borra_los_mensajes		;815f   ; cinco filas
	ld hl,08229h		;8162   ; un texto vacio
	call escribe_un_mensaje		;8165   ; el primer byte es la fila
	push ix		;8168
	pop hl			;816a
	call escribe_hasta_el_cero_2		;816b   ; lo escribe
	ld hl,0823dh		;816e   ; "は すでに ようきを もっています。"
	call escribe_hasta_el_cero_2		;8171   ; lo escribe
	call espera_ANY_KEY		;8174   ; pone [ANY KEY] y espera una tecla
	call borra_los_mensajes		;8177   ; cinco filas
	ld hl,083f0h		;817a   ; "[ANY KEY] Next Item [L] Leave"
	call escribe_un_mensaje		;817d   ; el primer byte es la fila
	pop bc			;8180
	jp un_articulo_de_botica		;8181   ; sigue ensenando
compra_el_frasco:
	ld (ix+024h),001h		;8184   ; sus pocimas: 0, ni frasco
	jr compra_la_pocima_p3		;8188
compra_la_pocima:
	ld a,(ix+024h)		;818a   ; sus pocimas: 0, ni frasco
	or a			;818d
	jr nz,compra_la_pocima_p1		;818e
	push bc			;8190
	call borra_los_mensajes		;8191   ; cinco filas
	ld hl,08229h		;8194   ; un texto vacio
	call escribe_un_mensaje		;8197   ; el primer byte es la fila
	push ix		;819a
	pop hl			;819c
	call escribe_hasta_el_cero_2		;819d   ; lo escribe
	ld hl,0822dh		;81a0   ; "は ようきを もっていません。"
	call escribe_hasta_el_cero_2		;81a3   ; lo escribe
	call espera_ANY_KEY		;81a6   ; pone [ANY KEY] y espera una tecla
	call borra_los_mensajes		;81a9   ; cinco filas
	ld hl,083f0h		;81ac   ; "[ANY KEY] Next Item [L] Leave"
	call escribe_un_mensaje		;81af   ; el primer byte es la fila
	pop bc			;81b2
	jp un_articulo_de_botica		;81b3   ; sigue ensenando
compra_la_pocima_p1:
	cp 006h		;81b6   ; cinco pocimas es lo mas
	jr nz,compra_la_pocima_p2		;81b8
	push bc			;81ba
	call borra_los_mensajes		;81bb   ; cinco filas
	ld hl,08229h		;81be   ; un texto vacio
	call escribe_un_mensaje		;81c1   ; el primer byte es la fila
	push ix		;81c4
	pop hl			;81c6
	call escribe_hasta_el_cero_2		;81c7   ; lo escribe
	ld hl,08256h		;81ca   ; "の ようきには もうはいりません。"
	call escribe_hasta_el_cero_2		;81cd   ; lo escribe
	call espera_ANY_KEY		;81d0   ; pone [ANY KEY] y espera una tecla
	call borra_los_mensajes		;81d3   ; cinco filas
	ld hl,083f0h		;81d6   ; "[ANY KEY] Next Item [L] Leave"
	call escribe_un_mensaje		;81d9   ; el primer byte es la fila
	pop bc			;81dc
	jp un_articulo_de_botica		;81dd   ; sigue ensenando
compra_la_pocima_p2:
	inc a			;81e0
	ld (ix+024h),a		;81e1   ; sus pocimas: 0, ni frasco
compra_la_pocima_p3:
	call paga		;81e4   ; le quita el precio y ensena lo que queda
	jp un_articulo_de_botica		;81e7   ; sigue ensenando
compra_la_pocima_p4:
	jp sale_a_la_calle		;81ea   ; un paso atras, sin girarse

; ----------------------------------------------------------------------
; DATOS mensaje_81ed: "いらっしゃいませ。 わたし Pandora やくざいしよ。 くすりと その ようきを おいてます。"
;   0x81ed..0x8229  (60 bytes)
DATA_mensaje_81ed:
	defb 012h,020h,020h,0b2h,0d7h,0afh,0bch,0ach,0b2h,0cfh,0beh,0a1h,020h,0dch,0c0h,0bch	; 81ed  .  ......... ...
	defb 020h,050h,061h,06eh,064h,06fh,072h,061h,00dh,020h,020h,020h,0d4h,0b8h,0bbh,0deh	; 81fd   Pandora.   ....
	defb 0b2h,0bch,0d6h,0a1h,00dh,020h,020h,020h,0b8h,0bdh,0d8h,0c4h,020h,0bfh,0c9h,020h	; 820d  .....   .... .. 
	defb 0d6h,0b3h,0b7h,0a6h,020h,0b5h,0b2h,0c3h,0cfh,0bdh,0a1h,000h	; 821d  .... .......

; ----------------------------------------------------------------------
; DATOS mensaje_8229: un texto vacio
;   0x8229..0x822d  (4 bytes)
DATA_mensaje_8229:
	defb 013h,020h,020h,000h	; 8229

; ----------------------------------------------------------------------
; DATOS mensaje_822d: "は ようきを もっていません。"
;   0x822d..0x823d  (16 bytes)
DATA_mensaje_822d:
	defb 0cah,020h,0d6h,0b3h,0b7h,0a6h,020h,0d3h,0afh,0c3h,0b2h,0cfh,0beh,0ddh,0a1h,000h	; 822d  . .... .........

; ----------------------------------------------------------------------
; DATOS mensaje_823d: "は すでに ようきを もっています。"
;   0x823d..0x8256  (25 bytes)
DATA_mensaje_823d:
	defb 0cah,020h,00dh,00dh,020h,020h,020h,0bdh,0c3h,0deh,0c6h,020h,0d6h,0b3h,0b7h,0a6h	; 823d  . ..   .... ....
	defb 020h,0d3h,0afh,0c3h,0b2h,0cfh,0bdh,0a1h,000h	; 824d   ........

; ----------------------------------------------------------------------
; DATOS mensaje_8256: "の ようきには もうはいりません。"
;   0x8256..0x8268  (18 bytes)
DATA_mensaje_8256:
	defb 0c9h,020h,0d6h,0b3h,0b7h,0c6h,0cah,020h,0d3h,0b3h,0cah,0b2h,0d8h,0cfh,0beh,0ddh	; 8256  . ..... ........
	defb 0a1h,000h	; 8266

; ----------------------------------------------------------------------
; DATOS articulos_de_la_botica: Precio y letrero de cada uno
;   0x8268..0x8288  (32 bytes)
DATA_articulos_de_la_botica:
	defb 037h,000h,0b8h,0bdh,0d8h,0cah,020h,035h,035h,020h,047h,02eh,050h,02eh,000h,001h	; 8268  7..... 55 G.P...
	defb 023h,000h,0d6h,0b3h,0b7h,0cah,020h,033h,035h,020h,047h,02eh,050h,02eh,000h,001h	; 8278  #..... 35 G.P...

; ======================================================================
; CODIGO 0x8288..0x8328  (160 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== LAS TIENDAS =====
; ----------------------------------------------------------------------
armeria:		; Blick Armstrong: armaduras
	call borra_lo_de_abajo		;8288   ; limpia el texto y los mensajes
	xor a			;828b
	call ficha_de		;828c   ; IX, los datos del numero A
	ld (ix+012h),000h		;828f   ; su cabeza
	ld (ix+013h),000h		;8293   ; su ropa
	call dibuja_al_tendero		;8297   ; el tendero, sin nada en las manos
	ld hl,0839dh		;829a   ; "ようこそ いらっしゃいませ。 わたしは Blick Armstrong と もうします。"
	call saluda		;829d   ; el saludo, y espera
armeria_p1:
	ld b,005h		;82a0
una_armadura:
	push bc			;82a2
	xor a			;82a3
	call ficha_de		;82a4   ; IX, los datos del numero A
	pop bc			;82a7
	push bc			;82a8
	ld a,006h		;82a9
	sub b			;82ab
	ld (ix+016h),a		;82ac   ; su armadura
	ld (0e806h),a		;82af   ; que articulo
	call borra_el_mostrador		;82b2   ; limpia el nombre del articulo
	ld de,08328h		;82b5   ; articulos de la armeria
	call ensena_el_articulo		;82b8   ; nombre y precio
	call elige_comprador		;82bb   ; A, del 1 al 5; 6 se va; FFh, otra cosa
	pop bc			;82be
	cp 006h		;82bf
	jr z,una_armadura_p2		;82c1
	cp 0ffh		;82c3
	jr nz,una_armadura_p1		;82c5
	djnz una_armadura		;82c7
	jr armeria_p1		;82c9
una_armadura_p1:
	ld (0e804h),a		;82cb   ; cual del grupo
	call le_llega		;82ce   ; acarreo, si no tiene bastante
	jr c,una_armadura		;82d1
	call quien_lo_va_a_llevar		;82d3   ; A, quien se lo pone
	ld a,(0e805h)		;82d6   ; quien se lo queda
	cp 006h		;82d9
	jr z,una_armadura_p2		;82db
	cp 0ffh		;82dd
	jr z,una_armadura		;82df
	push bc			;82e1
	call ficha_de		;82e2   ; IX, los datos del numero A
	ld a,(0e806h)		;82e5   ; que articulo
	ld (ix+016h),a		;82e8   ; su armadura
	call dibuja_al_grupo		;82eb   ; las figuras, como van vestidas ahora
	call paga		;82ee   ; le quita el precio y ensena lo que queda
	pop bc			;82f1
	jr una_armadura		;82f2
una_armadura_p2:
	jp sale_a_la_calle		;82f4   ; un paso atras, sin girarse
borra_el_mostrador:		; limpia el nombre del articulo
	push bc			;82f7
	ld hl,(0f3cbh)		;82f8   ; la tabla de los dibujos de los caracteres
	ld de,01210h		;82fb   ; fila 18, punto 16
	add hl,de			;82fe
	ld bc,000e0h		;82ff
	xor a			;8302   ; nada
	call 00056h		;8303   ; BIOS FILVRM - Fills VRAM with value
	ld de,00100h		;8306   ; una fila mas abajo
	add hl,de			;8309
	ld bc,000e0h		;830a
	xor a			;830d   ; nada
	call 00056h		;830e   ; BIOS FILVRM - Fills VRAM with value
	pop bc			;8311
	ret			;8312
busca_el_articulo:		; DE, el numero A de la lista
	dec a			;8313
	ret z			;8314
	ld b,a			;8315
busca_el_articulo_p1:
	ld a,(de)			;8316
	or a			;8317
	jr z,busca_el_articulo_p3		;8318
	inc de			;831a
	jr busca_el_articulo_p1		;831b
busca_el_articulo_p2:
	inc de			;831d
	ld a,b			;831e
	jr busca_el_articulo		;831f   ; DE, el numero A de la lista
busca_el_articulo_p3:
	inc de			;8321
	ld a,(de)			;8322
	dec a			;8323
	jr z,busca_el_articulo_p2		;8324
	jr busca_el_articulo_p1		;8326

; ----------------------------------------------------------------------
; DATOS articulos_de_la_armeria: Cinco: precio y letrero
;   0x8328..0x839d  (117 bytes)
DATA_articulos_de_la_armeria:
	defb 028h,000h,04ch,065h,061h,074h,068h,065h,072h,020h,028h,034h,030h,020h,047h,02eh	; 8328  (.Leather (40 G.
	defb 050h,02eh,029h,000h,001h,0a0h,000h,048h,061h,075h,062h,065h,072h,06bh,020h,028h	; 8338  P.)....Hauberk (
	defb 031h,036h,030h,020h,047h,02eh,050h,02eh,029h,000h,001h,080h,002h,048h,061h,06ch	; 8348  160 G.P.)....Hal
	defb 066h,020h,070h,06ch,061h,074h,065h,020h,028h,036h,034h,030h,020h,047h,02eh,050h	; 8358  f plate (640 G.P
	defb 02eh,029h,000h,001h,000h,00ah,046h,075h,06ch,06ch,020h,070h,06ch,061h,074h,065h	; 8368  .)....Full plate
	defb 020h,028h,032h,035h,036h,030h,020h,047h,02eh,050h,02eh,029h,000h,001h,000h,028h	; 8378   (2560 G.P.)...(
	defb 054h,061h,062h,061h,072h,064h,020h,028h,031h,030h,032h,034h,030h,020h,047h,02eh	; 8388  Tabard (10240 G.
	defb 050h,02eh,029h,000h,001h	; 8398

; ----------------------------------------------------------------------
; DATOS mensaje_839d: "ようこそ いらっしゃいませ。 わたしは Blick Armstrong と もうします。"
;   0x839d..0x83d1  (52 bytes)
DATA_mensaje_839d:
	defb 012h,020h,020h,0d6h,0b3h,0bah,0bfh,020h,0b2h,0d7h,0afh,0bch,0ach,0b2h,0cfh,0beh	; 839d  .  .... ........
	defb 0a1h,020h,0dch,0c0h,0bch,0cah,00dh,00dh,020h,020h,020h,042h,06ch,069h,063h,06bh	; 83ad  . ......   Blick
	defb 020h,041h,072h,06dh,073h,074h,072h,06fh,06eh,067h,020h,0c4h,020h,0d3h,0b3h,0bch	; 83bd   Armstrong . ...
	defb 0cfh,0bdh,0a1h,000h	; 83cd

; ----------------------------------------------------------------------
; DATOS mensaje_83d1: un texto vacio
;   0x83d1..0x83d4  (3 bytes)
DATA_mensaje_83d1:
	defb 012h,020h,000h	; 83d1

; ----------------------------------------------------------------------
; DATOS mensaje_83d4: "です。 どなたが おかいに なりますか ?"
;   0x83d4..0x83f0  (28 bytes)
DATA_mensaje_83d4:
	defb 020h,0c3h,0deh,0bdh,0a1h,00dh,020h,020h,0c4h,0deh,0c5h,0c0h,0b6h,0deh,020h,0b5h	; 83d4   .....  ...... .
	defb 0b6h,0b2h,0c6h,020h,0c5h,0d8h,0cfh,0bdh,0b6h,020h,03fh,000h	; 83e4  ... ..... ?.

; ----------------------------------------------------------------------
; DATOS mensaje_83f0: "[ANY KEY] Next Item [L] Leave"
;   0x83f0..0x8422  (50 bytes)
DATA_mensaje_83f0:
	defb 015h,020h,020h,020h,020h,020h,020h,05bh,041h,04eh,059h,020h,04bh,045h,059h,05dh	; 83f0  .      [ANY KEY]
	defb 020h,04eh,065h,078h,074h,020h,049h,074h,065h,06dh,00dh,020h,020h,020h,020h,020h	; 8400   Next Item.     
	defb 020h,020h,05bh,04ch,05dh,020h,020h,020h,020h,020h,020h,020h,04ch,065h,061h,076h	; 8410    [L]       Leav
	defb 065h,000h	; 8420

; ----------------------------------------------------------------------
; DATOS mensaje_8422: "どなたが おつかいに なりますか ?"
;   0x8422..0x8439  (23 bytes)
DATA_mensaje_8422:
	defb 013h,020h,0c4h,0deh,0c5h,0c0h,0b6h,0deh,020h,0b5h,0c2h,0b6h,0b2h,0c6h,020h,0c5h	; 8422  . ...... ..... .
	defb 0d8h,0cfh,0bdh,0b6h,020h,03fh,000h	; 8432

; ----------------------------------------------------------------------
; DATOS mensaje_8439: un texto vacio
;   0x8439..0x843d  (4 bytes)
DATA_mensaje_8439:
	defb 013h,020h,020h,000h	; 8439

; ----------------------------------------------------------------------
; DATOS mensaje_843d: "さん おかねが たりません。"
;   0x843d..0x8452  (21 bytes)
DATA_mensaje_843d:
	defb 020h,0bbh,0ddh,00dh,00dh,020h,020h,020h,0b5h,0b6h,0c8h,0b6h,0deh,020h,0c0h,0d8h	; 843d   ....   ..... ..
	defb 0cfh,0beh,0ddh,0a1h,000h	; 844d

; ======================================================================
; CODIGO 0x8452..0x8553  (257 bytes)
; ======================================================================


dibuja_al_tendero:		; el tendero, sin nada en las manos
	xor a			;8452
	call ficha_de		;8453   ; IX, los datos del numero A
	ld (ix+010h),000h		;8456   ; su arma
	ld (ix+015h),000h		;845a   ; su casco
	ld (ix+016h),000h		;845e   ; su armadura
	ld (ix+014h),000h		;8462   ; su escudo
	call pinta_al_tendero		;8466   ; el tendero, con lo que tenga puesto
	ret			;8469
pinta_al_tendero:		; el tendero, con lo que tenga puesto
	ld hl,(0f3cbh)		;846a   ; la tabla de los dibujos de los caracteres
	ld de,00db8h		;846d   ; fila 13, punto 184
	add hl,de			;8470
	xor a			;8471   ; a cero
	ld (0e8b1h),a		;8472   ; cual se dibuja, o en que fila esta la flecha
	call dibuja_la_cabeza		;8475   ; o el casco
	call dibuja_el_cuerpo		;8478   ; ropa o armadura
	call dibuja_las_manos		;847b   ; arma y escudo
	ret			;847e
ensena_el_articulo:		; nombre y precio
	push de			;847f
	ld hl,083d1h		;8480   ; un texto vacio
	call escribe_un_mensaje		;8483   ; el primer byte es la fila
	call pinta_al_tendero		;8486   ; el tendero, con lo que tenga puesto
	pop de			;8489
	ld a,(0e806h)		;848a   ; que articulo
	call busca_el_articulo		;848d   ; DE, el numero A de la lista
	ld a,(de)			;8490
	ld (0e807h),a		;8491   ; el precio, o el numero tecleado
	inc de			;8494
	ld a,(de)			;8495
	ld (0e808h),a		;8496   ; el precio, o el numero tecleado
	inc de			;8499
	ex de,hl			;849a
	call escribe_hasta_el_cero_2		;849b   ; lo escribe
	ld hl,083d4h		;849e   ; "です。 どなたが おかいに なりますか ?"
	call escribe_hasta_el_cero_2		;84a1   ; lo escribe
	ret			;84a4
le_llega:		; acarreo, si no tiene bastante
	push bc			;84a5
	call cuenta_el_dinero		;84a6   ; HL, lo que le quedaria
	jr nc,le_llega_p1		;84a9
	call borra_los_mensajes		;84ab   ; cinco filas
	ld hl,08439h		;84ae   ; un texto vacio
	call escribe_un_mensaje		;84b1   ; el primer byte es la fila
	push ix		;84b4
	pop hl			;84b6
	call escribe_hasta_el_cero_2		;84b7   ; lo escribe
	ld hl,0843dh		;84ba   ; "さん おかねが たりません。"
	call escribe_hasta_el_cero_2		;84bd   ; lo escribe
	call espera_ANY_KEY		;84c0   ; pone [ANY KEY] y espera una tecla
	call borra_los_mensajes		;84c3   ; cinco filas
	ld hl,083f0h		;84c6   ; "[ANY KEY] Next Item [L] Leave"
	call escribe_un_mensaje		;84c9   ; el primer byte es la fila
	pop bc			;84cc
	scf			;84cd
	ret			;84ce
le_llega_p1:
	pop bc			;84cf
	ret			;84d0
quien_lo_va_a_llevar:		; A, quien se lo pone
	push bc			;84d1
	call borra_el_mostrador		;84d2   ; limpia el nombre del articulo
	ld hl,08422h		;84d5   ; "どなたが おつかいに なりますか ?"
	call escribe_un_mensaje		;84d8   ; el primer byte es la fila
	call elige_comprador		;84db   ; A, del 1 al 5; 6 se va; FFh, otra cosa
	ld (0e805h),a		;84de   ; quien se lo queda
	pop bc			;84e1
	ret			;84e2
paga:		; le quita el precio y ensena lo que queda
	push bc			;84e3
	call cuenta_el_dinero		;84e4   ; HL, lo que le quedaria
	ld (ix+020h),l		;84e7   ; su dinero, byte bajo
	ld (ix+021h),h		;84ea   ; su dinero, byte alto
	call dinero_a_la_vista		;84ed   ; el dinero de cada uno, en la vista
	pop bc			;84f0
	ret			;84f1
cuenta_el_dinero:		; HL, lo que le quedaria
	ld a,(0e804h)		;84f2   ; cual del grupo
	call ficha_de		;84f5   ; IX, los datos del numero A
	ld l,(ix+020h)		;84f8   ; su dinero, byte bajo
	ld h,(ix+021h)		;84fb   ; su dinero, byte alto
	ld de,(0e807h)		;84fe   ; el precio, o el numero tecleado
	or a			;8502   ; sin acarreo, para restar
	sbc hl,de		;8503
	ret			;8505
saluda:		; el saludo, y espera
	call escribe_un_mensaje		;8506   ; el primer byte es la fila
	call espera_ANY_KEY		;8509   ; pone [ANY KEY] y espera una tecla
	call borra_los_mensajes		;850c   ; cinco filas
	call dinero_a_la_vista		;850f   ; el dinero de cada uno, en la vista
	ld hl,083f0h		;8512   ; "[ANY KEY] Next Item [L] Leave"
	call escribe_un_mensaje		;8515   ; el primer byte es la fila
	ret			;8518
dinero_a_la_vista:		; el dinero de cada uno, en la vista
	call borra_el_dibujo		;8519   ; diez filas de doce caracteres
	ld hl,08555h		;851c   ; un texto vacio
	call escribe_un_mensaje		;851f   ; el primer byte es la fila
	ld a,(0e8b3h)		;8522   ; cuantos son en el grupo
	ld b,a			;8525
	ld c,001h		;8526
	ld d,000h		;8528
dinero_a_la_vista_p1:
	push bc			;852a
	push de			;852b
	ld a,090h		;852c   ; columna 144
	ld (0fcb7h),a		;852e
	ld a,c			;8531
	call ficha_de		;8532   ; IX, los datos del numero A
	call escribe_su_dinero		;8535   ; en cinco cifras
	ld hl,08553h		;8538   ; ":"
	call escribe_hasta_el_cero_2		;853b   ; lo escribe
	pop de			;853e
	inc d			;853f
	push de			;8540
	ld a,d			;8541
	add a,030h		;8542   ; del numero a la tecla
	call escribe_una_letra		;8544   ; una letra, donde toque
	ld hl,08558h		;8547   ; un texto vacio
	call escribe_hasta_el_cero_2		;854a   ; lo escribe
	pop de			;854d
	pop bc			;854e
	inc c			;854f
	djnz dinero_a_la_vista_p1		;8550
	ret			;8552

; ----------------------------------------------------------------------
; DATOS mensaje_8553: ":"
;   0x8553..0x8555  (2 bytes)
DATA_mensaje_8553:
	defb 03ah,000h	; 8553

; ----------------------------------------------------------------------
; DATOS mensaje_8555: un texto vacio
;   0x8555..0x8558  (3 bytes)
DATA_mensaje_8555:
	defb 001h,020h,000h	; 8555

; ----------------------------------------------------------------------
; DATOS mensaje_8558: un texto vacio
;   0x8558..0x855b  (3 bytes)
DATA_mensaje_8558:
	defb 00dh,00dh,000h	; 8558

; ======================================================================
; CODIGO 0x855b..0x8573  (24 bytes)
; ======================================================================


espera_ANY_KEY:		; pone [ANY KEY] y espera una tecla
	ld hl,08573h		;855b   ; un texto vacio
	call escribe_un_mensaje		;855e   ; el primer byte es la fila
	ld a,0a8h		;8561   ; columna 168
	ld (0fcb7h),a		;8563
	ld hl,08576h		;8566   ; "[ANY KEY]"
	call escribe_hasta_el_cero_2		;8569   ; lo escribe
	call 00156h		;856c   ; BIOS KILBUF - Clears keyboard buffer
	call 0009fh		;856f   ; BIOS CHGET - One character input (waiting)
	ret			;8572

; ----------------------------------------------------------------------
; DATOS mensaje_8573: un texto vacio
;   0x8573..0x8576  (3 bytes)
DATA_mensaje_8573:
	defb 016h,020h,000h	; 8573

; ----------------------------------------------------------------------
; DATOS mensaje_8576: "[ANY KEY]"
;   0x8576..0x8580  (10 bytes)
DATA_mensaje_8576:
	defb 05bh,041h,04eh,059h,020h,04bh,045h,059h,05dh,000h	; 8576  [ANY KEY].

; ======================================================================
; CODIGO 0x8580..0x85fc  (124 bytes)
; ======================================================================


escudos:		; Hrolf Battershield
	call borra_lo_de_abajo		;8580   ; limpia el texto y los mensajes
	xor a			;8583
	call ficha_de		;8584   ; IX, los datos del numero A
	ld (ix+012h),003h		;8587   ; su cabeza
	ld (ix+013h),003h		;858b   ; su ropa
	call dibuja_al_tendero		;858f   ; el tendero, sin nada en las manos
	ld hl,085fch		;8592   ; "おれは この くに いちばんの Shield メーカー Hrolf Battershield だ。 なにか かってけよ。"
	call saluda		;8595   ; el saludo, y espera
escudos_p1:
	ld b,003h		;8598
un_escudo:
	push bc			;859a
	xor a			;859b
	call ficha_de		;859c   ; IX, los datos del numero A
	pop bc			;859f
	push bc			;85a0
	ld a,004h		;85a1
	sub b			;85a3
	ld (ix+014h),a		;85a4   ; su escudo
	ld (0e806h),a		;85a7   ; que articulo
	call borra_el_mostrador		;85aa   ; limpia el nombre del articulo
	ld de,0864ah		;85ad   ; articulos de los escudos
	call ensena_el_articulo		;85b0   ; nombre y precio
	call elige_comprador		;85b3   ; A, del 1 al 5; 6 se va; FFh, otra cosa
	pop bc			;85b6
	cp 006h		;85b7
	jr z,un_escudo_p3		;85b9
	cp 0ffh		;85bb
	jr nz,un_escudo_p1		;85bd
	djnz un_escudo		;85bf
	jr escudos_p1		;85c1
un_escudo_p1:
	ld (0e804h),a		;85c3   ; cual del grupo
	call le_llega		;85c6   ; acarreo, si no tiene bastante
	jr c,un_escudo		;85c9
	call quien_lo_va_a_llevar		;85cb   ; A, quien se lo pone
	ld a,(0e805h)		;85ce   ; quien se lo queda
	cp 006h		;85d1
	jr z,un_escudo_p3		;85d3
	cp 0ffh		;85d5
	jr z,un_escudo		;85d7
	call arma_de_dos_manos		;85d9   ; Z, si no puede llevar escudo
	jr nz,un_escudo_p2		;85dc
	call deja_el_arma		;85de   ; pregunta si la deja; Z, si
	jr nz,un_escudo		;85e1
un_escudo_p2:
	push bc			;85e3
	ld a,(0e805h)		;85e4   ; quien se lo queda
	call ficha_de		;85e7   ; IX, los datos del numero A
	ld a,(0e806h)		;85ea   ; que articulo
	ld (ix+014h),a		;85ed   ; su escudo
	call dibuja_al_grupo		;85f0   ; las figuras, como van vestidas ahora
	call paga		;85f3   ; le quita el precio y ensena lo que queda
	pop bc			;85f6
	jr un_escudo		;85f7
un_escudo_p3:
	jp sale_a_la_calle		;85f9   ; un paso atras, sin girarse

; ----------------------------------------------------------------------
; DATOS mensaje_85fc: "おれは この くに いちばんの Shield メーカー Hrolf Battershield だ。 なにか
;   かってけよ。"
;   0x85fc..0x864a  (78 bytes)
DATA_mensaje_85fc:
	defb 012h,020h,020h,0b5h,0dah,0cah,020h,0bah,0c9h,020h,0b8h,0c6h,020h,0b2h,0c1h,0cah	; 85fc  .  ... .. .. ...
	defb 0deh,0ddh,0c9h,00dh,020h,020h,020h,053h,068h,069h,065h,06ch,064h,020h,05ch,0d2h	; 860c  ....   Shield \.
	defb 0b0h,0b6h,0b0h,05ch,020h,00dh,020h,020h,020h,048h,072h,06fh,06ch,066h,020h,042h	; 861c  ...\ .   Hrolf B
	defb 061h,074h,074h,065h,072h,073h,068h,069h,065h,06ch,064h,020h,0c0h,0deh,0a1h,00dh	; 862c  attershield ....
	defb 020h,020h,020h,0c5h,0c6h,0b6h,020h,0b6h,0afh,0c3h,0b9h,0d6h,0a1h,000h	; 863c     ... .......

; ----------------------------------------------------------------------
; DATOS articulos_de_los_escudos: Tres: precio y letrero
;   0x864a..0x868f  (69 bytes)
DATA_articulos_de_los_escudos:
	defb 01eh,000h,053h,02dh,073h,068h,069h,065h,06ch,064h,020h,028h,033h,030h,020h,047h	; 864a  ..S-shield (30 G
	defb 02eh,050h,02eh,029h,000h,001h,00eh,001h,04dh,02dh,073h,068h,069h,065h,06ch,064h	; 865a  .P.)....M-shield
	defb 020h,028h,032h,037h,030h,020h,047h,02eh,050h,02eh,029h,000h,001h,07eh,009h,04ch	; 866a   (270 G.P.)..~.L
	defb 02dh,073h,068h,069h,065h,06ch,064h,020h,028h,032h,034h,033h,030h,020h,047h,02eh	; 867a  -shield (2430 G.
	defb 050h,02eh,029h,000h,001h	; 868a

; ======================================================================
; CODIGO 0x868f..0x86d5  (70 bytes)
; ======================================================================


arma_de_dos_manos:		; Z, si no puede llevar escudo
	ld a,(0e805h)		;868f   ; quien se lo queda
	push bc			;8692
	call ficha_de		;8693   ; IX, los datos del numero A
	pop bc			;8696
	ld a,(ix+010h)		;8697   ; su arma
	cp 006h		;869a
	ret z			;869c
	cp 008h		;869d
	ret z			;869f
	cp 009h		;86a0
	ret z			;86a2
	ld a,001h		;86a3
	or a			;86a5
	ret			;86a6
deja_el_arma:		; pregunta si la deja; Z, si
	push bc			;86a7
	call borra_los_mensajes		;86a8   ; cinco filas
	ld hl,086d5h		;86ab   ; "あなたの Weaponは りょうてで もつ ものです。 Weaponを てばなしますか ? [Y/N]"
	call escribe_un_mensaje		;86ae   ; el primer byte es la fila
	call si_o_no		;86b1   ; Z, si
	jr z,deja_el_arma_p2		;86b4
	call borra_los_mensajes		;86b6   ; cinco filas
	ld hl,083f0h		;86b9   ; "[ANY KEY] Next Item [L] Leave"
	call escribe_un_mensaje		;86bc   ; el primer byte es la fila
	ld a,001h		;86bf
	or a			;86c1
deja_el_arma_p1:
	pop bc			;86c2
	ret			;86c3
deja_el_arma_p2:
	call borra_los_mensajes		;86c4   ; cinco filas
	xor a			;86c7
	ld (ix+010h),a		;86c8   ; su arma
	ld hl,083f0h		;86cb   ; "[ANY KEY] Next Item [L] Leave"
	call escribe_un_mensaje		;86ce   ; el primer byte es la fila
	xor a			;86d1
	or a			;86d2
	jr deja_el_arma_p1		;86d3

; ----------------------------------------------------------------------
; DATOS mensaje_86d5: "あなたの Weaponは りょうてで もつ ものです。 Weaponを てばなしますか ? [Y/N]"
;   0x86d5..0x8717  (66 bytes)
DATA_mensaje_86d5:
	defb 012h,020h,020h,0b1h,0c5h,0c0h,0c9h,020h,057h,065h,061h,070h,06fh,06eh,0cah,020h	; 86d5  .  .... Weapon. 
	defb 0d8h,0aeh,0b3h,0c3h,0c3h,0deh,00dh,00dh,020h,020h,020h,0d3h,0c2h,020h,0d3h,0c9h	; 86e5  ........   .. ..
	defb 0c3h,0deh,0bdh,0a1h,00dh,00dh,020h,020h,020h,057h,065h,061h,070h,06fh,06eh,0a6h	; 86f5  ......   Weapon.
	defb 020h,0c3h,0cah,0deh,0c5h,0bch,0cfh,0bdh,0b6h,020h,03fh,020h,05bh,059h,02fh,04eh	; 8705   ........ ? [Y/N
	defb 05dh,000h	; 8715

; ======================================================================
; CODIGO 0x8717..0x8793  (124 bytes)
; ======================================================================


tienda_de_armas:		; Darnoc
	call borra_lo_de_abajo		;8717   ; limpia el texto y los mensajes
	xor a			;871a
	call ficha_de		;871b   ; IX, los datos del numero A
	ld (ix+012h),002h		;871e   ; su cabeza
	ld (ix+013h),002h		;8722   ; su ropa
	call dibuja_al_tendero		;8726   ; el tendero, sin nada en las manos
	ld hl,08793h		;8729   ; "いらっしゃいませ。 Darnoc ぶき せんもんで ございます。"
	call saluda		;872c   ; el saludo, y espera
tienda_de_armas_p1:
	ld b,009h		;872f
un_arma:
	push bc			;8731
	xor a			;8732
	call ficha_de		;8733   ; IX, los datos del numero A
	pop bc			;8736
	push bc			;8737
	ld a,00ah		;8738
	sub b			;873a
	ld (0e806h),a		;873b   ; que articulo
	ld (ix+010h),a		;873e   ; su arma
	call borra_el_mostrador		;8741   ; limpia el nombre del articulo
	ld de,087bfh		;8744   ; articulos de las armas
	call ensena_el_articulo		;8747   ; nombre y precio
	call elige_comprador		;874a   ; A, del 1 al 5; 6 se va; FFh, otra cosa
	pop bc			;874d
	cp 006h		;874e
	jr z,un_arma_p3		;8750
	cp 0ffh		;8752
	jr nz,un_arma_p1		;8754
	djnz un_arma		;8756
	jr tienda_de_armas_p1		;8758
un_arma_p1:
	ld (0e804h),a		;875a   ; cual del grupo
	call le_llega		;875d   ; acarreo, si no tiene bastante
	jr c,un_arma		;8760
	call quien_lo_va_a_llevar		;8762   ; A, quien se lo pone
	ld a,(0e805h)		;8765   ; quien se lo queda
	cp 006h		;8768
	jr z,un_arma_p3		;876a
	cp 0ffh		;876c
	jr z,un_arma		;876e
	call lleva_escudo		;8770   ; Z, si el arma es de dos manos y lo lleva
	jr nz,un_arma_p2		;8773
	call deja_el_escudo_en_la_tienda		;8775   ; pregunta si lo deja; Z, si
	jr nz,un_arma		;8778
un_arma_p2:
	push bc			;877a
	ld a,(0e805h)		;877b   ; quien se lo queda
	call ficha_de		;877e   ; IX, los datos del numero A
	ld a,(0e806h)		;8781   ; que articulo
	ld (ix+010h),a		;8784   ; su arma
	call dibuja_al_grupo		;8787   ; las figuras, como van vestidas ahora
	call paga		;878a   ; le quita el precio y ensena lo que queda
	pop bc			;878d
	jr un_arma		;878e
un_arma_p3:
	jp sale_a_la_calle		;8790   ; un paso atras, sin girarse

; ----------------------------------------------------------------------
; DATOS mensaje_8793: "いらっしゃいませ。 Darnoc ぶき せんもんで ございます。"
;   0x8793..0x87bf  (44 bytes)
DATA_mensaje_8793:
	defb 012h,020h,020h,0b2h,0d7h,0afh,0bch,0ach,0b2h,0cfh,0beh,0a1h,00dh,00dh,020h,020h	; 8793  .  ...........  
	defb 020h,044h,061h,072h,06eh,06fh,063h,020h,0cch,0deh,0b7h,020h,0beh,0ddh,0d3h,0ddh	; 87a3   Darnoc ... ....
	defb 0c3h,0deh,020h,0bah,0deh,0bbh,0deh,0b2h,0cfh,0bdh,0a1h,000h	; 87b3  .. .........

; ----------------------------------------------------------------------
; DATOS articulos_de_las_armas: Nueve: precio y letrero
;   0x87bf..0x8881  (194 bytes)
DATA_articulos_de_las_armas:
	defb 00ah,000h,04bh,06eh,069h,066h,065h,020h,028h,031h,030h,020h,047h,02eh,050h,02eh	; 87bf  ..Knife (10 G.P.
	defb 029h,000h,001h,014h,000h,043h,06ch,075h,062h,020h,028h,032h,030h,020h,047h,02eh	; 87cf  )....Club (20 G.
	defb 050h,02eh,029h,000h,001h,028h,000h,04dh,061h,063h,065h,020h,028h,034h,030h,020h	; 87df  P.)..(.Mace (40 
	defb 047h,02eh,050h,02eh,029h,000h,001h,050h,000h,053h,068h,06fh,072h,074h,020h,073h	; 87ef  G.P.)..P.Short s
	defb 077h,06fh,072h,064h,020h,028h,038h,030h,020h,047h,02eh,050h,02eh,029h,000h,001h	; 87ff  word (80 G.P.)..
	defb 0a0h,000h,041h,078h,065h,020h,028h,031h,036h,030h,020h,047h,02eh,050h,02eh,029h	; 880f  ..Axe (160 G.P.)
	defb 000h,001h,040h,001h,053h,070h,065h,061h,072h,020h,028h,033h,032h,030h,020h,047h	; 881f  ..@.Spear (320 G
	defb 02eh,050h,02eh,029h,000h,001h,080h,002h,042h,072h,06fh,061h,064h,020h,073h,077h	; 882f  .P.)....Broad sw
	defb 06fh,072h,064h,020h,028h,036h,034h,030h,020h,047h,02eh,050h,02eh,029h,000h,001h	; 883f  ord (640 G.P.)..
	defb 000h,005h,043h,06ch,061h,079h,06dh,06fh,072h,065h,020h,028h,031h,032h,038h,030h	; 884f  ..Claymore (1280
	defb 020h,047h,02eh,050h,02eh,029h,000h,001h,000h,00ah,042h,061h,074h,074h,06ch,065h	; 885f   G.P.)....Battle
	defb 020h,061h,078h,065h,020h,028h,032h,035h,036h,030h,020h,047h,02eh,050h,02eh,029h	; 886f   axe (2560 G.P.)
	defb 000h,001h	; 887f

; ======================================================================
; CODIGO 0x8881..0x88e7  (102 bytes)
; ======================================================================


lleva_escudo:		; Z, si el arma es de dos manos y lo lleva
	ld a,(0e806h)		;8881   ; que articulo
	cp 006h		;8884
	jr z,lleva_escudo_p2		;8886
	cp 008h		;8888
	jr z,lleva_escudo_p2		;888a
	cp 009h		;888c
	jr z,lleva_escudo_p2		;888e
lleva_escudo_p1:
	ld a,001h		;8890
	or a			;8892
	ret			;8893
lleva_escudo_p2:
	push bc			;8894
	ld a,(0e805h)		;8895   ; quien se lo queda
	call ficha_de		;8898   ; IX, los datos del numero A
	pop bc			;889b
	ld a,(ix+014h)		;889c   ; su escudo
	or a			;889f
	jr z,lleva_escudo_p1		;88a0
	xor a			;88a2
	or a			;88a3
	ret			;88a4
deja_el_escudo:		; pregunta si lo deja; Z, si
	push bc			;88a5
	call borra_los_mensajes		;88a6   ; cinco filas
	ld hl,088e7h		;88a9   ; "Shieldを もっていては この Weaponは つかえません。 Shieldを てばなしますか ? [Y/N]"
	call escribe_un_mensaje		;88ac   ; el primer byte es la fila
	call si_o_no		;88af   ; Z, si
	jr z,deja_el_escudo_en_la_tienda_p2		;88b2
	ld a,001h		;88b4
	or a			;88b6
	jr deja_el_escudo_en_la_tienda_p1		;88b7
deja_el_escudo_en_la_tienda:		; pregunta si lo deja; Z, si
	push bc			;88b9
	call borra_los_mensajes		;88ba   ; cinco filas
	ld hl,088e7h		;88bd   ; "Shieldを もっていては この Weaponは つかえません。 Shieldを てばなしますか ? [Y/N]"
	call escribe_un_mensaje		;88c0   ; el primer byte es la fila
	call si_o_no		;88c3   ; Z, si
	jr z,deja_el_escudo_en_la_tienda_p2		;88c6
	call borra_los_mensajes		;88c8   ; cinco filas
	ld hl,083f0h		;88cb   ; "[ANY KEY] Next Item [L] Leave"
	call escribe_un_mensaje		;88ce   ; el primer byte es la fila
	ld a,001h		;88d1
	or a			;88d3
deja_el_escudo_en_la_tienda_p1:
	pop bc			;88d4
	ret			;88d5
deja_el_escudo_en_la_tienda_p2:
	call borra_los_mensajes		;88d6   ; cinco filas
	xor a			;88d9
	ld (ix+014h),a		;88da   ; su escudo
	ld hl,083f0h		;88dd   ; "[ANY KEY] Next Item [L] Leave"
	call escribe_un_mensaje		;88e0   ; el primer byte es la fila
	xor a			;88e3
	or a			;88e4
	jr deja_el_escudo_en_la_tienda_p1		;88e5

; ----------------------------------------------------------------------
; DATOS mensaje_88e7: "Shieldを もっていては この Weaponは つかえません。 Shieldを てばなしますか ?
;   [Y/N]"
;   0x88e7..0x8930  (73 bytes)
DATA_mensaje_88e7:
	defb 012h,020h,020h,020h,053h,068h,069h,065h,06ch,064h,0a6h,020h,0d3h,0afh,0c3h,0b2h	; 88e7  .   Shield. ....
	defb 0c3h,0cah,00dh,00dh,020h,020h,020h,020h,0bah,0c9h,020h,057h,065h,061h,070h,06fh	; 88f7  ....    .. Weapo
	defb 06eh,0cah,020h,0c2h,0b6h,0b4h,0cfh,0beh,0ddh,0a1h,00dh,00dh,020h,020h,020h,020h	; 8907  n. .........    
	defb 053h,068h,069h,065h,06ch,064h,0a6h,020h,0c3h,0cah,0deh,0c5h,0bch,0cfh,0bdh,0b6h	; 8917  Shield. ........
	defb 020h,03fh,020h,05bh,059h,02fh,04eh,05dh,000h	; 8927   ? [Y/N].

; ======================================================================
; CODIGO 0x8930..0x89cc  (156 bytes)
; ======================================================================


cascos:		; Niels Hjelmersson
	call quita_y_pone_los_cascos		;8930   ; en la tienda se ven las cabezas; fuera, los cascos
	call borra_lo_de_abajo		;8933   ; limpia el texto y los mensajes
	xor a			;8936
	call ficha_de		;8937   ; IX, los datos del numero A
	ld (ix+012h),003h		;893a   ; su cabeza
	ld (ix+013h),003h		;893e   ; su ropa
	call dibuja_al_tendero		;8942   ; el tendero, sin nada en las manos
	ld hl,089cch		;8945   ; "いらっしゃい。 Niels Hjelmersson と もうします。"
	call saluda		;8948   ; el saludo, y espera
cascos_p1:
	ld b,003h		;894b
un_casco:
	push bc			;894d
	xor a			;894e
	call ficha_de		;894f   ; IX, los datos del numero A
	pop bc			;8952
	push bc			;8953
	ld a,018h		;8954
	sub b			;8956
	ld (ix+015h),a		;8957   ; su casco
	sub 014h		;895a
	ld (0e806h),a		;895c   ; que articulo
	call borra_el_mostrador		;895f   ; limpia el nombre del articulo
	ld de,089f6h		;8962   ; articulos de los cascos
	call ensena_el_articulo		;8965   ; nombre y precio
	call elige_comprador		;8968   ; A, del 1 al 5; 6 se va; FFh, otra cosa
	pop bc			;896b
	cp 006h		;896c
	jr z,un_casco_p2		;896e
	cp 0ffh		;8970
	jr nz,un_casco_p1		;8972
	djnz un_casco		;8974
	jr cascos_p1		;8976
un_casco_p1:
	ld (0e804h),a		;8978   ; cual del grupo
	call le_llega		;897b   ; acarreo, si no tiene bastante
	jr c,un_casco		;897e
	call quien_lo_va_a_llevar		;8980   ; A, quien se lo pone
	ld a,(0e805h)		;8983   ; quien se lo queda
	cp 006h		;8986
	jr z,un_casco_p2		;8988
	cp 0ffh		;898a
	jr z,un_casco		;898c
	push bc			;898e
	call ficha_de		;898f   ; IX, los datos del numero A
	ld a,(0e806h)		;8992   ; que articulo
	add a,014h		;8995
	ld (ix+015h),a		;8997   ; su casco
	call dibuja_al_grupo		;899a   ; las figuras, como van vestidas ahora
	call paga		;899d   ; le quita el precio y ensena lo que queda
	pop bc			;89a0
	jr un_casco		;89a1
un_casco_p2:
	call quita_y_pone_los_cascos		;89a3   ; en la tienda se ven las cabezas; fuera, los cascos
	jp sale_a_la_calle		;89a6   ; un paso atras, sin girarse
quita_y_pone_los_cascos:		; en la tienda se ven las cabezas; fuera, los cascos
	push af			;89a9
	ld a,(0e8b3h)		;89aa   ; cuantos son en el grupo
	ld b,a			;89ad
quita_y_pone_los_cascos_p1:
	push bc			;89ae
	ld a,(0e8b3h)		;89af   ; cuantos son en el grupo
	inc a			;89b2
	sub b			;89b3   ; del primero al ultimo
	call ficha_de		;89b4   ; IX, los datos del numero A
	ld a,(ix+012h)		;89b7   ; su cabeza
	ld c,a			;89ba
	ld a,(ix+015h)		;89bb   ; su casco
	ld (ix+015h),c		;89be   ; su casco
	ld (ix+012h),a		;89c1   ; su cabeza
	pop bc			;89c4
	djnz quita_y_pone_los_cascos_p1		;89c5
	call dibuja_al_grupo		;89c7   ; las figuras, como van vestidas ahora
	pop af			;89ca
	ret			;89cb

; ----------------------------------------------------------------------
; DATOS mensaje_89cc: "いらっしゃい。 Niels Hjelmersson と もうします。"
;   0x89cc..0x89f6  (42 bytes)
DATA_mensaje_89cc:
	defb 012h,020h,020h,0b2h,0d7h,0afh,0bch,0ach,0b2h,0a1h,00dh,00dh,020h,020h,020h,04eh	; 89cc  .  .........   N
	defb 069h,065h,06ch,073h,020h,048h,06ah,065h,06ch,06dh,065h,072h,073h,073h,06fh,06eh	; 89dc  iels Hjelmersson
	defb 020h,0c4h,020h,0d3h,0b3h,0bch,0cfh,0bdh,0a1h,000h	; 89ec   . .......

; ----------------------------------------------------------------------
; DATOS articulos_de_los_cascos: Tres: precio y letrero
;   0x89f6..0x8a43  (77 bytes)
DATA_articulos_de_los_cascos:
	defb 028h,000h,043h,068h,061h,069h,06eh,020h,063h,06fh,069h,066h,020h,028h,034h,030h	; 89f6  (.Chain coif (40
	defb 020h,047h,02eh,050h,02eh,029h,000h,001h,040h,001h,057h,069h,06eh,067h,065h,064h	; 8a06   G.P.)..@.Winged
	defb 020h,068h,065h,06ch,06dh,020h,028h,033h,032h,030h,020h,047h,02eh,050h,02eh,029h	; 8a16   helm (320 G.P.)
	defb 000h,001h,000h,00ah,048h,06fh,072h,06eh,065h,064h,020h,068h,065h,06ch,06dh,020h	; 8a26  ....Horned helm 
	defb 028h,032h,035h,036h,030h,020h,047h,02eh,050h,02eh,029h,000h,001h	; 8a36  (2560 G.P.)..

; ----------------------------------------------------------------------
; DATOS mensaje_8a43: "まことに すみません みせは つぶれて しまいました。"
;   0x8a43..0x8a67  (36 bytes)
DATA_mensaje_8a43:
	defb 012h,020h,020h,0cfh,0bah,0c4h,0c6h,020h,0bdh,0d0h,0cfh,0beh,0ddh,00dh,00dh,020h	; 8a43  .  .... ....... 
	defb 020h,020h,0d0h,0beh,0cah,020h,0c2h,0cch,0deh,0dah,0c3h,020h,0bch,0cfh,0b2h,0cfh	; 8a53    ... ..... ....
	defb 0bch,0c0h,0a1h,000h	; 8a63

; ======================================================================
; CODIGO 0x8a67..0x8ad8  (113 bytes)
; ======================================================================


sastre:		; la tienda ha cerrado
	call borra_lo_de_abajo		;8a67   ; limpia el texto y los mensajes
	ld (ix+012h),004h		;8a6a   ; su cabeza
	ld (ix+013h),004h		;8a6e   ; su ropa
	call dibuja_al_tendero		;8a72   ; el tendero, sin nada en las manos
	ld hl,08a43h		;8a75   ; "まことに すみません みせは つぶれて しまいました。"
	call escribe_un_mensaje		;8a78   ; el primer byte es la fila
	call espera_ANY_KEY		;8a7b   ; pone [ANY KEY] y espera una tecla
sale_a_la_calle:		; un paso atras, sin girarse
	call suma_la_defensa		;8a7e   ; casco, escudo y dos veces la armadura
	call borra_los_mensajes		;8a81   ; cinco filas
	ld hl,08ad8h		;8a84   ; "どうも ありがとう ございました。"
	call escribe_un_mensaje		;8a87   ; el primer byte es la fila
	call espera_de_lectura		;8a8a   ; mas larga cuanto mas alto el numero
	ld hl,04762h		;8a8d
	ld a,(0e830h)		;8a90   ; hacia donde mira: norte, este, sur, oeste
	inc a			;8a93
	inc a			;8a94
	and 003h		;8a95
	ld c,a			;8a97
	ld b,000h		;8a98
	add hl,bc			;8a9a
	ld c,(hl)			;8a9b
	ld a,(0e82dh)		;8a9c   ; la X
	add a,c			;8a9f
	ld (0e82dh),a		;8aa0   ; la X
	ld bc,00004h		;8aa3
	add hl,bc			;8aa6
	ld c,(hl)			;8aa7
	ld a,(0e82eh)		;8aa8   ; la Y
	add a,c			;8aab
	ld (0e82eh),a		;8aac   ; la Y
	pop hl			;8aaf
	jp una_vuelta		;8ab0   ; otra vuelta: dibuja y espera una tecla
suma_la_defensa:		; casco, escudo y dos veces la armadura
	ld a,(0e8b3h)		;8ab3   ; cuantos son en el grupo
	ld b,a			;8ab6
suma_la_defensa_p1:
	push bc			;8ab7
	ld a,(0e8b3h)		;8ab8   ; cuantos son en el grupo
	inc a			;8abb
	sub b			;8abc   ; del primero al ultimo
	call ficha_de		;8abd   ; IX, los datos del numero A
	ld a,(ix+015h)		;8ac0   ; su casco
	sub 014h		;8ac3
	jr nc,suma_la_defensa_p2		;8ac5
	xor a			;8ac7
suma_la_defensa_p2:
	add a,(ix+014h)		;8ac8   ; su escudo
	add a,(ix+016h)		;8acb   ; su armadura
	add a,(ix+016h)		;8ace   ; su armadura
	ld (ix+011h),a		;8ad1   ; su defensa
	pop bc			;8ad4
	djnz suma_la_defensa_p1		;8ad5
	ret			;8ad7

; ----------------------------------------------------------------------
; DATOS mensaje_8ad8: "どうも ありがとう ございました。"
;   0x8ad8..0x8af1  (25 bytes)
DATA_mensaje_8ad8:
	defb 013h,020h,020h,0c4h,0deh,0b3h,0d3h,020h,0b1h,0d8h,0b6h,0deh,0c4h,0b3h,020h,0bah	; 8ad8  .  .... ...... .
	defb 0deh,0bbh,0deh,0b2h,0cfh,0bch,0c0h,0a1h,000h	; 8ae8  .........

; ======================================================================
; CODIGO 0x8af1..0x8d3b  (586 bytes)
; ======================================================================


elige_comprador:		; A, del 1 al 5; 6 se va; FFh, otra cosa
	call 00156h		;8af1   ; BIOS KILBUF - Clears keyboard buffer
	call 0009fh		;8af4   ; BIOS CHGET - One character input (waiting)
	cp 06ch		;8af7   ; L
	jr z,se_va		;8af9
	cp 04ch		;8afb   ; ¿"L"?
	jr z,se_va		;8afd
	cp 036h		;8aff   ; ¿"6"?
	jr nc,otra_tecla		;8b01
	cp 031h		;8b03   ; ¿"1"?
	jr c,otra_tecla		;8b05
	sub 030h		;8b07   ; de la tecla al numero
	ld b,a			;8b09
	ld a,(0e8b3h)		;8b0a   ; cuantos son en el grupo
	sub b			;8b0d
	jr c,otra_tecla		;8b0e
	ld a,b			;8b10
	ret			;8b11
otra_tecla:
	ld a,0ffh		;8b12   ; si
	ret			;8b14
se_va:
	ld a,006h		;8b15
	ret			;8b17

; ----------------------------------------------------------------------
; ===== LOS LETREROS DE LA CALLE =====
; ----------------------------------------------------------------------
letrero_GATE:
	ld hl,08d69h		;8b18   ; "GATE"
	call letrero_en_el_dibujo		;8b1b   ; centrado, dentro de la vista
	ret			;8b1e
letrero_GATE_derecha:
	ld hl,08d6fh		;8b1f   ; "GATE >"
	call letrero_en_el_dibujo		;8b22   ; centrado, dentro de la vista
	ret			;8b25
letrero_GATE_izquierda:
	ld hl,08d77h		;8b26   ; "< GATE"
	call letrero_en_el_dibujo		;8b29   ; centrado, dentro de la vista
	ret			;8b2c
letrero_PHYSICKER:
	ld hl,08d99h		;8b2d   ; "PHYSICKER"
	call letrero_en_el_dibujo		;8b30   ; centrado, dentro de la vista
	ret			;8b33
letrero_ARENA:
	ld hl,08da4h		;8b34   ; "ARENA"
	call letrero_en_el_dibujo		;8b37   ; centrado, dentro de la vista
	ret			;8b3a
letrero_ARENA_derecha:
	ld hl,08dabh		;8b3b   ; "ARENA >"
	call letrero_en_el_dibujo		;8b3e   ; centrado, dentro de la vista
	ret			;8b41
letrero_ARENA_izquierda:
	ld hl,08db4h		;8b42   ; "< ARENA"
	call letrero_en_el_dibujo		;8b45   ; centrado, dentro de la vista
	ret			;8b48
letrero_MARKET_derecha:
	ld hl,08dd4h		;8b49   ; "MARKET >"
	call letrero_en_el_dibujo		;8b4c   ; centrado, dentro de la vista
	ret			;8b4f
letrero_MARKET_izquierda:
	ld hl,08ddeh		;8b50   ; "< MARKET"
	call letrero_en_el_dibujo		;8b53   ; centrado, dentro de la vista
	ret			;8b56
letrero_del_pozo:
	ld hl,08de8h		;8b57   ; "いどが"
	call letrero_en_el_dibujo		;8b5a   ; centrado, dentro de la vista
	ld hl,08df0h		;8b5d   ; "むこうに みえる。"
	call letrero_en_el_dibujo		;8b60   ; centrado, dentro de la vista
	ret			;8b63
letrero_THE_WALL:
	ld hl,08dfbh		;8b64   ; "THE WALL"
	call letrero_en_el_dibujo		;8b67   ; centrado, dentro de la vista
	ret			;8b6a
letrero_TEMPLE:
	ld hl,08e05h		;8b6b   ; "TEMPLE"
	call letrero_en_el_dibujo		;8b6e   ; centrado, dentro de la vista
	ret			;8b71
letrero_CEMETERY:
	ld hl,08e25h		;8b72   ; "CEMETERY"
	call letrero_en_el_dibujo		;8b75   ; centrado, dentro de la vista
	ret			;8b78
dentro_del_cementerio:
	ld hl,08e2fh		;8b79   ; "+ CEMETERY +"
	call letrero_en_el_dibujo		;8b7c   ; centrado, dentro de la vista
	ret			;8b7f
letrero_DO_NOT_ENTER:
	ld hl,08e3dh		;8b80   ; "DO NOT"
	call letrero_en_el_dibujo		;8b83   ; centrado, dentro de la vista
	ld hl,08e45h		;8b86   ; "ENTER !!"
	call letrero_en_el_dibujo		;8b89   ; centrado, dentro de la vista
	ret			;8b8c
letrero_JAIL:
	ld hl,08e4fh		;8b8d   ; "JAIL"
	call letrero_en_el_dibujo		;8b90   ; centrado, dentro de la vista
	ret			;8b93
letrero_EXIT:
	ld hl,08e55h		;8b94   ; "EXIT"
	call letrero_en_el_dibujo		;8b97   ; centrado, dentro de la vista
	ret			;8b9a
letrero_EXIT_derecha:
	ld hl,08e5bh		;8b9b   ; "EXIT >"
	call letrero_en_el_dibujo		;8b9e   ; centrado, dentro de la vista
	ret			;8ba1
letrero_EXIT_izquierda:
	ld hl,08e63h		;8ba2   ; "< EXIT"
	call letrero_en_el_dibujo		;8ba5   ; centrado, dentro de la vista
	ret			;8ba8
letrero_celda_1:
	ld hl,08e6bh		;8ba9   ; "CELL #1"
	call letrero_en_el_dibujo		;8bac   ; centrado, dentro de la vista
	ret			;8baf
letrero_celda_2:
	ld hl,08e74h		;8bb0   ; "CELL #2"
	call letrero_en_el_dibujo		;8bb3   ; centrado, dentro de la vista
	ret			;8bb6
letrero_celda_3:
	ld hl,08e7dh		;8bb7   ; "CELL #3"
	call letrero_en_el_dibujo		;8bba   ; centrado, dentro de la vista
	ret			;8bbd
letrero_celda_4:
	ld hl,08e86h		;8bbe   ; "CELL #4"
	call letrero_en_el_dibujo		;8bc1   ; centrado, dentro de la vista
	ret			;8bc4
letrero_UTSURO_INN:
	ld hl,08e8fh		;8bc5   ; "UTSURO INN"
	call letrero_en_el_dibujo		;8bc8   ; centrado, dentro de la vista
	ret			;8bcb
letrero_cuarto_1:
	ld hl,08e9bh		;8bcc   ; "ROOM #1"
	call letrero_en_el_dibujo		;8bcf   ; centrado, dentro de la vista
	ret			;8bd2
letrero_cuarto_2:
	ld hl,08ea4h		;8bd3   ; "ROOM #2"
	call letrero_en_el_dibujo		;8bd6   ; centrado, dentro de la vista
	ret			;8bd9
letrero_cuarto_3:
	ld hl,08eadh		;8bda   ; "ROOM #3"
	call letrero_en_el_dibujo		;8bdd   ; centrado, dentro de la vista
	ret			;8be0
letrero_cuarto_4:
	ld hl,08eb6h		;8be1   ; "ROOM #4"
	call letrero_en_el_dibujo		;8be4   ; centrado, dentro de la vista
	ret			;8be7
letrero_ARMOR:
	ld hl,08ebfh		;8be8   ; "ARMOR"
	call letrero_en_el_dibujo		;8beb   ; centrado, dentro de la vista
	ret			;8bee
letrero_SHIELDS:
	ld hl,08ec6h		;8bef   ; "SHIELDS"
	call letrero_en_el_dibujo		;8bf2   ; centrado, dentro de la vista
	ret			;8bf5
letrero_WEAPONS:
	ld hl,08ecfh		;8bf6   ; "WEAPONS"
	call letrero_en_el_dibujo		;8bf9   ; centrado, dentro de la vista
	ret			;8bfc
letrero_HELMS:
	ld hl,08ed8h		;8bfd   ; "HELMS"
	call letrero_en_el_dibujo		;8c00   ; centrado, dentro de la vista
	ret			;8c03
letrero_TAILOR:
	ld hl,08edfh		;8c04   ; "TAILOR"
	call letrero_en_el_dibujo		;8c07   ; centrado, dentro de la vista
	ret			;8c0a
letrero_BANK:
	ld hl,08ee7h		;8c0b   ; "BANK"
	call letrero_en_el_dibujo		;8c0e   ; centrado, dentro de la vista
	ret			;8c11
letrero_ARNOLDS_PUB:
	ld hl,08eedh		;8c12   ; "ARNOLD'S PUB"
	call letrero_en_el_dibujo		;8c15   ; centrado, dentro de la vista
	ret			;8c18
letrero_TOMS_GROG:
	ld hl,08efbh		;8c19   ; "TOM'S GROG"
	call letrero_en_el_dibujo		;8c1c   ; centrado, dentro de la vista
	ret			;8c1f
letrero_GRUB:
	ld hl,08f07h		;8c20   ; "GRUB"
	call letrero_en_el_dibujo		;8c23   ; centrado, dentro de la vista
	ret			;8c26
letrero_SURGERY:
	call entra_en_casa_del_medico		;8c27   ; ahi no puede venir nadie
	ld hl,08f0dh		;8c2a   ; "SURGERY"
	call letrero_en_el_dibujo		;8c2d   ; centrado, dentro de la vista
	ret			;8c30
letrero_EXAMINATIONS:
	ld hl,08f16h		;8c31   ; "EXAMINATIONS"
	call letrero_en_el_dibujo		;8c34   ; centrado, dentro de la vista
	ret			;8c37
letrero_DRUGS:
	ld hl,08f24h		;8c38   ; "DRUGS"
	call letrero_en_el_dibujo		;8c3b   ; centrado, dentro de la vista
	ret			;8c3e
letrero_PATIENTS:
	ld hl,08f2bh		;8c3f   ; "PATIENTS"
	call letrero_en_el_dibujo		;8c42   ; centrado, dentro de la vista
	ret			;8c45
puerta_abierta:
	xor a			;8c46   ; a cero
	ld (0e834h),a		;8c47   ; lo que tiene delante: 0 nada, 1 puerta secreta, 2 muro, 3 puerta
	ret			;8c4a
la_pista:		; Iro ikkai zutsu, cada color una vez; y aparece en otro sitio
	ld hl,08f35h		;8c4b   ; "いろ いっかいづつ.."
	call letrero_en_el_dibujo		;8c4e   ; centrado, dentro de la vista
	ld a,00ah		;8c51
	ld (0e82dh),a		;8c53   ; la X
	ld a,00ch		;8c56
	ld (0e82eh),a		;8c58   ; la Y
	ret			;8c5b
puerta_de_la_ciudad:		; aun no se puede salir
	ld hl,08d69h		;8c5c   ; "GATE"
	call letrero_en_el_dibujo		;8c5f   ; centrado, dentro de la vista
	ld hl,08d7fh		;8c62   ; "まだ まちを でることは できません。"
	call escribe_un_mensaje		;8c65   ; el primer byte es la fila
	call acuerdate_de_guardar		;8c68   ; para guardar, Q; y cierra el paso
	ret			;8c6b
puerta_del_templo:		; aun no se puede entrar
	ld hl,08e05h		;8c6c   ; "TEMPLE"
	call letrero_en_el_dibujo		;8c6f   ; centrado, dentro de la vista
	ld hl,08e0dh		;8c72   ; "まだ Templeには はいれません。"
	call escribe_un_mensaje		;8c75   ; el primer byte es la fila
	call acuerdate_de_guardar		;8c78   ; para guardar, Q; y cierra el paso
	ret			;8c7b
puerta_de_la_arena:		; aun no se puede entrar
	ld hl,08da4h		;8c7c   ; "ARENA"
	call letrero_en_el_dibujo		;8c7f   ; centrado, dentro de la vista
	ld hl,08dbdh		;8c82   ; "まだ Arenaには はいれません。"
	call escribe_un_mensaje		;8c85   ; el primer byte es la fila
	call acuerdate_de_guardar		;8c88   ; para guardar, Q; y cierra el paso
	ret			;8c8b
acuerdate_de_guardar:		; para guardar, Q; y cierra el paso
	ld hl,08d3bh		;8c8c   ; "セーブの ときは [Q]uit (セーブ)を"
	call escribe_un_mensaje		;8c8f   ; el primer byte es la fila
	ld hl,08d5bh		;8c92   ; "おして ください。"
	call escribe_un_mensaje		;8c95   ; el primer byte es la fila
	ld a,002h		;8c98
	ld (0e834h),a		;8c9a   ; lo que tiene delante: 0 nada, 1 puerta secreta, 2 muro, 3 puerta
	ret			;8c9d

; ----------------------------------------------------------------------
; ===== ESCRIBIR =====
; ----------------------------------------------------------------------
escribe_una_letra:		; una letra, donde toque
	push af			;8c9e
	push bc			;8c9f
	push de			;8ca0
	push hl			;8ca1
	cp 05ch		;8ca2   ; cambia entre hiragana y katakana
	jp z,cambia_de_kana		;8ca4
	call hiragana		;8ca7   ; los codigos del katakana, a los del hiragana
	cp 00dh		;8caa   ; linea nueva
	jr z,linea_nueva		;8cac
	cp 020h		;8cae
	jr z,letra_siguiente		;8cb0
	ld l,a			;8cb2
	ld h,000h		;8cb3
	add hl,hl			;8cb5   ; por 8
	add hl,hl			;8cb6
	add hl,hl			;8cb7
	ld de,(0f920h)		;8cb8
	add hl,de			;8cbc
	push hl			;8cbd
	ld a,(0fcb9h)		;8cbe
	ld l,a			;8cc1
	ld h,000h		;8cc2
	add hl,hl			;8cc4   ; por 32
	add hl,hl			;8cc5
	add hl,hl			;8cc6
	add hl,hl			;8cc7
	add hl,hl			;8cc8
	ld d,000h		;8cc9
	ld a,(0fcb7h)		;8ccb
	ld e,a			;8cce
	add hl,de			;8ccf
	ex de,hl			;8cd0
	pop hl			;8cd1
	push de			;8cd2
	ld bc,00008h		;8cd3
	call 0005ch		;8cd6   ; BIOS LDIRVM - Block transfers to VRAM from memory
	pop de			;8cd9
	ld hl,(0e822h)		;8cda   ; de la forma a su color, en la VRAM
	add hl,de			;8cdd
	ld a,(0e8a7h)		;8cde   ; el color de las letras
	ld bc,00008h		;8ce1
	call 00056h		;8ce4   ; BIOS FILVRM - Fills VRAM with value
letra_siguiente:
	ld a,(0fcb7h)		;8ce7
	add a,008h		;8cea
	ld (0fcb7h),a		;8cec
letra_siguiente_p1:
	pop hl			;8cef
	pop de			;8cf0
	pop bc			;8cf1
	pop af			;8cf2
	ret			;8cf3
linea_nueva:
	xor a			;8cf4
	ld (0fcb7h),a		;8cf5
	ld a,(0fcb9h)		;8cf8
	add a,008h		;8cfb   ; ocho lineas mas abajo
	ld (0fcb9h),a		;8cfd
	jr letra_siguiente_p1		;8d00
cambia_de_kana:
	ld a,(0e858h)		;8d02   ; FFh, katakana; 0, hiragana
	cpl			;8d05
	ld (0e858h),a		;8d06   ; FFh, katakana; 0, hiragana
	jr letra_siguiente_p1		;8d09
hiragana:		; los codigos del katakana, a los del hiragana
	cp 080h		;8d0b   ; ¿negativo?
	ret c			;8d0d
	ld c,a			;8d0e
	ld a,(0e858h)		;8d0f   ; FFh, katakana; 0, hiragana
	or a			;8d12   ; en hiragana
	ld a,c			;8d13
	ret nz			;8d14
	cp 0a6h		;8d15
	ret c			;8d17
	cp 0deh		;8d18
	ret nc			;8d1a
	cp 0c0h		;8d1b
	jr c,hiragana_p1		;8d1d
	add a,020h		;8d1f
	ret			;8d21
hiragana_p1:
	sub 020h		;8d22
	ret			;8d24
escribe_un_mensaje:		; el primer byte es la fila
	ld a,(hl)			;8d25
	inc hl			;8d26
	rlca			;8d27   ; los bits altos, abajo
	rlca			;8d28
	rlca			;8d29
	ld (0fcb9h),a		;8d2a
	ld a,008h		;8d2d   ; columna 8
	ld (0fcb7h),a		;8d2f
escribe_un_mensaje_p1:
	ld a,(hl)			;8d32
	or a			;8d33
	ret z			;8d34
	call escribe_una_letra		;8d35   ; una letra, donde toque
	inc hl			;8d38
	jr escribe_un_mensaje_p1		;8d39

; ----------------------------------------------------------------------
; DATOS mensaje_8d3b: "セーブの ときは [Q]uit (セーブ)を"
;   0x8d3b..0x8d5b  (32 bytes)
DATA_mensaje_8d3b:
	defb 013h,020h,020h,05ch,0beh,0b0h,0cch,0deh,05ch,0c9h,020h,0c4h,0b7h,0cah,020h,05bh	; 8d3b  .  \....\. ... [
	defb 051h,05dh,075h,069h,074h,020h,028h,05ch,0beh,0b0h,0cch,0deh,05ch,029h,0a6h,000h	; 8d4b  Q]uit (\....\)..

; ----------------------------------------------------------------------
; DATOS mensaje_8d5b: "おして ください。"
;   0x8d5b..0x8d69  (14 bytes)
DATA_mensaje_8d5b:
	defb 014h,020h,020h,0b5h,0bch,0c3h,020h,0b8h,0c0h,0deh,0bbh,0b2h,0a1h,000h	; 8d5b  .  ... .......

; ----------------------------------------------------------------------
; DATOS mensaje_8d69: "GATE"
;   0x8d69..0x8d6f  (6 bytes)
DATA_mensaje_8d69:
	defb 00eh,047h,041h,054h,045h,000h	; 8d69

; ----------------------------------------------------------------------
; DATOS mensaje_8d6f: "GATE >"
;   0x8d6f..0x8d77  (8 bytes)
DATA_mensaje_8d6f:
	defb 00eh,047h,041h,054h,045h,020h,03eh,000h	; 8d6f  .GATE >.

; ----------------------------------------------------------------------
; DATOS mensaje_8d77: "< GATE"
;   0x8d77..0x8d7f  (8 bytes)
DATA_mensaje_8d77:
	defb 00eh,03ch,020h,047h,041h,054h,045h,000h	; 8d77  .< GATE.

; ----------------------------------------------------------------------
; DATOS mensaje_8d7f: "まだ まちを でることは できません。"
;   0x8d7f..0x8d99  (26 bytes)
DATA_mensaje_8d7f:
	defb 012h,020h,020h,0cfh,0c0h,0deh,020h,0cfh,0c1h,0a6h,020h,0c3h,0deh,0d9h,0bah,0c4h	; 8d7f  .  ... ... .....
	defb 0cah,020h,0c3h,0deh,0b7h,0cfh,0beh,0ddh,0a1h,000h	; 8d8f  . ........

; ----------------------------------------------------------------------
; DATOS mensaje_8d99: "PHYSICKER"
;   0x8d99..0x8da4  (11 bytes)
DATA_mensaje_8d99:
	defb 00eh,050h,048h,059h,053h,049h,043h,04bh,045h,052h,000h	; 8d99  .PHYSICKER.

; ----------------------------------------------------------------------
; DATOS mensaje_8da4: "ARENA"
;   0x8da4..0x8dab  (7 bytes)
DATA_mensaje_8da4:
	defb 00eh,041h,052h,045h,04eh,041h,000h	; 8da4

; ----------------------------------------------------------------------
; DATOS mensaje_8dab: "ARENA >"
;   0x8dab..0x8db4  (9 bytes)
DATA_mensaje_8dab:
	defb 00eh,041h,052h,045h,04eh,041h,020h,03eh,000h	; 8dab  .ARENA >.

; ----------------------------------------------------------------------
; DATOS mensaje_8db4: "< ARENA"
;   0x8db4..0x8dbd  (9 bytes)
DATA_mensaje_8db4:
	defb 00eh,03ch,020h,041h,052h,045h,04eh,041h,000h	; 8db4  .< ARENA.

; ----------------------------------------------------------------------
; DATOS mensaje_8dbd: "まだ Arenaには はいれません。"
;   0x8dbd..0x8dd4  (23 bytes)
DATA_mensaje_8dbd:
	defb 012h,020h,020h,0cfh,0c0h,0deh,020h,041h,072h,065h,06eh,061h,0c6h,0cah,020h,0cah	; 8dbd  .  ... Arena.. .
	defb 0b2h,0dah,0cfh,0beh,0ddh,0a1h,000h	; 8dcd

; ----------------------------------------------------------------------
; DATOS mensaje_8dd4: "MARKET >"
;   0x8dd4..0x8dde  (10 bytes)
DATA_mensaje_8dd4:
	defb 00eh,04dh,041h,052h,04bh,045h,054h,020h,03eh,000h	; 8dd4  .MARKET >.

; ----------------------------------------------------------------------
; DATOS mensaje_8dde: "< MARKET"
;   0x8dde..0x8de8  (10 bytes)
DATA_mensaje_8dde:
	defb 00eh,03ch,020h,04dh,041h,052h,04bh,045h,054h,000h	; 8dde  .< MARKET.

; ----------------------------------------------------------------------
; DATOS mensaje_8de8: "いどが"
;   0x8de8..0x8df0  (8 bytes)
DATA_mensaje_8de8:
	defb 00dh,0b2h,0c4h,0deh,0b6h,0deh,020h,000h	; 8de8  ...... .

; ----------------------------------------------------------------------
; DATOS mensaje_8df0: "むこうに みえる。"
;   0x8df0..0x8dfb  (11 bytes)
DATA_mensaje_8df0:
	defb 00fh,0d1h,0bah,0b3h,0c6h,020h,0d0h,0b4h,0d9h,0a1h,000h	; 8df0  ..... .....

; ----------------------------------------------------------------------
; DATOS mensaje_8dfb: "THE WALL"
;   0x8dfb..0x8e05  (10 bytes)
DATA_mensaje_8dfb:
	defb 00eh,054h,048h,045h,020h,057h,041h,04ch,04ch,000h	; 8dfb  .THE WALL.

; ----------------------------------------------------------------------
; DATOS mensaje_8e05: "TEMPLE"
;   0x8e05..0x8e0d  (8 bytes)
DATA_mensaje_8e05:
	defb 00eh,054h,045h,04dh,050h,04ch,045h,000h	; 8e05  .TEMPLE.

; ----------------------------------------------------------------------
; DATOS mensaje_8e0d: "まだ Templeには はいれません。"
;   0x8e0d..0x8e25  (24 bytes)
DATA_mensaje_8e0d:
	defb 012h,020h,020h,0cfh,0c0h,0deh,020h,054h,065h,06dh,070h,06ch,065h,0c6h,0cah,020h	; 8e0d  .  ... Temple.. 
	defb 0cah,0b2h,0dah,0cfh,0beh,0ddh,0a1h,000h	; 8e1d  ........

; ----------------------------------------------------------------------
; DATOS mensaje_8e25: "CEMETERY"
;   0x8e25..0x8e2f  (10 bytes)
DATA_mensaje_8e25:
	defb 00eh,043h,045h,04dh,045h,054h,045h,052h,059h,000h	; 8e25  .CEMETERY.

; ----------------------------------------------------------------------
; DATOS mensaje_8e2f: "+ CEMETERY +"
;   0x8e2f..0x8e3d  (14 bytes)
DATA_mensaje_8e2f:
	defb 00eh,02bh,020h,043h,045h,04dh,045h,054h,045h,052h,059h,020h,02bh,000h	; 8e2f  .+ CEMETERY +.

; ----------------------------------------------------------------------
; DATOS mensaje_8e3d: "DO NOT"
;   0x8e3d..0x8e45  (8 bytes)
DATA_mensaje_8e3d:
	defb 00dh,044h,04fh,020h,04eh,04fh,054h,000h	; 8e3d  .DO NOT.

; ----------------------------------------------------------------------
; DATOS mensaje_8e45: "ENTER !!"
;   0x8e45..0x8e4f  (10 bytes)
DATA_mensaje_8e45:
	defb 00fh,045h,04eh,054h,045h,052h,020h,021h,021h,000h	; 8e45  .ENTER !!.

; ----------------------------------------------------------------------
; DATOS mensaje_8e4f: "JAIL"
;   0x8e4f..0x8e55  (6 bytes)
DATA_mensaje_8e4f:
	defb 00eh,04ah,041h,049h,04ch,000h	; 8e4f

; ----------------------------------------------------------------------
; DATOS mensaje_8e55: "EXIT"
;   0x8e55..0x8e5b  (6 bytes)
DATA_mensaje_8e55:
	defb 00eh,045h,058h,049h,054h,000h	; 8e55

; ----------------------------------------------------------------------
; DATOS mensaje_8e5b: "EXIT >"
;   0x8e5b..0x8e63  (8 bytes)
DATA_mensaje_8e5b:
	defb 00eh,045h,058h,049h,054h,020h,03eh,000h	; 8e5b  .EXIT >.

; ----------------------------------------------------------------------
; DATOS mensaje_8e63: "< EXIT"
;   0x8e63..0x8e6b  (8 bytes)
DATA_mensaje_8e63:
	defb 00eh,03ch,020h,045h,058h,049h,054h,000h	; 8e63  .< EXIT.

; ----------------------------------------------------------------------
; DATOS mensaje_8e6b: "CELL #1"
;   0x8e6b..0x8e74  (9 bytes)
DATA_mensaje_8e6b:
	defb 00eh,043h,045h,04ch,04ch,020h,023h,031h,000h	; 8e6b  .CELL #1.

; ----------------------------------------------------------------------
; DATOS mensaje_8e74: "CELL #2"
;   0x8e74..0x8e7d  (9 bytes)
DATA_mensaje_8e74:
	defb 00eh,043h,045h,04ch,04ch,020h,023h,032h,000h	; 8e74  .CELL #2.

; ----------------------------------------------------------------------
; DATOS mensaje_8e7d: "CELL #3"
;   0x8e7d..0x8e86  (9 bytes)
DATA_mensaje_8e7d:
	defb 00eh,043h,045h,04ch,04ch,020h,023h,033h,000h	; 8e7d  .CELL #3.

; ----------------------------------------------------------------------
; DATOS mensaje_8e86: "CELL #4"
;   0x8e86..0x8e8f  (9 bytes)
DATA_mensaje_8e86:
	defb 00eh,043h,045h,04ch,04ch,020h,023h,034h,000h	; 8e86  .CELL #4.

; ----------------------------------------------------------------------
; DATOS mensaje_8e8f: "UTSURO INN"
;   0x8e8f..0x8e9b  (12 bytes)
DATA_mensaje_8e8f:
	defb 00eh,055h,054h,053h,055h,052h,04fh,020h,049h,04eh,04eh,000h	; 8e8f  .UTSURO INN.

; ----------------------------------------------------------------------
; DATOS mensaje_8e9b: "ROOM #1"
;   0x8e9b..0x8ea4  (9 bytes)
DATA_mensaje_8e9b:
	defb 00eh,052h,04fh,04fh,04dh,020h,023h,031h,000h	; 8e9b  .ROOM #1.

; ----------------------------------------------------------------------
; DATOS mensaje_8ea4: "ROOM #2"
;   0x8ea4..0x8ead  (9 bytes)
DATA_mensaje_8ea4:
	defb 00eh,052h,04fh,04fh,04dh,020h,023h,032h,000h	; 8ea4  .ROOM #2.

; ----------------------------------------------------------------------
; DATOS mensaje_8ead: "ROOM #3"
;   0x8ead..0x8eb6  (9 bytes)
DATA_mensaje_8ead:
	defb 00eh,052h,04fh,04fh,04dh,020h,023h,033h,000h	; 8ead  .ROOM #3.

; ----------------------------------------------------------------------
; DATOS mensaje_8eb6: "ROOM #4"
;   0x8eb6..0x8ebf  (9 bytes)
DATA_mensaje_8eb6:
	defb 00eh,052h,04fh,04fh,04dh,020h,023h,034h,000h	; 8eb6  .ROOM #4.

; ----------------------------------------------------------------------
; DATOS mensaje_8ebf: "ARMOR"
;   0x8ebf..0x8ec6  (7 bytes)
DATA_mensaje_8ebf:
	defb 00eh,041h,052h,04dh,04fh,052h,000h	; 8ebf

; ----------------------------------------------------------------------
; DATOS mensaje_8ec6: "SHIELDS"
;   0x8ec6..0x8ecf  (9 bytes)
DATA_mensaje_8ec6:
	defb 00eh,053h,048h,049h,045h,04ch,044h,053h,000h	; 8ec6  .SHIELDS.

; ----------------------------------------------------------------------
; DATOS mensaje_8ecf: "WEAPONS"
;   0x8ecf..0x8ed8  (9 bytes)
DATA_mensaje_8ecf:
	defb 00eh,057h,045h,041h,050h,04fh,04eh,053h,000h	; 8ecf  .WEAPONS.

; ----------------------------------------------------------------------
; DATOS mensaje_8ed8: "HELMS"
;   0x8ed8..0x8edf  (7 bytes)
DATA_mensaje_8ed8:
	defb 00eh,048h,045h,04ch,04dh,053h,000h	; 8ed8

; ----------------------------------------------------------------------
; DATOS mensaje_8edf: "TAILOR"
;   0x8edf..0x8ee7  (8 bytes)
DATA_mensaje_8edf:
	defb 00eh,054h,041h,049h,04ch,04fh,052h,000h	; 8edf  .TAILOR.

; ----------------------------------------------------------------------
; DATOS mensaje_8ee7: "BANK"
;   0x8ee7..0x8eed  (6 bytes)
DATA_mensaje_8ee7:
	defb 00eh,042h,041h,04eh,04bh,000h	; 8ee7

; ----------------------------------------------------------------------
; DATOS mensaje_8eed: "ARNOLD'S PUB"
;   0x8eed..0x8efb  (14 bytes)
DATA_mensaje_8eed:
	defb 00eh,041h,052h,04eh,04fh,04ch,044h,027h,053h,020h,050h,055h,042h,000h	; 8eed  .ARNOLD'S PUB.

; ----------------------------------------------------------------------
; DATOS mensaje_8efb: "TOM'S GROG"
;   0x8efb..0x8f07  (12 bytes)
DATA_mensaje_8efb:
	defb 00eh,054h,04fh,04dh,027h,053h,020h,047h,052h,04fh,047h,000h	; 8efb  .TOM'S GROG.

; ----------------------------------------------------------------------
; DATOS mensaje_8f07: "GRUB"
;   0x8f07..0x8f0d  (6 bytes)
DATA_mensaje_8f07:
	defb 00eh,047h,052h,055h,042h,000h	; 8f07

; ----------------------------------------------------------------------
; DATOS mensaje_8f0d: "SURGERY"
;   0x8f0d..0x8f16  (9 bytes)
DATA_mensaje_8f0d:
	defb 00eh,053h,055h,052h,047h,045h,052h,059h,000h	; 8f0d  .SURGERY.

; ----------------------------------------------------------------------
; DATOS mensaje_8f16: "EXAMINATIONS"
;   0x8f16..0x8f24  (14 bytes)
DATA_mensaje_8f16:
	defb 00eh,045h,058h,041h,04dh,049h,04eh,041h,054h,049h,04fh,04eh,053h,000h	; 8f16  .EXAMINATIONS.

; ----------------------------------------------------------------------
; DATOS mensaje_8f24: "DRUGS"
;   0x8f24..0x8f2b  (7 bytes)
DATA_mensaje_8f24:
	defb 00eh,044h,052h,055h,047h,053h,000h	; 8f24

; ----------------------------------------------------------------------
; DATOS mensaje_8f2b: "PATIENTS"
;   0x8f2b..0x8f35  (10 bytes)
DATA_mensaje_8f2b:
	defb 00eh,050h,041h,054h,049h,045h,04eh,054h,053h,000h	; 8f2b  .PATIENTS.

; ----------------------------------------------------------------------
; DATOS mensaje_8f35: "いろ いっかいづつ.."
;   0x8f35..0x8f43  (14 bytes)
DATA_mensaje_8f35:
	defb 00eh,0b2h,0dbh,020h,0b2h,0afh,0b6h,0b2h,0c2h,0deh,0c2h,02eh,02eh,000h	; 8f35  ... ..........

; ----------------------------------------------------------------------
; DATOS mensaje_8f43: "うえに あがる"
;   0x8f43..0x8f4e  (11 bytes)
DATA_mensaje_8f43:
	defb 00dh,0b3h,0b4h,0c6h,020h,0b1h,0b6h,0deh,0d9h,020h,000h	; 8f43  .... .... .

; ----------------------------------------------------------------------
; DATOS mensaje_8f4e: "かいだんが ある!"
;   0x8f4e..0x8f5b  (13 bytes)
DATA_mensaje_8f4e:
	defb 00fh,0b6h,0b2h,0c0h,0deh,0ddh,0b6h,0deh,020h,0b1h,0d9h,021h,000h	; 8f4e  ........ ..!.

; ----------------------------------------------------------------------
; DATOS mensaje_8f5b: "したに おりる"
;   0x8f5b..0x8f65  (10 bytes)
DATA_mensaje_8f5b:
	defb 00dh,0bch,0c0h,0c6h,020h,0b5h,0d8h,0d9h,020h,000h	; 8f5b  .... ... .

; ----------------------------------------------------------------------
; DATOS mensaje_8f65: "かいだんが ある!"
;   0x8f65..0x8f72  (13 bytes)
DATA_mensaje_8f65:
	defb 00fh,0b6h,0b2h,0c0h,0deh,0ddh,0b6h,0deh,020h,0b1h,0d9h,021h,000h	; 8f65  ........ ..!.

; ----------------------------------------------------------------------
; DATOS mensaje_8f72: "てんじょうに"
;   0x8f72..0x8f7c  (10 bytes)
DATA_mensaje_8f72:
	defb 00dh,0c3h,0ddh,0bch,0deh,0aeh,0b3h,0c6h,020h,000h	; 8f72  ........ .

; ----------------------------------------------------------------------
; DATOS mensaje_8f7c: "ぬけあなが ある!"
;   0x8f7c..0x8f88  (12 bytes)
DATA_mensaje_8f7c:
	defb 00fh,0c7h,0b9h,0b1h,0c5h,0b6h,0deh,020h,0b1h,0d9h,021h,000h	; 8f7c  ....... ..!.

; ----------------------------------------------------------------------
; DATOS mensaje_8f88: "じめんに"
;   0x8f88..0x8f90  (8 bytes)
DATA_mensaje_8f88:
	defb 00dh,0bch,0deh,0d2h,0ddh,0c6h,020h,000h	; 8f88  ...... .

; ----------------------------------------------------------------------
; DATOS mensaje_8f90: "ぬけあなが ある!"
;   0x8f90..0x8f9c  (12 bytes)
DATA_mensaje_8f90:
	defb 00fh,0c7h,0b9h,0b1h,0c5h,0b6h,0deh,020h,0b1h,0d9h,021h,000h	; 8f90  ....... ..!.

; ----------------------------------------------------------------------
; DATOS mensaje_8f9c: "てんじょうと"
;   0x8f9c..0x8fa6  (10 bytes)
DATA_mensaje_8f9c:
	defb 00ch,0c3h,0ddh,0bch,0deh,0aeh,0b3h,0c4h,020h,000h	; 8f9c  ........ .

; ----------------------------------------------------------------------
; DATOS mensaje_8fa6: "じめんに"
;   0x8fa6..0x8fae  (8 bytes)
DATA_mensaje_8fa6:
	defb 00eh,0bch,0deh,0d2h,0ddh,0c6h,020h,000h	; 8fa6  ...... .

; ----------------------------------------------------------------------
; DATOS mensaje_8fae: "ぬけあなが ある!"
;   0x8fae..0x8fba  (12 bytes)
DATA_mensaje_8fae:
	defb 010h,0c7h,0b9h,0b1h,0c5h,0b6h,0deh,020h,0b1h,0d9h,021h,000h	; 8fae  ....... ..!.

; ======================================================================
; CODIGO 0x8fba..0x9025  (107 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== LA VISTA EN TRES DIMENSIONES =====
; ----------------------------------------------------------------------
marcos:		; las cuatro ventanas
	call pantalla_en_blanco		;8fba   ; SCREEN 2, todo negro
	ld de,08c00h		;8fbd
	ld c,08bh		;8fc0
	call raya_vertical		;8fc2   ; una raya, en la columna D
	ld de,00c00h		;8fc5
	ld c,0bfh		;8fc8
	call raya_vertical		;8fca   ; una raya, en la columna D
	ld de,0f300h		;8fcd
	ld c,0bfh		;8fd0
	call raya_vertical		;8fd2   ; una raya, en la columna D
	ld de,00c00h		;8fd5
	ld c,0f3h		;8fd8
	call raya_horizontal		;8fda   ; una raya, en la linea E
	ld de,00c5bh		;8fdd
	ld c,0f3h		;8fe0
	call raya_horizontal		;8fe2   ; una raya, en la linea E
	ld de,00c8ch		;8fe5
	ld c,0f3h		;8fe8
	call raya_horizontal		;8fea   ; una raya, en la linea E
	ld de,00cbfh		;8fed
	ld c,0f3h		;8ff0
	call raya_horizontal		;8ff2   ; una raya, en la linea E
	ret			;8ff5
pantalla_en_blanco:		; SCREEN 2, todo negro
	ld a,002h		;8ff6
	ld (0fcafh),a		;8ff8
	call 0005fh		;8ffb   ; BIOS CHGMOD - Switches to given screen mode
	ld a,00fh		;8ffe
	ld (0f3e9h),a		;9000
	ld hl,00101h		;9003
	ld (0f3eah),hl		;9006
	call 00062h		;9009   ; BIOS CHGCLR - Changes the screen colors
	ld a,041h		;900c
	ld hl,(0f3c9h)		;900e   ; la tabla de los colores
	ld bc,01800h		;9011
	call 00056h		;9014   ; BIOS FILVRM - Fills VRAM with value
	ld hl,(0f3c9h)		;9017   ; la tabla de los colores
	ld de,(0f3cbh)		;901a   ; la tabla de los dibujos de los caracteres
	or a			;901e   ; sin acarreo, para restar
	sbc hl,de		;901f
	ld (0e822h),hl		;9021   ; de la forma a su color, en la VRAM
	ret			;9024

; ----------------------------------------------------------------------
; DATOS diagonales: Seis trozos de raya inclinada
;   0x9025..0x9055  (48 bytes)
DATA_diagonales:
	defb 001h,002h,004h,008h,010h,020h,040h,080h,080h,040h,020h,010h,008h,004h,002h,001h	; 9025  ..... @..@ .....
	defb 000h,000h,000h,000h,010h,020h,040h,080h,000h,000h,000h,000h,008h,004h,002h,001h	; 9035  ..... @.........
	defb 080h,040h,020h,010h,000h,000h,000h,000h,001h,002h,004h,008h,000h,000h,000h,000h	; 9045  .@ .............

; ======================================================================
; CODIGO 0x9055..0x9448  (1011 bytes)
; ======================================================================


raya_horizontal:		; una raya, en la linea E
	push de			;9055
	ld a,c			;9056
	sub d			;9057
	srl a		;9058   ; entre 8
	srl a		;905a
	srl a		;905c
	ld (0e81fh),a		;905e   ; cuantos puntos, o lo que se mezcla
	call direccion_del_punto		;9061
	ld (0e820h),hl		;9064   ; por donde va la raya
	pop de			;9067
	push de			;9068
	ld a,d			;9069
	ld b,0ffh		;906a
	call mascara_del_punto		;906c   ; los bits desde ese punto
	call escribe_un_byte		;906f   ; A, en la pantalla
	pop de			;9072
	ld d,c			;9073
	call direccion_del_punto		;9074
	ld a,c			;9077
	ld b,07fh		;9078
	call mascara_del_punto		;907a   ; los bits desde ese punto
	cpl			;907d
	call escribe_un_byte		;907e   ; A, en la pantalla
	ld a,(0e81fh)		;9081   ; cuantos puntos, o lo que se mezcla
	or a			;9084
	ret z			;9085
	ld b,a			;9086
	ld hl,(0e820h)		;9087   ; por donde va la raya
raya_de_caracteres:
	ld a,0ffh		;908a
	ld de,00008h		;908c   ; un caracter a la derecha
	add hl,de			;908f
	push hl			;9090
	call escribe_un_byte		;9091   ; A, en la pantalla
	pop hl			;9094
	djnz raya_de_caracteres		;9095
	ret			;9097
mascara_del_punto:		; los bits desde ese punto
	and 007h		;9098
mascara_del_punto_p1:
	or a			;909a
	jr z,mascara_del_punto_p2		;909b
	srl b		;909d   ; entre 2
	dec a			;909f
	jr mascara_del_punto_p1		;90a0
mascara_del_punto_p2:
	ld a,b			;90a2
	ret			;90a3
escribe_un_byte:		; A, en la pantalla
	ex de,hl			;90a4
	ld hl,(0f3cbh)		;90a5   ; la tabla de los dibujos de los caracteres
	add hl,de			;90a8
	call 0004dh		;90a9   ; BIOS WRTVRM - Writes data in VRAM
	ret			;90ac
direccion_del_punto:
	push de			;90ad
	ld a,e			;90ae
	and 0f8h		;90af
	ld l,a			;90b1
	ld h,000h		;90b2
	ld b,005h		;90b4   ; 5 veces
direccion_del_punto_p1:
	sla l		;90b6   ; por treinta y dos... y por ocho
	rl h		;90b8
	djnz direccion_del_punto_p1		;90ba
	ld a,e			;90bc
	and 007h		;90bd
	ld e,a			;90bf   ; la linea dentro del caracter
	ld d,000h		;90c0
	add hl,de			;90c2
	pop de			;90c3
	ld a,d			;90c4
	and 0f8h		;90c5
	ld e,a			;90c7   ; y la columna
	ld d,000h		;90c8
	add hl,de			;90ca
	ret			;90cb
raya_vertical:		; una raya, en la columna D
	ld a,c			;90cc
	sub e			;90cd
	ld (0e81fh),a		;90ce   ; cuantos puntos, o lo que se mezcla
	push de			;90d1
	call direccion_del_punto		;90d2
	ld (0e820h),hl		;90d5   ; por donde va la raya
	pop de			;90d8
	push de			;90d9
	ld a,d			;90da
	and 007h		;90db
	ld b,080h		;90dd
raya_vertical_p1:
	or a			;90df
	jr z,raya_vertical_p2		;90e0
	srl b		;90e2   ; entre 2
	dec a			;90e4
	jr raya_vertical_p1		;90e5
raya_vertical_p2:
	pop de			;90e7
	push de			;90e8
	ld a,b			;90e9
	ld (0e824h),a		;90ea   ; la mascara de un punto
	ld a,e			;90ed
	and 007h		;90ee
	ld b,a			;90f0
	ld a,008h		;90f1
	sub b			;90f3
	ld b,a			;90f4
	ld hl,(0e820h)		;90f5   ; por donde va la raya
raya_vertical_p3:
	ld a,(0e824h)		;90f8   ; la mascara de un punto
	push hl			;90fb
	call escribe_un_byte		;90fc   ; A, en la pantalla
	pop hl			;90ff
	inc hl			;9100
	djnz raya_vertical_p3		;9101
	pop de			;9103
	ld a,c			;9104
	sub e			;9105
	push bc			;9106
	srl a		;9107   ; entre 8
	srl a		;9109
	srl a		;910b
	dec a			;910d
	ld b,a			;910e
	ld hl,(0e820h)		;910f   ; por donde va la raya
	ld a,0f8h		;9112
	and l			;9114
	ld l,a			;9115
raya_vertical_p4:
	ld de,00100h		;9116   ; una fila mas abajo
	add hl,de			;9119
	ld a,(0e824h)		;911a   ; la mascara de un punto
	push bc			;911d
	ld bc,00008h		;911e
	push hl			;9121
	call 00056h		;9122   ; BIOS FILVRM - Fills VRAM with value
	pop hl			;9125
	pop bc			;9126
	djnz raya_vertical_p4		;9127
	pop bc			;9129
	ld a,c			;912a
	and 007h		;912b
	ld c,a			;912d
	inc c			;912e
	ld b,000h		;912f
	ld de,00100h		;9131   ; una fila mas abajo
	add hl,de			;9134
	ld a,(0e824h)		;9135   ; la mascara de un punto
	call 00056h		;9138   ; BIOS FILVRM - Fills VRAM with value
	ret			;913b
borra_la_vista:		; limpia el dibujo y el texto
	call borra_lo_de_abajo		;913c   ; limpia el texto y los mensajes
borra_el_dibujo:		; diez filas de doce caracteres
	ld hl,(0f3cdh)		;913f   ; la tabla de los sprites
	ld de,00014h		;9142
	add hl,de			;9145
	ld a,0d0h		;9146
	call 0004dh		;9148   ; BIOS WRTVRM - Writes data in VRAM
	ld hl,(0f3cbh)		;914b   ; la tabla de los dibujos de los caracteres
	ld de,00190h		;914e   ; fila 1, punto 144
	add hl,de			;9151
	ld de,00100h		;9152
	push hl			;9155
	ld b,00ah		;9156   ; 10 veces
borra_el_dibujo_p1:
	push bc			;9158
	ld bc,00060h		;9159
	xor a			;915c   ; nada
	call 00056h		;915d   ; BIOS FILVRM - Fills VRAM with value
	pop bc			;9160
	add hl,de			;9161
	djnz borra_el_dibujo_p1		;9162
	pop hl			;9164
	ld de,(0e822h)		;9165   ; de la forma a su color, en la VRAM
	add hl,de			;9169   ; su color
	ld b,00ah		;916a   ; 10 veces
	ld de,00100h		;916c
borra_el_dibujo_p2:
	push bc			;916f
	ld bc,00060h		;9170
	ld a,040h		;9173
	call 00056h		;9175   ; BIOS FILVRM - Fills VRAM with value
	pop bc			;9178
	add hl,de			;9179
	djnz borra_el_dibujo_p2		;917a
	ld hl,(0f3c7h)		;917c   ; la tabla de los nombres
	ld de,00033h		;917f
	add hl,de			;9182
	ld b,007h		;9183
	ld a,013h		;9185
	add a,020h		;9187
	call reparte_los_numeros_de_caracter		;9189
	ld b,003h		;918c
	ld a,013h		;918e
	call reparte_los_numeros_de_caracter		;9190
	ret			;9193
reparte_los_numeros_de_caracter:
	ld de,00016h		;9194
reparte_los_numeros_de_caracter_p1:
	ld c,00ah		;9197
reparte_los_numeros_de_caracter_p2:
	push af			;9199
	call 0004dh		;919a   ; BIOS WRTVRM - Writes data in VRAM | numeros seguidos, de diez en diez
	pop af			;919d
	inc a			;919e
	inc hl			;919f   ; la casilla siguiente
	dec c			;91a0
	jr nz,reparte_los_numeros_de_caracter_p2		;91a1
	add hl,de			;91a3
	add a,016h		;91a4
	djnz reparte_los_numeros_de_caracter_p1		;91a6
	ret			;91a8
borra_lo_de_abajo:		; limpia el texto y los mensajes
	call borra_el_texto		;91a9
	call borra_los_mensajes		;91ac   ; cinco filas
	ret			;91af
borra_el_texto:
	ld b,005h		;91b0
	ld hl,(0f3cbh)		;91b2   ; la tabla de los dibujos de los caracteres
	ld de,00c90h		;91b5   ; fila 12, punto 144
	add hl,de			;91b8
borra_el_texto_p1:
	push bc			;91b9
	xor a			;91ba   ; nada
	ld bc,00060h		;91bb
	call 00056h		;91be   ; BIOS FILVRM - Fills VRAM with value
	push hl			;91c1
	ld de,(0e822h)		;91c2   ; de la forma a su color, en la VRAM
	add hl,de			;91c6   ; su color
	ld bc,00060h		;91c7
	xor a			;91ca   ; nada
	call 00056h		;91cb   ; BIOS FILVRM - Fills VRAM with value
	pop hl			;91ce
	pop bc			;91cf
	ld de,00100h		;91d0   ; una fila mas abajo
	add hl,de			;91d3
	djnz borra_el_texto_p1		;91d4
	ret			;91d6
borra_los_mensajes:		; cinco filas
	ld hl,(0f3cbh)		;91d7   ; la tabla de los dibujos de los caracteres
	ld de,01210h		;91da   ; fila 18, punto 16
	add hl,de			;91dd
	ld b,005h		;91de   ; 5 veces
borra_los_mensajes_p1:
	push bc			;91e0
	xor a			;91e1   ; nada
	ld bc,000e0h		;91e2
	call 00056h		;91e5   ; BIOS FILVRM - Fills VRAM with value
	pop bc			;91e8
	ld de,00100h		;91e9   ; una fila mas abajo
	add hl,de			;91ec
	djnz borra_los_mensajes_p1		;91ed
	ret			;91ef
techo_en_punta:		; las rayas del techo
	ld de,00198h		;91f0   ; fila 1, punto 152
	ld hl,(0f3cbh)		;91f3   ; la tabla de los dibujos de los caracteres
	add hl,de			;91f6
	ld b,004h		;91f7   ; 4 veces
techo_en_punta_p1:
	push bc			;91f9
	push hl			;91fa
	ex de,hl			;91fb
	ld hl,0902dh		;91fc
	ld bc,00008h		;91ff
	call 0005ch		;9202   ; BIOS LDIRVM - Block transfers to VRAM from memory
	pop hl			;9205
	pop bc			;9206
	ld de,00108h		;9207   ; una fila mas abajo y un caracter a la derecha
	add hl,de			;920a
	djnz techo_en_punta_p1		;920b
	ex de,hl			;920d
	ld hl,09045h		;920e
	ld bc,00004h		;9211
	call 0005ch		;9214   ; BIOS LDIRVM - Block transfers to VRAM from memory
	ld de,001e0h		;9217   ; fila 1, punto 224
	ld hl,(0f3cbh)		;921a   ; la tabla de los dibujos de los caracteres
	add hl,de			;921d
	ld b,004h		;921e   ; 4 veces
techo_en_punta_p2:
	push bc			;9220
	push hl			;9221
	ex de,hl			;9222
	ld hl,09025h		;9223   ; diagonales
	ld bc,00008h		;9226
	call 0005ch		;9229   ; BIOS LDIRVM - Block transfers to VRAM from memory
	pop hl			;922c
	pop bc			;922d
	ld de,000f8h		;922e   ; una fila mas abajo y un caracter a la izquierda
	add hl,de			;9231
	djnz techo_en_punta_p2		;9232
	ex de,hl			;9234
	ld hl,0904dh		;9235
	ld bc,00004h		;9238
	call 0005ch		;923b   ; BIOS LDIRVM - Block transfers to VRAM from memory
	ret			;923e
rayas_del_techo:
	ld d,098h		;923f
	ld e,00fh		;9241
	ld c,0e0h		;9243
	call raya_horizontal		;9245   ; una raya, en la linea E
	ld d,098h		;9248
	ld e,01fh		;924a
	ld c,0e0h		;924c
	call raya_horizontal		;924e   ; una raya, en la linea E
	ld d,0a8h		;9251
	ld e,027h		;9253
	ld c,0d0h		;9255
	call raya_horizontal		;9257   ; una raya, en la linea E
	ld d,0b0h		;925a
	ld e,02bh		;925c
	ld c,0cfh		;925e
	call raya_horizontal		;9260   ; una raya, en la linea E
	ret			;9263
suelo_en_punta:		; las rayas del suelo
	ld de,00a98h		;9264   ; fila 10, punto 152
	ld hl,(0f3cbh)		;9267   ; la tabla de los dibujos de los caracteres
	add hl,de			;926a
	ld b,004h		;926b   ; 4 veces
suelo_en_punta_p1:
	push bc			;926d
	push hl			;926e
	ex de,hl			;926f
	ld hl,09025h		;9270   ; diagonales
	ld bc,00008h		;9273
	call 0005ch		;9276   ; BIOS LDIRVM - Block transfers to VRAM from memory
	pop hl			;9279
	pop bc			;927a
	ld de,000f8h		;927b
	or a			;927e   ; sin acarreo, para restar
	sbc hl,de		;927f
	djnz suelo_en_punta_p1		;9281
	ex de,hl			;9283
	ld hl,09035h		;9284
	ld bc,00008h		;9287
	call 0005ch		;928a   ; BIOS LDIRVM - Block transfers to VRAM from memory
	ld de,00ae0h		;928d   ; fila 10, punto 224
	ld hl,(0f3cbh)		;9290   ; la tabla de los dibujos de los caracteres
	add hl,de			;9293
	ld b,004h		;9294   ; 4 veces
suelo_en_punta_p2:
	push bc			;9296
	push hl			;9297
	ex de,hl			;9298
	ld hl,0902dh		;9299
	ld bc,00008h		;929c
	call 0005ch		;929f   ; BIOS LDIRVM - Block transfers to VRAM from memory
	pop hl			;92a2
	pop bc			;92a3
	ld de,00108h		;92a4
	or a			;92a7   ; sin acarreo, para restar
	sbc hl,de		;92a8
	djnz suelo_en_punta_p2		;92aa
	ex de,hl			;92ac
	ld hl,0903dh		;92ad
	ld bc,00008h		;92b0
	call 0005ch		;92b3   ; BIOS LDIRVM - Block transfers to VRAM from memory
	ret			;92b6
rayas_del_suelo:
	ld d,098h		;92b7
	ld e,050h		;92b9
	ld c,0e0h		;92bb
	call raya_horizontal		;92bd   ; una raya, en la linea E
	ld d,098h		;92c0
	ld e,040h		;92c2
	ld c,0e0h		;92c4
	call raya_horizontal		;92c6   ; una raya, en la linea E
	ld d,0a8h		;92c9
	ld e,038h		;92cb
	ld c,0d0h		;92cd
	call raya_horizontal		;92cf   ; una raya, en la linea E
	ld d,0b0h		;92d2
	ld e,034h		;92d4
	ld c,0cfh		;92d6
	call raya_horizontal		;92d8   ; una raya, en la linea E
	ret			;92db
dibuja_lo_que_ve:		; techo, suelo y muros
	call borra_la_vista		;92dc   ; limpia el dibujo y el texto
	ld a,(0e82fh)		;92df   ; el piso: 0 la ciudad, 1 a 5 bajo tierra, 6 los colores, 7 la torre
	and 007h		;92e2
	cp 007h		;92e4   ; en la torre, sin techo
	jr z,dibuja_lo_que_ve_p1		;92e6
	or a			;92e8
	call nz,techo_en_punta		;92e9   ; las rayas del techo
	call suelo_en_punta		;92ec   ; las rayas del suelo
dibuja_lo_que_ve_p1:
	call mira_alrededor		;92ef
	call dibuja_los_muros		;92f2
	ld a,(0e82fh)		;92f5   ; el piso: 0 la ciudad, 1 a 5 bajo tierra, 6 los colores, 7 la torre
	cp 007h		;92f8   ; la torre
	jr z,dibuja_lo_que_ve_p2		;92fa
	call rayas_del_suelo		;92fc
	ld a,(0e82fh)		;92ff   ; el piso: 0 la ciudad, 1 a 5 bajo tierra, 6 los colores, 7 la torre
	or a			;9302   ; en la ciudad
	call nz,rayas_del_techo		;9303
dibuja_lo_que_ve_p2:
	ld hl,(0f3c9h)		;9306   ; la tabla de los colores
	ld de,00098h		;9309
	add hl,de			;930c
	ld a,041h		;930d
	call 0004dh		;930f   ; BIOS WRTVRM - Writes data in VRAM
	ld de,00048h		;9312
	add hl,de			;9315
	ld a,041h		;9316
	call 0004dh		;9318   ; BIOS WRTVRM - Writes data in VRAM
	ret			;931b
mira_alrededor:
	call deja_en_su_sitio		;931c   ; el mapa da la vuelta: de un borde se pasa al otro
	call lee_la_casilla		;931f   ; que hay aqui y quien espera
	call mira_cuatro_casillas		;9322   ; adelante, y los lados de cada una
	ret			;9325
deja_en_su_sitio:		; el mapa da la vuelta: de un borde se pasa al otro
	ld a,(0e82dh)		;9326   ; la X
	and 00fh		;9329
	ld (0e82dh),a		;932b   ; la X
	ld b,a			;932e
	ld a,(0e82eh)		;932f   ; la Y
	and 00fh		;9332
	ld (0e82eh),a		;9334   ; la Y
	rrca			;9337
	rrca			;9338
	rrca			;9339
	rrca			;933a
	or b			;933b
	ld (0e82ah),a		;933c   ; la casilla: Y por dieciseis, mas X
	ld a,(0e82fh)		;933f   ; el piso: 0 la ciudad, 1 a 5 bajo tierra, 6 los colores, 7 la torre
	and 007h		;9342
	ld (0e82fh),a		;9344   ; el piso: 0 la ciudad, 1 a 5 bajo tierra, 6 los colores, 7 la torre
	ld a,(0e830h)		;9347   ; hacia donde mira: norte, este, sur, oeste
	and 003h		;934a
	ld (0e830h),a		;934c   ; hacia donde mira: norte, este, sur, oeste
	ld b,a			;934f
	ld a,003h		;9350
	sub b			;9352
	ld (0e825h),a		;9353   ; que dos bits son los de enfrente
	inc a			;9356
	and 003h		;9357
	ld (0e828h),a		;9359   ; los de la izquierda
	dec a			;935c
	dec a			;935d
	and 003h		;935e
	ld (0e826h),a		;9360   ; los de la derecha
	dec a			;9363
	and 003h		;9364
	ld (0e827h),a		;9366   ; los de detras
	ret			;9369
lee_la_casilla:		; que hay aqui y quien espera
	ld hl,0b000h		;936a
	ld a,(0e82ah)		;936d   ; la casilla: Y por dieciseis, mas X
	ld e,a			;9370
	ld a,(0e82fh)		;9371   ; el piso: 0 la ciudad, 1 a 5 bajo tierra, 6 los colores, 7 la torre
	ld d,a			;9374
	add hl,de			;9375
	ld (0e82bh),hl		;9376   ; donde esta en el mapa
	ld de,03000h		;9379   ; de la ROM a la copia de la RAM
	add hl,de			;937c
	ld a,(hl)			;937d
	push af			;937e
	and 00fh		;937f
	ld (0e832h),a		;9381   ; que casilla es
	pop af			;9384
	and 0f0h		;9385
	rrca			;9387
	rrca			;9388
	rrca			;9389
	rrca			;938a
	ld (0e831h),a		;938b   ; quien espera en esta casilla
	ret			;938e
mira_cuatro_casillas:		; adelante, y los lados de cada una
	ld ix,0e809h		;938f   ; los cuatro muros de enfrente
	ld hl,(0e82bh)		;9393   ; donde esta en el mapa
	ld b,004h		;9396
una_casilla_mas_alla:
	push bc			;9398
	ld a,(0e825h)		;9399   ; que dos bits son los de enfrente
	ld (0e829h),a		;939c   ; los que se miran ahora
	call muro_de_ese_lado		;939f   ; dos bits
	ld (ix+000h),a		;93a2   ; enfrente
	ld a,(0e826h)		;93a5   ; los de la derecha
	ld (0e829h),a		;93a8   ; los que se miran ahora
	call muro_de_ese_lado		;93ab   ; dos bits
	ld (ix+004h),a		;93ae   ; a la derecha
	ld a,(0e828h)		;93b1   ; los de la izquierda
	ld (0e829h),a		;93b4   ; los que se miran ahora
	call muro_de_ese_lado		;93b7   ; dos bits
	ld (ix+008h),a		;93ba   ; a la izquierda
	push hl			;93bd
	call da_un_paso_a_un_lado		;93be
	ld a,(0e825h)		;93c1   ; que dos bits son los de enfrente
	ld (0e829h),a		;93c4   ; los que se miran ahora
	call muro_de_ese_lado		;93c7   ; dos bits
	ld (ix+00ch),a		;93ca   ; detras, a la derecha
	pop hl			;93cd
	push hl			;93ce
	call da_un_paso_al_otro_lado		;93cf
	call muro_de_ese_lado		;93d2   ; dos bits
	ld (ix+010h),a		;93d5   ; detras, a la izquierda
	pop hl			;93d8
	call da_un_paso_adelante		;93d9
	inc ix		;93dc
	pop bc			;93de
	djnz una_casilla_mas_alla		;93df
	ld a,(0e809h)		;93e1   ; los cuatro muros de enfrente
	ld (0e834h),a		;93e4   ; lo que tiene delante: 0 nada, 1 puerta secreta, 2 muro, 3 puerta
	ld c,000h		;93e7
	ld hl,(0e82bh)		;93e9   ; donde esta en el mapa
	ld a,(0e827h)		;93ec   ; los de detras
	ld (0e829h),a		;93ef   ; los que se miran ahora
	call muro_de_ese_lado		;93f2   ; dos bits
	cp 001h		;93f5
	jr nz,hay_puerta_secreta		;93f7
	ld c,001h		;93f9
hay_puerta_secreta:
	ld a,(0e809h)		;93fb   ; los cuatro muros de enfrente
	cp 001h		;93fe   ; una puerta secreta
	jr nz,hay_puerta_secreta_p1		;9400
	ld c,001h		;9402
hay_puerta_secreta_p1:
	ld a,(0e80dh)		;9404   ; los cuatro muros de la derecha
	cp 001h		;9407   ; una puerta secreta
	jr nz,hay_puerta_secreta_p2		;9409
	ld c,001h		;940b
hay_puerta_secreta_p2:
	ld a,(0e811h)		;940d   ; los cuatro muros de la izquierda
	cp 001h		;9410   ; una puerta secreta
	jr nz,hay_puerta_secreta_p3		;9412
	ld c,001h		;9414
hay_puerta_secreta_p3:
	ld a,c			;9416
	ld (0e833h),a		;9417   ; 1, hay una puerta secreta al lado
	ret			;941a
muro_de_ese_lado:		; dos bits
	ld a,(0e829h)		;941b   ; los que se miran ahora
	ld b,a			;941e
	inc b			;941f
	ld a,(hl)			;9420
muro_de_ese_lado_p1:
	dec b			;9421
	jr z,muro_de_ese_lado_p2		;9422
	rrca			;9424
	rrca			;9425
	jr muro_de_ese_lado_p1		;9426
muro_de_ese_lado_p2:
	and 003h		;9428
	ret			;942a
da_un_paso_a_un_lado:
	push hl			;942b
	ld hl,0944ah		;942c
	jr da_un_paso_adelante_p1		;942f
da_un_paso_al_otro_lado:
	push hl			;9431
	ld hl,0944eh		;9432
	jr da_un_paso_adelante_p1		;9435
da_un_paso_adelante:
	push hl			;9437
	ld hl,09448h		;9438   ; un paso hacia
da_un_paso_adelante_p1:
	ld a,(0e830h)		;943b   ; hacia donde mira: norte, este, sur, oeste
	add a,a			;943e   ; por 2
	ld e,a			;943f
	ld d,000h		;9440
	add hl,de			;9442
	ld e,(hl)			;9443
	inc hl			;9444
	ld d,(hl)			;9445
	ex de,hl			;9446
	jp (hl)			;9447

; ----------------------------------------------------------------------
; DATOS un_paso_hacia: Siete direcciones: una casilla al norte, al este, al
;   sur o al oeste
;   0x9448..0x9456  (14 bytes)
DATA_un_paso_hacia:
	defb 056h,094h,05ch,094h,06ah,094h,070h,094h,056h,094h,05ch,094h,06ah,094h	; 9448  V.\.j.p.V.\.j.

; ======================================================================
; CODIGO 0x9456..0x956b  (277 bytes)
; ======================================================================


una_al_norte:
	pop hl			;9456
	ld a,l			;9457
	sub 010h		;9458
	ld l,a			;945a
	ret			;945b
una_al_este:
	pop hl			;945c
	ld a,l			;945d
	inc a			;945e   ; una columna mas
	and 00fh		;945f   ; sin salir de la fila: da la vuelta
	push af			;9461
	ld a,l			;9462
	and 0f0h		;9463
	ld l,a			;9465
	pop af			;9466
	or l			;9467
	ld l,a			;9468
	ret			;9469
una_al_sur:
	pop hl			;946a
	ld a,l			;946b
	add a,010h		;946c
	ld l,a			;946e
	ret			;946f
una_al_oeste:
	pop hl			;9470
	ld a,l			;9471
	dec a			;9472   ; una columna menos
	and 00fh		;9473   ; sin salir de la fila: da la vuelta
	push af			;9475
	ld a,l			;9476
	and 0f0h		;9477
	ld l,a			;9479
	pop af			;947a
	or l			;947b
	ld l,a			;947c
	ret			;947d
dibuja_los_muros:
	call lado_derecho		;947e
	call lado_izquierdo		;9481
	call enfrente		;9484
	ret			;9487
lado_derecho:
	call muro_derecho_1		;9488
	ret nz			;948b   ; si habia muro, ya esta
	call hueco_derecho_1		;948c
	ret nz			;948f
	call hueco_derecho_1_lejos		;9490
	ret			;9493
lado_izquierdo:
	call muro_izquierdo_1		;9494
	ret nz			;9497   ; si habia muro, ya esta
	call hueco_izquierdo_1		;9498
	ret nz			;949b
	call hueco_izquierdo_1_lejos		;949c
	ret			;949f
enfrente:
	ld a,(0e809h)		;94a0   ; los cuatro muros de enfrente
	or a			;94a3   ; nada enfrente
	jr z,si_enfrente_esta_abierto		;94a4
	call muro_pegado		;94a6
	ret			;94a9
si_enfrente_esta_abierto:
	call segundo_a_la_derecha		;94aa
	call segundo_a_la_izquierda		;94ad
	call segundo_enfrente		;94b0
	ret			;94b3
segundo_a_la_derecha:
	call muro_derecho_2		;94b4
	ret nz			;94b7   ; si habia muro, ya esta
	call hueco_derecho_2		;94b8
	ret nz			;94bb
	call hueco_derecho_2_lejos		;94bc
	ret			;94bf
segundo_a_la_izquierda:
	call muro_izquierdo_2		;94c0
	ret nz			;94c3   ; si habia muro, ya esta
	call hueco_izquierdo_2		;94c4
	ret nz			;94c7
	call hueco_izquierdo_2_lejos		;94c8
	ret			;94cb
segundo_enfrente:
	ld a,(0e80ah)		;94cc   ; los cuatro muros de enfrente
	or a			;94cf   ; nada a dos pasos
	jr z,si_el_segundo_esta_abierto		;94d0
	call muro_a_dos_pasos		;94d2
	ret			;94d5
si_el_segundo_esta_abierto:
	call tercero_a_la_derecha		;94d6
	call tercero_a_la_izquierda		;94d9
	call tercero_enfrente		;94dc
	ret			;94df
tercero_a_la_derecha:
	call muro_derecho_3		;94e0
	ret nz			;94e3   ; si habia muro, ya esta
	call hueco_derecho_3		;94e4
	ret nz			;94e7
	call hueco_derecho_3_lejos		;94e8
	ret			;94eb
tercero_a_la_izquierda:
	call muro_izquierdo_3		;94ec
	ret nz			;94ef   ; si habia muro, ya esta
	call hueco_izquierdo_3		;94f0
	ret nz			;94f3
	call hueco_izquierdo_3_lejos		;94f4
	ret			;94f7
tercero_enfrente:
	ld a,(0e80bh)		;94f8   ; los cuatro muros de enfrente
	or a			;94fb   ; nada a tres
	jr z,tercero_enfrente_p1		;94fc
	call muro_a_tres_pasos		;94fe
	ret			;9501
tercero_enfrente_p1:
	call cuarto_a_la_derecha		;9502
	call cuarto_a_la_izquierda		;9505
	call muro_al_fondo		;9508
	ret			;950b
cuarto_a_la_derecha:
	call muro_derecho_4		;950c
	ret nz			;950f
	call hueco_derecho_4		;9510
	ret			;9513
cuarto_a_la_izquierda:
	call muro_izquierdo_4		;9514
	ret nz			;9517
	call hueco_izquierdo_4		;9518
	ret			;951b
muro_pegado:
	call color_de_frente		;951c   ; segun sea muro, puerta secreta o puerta
	ld de,00208h		;951f
	ld bc,00608h		;9522
	ld a,054h		;9525
	call pinta_un_muro		;9527   ; C columnas por B filas
	ld de,00808h		;952a
	ld bc,00208h		;952d
	ld a,014h		;9530
	call pinta_la_parte_de_abajo		;9532   ; las otras dos filas
	ld a,(0e809h)		;9535   ; los cuatro muros de enfrente
	cp 003h		;9538   ; una puerta: con su adorno
	jr nz,muro_pegado_p1		;953a
	ld hl,(0f3c7h)		;953c   ; la tabla de los nombres
	ld de,000b5h		;953f
	add hl,de			;9542
	ld a,e			;9543
	call 0004dh		;9544   ; BIOS WRTVRM - Writes data in VRAM
	call esquina_de_la_vista		;9547   ; HL, donde empieza el dibujo en tres dimensiones
	ld de,00510h		;954a   ; fila 5, punto 16
	add hl,de			;954d
	push hl			;954e
	ex de,hl			;954f
	ld hl,0956bh		;9550   ; adorno de la puerta
	ld bc,00008h		;9553
	call 0005ch		;9556   ; BIOS LDIRVM - Block transfers to VRAM from memory
	pop hl			;9559
	ld de,(0e822h)		;955a   ; de la forma a su color, en la VRAM
	add hl,de			;955e   ; su color
	ld a,(0e838h)		;955f   ; el color de las puertas
	ld bc,00008h		;9562
	call 00056h		;9565   ; BIOS FILVRM - Fills VRAM with value
muro_pegado_p1:
	jp dibujado		;9568   ; ya esta: no hace falta mirar mas lejos

; ----------------------------------------------------------------------
; DATOS adorno_de_la_puerta: Un cuadrado pequeno
;   0x956b..0x9573  (8 bytes)
DATA_adorno_de_la_puerta:
	defb 000h,000h,03ch,03ch,03ch,03ch,000h,000h	; 956b  ..<<<<..

; ======================================================================
; CODIGO 0x9573..0x974a  (471 bytes)
; ======================================================================


pinta_un_muro:		; C columnas por B filas
	call raya_de_arriba_del_muro		;9573
	ld d,000h		;9576
	call numera_el_muro		;9578   ; los numeros de caracter, para pintarlo
	ret			;957b
raya_de_arriba_del_muro:
	push af			;957c
	push bc			;957d
	ld a,c			;957e
	ld (0e81dh),a		;957f   ; cuantas columnas
	call esquina_de_la_vista		;9582   ; HL, donde empieza el dibujo en tres dimensiones
	add hl,de			;9585
	call un_caracter_lleno		;9586   ; ocho lineas del color del muro
	pop bc			;9589
	pop af			;958a
	ld hl,(0f3c7h)		;958b   ; la tabla de los nombres
	ld e,a			;958e
	ret			;958f
numera_el_muro:		; los numeros de caracter, para pintarlo
	add hl,de			;9590
numera_el_muro_p1:
	push hl			;9591
	push af			;9592
	ld a,(0e81dh)		;9593   ; cuantas columnas
	ld c,a			;9596
	pop af			;9597
numera_el_muro_p2:
	push af			;9598
	call 0004dh		;9599   ; BIOS WRTVRM - Writes data in VRAM
	pop af			;959c
	inc hl			;959d
	dec c			;959e
	jr nz,numera_el_muro_p2		;959f
	pop hl			;95a1
	ld de,00020h		;95a2   ; un renglon de la pantalla
	add hl,de			;95a5
	djnz numera_el_muro_p1		;95a6
	ret			;95a8
pinta_la_parte_de_abajo:		; las otras dos filas
	call raya_de_arriba_del_muro		;95a9
	ld d,001h		;95ac
	call numera_el_muro		;95ae   ; los numeros de caracter, para pintarlo
	ret			;95b1
muro_a_dos_pasos:
	call color_de_frente		;95b2   ; segun sea muro, puerta secreta o puerta
	ld de,00418h		;95b5
	ld bc,00404h		;95b8
	ld a,096h		;95bb
	call pinta_un_muro		;95bd   ; C columnas por B filas
	jp dibujado		;95c0   ; ya esta: no hace falta mirar mas lejos
muro_a_tres_pasos:
	call color_de_frente		;95c3   ; segun sea muro, puerta secreta o puerta
	ld de,00520h		;95c6
	ld bc,00202h		;95c9
	ld a,0b7h		;95cc
	call pinta_un_muro		;95ce   ; C columnas por B filas
	jp dibujado		;95d1   ; ya esta: no hace falta mirar mas lejos
muro_al_fondo:
	ld a,(0e80ch)		;95d4   ; los cuatro muros de enfrente
	or a			;95d7   ; nada al fondo
	ret z			;95d8
	call color_de_frente		;95d9   ; segun sea muro, puerta secreta o puerta
	call esquina_de_la_vista		;95dc   ; HL, donde empieza el dibujo en tres dimensiones
	ld a,(0e814h)		;95df   ; los cuatro muros de la izquierda
	or a			;95e2   ; ese lado esta abierto
	jr nz,muro_al_fondo_p1		;95e3
	ld a,(0e81ch)		;95e5   ; lo que hay detras de los huecos de la izquierda
	or a			;95e8   ; no hay
	jr z,muro_al_fondo_p2		;95e9
muro_al_fondo_p1:
	ld de,00524h		;95eb
	call pinta_un_pico		;95ee   ; la punta donde se juntan dos muros
	ld de,00620h		;95f1
	call pinta_un_pico		;95f4   ; la punta donde se juntan dos muros
	jr muro_al_fondo_p3		;95f7
muro_al_fondo_p2:
	push hl			;95f9
	ld de,00524h		;95fa   ; fila 5, punto 36
	add hl,de			;95fd
	ld a,00fh		;95fe
	call mezcla_un_trozo		;9600   ; medio caracter, sin borrar el otro medio
	ld de,000fch		;9603   ; la otra mitad, una fila mas abajo
	add hl,de			;9606
	ld a,00fh		;9607
	call mezcla_un_trozo		;9609   ; medio caracter, sin borrar el otro medio
	pop hl			;960c
muro_al_fondo_p3:
	ld a,(0e810h)		;960d   ; los cuatro muros de la derecha
	or a			;9610   ; ese lado esta abierto
	jr nz,muro_al_fondo_p4		;9611
	ld a,(0e818h)		;9613   ; lo que hay detras de los huecos de la derecha
	or a			;9616   ; no hay
	jr z,muro_al_fondo_p5		;9617
muro_al_fondo_p4:
	ld de,0052ch		;9619
	call pinta_un_pico		;961c   ; la punta donde se juntan dos muros
	ld de,00628h		;961f
	call pinta_un_pico		;9622   ; la punta donde se juntan dos muros
	jr muro_al_fondo_p6		;9625
muro_al_fondo_p5:
	ld de,0052ch		;9627   ; fila 5, punto 44
	add hl,de			;962a
	ld a,0f0h		;962b
	call mezcla_un_trozo		;962d   ; medio caracter, sin borrar el otro medio
	ld de,000fch		;9630   ; la otra mitad, una fila mas abajo
	add hl,de			;9633
	ld a,0f0h		;9634
	call mezcla_un_trozo		;9636   ; medio caracter, sin borrar el otro medio
muro_al_fondo_p6:
	jp dibujado		;9639   ; ya esta: no hace falta mirar mas lejos
mezcla_un_trozo:		; medio caracter, sin borrar el otro medio
	push hl			;963c
	ld (0e81fh),a		;963d   ; cuantos puntos, o lo que se mezcla
	ld b,004h		;9640
mezcla_un_trozo_p1:
	call 0004ah		;9642   ; BIOS RDVRM - Reads the content of VRAM
	ld e,a			;9645
	ld a,(0e81fh)		;9646   ; cuantos puntos, o lo que se mezcla
	or e			;9649
	call 0004dh		;964a   ; BIOS WRTVRM - Writes data in VRAM
	push hl			;964d
	ld de,(0e822h)		;964e   ; de la forma a su color, en la VRAM
	add hl,de			;9652   ; su color
	call 0004ah		;9653   ; BIOS RDVRM - Reads the content of VRAM
	and 00fh		;9656
	ld e,a			;9658
	ld a,(0e81eh)		;9659   ; de que color
	or e			;965c
	call 0004dh		;965d   ; BIOS WRTVRM - Writes data in VRAM
	pop hl			;9660
	inc hl			;9661
	djnz mezcla_un_trozo_p1		;9662
	pop hl			;9664
	ret			;9665
pinta_un_pico:		; la punta donde se juntan dos muros
	push hl			;9666
	add hl,de			;9667
	ld de,(0e822h)		;9668   ; de la forma a su color, en la VRAM
	add hl,de			;966c   ; su color
	ld b,004h		;966d
	ld a,(0e81eh)		;966f   ; de que color
	and 0f0h		;9672
	rrca			;9674
	rrca			;9675
	rrca			;9676
	rrca			;9677
pinta_un_pico_p1:
	push af			;9678
	call 0004ah		;9679   ; BIOS RDVRM - Reads the content of VRAM
	and 0f0h		;967c
	ld c,a			;967e
	pop af			;967f
	or c			;9680
	call 0004dh		;9681   ; BIOS WRTVRM - Writes data in VRAM
	inc hl			;9684
	djnz pinta_un_pico_p1		;9685
	pop hl			;9687
	ret			;9688
muro_derecho_1:
	ld a,(0e80dh)		;9689   ; los cuatro muros de la derecha
	or a			;968c   ; ese lado esta abierto
	ret z			;968d
	call color_de_lado		;968e   ; segun sea muro, puerta secreta o puerta
	call esquina_de_la_vista		;9691   ; HL, donde empieza el dibujo en tres dimensiones
	ld de,00148h		;9694   ; fila 1, punto 72
	add hl,de			;9697
	call cuesta_derecha_arriba		;9698   ; un caracter en cuesta
	ld de,00700h		;969b   ; siete filas mas abajo
	add hl,de			;969e
	call un_caracter_lleno		;969f   ; ocho lineas del color del muro
	call una_fila_mas_abajo		;96a2   ; HL, una fila mas abajo
	call un_caracter_lleno		;96a5   ; ocho lineas del color del muro
	call una_fila_mas_abajo		;96a8   ; HL, una fila mas abajo
	call cuesta_derecha_abajo		;96ab   ; un caracter en cuesta
	ld de,00248h		;96ae
	ld bc,00601h		;96b1
	ld a,05ch		;96b4
	call pinta_un_muro		;96b6   ; C columnas por B filas
	jp dibujado		;96b9   ; ya esta: no hace falta mirar mas lejos
muro_derecho_2:
	ld a,(0e80eh)		;96bc   ; los cuatro muros de la derecha
	or a			;96bf   ; ese lado esta abierto
	ret z			;96c0
	call color_de_lado		;96c1   ; segun sea muro, puerta secreta o puerta
	call esquina_de_la_vista		;96c4   ; HL, donde empieza el dibujo en tres dimensiones
	ld de,00240h		;96c7   ; fila 2, punto 64
	add hl,de			;96ca
	call cuesta_derecha_arriba		;96cb   ; un caracter en cuesta
	ld de,000f8h		;96ce   ; una fila mas abajo y un caracter a la izquierda
	add hl,de			;96d1
	call cuesta_derecha_arriba		;96d2   ; un caracter en cuesta
	ld de,00008h		;96d5   ; un caracter a la derecha
	add hl,de			;96d8
	call un_caracter_lleno		;96d9   ; ocho lineas del color del muro
	ld de,004f8h		;96dc   ; fila 4, punto 248
	add hl,de			;96df
	call cuesta_derecha_abajo		;96e0   ; un caracter en cuesta
	ld de,00008h		;96e3   ; un caracter a la derecha
	add hl,de			;96e6
	call un_caracter_lleno		;96e7   ; ocho lineas del color del muro
	ld de,00100h		;96ea   ; una fila mas abajo
	add hl,de			;96ed
	call cuesta_derecha_abajo		;96ee   ; un caracter en cuesta
	ld de,00438h		;96f1
	ld bc,00402h		;96f4
	ld a,09ah		;96f7
	call pinta_un_muro		;96f9   ; C columnas por B filas
	jp dibujado		;96fc   ; ya esta: no hace falta mirar mas lejos
muro_derecho_3:
	ld a,(0e80fh)		;96ff   ; los cuatro muros de la derecha
	or a			;9702   ; ese lado esta abierto
	ret z			;9703
	call color_de_lado		;9704   ; segun sea muro, puerta secreta o puerta
	call esquina_de_la_vista		;9707   ; HL, donde empieza el dibujo en tres dimensiones
	ld de,00430h		;970a   ; fila 4, punto 48
	add hl,de			;970d
	call cuesta_derecha_arriba		;970e   ; un caracter en cuesta
	ld de,00300h		;9711   ; tres filas mas abajo
	add hl,de			;9714
	call cuesta_derecha_abajo		;9715   ; un caracter en cuesta
	ld de,00530h		;9718
	ld bc,00201h		;971b
	ld a,0b9h		;971e
	call pinta_un_muro		;9720   ; C columnas por B filas
	jp dibujado		;9723   ; ya esta: no hace falta mirar mas lejos
muro_derecho_4:
	ld a,(0e810h)		;9726   ; los cuatro muros de la derecha
	or a			;9729   ; ese lado esta abierto
	ret z			;972a
	call color_de_lado		;972b   ; segun sea muro, puerta secreta o puerta
	call esquina_de_la_vista		;972e   ; HL, donde empieza el dibujo en tres dimensiones
	push hl			;9731
	ld de,00528h		;9732   ; fila 5, punto 40
	add hl,de			;9735
	ld de,0974ah		;9736   ; pico del fondo A
	call pinta_el_pico		;9739   ; la punta donde se juntan dos muros
	ld de,00104h		;973c   ; fila 1, punto 4
	add hl,de			;973f
	ld de,0974eh		;9740
	call pinta_el_pico		;9743   ; la punta donde se juntan dos muros
	pop hl			;9746
	jp hueco_derecho_4_trozo		;9747

; ----------------------------------------------------------------------
; DATOS pico_del_fondo_A: Para el ultimo muro
;   0x974a..0x9752  (8 bytes)
DATA_pico_del_fondo_A:
	defb 001h,003h,007h,00fh,00fh,007h,003h,001h	; 974a  ........

; ======================================================================
; CODIGO 0x9752..0x9834  (226 bytes)
; ======================================================================


pinta_el_pico:		; la punta donde se juntan dos muros
	push hl			;9752
	ld b,004h		;9753   ; 4 veces
pinta_el_pico_p1:
	call 0004ah		;9755   ; BIOS RDVRM - Reads the content of VRAM
	ex de,hl			;9758
	or (hl)			;9759
	ex de,hl			;975a
	call 0004dh		;975b   ; BIOS WRTVRM - Writes data in VRAM
	inc hl			;975e
	inc de			;975f
	djnz pinta_el_pico_p1		;9760
	pop hl			;9762
	push hl			;9763
	ld de,(0e822h)		;9764   ; de la forma a su color, en la VRAM
	add hl,de			;9768   ; su color
	ld bc,00004h		;9769
	ld a,(0e81eh)		;976c   ; de que color
	call 00056h		;976f   ; BIOS FILVRM - Fills VRAM with value
	pop hl			;9772
	ret			;9773
muro_izquierdo_1:
	ld a,(0e811h)		;9774   ; los cuatro muros de la izquierda
	or a			;9777   ; ese lado esta abierto
	ret z			;9778
	call color_de_lado		;9779   ; segun sea muro, puerta secreta o puerta
	call esquina_de_la_vista		;977c   ; HL, donde empieza el dibujo en tres dimensiones
	call una_fila_mas_abajo		;977f   ; HL, una fila mas abajo
	call cuesta_izquierda_arriba		;9782   ; un caracter en cuesta
	ld de,00700h		;9785   ; siete filas mas abajo
	add hl,de			;9788
	call un_caracter_lleno		;9789   ; ocho lineas del color del muro
	call una_fila_mas_abajo		;978c   ; HL, una fila mas abajo
	call un_caracter_lleno		;978f   ; ocho lineas del color del muro
	call una_fila_mas_abajo		;9792   ; HL, una fila mas abajo
	call cuesta_izquierda_abajo		;9795   ; un caracter en cuesta
	ld de,00200h		;9798
	ld bc,00601h		;979b
	ld a,053h		;979e
	call pinta_un_muro		;97a0   ; C columnas por B filas
	jp dibujado		;97a3   ; ya esta: no hace falta mirar mas lejos
muro_izquierdo_2:
	ld a,(0e812h)		;97a6   ; los cuatro muros de la izquierda
	or a			;97a9   ; ese lado esta abierto
	ret z			;97aa
	call color_de_lado		;97ab   ; segun sea muro, puerta secreta o puerta
	call esquina_de_la_vista		;97ae   ; HL, donde empieza el dibujo en tres dimensiones
	ld de,00208h		;97b1   ; fila 2, punto 8
	add hl,de			;97b4
	call cuesta_izquierda_arriba		;97b5   ; un caracter en cuesta
	ld de,00100h		;97b8   ; una fila mas abajo
	add hl,de			;97bb
	call un_caracter_lleno		;97bc   ; ocho lineas del color del muro
	ld de,00008h		;97bf   ; un caracter a la derecha
	add hl,de			;97c2
	call cuesta_izquierda_arriba		;97c3   ; un caracter en cuesta
	ld de,004f8h		;97c6   ; fila 4, punto 248
	add hl,de			;97c9
	call un_caracter_lleno		;97ca   ; ocho lineas del color del muro
	ld de,00008h		;97cd   ; un caracter a la derecha
	add hl,de			;97d0
	call cuesta_izquierda_abajo		;97d1   ; un caracter en cuesta
	ld de,000f8h		;97d4   ; una fila mas abajo y un caracter a la izquierda
	add hl,de			;97d7
	call cuesta_izquierda_abajo		;97d8   ; un caracter en cuesta
	ld de,00408h		;97db
	ld bc,00402h		;97de
	ld a,094h		;97e1
	call pinta_un_muro		;97e3   ; C columnas por B filas
	jp dibujado		;97e6   ; ya esta: no hace falta mirar mas lejos
muro_izquierdo_3:
	ld a,(0e813h)		;97e9   ; los cuatro muros de la izquierda
	or a			;97ec   ; ese lado esta abierto
	ret z			;97ed
	call color_de_lado		;97ee   ; segun sea muro, puerta secreta o puerta
	call esquina_de_la_vista		;97f1   ; HL, donde empieza el dibujo en tres dimensiones
	ld de,00418h		;97f4   ; fila 4, punto 24
	add hl,de			;97f7
	call cuesta_izquierda_arriba		;97f8   ; un caracter en cuesta
	ld de,00300h		;97fb   ; tres filas mas abajo
	add hl,de			;97fe
	call cuesta_izquierda_abajo		;97ff   ; un caracter en cuesta
	ld de,00518h		;9802
	ld bc,00201h		;9805
	ld a,0b6h		;9808
	call pinta_un_muro		;980a   ; C columnas por B filas
	jp dibujado		;980d   ; ya esta: no hace falta mirar mas lejos
muro_izquierdo_4:
	ld a,(0e814h)		;9810   ; los cuatro muros de la izquierda
	or a			;9813   ; ese lado esta abierto
	ret z			;9814
	call color_de_lado		;9815   ; segun sea muro, puerta secreta o puerta
	call esquina_de_la_vista		;9818   ; HL, donde empieza el dibujo en tres dimensiones
	push hl			;981b
	ld de,00520h		;981c   ; fila 5, punto 32
	add hl,de			;981f
	ld de,09834h		;9820   ; pico del fondo B
	call pinta_el_pico		;9823   ; la punta donde se juntan dos muros
	ld de,00104h		;9826   ; fila 1, punto 4
	add hl,de			;9829
	ld de,09838h		;982a
	call pinta_el_pico		;982d   ; la punta donde se juntan dos muros
	pop hl			;9830
	jp hueco_izquierdo_4_trozo		;9831

; ----------------------------------------------------------------------
; DATOS pico_del_fondo_B: Para el ultimo muro
;   0x9834..0x983c  (8 bytes)
DATA_pico_del_fondo_B:
	defb 080h,0c0h,0e0h,0f0h,0f0h,0e0h,0c0h,080h	; 9834  ........

; ======================================================================
; CODIGO 0x983c..0x9a1e  (482 bytes)
; ======================================================================


hueco_derecho_1:
	ld a,(0e815h)		;983c   ; lo que hay detras de los huecos de la derecha
	or a			;983f   ; no hay
	ret z			;9840
	call color_de_frente		;9841   ; segun sea muro, puerta secreta o puerta
	call esquina_de_la_vista		;9844   ; HL, donde empieza el dibujo en tres dimensiones
	ld de,00848h		;9847   ; fila 8, punto 72
	add hl,de			;984a
	call un_caracter_lleno		;984b   ; ocho lineas del color del muro
	call una_fila_mas_abajo		;984e   ; HL, una fila mas abajo
	call un_caracter_lleno		;9851   ; ocho lineas del color del muro
	ld de,00248h		;9854
	ld bc,00601h		;9857
	ld a,05ch		;985a
	call pinta_un_muro		;985c   ; C columnas por B filas
	jp dibujado		;985f   ; ya esta: no hace falta mirar mas lejos
hueco_derecho_1_lejos:
	call hay_muro_derecho_2		;9862
	ret z			;9865
	call color_de_frente		;9866   ; segun sea muro, puerta secreta o puerta
	ld de,00448h		;9869
	ld bc,00401h		;986c
	ld a,09ch		;986f
	call pinta_un_muro		;9871   ; C columnas por B filas
	jp dibujado		;9874   ; ya esta: no hace falta mirar mas lejos
hueco_derecho_2:
	call hay_muro_derecho_2		;9877
	ret z			;987a
	call color_de_frente		;987b   ; segun sea muro, puerta secreta o puerta
	ld de,00438h		;987e
	ld bc,00402h		;9881
	ld a,09ah		;9884
	call pinta_un_muro		;9886   ; C columnas por B filas
	jp dibujado		;9889   ; ya esta: no hace falta mirar mas lejos
hay_muro_derecho_2:
	ld a,(0e816h)		;988c   ; lo que hay detras de los huecos de la derecha
	or a			;988f   ; no hay
	ret			;9890
hueco_derecho_2_lejos:
	call hay_muro_derecho_3		;9891
	ret z			;9894
	call color_de_frente		;9895   ; segun sea muro, puerta secreta o puerta
	ld de,00538h		;9898
	ld bc,00201h		;989b
	ld a,0bah		;989e
	call pinta_un_muro		;98a0   ; C columnas por B filas
	jp dibujado		;98a3   ; ya esta: no hace falta mirar mas lejos
hueco_derecho_3:
	call hay_muro_derecho_3		;98a6
	ret z			;98a9
	call color_de_frente		;98aa   ; segun sea muro, puerta secreta o puerta
	ld de,00530h		;98ad
	ld bc,00201h		;98b0
	ld a,0b9h		;98b3
	call pinta_un_muro		;98b5   ; C columnas por B filas
	jp dibujado		;98b8   ; ya esta: no hace falta mirar mas lejos
ret_suelto_1:		; no llega nadie
	ret			;98bb
hay_muro_derecho_3:
	ld a,(0e817h)		;98bc   ; lo que hay detras de los huecos de la derecha
	or a			;98bf   ; no hay
	ret			;98c0
hueco_derecho_3_lejos:
	call hay_muro_derecho_4		;98c1
	ret z			;98c4
	call color_de_frente		;98c5   ; segun sea muro, puerta secreta o puerta
	call esquina_de_la_vista		;98c8   ; HL, donde empieza el dibujo en tres dimensiones
	ld de,00534h		;98cb   ; fila 5, punto 52
	add hl,de			;98ce
	ld a,0f0h		;98cf
	call trozo_pequeno		;98d1   ; medio caracter
	ld de,000fch		;98d4   ; la otra mitad, una fila mas abajo
	add hl,de			;98d7
	ld a,0f0h		;98d8
	call trozo_pequeno		;98da   ; medio caracter
	jp dibujado		;98dd   ; ya esta: no hace falta mirar mas lejos
trozo_pequeno:		; medio caracter
	push hl			;98e0
	ld bc,00004h		;98e1
	call 00056h		;98e4   ; BIOS FILVRM - Fills VRAM with value
	pop hl			;98e7
	push hl			;98e8
	ld de,(0e822h)		;98e9   ; de la forma a su color, en la VRAM
	add hl,de			;98ed   ; su color
	ld a,(0e81eh)		;98ee   ; de que color
	ld bc,00004h		;98f1
	call 00056h		;98f4   ; BIOS FILVRM - Fills VRAM with value
	pop hl			;98f7
	ret			;98f8
hueco_derecho_4:
	call hay_muro_derecho_4		;98f9
	ret z			;98fc
	call color_de_frente		;98fd   ; segun sea muro, puerta secreta o puerta
	call esquina_de_la_vista		;9900   ; HL, donde empieza el dibujo en tres dimensiones
hueco_derecho_4_trozo:
	ld de,0052ch		;9903   ; fila 5, punto 44
	add hl,de			;9906
	ld a,00fh		;9907
	call mezcla_un_trozo		;9909   ; medio caracter, sin borrar el otro medio
	ld de,000fch		;990c   ; la otra mitad, una fila mas abajo
	add hl,de			;990f
	ld a,00fh		;9910
	call mezcla_un_trozo		;9912   ; medio caracter, sin borrar el otro medio
	jp dibujado		;9915   ; ya esta: no hace falta mirar mas lejos
hay_muro_derecho_4:
	ld a,(0e818h)		;9918   ; lo que hay detras de los huecos de la derecha
	or a			;991b   ; no hay
	ret			;991c
hueco_izquierdo_1:
	ld a,(0e819h)		;991d   ; lo que hay detras de los huecos de la izquierda
	or a			;9920   ; no hay
	ret z			;9921
	call color_de_frente		;9922   ; segun sea muro, puerta secreta o puerta
	call esquina_de_la_vista		;9925   ; HL, donde empieza el dibujo en tres dimensiones
	ld de,00800h		;9928   ; fila 8, punto 0
	add hl,de			;992b
	call un_caracter_lleno		;992c   ; ocho lineas del color del muro
	call una_fila_mas_abajo		;992f   ; HL, una fila mas abajo
	call un_caracter_lleno		;9932   ; ocho lineas del color del muro
	ld de,00200h		;9935
	ld bc,00601h		;9938
	ld a,053h		;993b
	call pinta_un_muro		;993d   ; C columnas por B filas
	jp dibujado		;9940   ; ya esta: no hace falta mirar mas lejos
hueco_izquierdo_2:
	call hay_muro_izquierdo_2		;9943
	ret z			;9946
	call color_de_frente		;9947   ; segun sea muro, puerta secreta o puerta
	ld de,00408h		;994a
	ld bc,00402h		;994d
	ld a,094h		;9950
	call pinta_un_muro		;9952   ; C columnas por B filas
	jp dibujado		;9955   ; ya esta: no hace falta mirar mas lejos
hueco_izquierdo_1_lejos:
	call hay_muro_izquierdo_2		;9958
	ret z			;995b
	call color_de_frente		;995c   ; segun sea muro, puerta secreta o puerta
	ld de,00400h		;995f
	ld bc,00401h		;9962
	ld a,093h		;9965
	call pinta_un_muro		;9967   ; C columnas por B filas
	ret			;996a
hay_muro_izquierdo_2:
	ld a,(0e81ah)		;996b   ; lo que hay detras de los huecos de la izquierda
	or a			;996e   ; no hay
	ret			;996f
hueco_izquierdo_3:
	call hay_muro_izquierdo_3		;9970
	ret z			;9973
	call color_de_frente		;9974   ; segun sea muro, puerta secreta o puerta
	ld de,00518h		;9977
	ld bc,00201h		;997a
	ld a,0b6h		;997d
	call pinta_un_muro		;997f   ; C columnas por B filas
	jp dibujado		;9982   ; ya esta: no hace falta mirar mas lejos
hueco_izquierdo_2_lejos:
	call hay_muro_izquierdo_3		;9985
	ret z			;9988
	call color_de_frente		;9989   ; segun sea muro, puerta secreta o puerta
	ld de,00510h		;998c
	ld bc,00201h		;998f
	ld a,0b5h		;9992
	call pinta_un_muro		;9994   ; C columnas por B filas
	ret			;9997
hay_muro_izquierdo_3:
	ld a,(0e81bh)		;9998   ; lo que hay detras de los huecos de la izquierda
	or a			;999b   ; no hay
	ret			;999c
hueco_izquierdo_4:
	call hay_muro_izquierdo_4		;999d
	ret z			;99a0
	call color_de_frente		;99a1   ; segun sea muro, puerta secreta o puerta
	call esquina_de_la_vista		;99a4   ; HL, donde empieza el dibujo en tres dimensiones
hueco_izquierdo_4_trozo:
	ld de,00524h		;99a7   ; fila 5, punto 36
	add hl,de			;99aa
	ld a,0f0h		;99ab
	call mezcla_un_trozo		;99ad   ; medio caracter, sin borrar el otro medio
	ld de,000fch		;99b0   ; la otra mitad, una fila mas abajo
	add hl,de			;99b3
	ld a,0f0h		;99b4
	call mezcla_un_trozo		;99b6   ; medio caracter, sin borrar el otro medio
	jp dibujado		;99b9   ; ya esta: no hace falta mirar mas lejos
ret_suelto_2:		; no llega nadie
	ret			;99bc
hueco_izquierdo_3_lejos:
	call hay_muro_izquierdo_4		;99bd
	ret z			;99c0
	call color_de_frente		;99c1   ; segun sea muro, puerta secreta o puerta
	call esquina_de_la_vista		;99c4   ; HL, donde empieza el dibujo en tres dimensiones
	ld de,0051ch		;99c7   ; fila 5, punto 28
	add hl,de			;99ca
	ld a,00fh		;99cb
	call trozo_pequeno		;99cd   ; medio caracter
	ld de,000fch		;99d0   ; la otra mitad, una fila mas abajo
	add hl,de			;99d3
	ld a,00fh		;99d4
	call trozo_pequeno		;99d6   ; medio caracter
	jp dibujado		;99d9   ; ya esta: no hace falta mirar mas lejos
hay_muro_izquierdo_4:
	ld a,(0e81ch)		;99dc   ; lo que hay detras de los huecos de la izquierda
	or a			;99df   ; no hay
	ret			;99e0
una_fila_mas_abajo:		; HL, una fila mas abajo
	ld de,00100h		;99e1   ; una fila mas abajo
	add hl,de			;99e4
	ret			;99e5
un_caracter_lleno:		; ocho lineas del color del muro
	push hl			;99e6
	ld a,0ffh		;99e7
	ld bc,00008h		;99e9
	call 00056h		;99ec   ; BIOS FILVRM - Fills VRAM with value
	pop hl			;99ef
	push hl			;99f0
	ld de,(0e822h)		;99f1   ; de la forma a su color, en la VRAM
	add hl,de			;99f5   ; su color
	ld a,(0e81eh)		;99f6   ; de que color
	ld bc,00008h		;99f9
	call 00056h		;99fc   ; BIOS FILVRM - Fills VRAM with value
	pop hl			;99ff
	ret			;9a00
cuesta_izquierda_arriba:		; un caracter en cuesta
	ld de,09a1eh		;9a01   ; cuesta A
pinta_la_cuesta:
	push hl			;9a04
	ex de,hl			;9a05
	ld bc,00008h		;9a06
	call 0005ch		;9a09   ; BIOS LDIRVM - Block transfers to VRAM from memory
	pop hl			;9a0c
	push hl			;9a0d
	ld de,(0e822h)		;9a0e   ; de la forma a su color, en la VRAM
	add hl,de			;9a12   ; su color
	ld a,(0e81eh)		;9a13   ; de que color
	ld bc,00008h		;9a16
	call 00056h		;9a19   ; BIOS FILVRM - Fills VRAM with value
	pop hl			;9a1c
	ret			;9a1d

; ----------------------------------------------------------------------
; DATOS cuesta_A: Un caracter en diagonal
;   0x9a1e..0x9a26  (8 bytes)
DATA_cuesta_A:
	defb 080h,0c0h,0e0h,0f0h,0f8h,0fch,0feh,0ffh	; 9a1e  ........

; ======================================================================
; CODIGO 0x9a26..0x9a2b  (5 bytes)
; ======================================================================


cuesta_izquierda_abajo:		; un caracter en cuesta
	ld de,09a2bh		;9a26   ; cuesta B
	jr $-37		;9a29

; ----------------------------------------------------------------------
; DATOS cuesta_B: Un caracter en diagonal
;   0x9a2b..0x9a33  (8 bytes)
DATA_cuesta_B:
	defb 0ffh,0feh,0fch,0f8h,0f0h,0e0h,0c0h,080h	; 9a2b  ........

; ======================================================================
; CODIGO 0x9a33..0x9a38  (5 bytes)
; ======================================================================


cuesta_derecha_arriba:		; un caracter en cuesta
	ld de,09a38h		;9a33   ; cuesta C
	jr $-50		;9a36

; ----------------------------------------------------------------------
; DATOS cuesta_C: Un caracter en diagonal
;   0x9a38..0x9a40  (8 bytes)
DATA_cuesta_C:
	defb 001h,003h,007h,00fh,01fh,03fh,07fh,0ffh	; 9a38  .....?..

; ======================================================================
; CODIGO 0x9a40..0x9a45  (5 bytes)
; ======================================================================


cuesta_derecha_abajo:		; un caracter en cuesta
	ld de,09a45h		;9a40   ; cuesta D
	jr $-63		;9a43

; ----------------------------------------------------------------------
; DATOS cuesta_D: Un caracter en diagonal
;   0x9a45..0x9a4d  (8 bytes)
DATA_cuesta_D:
	defb 0ffh,07fh,03fh,01fh,00fh,007h,003h,001h	; 9a45  ..?.....

; ======================================================================
; CODIGO 0x9a4d..0x9a9a  (77 bytes)
; ======================================================================


esquina_de_la_vista:		; HL, donde empieza el dibujo en tres dimensiones
	push de			;9a4d
	ld hl,(0f3cbh)		;9a4e   ; la tabla de los dibujos de los caracteres
	ld de,00098h		;9a51
	add hl,de			;9a54
	pop de			;9a55
	ret			;9a56
dibujado:		; ya esta: no hace falta mirar mas lejos
	ld a,0ffh		;9a57
	or a			;9a59
	ret			;9a5a
color_de_frente:		; segun sea muro, puerta secreta o puerta
	cp 003h		;9a5b
	jr z,color_de_frente_p2		;9a5d
	cp 001h		;9a5f
	jr z,color_de_frente_p3		;9a61
	ld a,(0e835h)		;9a63   ; el color de los muros de frente
color_de_frente_p1:
	ld (0e81eh),a		;9a66   ; de que color
	ret			;9a69
color_de_frente_p2:
	ld a,(0e838h)		;9a6a   ; el color de las puertas
	jr color_de_frente_p1		;9a6d
color_de_frente_p3:
	ld a,(0e836h)		;9a6f   ; el color de las puertas secretas
	jr color_de_frente_p1		;9a72
color_de_lado:		; segun sea muro, puerta secreta o puerta
	cp 003h		;9a74
	jr z,color_de_frente_p2		;9a76
	cp 001h		;9a78
	jr z,color_de_frente_p3		;9a7a
	ld a,(0e837h)		;9a7c   ; el color de los muros de lado
	jr color_de_frente_p1		;9a7f

; ----------------------------------------------------------------------
; ===== HACER UN PERSONAJE =====
; ----------------------------------------------------------------------
menu:
	call pantalla_en_blanco		;9a81   ; SCREEN 2, todo negro
	ld hl,09a9ah		;9a84   ; "THE BLACK ONYX *** MENU *** [1] なかまを つくる [2] ウツロの まちへ いく"
	call escribe_un_mensaje		;9a87   ; el primer byte es la fila
	call 00156h		;9a8a   ; BIOS KILBUF - Clears keyboard buffer
menu_p1:
	call 0009fh		;9a8d   ; BIOS CHGET - One character input (waiting)
	cp 031h		;9a90   ; 1: hacer uno
	jp z,hace_un_personaje		;9a92
	cp 032h		;9a95   ; 2: a la ciudad
	ret z			;9a97
	jr menu_p1		;9a98

; ----------------------------------------------------------------------
; DATOS mensaje_9a9a: "THE BLACK ONYX *** MENU *** [1] なかまを つくる [2] ウツロの まちへ
;   いく"
;   0x9a9a..0x9b00  (102 bytes)
DATA_mensaje_9a9a:
	defb 005h,020h,020h,020h,020h,020h,020h,020h,020h,054h,048h,045h,020h,042h,04ch,041h	; 9a9a  .        THE BLA
	defb 043h,04bh,020h,04fh,04eh,059h,058h,00dh,00dh,00dh,020h,020h,020h,020h,020h,020h	; 9aaa  CK ONYX...      
	defb 020h,020h,020h,020h,02ah,02ah,02ah,020h,04dh,045h,04eh,055h,020h,02ah,02ah,02ah	; 9aba      *** MENU ***
	defb 00dh,00dh,00dh,00dh,020h,020h,020h,020h,020h,020h,020h,020h,020h,05bh,031h,05dh	; 9aca  ....         [1]
	defb 020h,0c5h,0b6h,0cfh,0a6h,020h,0c2h,0b8h,0d9h,00dh,00dh,020h,020h,020h,020h,020h	; 9ada   .... .....     
	defb 020h,020h,020h,020h,05bh,032h,05dh,020h,05ch,0b3h,0c2h,0dbh,05ch,0c9h,020h,0cfh	; 9aea      [2] \...\. .
	defb 0c1h,0cdh,020h,0b2h,0b8h,000h	; 9afa

; ----------------------------------------------------------------------
; DATOS mensaje_9b00: "カセットの じゅんびを してください [RET]"
;   0x9b00..0x9b21  (33 bytes)
DATA_mensaje_9b00:
	defb 00fh,020h,020h,05ch,0b6h,0beh,0afh,0c4h,05ch,0c9h,020h,0bch,0deh,0adh,0ddh,0cbh	; 9b00  .  \....\. .....
	defb 0deh,0a6h,020h,0bch,0c3h,0b8h,0c0h,0deh,0bbh,0b2h,020h,05bh,052h,045h,054h,05dh	; 9b10  .. ....... [RET]
	defb 000h	; 9b20

; ----------------------------------------------------------------------
; DATOS mensaje_9b21: "もうひとり つくりますか ? [Y/N]"
;   0x9b21..0x9b3a  (25 bytes)
DATA_mensaje_9b21:
	defb 00fh,020h,020h,020h,0d3h,0b3h,0cbh,0c4h,0d8h,020h,0c2h,0b8h,0d8h,0cfh,0bdh,0b6h	; 9b21  .   ..... ......
	defb 020h,03fh,020h,05bh,059h,02fh,04eh,05dh,000h	; 9b31   ? [Y/N].

; ======================================================================
; CODIGO 0x9b3a..0x9c25  (235 bytes)
; ======================================================================


empieza_el_azar:
	ld a,r		;9b3a
	or 001h		;9b3c
	ld (0e803h),a		;9b3e   ; el numero de antes, para el azar
	ret			;9b41
azar:		; un byte
	ld c,000h		;9b42
	ld a,(0e803h)		;9b44   ; el numero de antes, para el azar
	ld b,a			;9b47
	and 080h		;9b48
	call nz,cuenta_un_bit		;9b4a   ; C, uno mas
	ld a,002h		;9b4d
	and b			;9b4f
	call nz,cuenta_un_bit		;9b50   ; C, uno mas
	ld a,004h		;9b53
	and b			;9b55
	call nz,cuenta_un_bit		;9b56   ; C, uno mas
	ld a,008h		;9b59
	and b			;9b5b
	call nz,cuenta_un_bit		;9b5c   ; C, uno mas
	ld a,001h		;9b5f
	and c			;9b61
	sla b		;9b62
	add a,b			;9b64
	ld (0e803h),a		;9b65   ; el numero de antes, para el azar
	ld b,a			;9b68
	ld a,r		;9b69
	add a,b			;9b6b
	ret			;9b6c
cuenta_un_bit:		; C, uno mas
	inc c			;9b6d
	ret			;9b6e
hace_un_personaje:
	call marco_de_la_ficha		;9b6f
otro_personaje:
	call borra_la_ficha		;9b72
	ld a,0e0h		;9b75   ; columna 224
	ld (0fcb7h),a		;9b77
	ld a,018h		;9b7a   ; fila 24
	ld (0fcb9h),a		;9b7c
	call ficha_en_blanco		;9b7f   ; cuarenta ceros
	call teclea_el_nombre		;9b82   ; hasta diez letras; Z, si ninguna
	jp z,menu		;9b85
	call ya_esta		;9b88   ; Z, si hay uno con el mismo nombre
	jr z,ya_esta_en_el_grupo		;9b8b
	call elige_la_cabeza_y_la_ropa		;9b8d
	call borra_el_mensaje_de_la_ficha		;9b90   ; limpia las tres filas de abajo
	ld hl,0010bh		;9b93   ; sale en la casilla 11, 1, al lado de la puerta
	ld (0e8ceh),hl		;9b96   ; una ficha suelta: la que se hace, se carga o se guarda
	ld hl,00000h		;9b99
	ld (0e8d0h),hl		;9b9c   ; una ficha suelta: la que se hace, se carga o se guarda
	ld a,0ffh		;9b9f   ; FFh: si
	ld (0e8ddh),a		;9ba1   ; una ficha suelta: la que se hace, se carga o se guarda
	ld a,001h		;9ba4
	ld (0e8d2h),a		;9ba6   ; una ficha suelta: la que se hace, se carga o se guarda
tira_los_dados:		; vida, destreza y fuerza, del 1 al 16
	call un_dado		;9ba9   ; del 1 al 16
	ld (0e8c3h),a		;9bac   ; una ficha suelta: la que se hace, se carga o se guarda
	ld (0e8c4h),a		;9baf   ; una ficha suelta: la que se hace, se carga o se guarda
	ld b,a			;9bb2
	call un_dado		;9bb3   ; del 1 al 16
	ld (0e8c5h),a		;9bb6   ; una ficha suelta: la que se hace, se carga o se guarda
	add a,b			;9bb9
	ld b,a			;9bba
	call un_dado		;9bbb   ; del 1 al 16
	ld (0e8c6h),a		;9bbe   ; una ficha suelta: la que se hace, se carga o se guarda
	add a,b			;9bc1
	cp 01eh		;9bc2   ; si no suman treinta, otra vez
	jr c,tira_los_dados		;9bc4   ; vida, destreza y fuerza, del 1 al 16
	ld a,001h		;9bc6   ; un cuchillo
	ld (0e8c7h),a		;9bc8   ; una ficha suelta: la que se hace, se carga o se guarda
	xor a			;9bcb   ; a cero
	ld (0e8c8h),a		;9bcc   ; una ficha suelta: la que se hace, se carga o se guarda
	call azar		;9bcf   ; un byte
	and 03fh		;9bd2
	ld b,032h		;9bd4
	add a,b			;9bd6   ; de 50 a 113 monedas
	ld (0e8d7h),a		;9bd7   ; una ficha suelta: la que se hace, se carga o se guarda
	ld hl,(0e8afh)		;9bda   ; la cabeza escogida
	ld (0e8c9h),hl		;9bdd   ; una ficha suelta: la que se hace, se carga o se guarda
	ld a,l			;9be0
	ld (0e8cch),a		;9be1   ; una ficha suelta: la que se hace, se carga o se guarda
	ld hl,09b00h		;9be4   ; "カセットの じゅんびを してください [RET]"
	call escribe_un_mensaje		;9be7   ; el primer byte es la fila
	call 00156h		;9bea   ; BIOS KILBUF - Clears keyboard buffer
	call 0009fh		;9bed   ; BIOS CHGET - One character input (waiting)
	cp 00dh		;9bf0
	call z,lo_apunta_y_lo_guarda		;9bf2
	call borra_el_mensaje_de_la_ficha		;9bf5   ; limpia las tres filas de abajo
	ld hl,09b21h		;9bf8   ; "もうひとり つくりますか ? [Y/N]"
	call escribe_un_mensaje		;9bfb   ; el primer byte es la fila
	call si_o_no		;9bfe   ; Z, si
	jp z,otro_personaje		;9c01
	jp menu		;9c04
ya_esta_en_el_grupo:
	call borra_el_mensaje_de_la_ficha		;9c07   ; limpia las tres filas de abajo
	ld hl,09c25h		;9c0a   ; un texto vacio
	call escribe_un_mensaje		;9c0d   ; el primer byte es la fila
	ld hl,0e8b7h		;9c10   ; una ficha suelta: la que se hace, se carga o se guarda
	call escribe_hasta_el_cero_2		;9c13   ; lo escribe
	ld hl,09c29h		;9c16   ; "は すでに います。 [ANY KEY]"
	call escribe_hasta_el_cero_2		;9c19   ; lo escribe
	call 0009fh		;9c1c   ; BIOS CHGET - One character input (waiting)
	call borra_el_mensaje_de_la_ficha		;9c1f   ; limpia las tres filas de abajo
	jp otro_personaje		;9c22

; ----------------------------------------------------------------------
; DATOS mensaje_9c25: un texto vacio
;   0x9c25..0x9c29  (4 bytes)
DATA_mensaje_9c25:
	defb 00eh,020h,020h,000h	; 9c25

; ----------------------------------------------------------------------
; DATOS mensaje_9c29: "は すでに います。 [ANY KEY]"
;   0x9c29..0x9c43  (26 bytes)
DATA_mensaje_9c29:
	defb 0cah,020h,0bdh,0c3h,0deh,0c6h,020h,0b2h,0cfh,0bdh,0a1h,00dh,00dh,020h,020h,020h	; 9c29  . .... ......   
	defb 05bh,041h,04eh,059h,020h,04bh,045h,059h,05dh,000h	; 9c39  [ANY KEY].

; ======================================================================
; CODIGO 0x9c43..0x9cdb  (152 bytes)
; ======================================================================


un_dado:		; del 1 al 16
	push bc			;9c43
	call azar		;9c44   ; un byte
	pop bc			;9c47
	and 00fh		;9c48
	inc a			;9c4a
	ret			;9c4b
apunta_en_el_grupo:		; la ficha suelta, al grupo
	ld a,(0e8b3h)		;9c4c   ; cuantos son en el grupo
	cp 006h		;9c4f   ; cinco
	ret nc			;9c51
	inc a			;9c52
	ld (0e8b3h),a		;9c53   ; cuantos son en el grupo
	dec a			;9c56
	ld hl,0e8dfh		;9c57   ; las fichas del grupo, de cuarenta bytes
	ld bc,00028h		;9c5a
apunta_en_el_grupo_p1:
	or a			;9c5d
	jr z,copia_al_grupo		;9c5e   ; cuarenta bytes
	add hl,bc			;9c60
	dec a			;9c61
	jr apunta_en_el_grupo_p1		;9c62
copia_al_grupo:		; cuarenta bytes
	ex de,hl			;9c64
	ld hl,0e8b7h		;9c65   ; una ficha suelta: la que se hace, se carga o se guarda
	ldir		;9c68
	ret			;9c6a
ficha_en_blanco:		; cuarenta ceros
	ld hl,0e8b7h		;9c6b   ; una ficha suelta: la que se hace, se carga o se guarda
	ld b,028h		;9c6e   ; 40 veces
ficha_en_blanco_p1:
	ld (hl),000h		;9c70   ; una ficha suelta: la que se hace, se carga o se guarda
	inc hl			;9c72
	djnz ficha_en_blanco_p1		;9c73
	ret			;9c75
guarda_a_todos:		; uno a uno
	ld a,(0e8b3h)		;9c76   ; cuantos son en el grupo
	ld b,a			;9c79
	ld hl,0e8dfh		;9c7a   ; las fichas del grupo, de cuarenta bytes
guarda_a_todos_p1:
	push bc			;9c7d
	push hl			;9c7e
	call borra_lo_de_abajo		;9c7f   ; limpia el texto y los mensajes
	ld hl,09cdbh		;9c82   ; un texto vacio
	call escribe_un_mensaje		;9c85   ; el primer byte es la fila
	pop hl			;9c88
	push hl			;9c89
	call escribe_hasta_el_cero_2		;9c8a   ; lo escribe
	ld hl,09cdfh		;9c8d   ; "の データを セーブしますか ? [Y/N]"
	call escribe_hasta_el_cero_2		;9c90   ; lo escribe
	call si_o_no		;9c93   ; Z, si
	pop hl			;9c96
	jr nz,guarda_a_todos_p2		;9c97
	push hl			;9c99
	call borra_lo_de_abajo		;9c9a   ; limpia el texto y los mensajes
	ld hl,0a30eh		;9c9d
	call escribe_un_mensaje		;9ca0   ; el primer byte es la fila
	call espera_RETURN_2		;9ca3
	call borra_lo_de_abajo		;9ca6   ; limpia el texto y los mensajes
	ld hl,09d00h		;9ca9   ; "Saving"
	call escribe_un_mensaje		;9cac   ; el primer byte es la fila
	pop hl			;9caf
	push hl			;9cb0
	call escribe_hasta_el_cero_2		;9cb1   ; lo escribe
	pop hl			;9cb4
	push hl			;9cb5
	ld de,0e8b7h		;9cb6   ; una ficha suelta: la que se hace, se carga o se guarda
	ld bc,00028h		;9cb9
	ldir		;9cbc   ; 40 bytes
	ld hl,0e82dh		;9cbe   ; la X
	ld de,0e8ceh		;9cc1   ; una ficha suelta: la que se hace, se carga o se guarda
	ld bc,00004h		;9cc4
	ldir		;9cc7   ; 4 bytes
	ld a,(0e839h)		;9cc9   ; el color que llevan encima
	ld (0e8ddh),a		;9ccc   ; una ficha suelta: la que se hace, se carga o se guarda
	call guarda_una_ficha		;9ccf   ; la graba en la cinta
	pop hl			;9cd2
guarda_a_todos_p2:
	ld de,00028h		;9cd3   ; cuarenta bytes: la ficha siguiente
	add hl,de			;9cd6
	pop bc			;9cd7
	djnz guarda_a_todos_p1		;9cd8
	ret			;9cda

; ----------------------------------------------------------------------
; DATOS mensaje_9cdb: un texto vacio
;   0x9cdb..0x9cdf  (4 bytes)
DATA_mensaje_9cdb:
	defb 013h,020h,020h,000h	; 9cdb

; ----------------------------------------------------------------------
; DATOS mensaje_9cdf: "の データを セーブしますか ? [Y/N]"
;   0x9cdf..0x9d00  (33 bytes)
DATA_mensaje_9cdf:
	defb 0c9h,020h,05ch,0c3h,0deh,0b0h,0c0h,05ch,0a6h,00dh,00dh,020h,020h,020h,05ch,0beh	; 9cdf  . \....\...   \.
	defb 0b0h,0cch,0deh,05ch,0bch,0cfh,0bdh,0b6h,020h,03fh,020h,05bh,059h,02fh,04eh,05dh	; 9cef  ...\.... ? [Y/N]
	defb 000h	; 9cff

; ----------------------------------------------------------------------
; DATOS mensaje_9d00: "Saving"
;   0x9d00..0x9d0b  (11 bytes)
DATA_mensaje_9d00:
	defb 014h,020h,020h,053h,061h,076h,069h,06eh,067h,020h,000h	; 9d00  .  Saving .

; ======================================================================
; CODIGO 0x9d0b..0x9e7f  (372 bytes)
; ======================================================================


lo_apunta_y_lo_guarda:
	ld a,(0e8b3h)		;9d0b   ; cuantos son en el grupo
	cp 005h		;9d0e   ; ya son cinco
	call nz,apunta_en_el_grupo		;9d10   ; la ficha suelta, al grupo
guarda_una_ficha:		; la graba en la cinta
	ld hl,0e8b7h		;9d13   ; una ficha suelta: la que se hace, se carga o se guarda
	ld b,027h		;9d16   ; la suma de los 39 primeros, al final
	ld c,000h		;9d18
suma_la_ficha:
	ld a,(hl)			;9d1a   ; una ficha suelta: la que se hace, se carga o se guarda
	add a,c			;9d1b
	ld c,a			;9d1c
	inc hl			;9d1d
	djnz suma_la_ficha		;9d1e
	ld (hl),c			;9d20
	ld hl,0e8b7h		;9d21   ; una ficha suelta: la que se hace, se carga o se guarda
	ld b,028h		;9d24
	call graba_en_la_cinta		;9d26
	ret			;9d29
carga_una_ficha:		; la lee de la cinta y la mete en el grupo
	call borra_lo_de_abajo		;9d2a   ; limpia el texto y los mensajes
	ld hl,0a29dh		;9d2d
	call escribe_un_mensaje		;9d30   ; el primer byte es la fila
	ld hl,0e8b7h		;9d33   ; una ficha suelta: la que se hace, se carga o se guarda
	ld b,028h		;9d36   ; 40 veces
	call lee_de_la_cinta		;9d38
	jp c,error_de_la_cinta		;9d3b
	ld hl,0e8b7h		;9d3e   ; una ficha suelta: la que se hace, se carga o se guarda
	ld b,027h		;9d41   ; 39 veces
	ld c,000h		;9d43
comprueba_la_suma:
	ld a,(hl)			;9d45   ; una ficha suelta: la que se hace, se carga o se guarda
	add a,c			;9d46
	ld c,a			;9d47
	inc hl			;9d48
	djnz comprueba_la_suma		;9d49
	cp (hl)			;9d4b
	jp nz,error_de_la_cinta		;9d4c
	call borra_lo_de_abajo		;9d4f   ; limpia el texto y los mensajes
	ld hl,0a2abh		;9d52
	call escribe_un_mensaje		;9d55   ; el primer byte es la fila
	ld hl,0e8b7h		;9d58   ; una ficha suelta: la que se hace, se carga o se guarda
	call escribe_hasta_el_cero_2		;9d5b   ; lo escribe
	ld hl,0a2b9h		;9d5e
	call escribe_hasta_el_cero_2		;9d61   ; lo escribe
	call ya_esta		;9d64   ; Z, si hay uno con el mismo nombre
	jr nz,no_esta_en_el_grupo		;9d67
	ld hl,0a2d9h		;9d69
	call escribe_un_mensaje		;9d6c   ; el primer byte es la fila
	ld hl,0e8b7h		;9d6f   ; una ficha suelta: la que se hace, se carga o se guarda
	call escribe_hasta_el_cero_2		;9d72   ; lo escribe
	ld hl,0a2deh		;9d75
	call escribe_hasta_el_cero_2		;9d78   ; lo escribe
	jr otro_mas		;9d7b
no_esta_en_el_grupo:
	ld a,(0e8b3h)		;9d7d   ; cuantos son en el grupo
	or a			;9d80   ; no hay nadie
	jr z,el_primero_manda		;9d81   ; donde se grabo el, empieza el grupo
	call esta_en_el_mismo_sitio		;9d83   ; Z, si se grabo donde esta el grupo
	jr z,le_hace_sitio		;9d86
	ld hl,0a2d9h		;9d88
	call escribe_un_mensaje		;9d8b   ; el primer byte es la fila
	ld hl,0e8b7h		;9d8e   ; una ficha suelta: la que se hace, se carga o se guarda
	call escribe_hasta_el_cero_2		;9d91   ; lo escribe
	ld hl,0a2eah		;9d94
	call escribe_hasta_el_cero_2		;9d97   ; lo escribe
	jr otro_mas		;9d9a
el_primero_manda:		; donde se grabo el, empieza el grupo
	ld hl,0e8ceh		;9d9c   ; una ficha suelta: la que se hace, se carga o se guarda
	ld de,0e82dh		;9d9f   ; la X
	ld bc,00004h		;9da2
	ldir		;9da5   ; 4 bytes
le_hace_sitio:
	ld a,(0e8b3h)		;9da7   ; cuantos son en el grupo
	or a			;9daa   ; no hay nadie
	jr z,le_hace_sitio_p1		;9dab
	ld hl,0a2c2h		;9dad
	call escribe_un_mensaje		;9db0   ; el primer byte es la fila
	call si_o_no		;9db3   ; Z, si
	jr nz,le_hace_sitio_p2		;9db6
le_hace_sitio_p1:
	call apunta_en_el_grupo		;9db8   ; la ficha suelta, al grupo
	call pinta_el_grupo		;9dbb   ; nombres, vidas y figuras
le_hace_sitio_p2:
	ld a,(0e8b3h)		;9dbe   ; cuantos son en el grupo
	cp 005h		;9dc1   ; ya son cinco
	jr z,otro_mas_p1		;9dc3
otro_mas:
	ld hl,0a2f7h		;9dc5
	call escribe_un_mensaje		;9dc8   ; el primer byte es la fila
	call si_o_no		;9dcb   ; Z, si
	jr nz,otro_mas_p1		;9dce
	call borra_lo_de_abajo		;9dd0   ; limpia el texto y los mensajes
	ld hl,0a30eh		;9dd3
	call escribe_un_mensaje		;9dd6   ; el primer byte es la fila
	call espera_RETURN_2		;9dd9
	jp carga_una_ficha		;9ddc   ; la lee de la cinta y la mete en el grupo
otro_mas_p1:
	ld a,(0e8ddh)		;9ddf   ; una ficha suelta: la que se hace, se carga o se guarda
	ld (0e839h),a		;9de2   ; el color que llevan encima
	ld (0e83ah),a		;9de5   ; el color de los muros de lado, en el laberinto
	ret			;9de8
error_de_la_cinta:
	call 000e7h		;9de9   ; BIOS TAPIOF - Stops reading from the tape
	ld hl,0a32fh		;9dec
	call escribe_un_mensaje		;9def   ; el primer byte es la fila
	call 0009fh		;9df2   ; BIOS CHGET - One character input (waiting)
	call borra_lo_de_abajo		;9df5   ; limpia el texto y los mensajes
	jr otro_mas		;9df8
esta_en_el_mismo_sitio:		; Z, si se grabo donde esta el grupo
	ld hl,0e8ceh		;9dfa   ; una ficha suelta: la que se hace, se carga o se guarda
	ld de,0e82dh		;9dfd   ; la X
	ld b,003h		;9e00   ; 3 veces
esta_en_el_mismo_sitio_p1:
	ld a,(de)			;9e02
	cp (hl)			;9e03   ; una ficha suelta: la que se hace, se carga o se guarda
	ret nz			;9e04
	inc hl			;9e05
	inc de			;9e06
	djnz esta_en_el_mismo_sitio_p1		;9e07
	ret			;9e09
pinta_el_grupo:		; nombres, vidas y figuras
	ld a,(0e8b3h)		;9e0a   ; cuantos son en el grupo
	ld b,a			;9e0d
	ld hl,0a235h		;9e0e
	call escribe_un_mensaje		;9e11   ; el primer byte es la fila
	ld hl,0e8dfh		;9e14   ; las fichas del grupo, de cuarenta bytes
pinta_a_uno:
	push hl			;9e17
	call escribe_hasta_el_cero_2		;9e18   ; lo escribe
	ld hl,0a23ah		;9e1b
	call escribe_hasta_el_cero_2		;9e1e   ; lo escribe
	call barras_de_uno		;9e21
	pop hl			;9e24
	ld de,00028h		;9e25   ; cuarenta bytes: la ficha siguiente
	add hl,de			;9e28
	djnz pinta_a_uno		;9e29
	call dibuja_al_grupo		;9e2b   ; las figuras, como van vestidas ahora
	ret			;9e2e
sprite_de_su_barra:
	push bc			;9e2f
	push hl			;9e30
	dec a			;9e31
	push af			;9e32
	ld c,a			;9e33
	ld b,a			;9e34
	ld a,010h		;9e35
	ld d,010h		;9e37
	ld hl,(0f3cdh)		;9e39   ; la tabla de los sprites
	inc b			;9e3c
sprite_de_su_barra_p1:
	dec b			;9e3d
	jr z,sprite_de_su_barra_p2		;9e3e
	inc hl			;9e40
	inc hl			;9e41
	inc hl			;9e42
	inc hl			;9e43
	add a,d			;9e44   ; cuatro bytes, y dieciseis lineas mas abajo
	jr sprite_de_su_barra_p1		;9e45
sprite_de_su_barra_p2:
	call 0004dh		;9e47   ; BIOS WRTVRM - Writes data in VRAM
	inc hl			;9e4a
	ld a,(ix+00dh)		;9e4b   ; su vida, entera
	cp 058h		;9e4e
	jr c,sprite_de_su_barra_p3		;9e50
	ld a,058h		;9e52
sprite_de_su_barra_p3:
	add a,010h		;9e54
	call 0004dh		;9e56   ; BIOS WRTVRM - Writes data in VRAM
	inc hl			;9e59
	ld a,c			;9e5a
	call 0004dh		;9e5b   ; BIOS WRTVRM - Writes data in VRAM
	inc hl			;9e5e
	ld a,001h		;9e5f
	call 0004dh		;9e61   ; BIOS WRTVRM - Writes data in VRAM
	pop af			;9e64
	ld hl,(0f3cfh)		;9e65   ; los dibujos de los sprites
	ld de,00008h		;9e68   ; un caracter a la derecha
sprite_de_su_barra_p4:
	or a			;9e6b
	jr z,sprite_de_su_barra_p5		;9e6c
	add hl,de			;9e6e
	dec a			;9e6f
	jr sprite_de_su_barra_p4		;9e70
sprite_de_su_barra_p5:
	ex de,hl			;9e72
	ld hl,09e7fh		;9e73   ; raya de la vida 2
	ld bc,00008h		;9e76
	call 0005ch		;9e79   ; BIOS LDIRVM - Block transfers to VRAM from memory
	pop hl			;9e7c
	pop bc			;9e7d
	ret			;9e7e

; ----------------------------------------------------------------------
; DATOS raya_de_la_vida_2: El sprite que marca el final de la barra
;   0x9e7f..0x9e87  (8 bytes)
DATA_raya_de_la_vida_2:
	defb 0ffh,0ffh,0ffh,0ffh,000h,000h,000h,000h	; 9e7f  ........

; ======================================================================
; CODIGO 0x9e87..0x9f76  (239 bytes)
; ======================================================================


barras_de_uno:
	xor a			;9e87   ; a cero
	ld (0e843h),a		;9e88   ; que mitad de la barra
	push bc			;9e8b
	ld hl,(0f3cbh)		;9e8c   ; la tabla de los dibujos de los caracteres
	ld a,(0e8b3h)		;9e8f   ; cuantos son en el grupo
	inc a			;9e92
	sub b			;9e93   ; del primero al ultimo
	ld b,a			;9e94
	ld de,00200h		;9e95   ; dos filas mas abajo
barras_de_uno_p1:
	add hl,de			;9e98
	djnz barras_de_uno_p1		;9e99
	push af			;9e9b
	call barra_de_vida		;9e9c   ; la vida
	pop af			;9e9f
	push af			;9ea0
	call barra_de_experiencia		;9ea1   ; la experiencia
	pop af			;9ea4
	call sprite_de_su_barra		;9ea5
	pop bc			;9ea8
	ret			;9ea9
barra_de_vida:		; la que tiene, sobre la que puede tener
	push hl			;9eaa
	push bc			;9eab
	call ficha_de		;9eac   ; IX, los datos del numero A
	ld a,099h		;9eaf
	ld (0e8b2h),a		;9eb1   ; el color de la barra, o en que columna esta la flecha
	ld a,(ix+00dh)		;9eb4   ; su vida, entera
	call pinta_una_barra		;9eb7   ; una barra de A puntos
	pop bc			;9eba
	pop hl			;9ebb
	push hl			;9ebc
	ld a,059h		;9ebd
	ld (0e8b2h),a		;9ebf   ; el color de la barra, o en que columna esta la flecha
	ld a,(ix+00ch)		;9ec2   ; su vida
	call pinta_una_barra		;9ec5   ; una barra de A puntos
	pop hl			;9ec8
	ret			;9ec9
pinta_una_barra:		; una barra de A puntos
	cp 058h		;9eca   ; no pasa de 88 puntos
	jr c,pinta_una_barra_p1		;9ecc
	ld a,058h		;9ece
pinta_una_barra_p1:
	push hl			;9ed0
	call entre_ocho		;9ed1   ; B, los enteros; C, lo que sobra en puntos
	pop hl			;9ed4
	ld a,(0e843h)		;9ed5   ; que mitad de la barra
	or a			;9ed8   ; la mitad de arriba
	jr z,pinta_una_barra_p2		;9ed9
	ld de,00080h		;9edb
	add hl,de			;9ede
pinta_una_barra_p2:
	ld de,00011h		;9edf
	add hl,de			;9ee2
pinta_una_barra_p3:
	inc b			;9ee3
	dec b			;9ee4
	jr z,pinta_una_barra_p4		;9ee5
	ld a,0ffh		;9ee7
	push bc			;9ee9
	ld bc,00004h		;9eea
	call 00056h		;9eed   ; BIOS FILVRM - Fills VRAM with value
	push hl			;9ef0
	ld de,(0e822h)		;9ef1   ; de la forma a su color, en la VRAM
	add hl,de			;9ef5   ; su color
	ld a,(0e8b2h)		;9ef6   ; el color de la barra, o en que columna esta la flecha
	ld bc,00004h		;9ef9
	call 00056h		;9efc   ; BIOS FILVRM - Fills VRAM with value
	pop hl			;9eff
	pop bc			;9f00
	ld de,00008h		;9f01   ; un caracter a la derecha
	add hl,de			;9f04
	dec b			;9f05
	jr pinta_una_barra_p3		;9f06
pinta_una_barra_p4:
	ld a,c			;9f08
	or a			;9f09
	jr z,pinta_una_barra_p5		;9f0a
	ld bc,00004h		;9f0c
	call 00056h		;9f0f   ; BIOS FILVRM - Fills VRAM with value
	ld de,(0e822h)		;9f12   ; de la forma a su color, en la VRAM
	add hl,de			;9f16   ; su color
	ld a,(0e8b2h)		;9f17   ; el color de la barra, o en que columna esta la flecha
	ld bc,00004h		;9f1a
	call 00056h		;9f1d   ; BIOS FILVRM - Fills VRAM with value
pinta_una_barra_p5:
	ret			;9f20
barra_de_experiencia:
	push hl			;9f21
	call ficha_de		;9f22   ; IX, los datos del numero A
	ld a,(ix+01ch)		;9f25   ; su experiencia
	srl a		;9f28   ; entre 2
	inc a			;9f2a
	call entre_ocho		;9f2b   ; B, los enteros; C, lo que sobra en puntos
	pop hl			;9f2e
	push hl			;9f2f
	ld de,00016h		;9f30
	add hl,de			;9f33
barra_de_experiencia_p1:
	inc b			;9f34
	dec b			;9f35
	jr z,barra_de_experiencia_p2		;9f36
	ld a,0ffh		;9f38
	call 0004dh		;9f3a   ; BIOS WRTVRM - Writes data in VRAM
	push hl			;9f3d
	ld de,(0e822h)		;9f3e   ; de la forma a su color, en la VRAM
	add hl,de			;9f42   ; su color
	ld a,070h		;9f43
	call 0004dh		;9f45   ; BIOS WRTVRM - Writes data in VRAM
	pop hl			;9f48
	ld de,00008h		;9f49   ; un caracter a la derecha
	add hl,de			;9f4c
	dec b			;9f4d
	jr barra_de_experiencia_p1		;9f4e
barra_de_experiencia_p2:
	ld a,c			;9f50
	call 0004dh		;9f51   ; BIOS WRTVRM - Writes data in VRAM
	ld de,(0e822h)		;9f54   ; de la forma a su color, en la VRAM
	add hl,de			;9f58   ; su color
	ld a,070h		;9f59
	call 0004dh		;9f5b   ; BIOS WRTVRM - Writes data in VRAM
	pop hl			;9f5e
	ret			;9f5f
entre_ocho:		; B, los enteros; C, lo que sobra en puntos
	push af			;9f60
	and 007h		;9f61
	ld c,000h		;9f63
entre_ocho_p1:
	or a			;9f65
	jr z,entre_ocho_p2		;9f66
	scf			;9f68
	rr c		;9f69   ; un punto mas
	dec a			;9f6b
	jr entre_ocho_p1		;9f6c
entre_ocho_p2:
	pop af			;9f6e
	and 0f8h		;9f6f
	rrca			;9f71   ; entre ocho
	rrca			;9f72
	rrca			;9f73
	ld b,a			;9f74
	ret			;9f75

; ----------------------------------------------------------------------
; DATOS mensaje_9f76: "+++ ぜんめつ しました +++"
;   0x9f76..0x9f91  (27 bytes)
DATA_mensaje_9f76:
	defb 014h,020h,020h,020h,020h,020h,020h,020h,02bh,02bh,02bh,020h,0beh,0deh,0ddh,0d2h	; 9f76  .       +++ ....
	defb 0c2h,020h,0bch,0cfh,0bch,0c0h,020h,02bh,02bh,02bh,000h	; 9f86  . .... +++.

; ======================================================================
; CODIGO 0x9f91..0xa009  (120 bytes)
; ======================================================================


acabado_el_grupo:		; no queda nadie
	call borra_los_nombres		;9f91   ; las diez filas de los nombres
	call borra_el_dibujo		;9f94   ; diez filas de doce caracteres
	call borra_lo_de_abajo		;9f97   ; limpia el texto y los mensajes
	call borra_las_figuras		;9f9a   ; las cinco filas de las figuras
	ld a,0f0h		;9f9d   ; blanco
	ld (0e8a7h),a		;9f9f   ; el color de las letras
	ld hl,09f76h		;9fa2   ; "+++ ぜんめつ しました +++"
	call escribe_un_mensaje		;9fa5   ; el primer byte es la fila
	call 00156h		;9fa8   ; BIOS KILBUF - Clears keyboard buffer
	call 0009fh		;9fab   ; BIOS CHGET - One character input (waiting)
	jp inicio		;9fae
quita_a_uno:		; los de detras, un sitio adelante
	ld b,a			;9fb1
	ld a,(0e8b3h)		;9fb2   ; cuantos son en el grupo
	cp 001h		;9fb5   ; es el unico
	jr z,acabado_el_grupo		;9fb7   ; no queda nadie
	dec b			;9fb9
	ld de,00028h		;9fba
	ld hl,0e8dfh		;9fbd   ; las fichas del grupo, de cuarenta bytes
	ld a,b			;9fc0
quita_a_uno_p1:
	or a			;9fc1
	jr z,quita_a_uno_p2		;9fc2
	add hl,de			;9fc4
	dec a			;9fc5
	jr quita_a_uno_p1		;9fc6
quita_a_uno_p2:
	push hl			;9fc8
	add hl,de			;9fc9
	push hl			;9fca
	ld a,004h		;9fcb
	sub b			;9fcd   ; cuantos hay detras
	or a			;9fce
	jr z,quita_a_uno_p5		;9fcf
	ld hl,00000h		;9fd1
quita_a_uno_p3:
	add hl,de			;9fd4
	dec a			;9fd5
	jr nz,quita_a_uno_p3		;9fd6
	ld c,l			;9fd8
	ld b,h			;9fd9
	pop hl			;9fda
	pop de			;9fdb
	ldir		;9fdc   ; un sitio adelante
quita_a_uno_p4:
	ld a,(0e8b3h)		;9fde   ; cuantos son en el grupo
	dec a			;9fe1
	ld (0e8b3h),a		;9fe2   ; cuantos son en el grupo
	call borra_los_nombres		;9fe5   ; las diez filas de los nombres
	call pinta_el_grupo		;9fe8   ; nombres, vidas y figuras
	ret			;9feb
quita_a_uno_p5:
	pop hl			;9fec
	pop hl			;9fed
	jr quita_a_uno_p4		;9fee
dibuja_al_grupo:		; las figuras, como van vestidas ahora
	call borra_las_figuras		;9ff0   ; las cinco filas de las figuras
	ld a,(0e8b3h)		;9ff3   ; cuantos son en el grupo
	dec a			;9ff6
	add a,a			;9ff7   ; por 2
	ld hl,0a009h		;9ff8
	ld e,a			;9ffb
	ld d,000h		;9ffc
	add hl,de			;9ffe
	ld e,(hl)			;9fff
	inc hl			;a000
	ld d,(hl)			;a001
	ex de,hl			;a002
	ld a,001h		;a003
	ld (0e8b1h),a		;a005   ; cual se dibuja, o en que fila esta la flecha
	jp (hl)			;a008

; ----------------------------------------------------------------------
; DATOS donde_se_pone_cada_uno: Cinco rutinas: segun cuantos sean
;   0xa009..0xa013  (10 bytes)
DATA_donde_se_pone_cada_uno:
	defb 013h,0a0h,017h,0a0h,01eh,0a0h,028h,0a0h,035h,0a0h	; a009  ......(.5.

; ======================================================================
; CODIGO 0xa013..0xa235  (546 bytes)
; ======================================================================


si_es_uno:
	call sitio_A		;a013
	ret			;a016
si_son_dos:
	call sitio_E		;a017
	call sitio_C		;a01a
	ret			;a01d
si_son_tres:
	call sitio_F		;a01e
	call sitio_B		;a021
	call sitio_D		;a024
	ret			;a027
si_son_cuatro:
	call sitio_L		;a028
	call sitio_K		;a02b
	call sitio_J		;a02e
	call sitio_I		;a031
	ret			;a034
si_son_cinco:
	call sitio_H		;a035
	call si_son_tres		;a038
	call sitio_G		;a03b
	ret			;a03e
sitio_A:
	ld de,00d48h		;a03f   ; fila 13, punto 72
	jr dibuja_uno_ahi		;a042   ; una figura, en ese sitio
sitio_B:
	ld de,00c48h		;a044   ; fila 12, punto 72
	jr dibuja_uno_ahi		;a047   ; una figura, en ese sitio
sitio_C:
	ld de,00d60h		;a049   ; fila 13, punto 96
	jr dibuja_uno_ahi		;a04c   ; una figura, en ese sitio
sitio_D:
	ld de,00e60h		;a04e   ; fila 14, punto 96
	jr dibuja_uno_ahi		;a051   ; una figura, en ese sitio
sitio_E:
	ld de,00d30h		;a053   ; fila 13, punto 48
	jr dibuja_uno_ahi		;a056   ; una figura, en ese sitio
sitio_F:
	ld de,00e30h		;a058   ; fila 14, punto 48
	jr dibuja_uno_ahi		;a05b   ; una figura, en ese sitio
sitio_G:
	ld de,00c78h		;a05d   ; fila 12, punto 120
	jr dibuja_uno_ahi		;a060   ; una figura, en ese sitio
sitio_H:
	ld de,00c18h		;a062   ; fila 12, punto 24
	jr dibuja_uno_ahi		;a065   ; una figura, en ese sitio
sitio_I:
	ld de,00c70h		;a067   ; fila 12, punto 112
	jr dibuja_uno_ahi		;a06a   ; una figura, en ese sitio
sitio_J:
	ld de,00e58h		;a06c   ; fila 14, punto 88
	jr dibuja_uno_ahi		;a06f   ; una figura, en ese sitio
sitio_K:
	ld de,00c40h		;a071   ; fila 12, punto 64
	jr dibuja_uno_ahi		;a074   ; una figura, en ese sitio
sitio_L:
	ld de,00e28h		;a076   ; fila 14, punto 40
	jr dibuja_uno_ahi		;a079   ; una figura, en ese sitio
dibuja_uno_ahi:		; una figura, en ese sitio
	ld hl,(0f3cbh)		;a07b   ; la tabla de los dibujos de los caracteres
	add hl,de			;a07e
	call dibuja_la_cabeza		;a07f   ; o el casco
	call dibuja_el_cuerpo		;a082   ; ropa o armadura
	call dibuja_las_manos		;a085   ; arma y escudo
	ld a,(0e8b1h)		;a088   ; cual se dibuja, o en que fila esta la flecha
	inc a			;a08b
	ld (0e8b1h),a		;a08c   ; cual se dibuja, o en que fila esta la flecha
	ret			;a08f
por_dieciseis:		; HL por dieciseis
	add hl,hl			;a090   ; por 16
	add hl,hl			;a091
	add hl,hl			;a092
	add hl,hl			;a093
	ret			;a094
dibuja_la_cabeza:		; o el casco
	push hl			;a095
	ld a,(0e8b1h)		;a096   ; cual se dibuja, o en que fila esta la flecha
	call ficha_de		;a099   ; IX, los datos del numero A
	ld a,(ix+015h)		;a09c   ; su casco
	cp 015h		;a09f   ; de ahi en adelante, cascos
	jr c,dibuja_la_cabeza_p1		;a0a1
	cp 018h		;a0a3
	jr z,dibuja_la_cabeza_p3		;a0a5
	sub 015h		;a0a7
	ld de,0ab71h		;a0a9
	jr dibuja_la_cabeza_p2		;a0ac
dibuja_la_cabeza_p1:
	ld a,(ix+015h)		;a0ae   ; su casco
	ld de,0a691h		;a0b1
dibuja_la_cabeza_p2:
	ld l,a			;a0b4
	ld h,000h		;a0b5
	call por_dieciseis		;a0b7   ; HL por dieciseis
	add hl,de			;a0ba
	ex de,hl			;a0bb
	pop hl			;a0bc
	push hl			;a0bd
	ex de,hl			;a0be
	call pinta_un_caracter		;a0bf   ; forma y color
dibuja_la_cabeza_p3:
	pop hl			;a0c2
	ret			;a0c3
dibuja_el_cuerpo:		; ropa o armadura
	push hl			;a0c4
	ld a,(0e8b1h)		;a0c5   ; cual se dibuja, o en que fila esta la flecha
	call ficha_de		;a0c8   ; IX, los datos del numero A
	ld a,(ix+016h)		;a0cb   ; su armadura
	or a			;a0ce
	jr nz,dibuja_el_cuerpo_p2		;a0cf
	ld a,(ix+013h)		;a0d1   ; su ropa
	ld de,0a911h		;a0d4
	ld l,a			;a0d7
	ld h,000h		;a0d8
	call por_dieciseis		;a0da   ; HL por dieciseis
	add hl,de			;a0dd
	ex de,hl			;a0de
	pop hl			;a0df
	push hl			;a0e0
	ld bc,00100h		;a0e1
	add hl,bc			;a0e4
	ex de,hl			;a0e5
	call pinta_un_caracter		;a0e6   ; forma y color
	pop hl			;a0e9
	call dibuja_las_piernas		;a0ea
	push hl			;a0ed
dibuja_el_cuerpo_p1:
	pop hl			;a0ee
	ret			;a0ef
dibuja_el_cuerpo_p2:
	cp 006h		;a0f0
	jr z,dibuja_el_cuerpo_p1		;a0f2
	dec a			;a0f4
	ld de,0aa91h		;a0f5
	ld l,a			;a0f8
	ld h,000h		;a0f9
	call por_dieciseis		;a0fb   ; HL por dieciseis
	add hl,hl			;a0fe   ; por 2
	add hl,de			;a0ff
	ex de,hl			;a100
	pop hl			;a101
	push hl			;a102
	ld bc,00100h		;a103
	add hl,bc			;a106
	ex de,hl			;a107
	ld b,002h		;a108
	call pinta_varios_caracteres		;a10a   ; uno debajo de otro
	jr dibuja_el_cuerpo_p1		;a10d
dibuja_las_manos:		; arma y escudo
	ld a,(ix+010h)		;a10f   ; su arma
	or a			;a112
	jr nz,con_arma		;a113
	push hl			;a115
	ld de,000f8h		;a116   ; una fila mas abajo y un caracter a la izquierda
	add hl,de			;a119
	ex de,hl			;a11a
	ld hl,0aa51h		;a11b
	call pinta_un_caracter		;a11e   ; forma y color
	pop hl			;a121
dibuja_el_escudo:
	ld a,(ix+014h)		;a122   ; su escudo
	or a			;a125
	jr nz,con_escudo		;a126
	ld a,(ix+016h)		;a128   ; su armadura
	cp 006h		;a12b
	ret z			;a12d
	push hl			;a12e
	ld de,00108h		;a12f   ; una fila mas abajo y un caracter a la derecha
	add hl,de			;a132
	ex de,hl			;a133
	ld hl,0aa61h		;a134
	call pinta_un_caracter		;a137   ; forma y color
	pop hl			;a13a
	ret			;a13b
con_escudo:
	push hl			;a13c
	ld de,0ad51h		;a13d
	dec a			;a140
	ld l,a			;a141
	ld h,000h		;a142
	call por_dieciseis		;a144   ; HL por dieciseis
	add hl,hl			;a147   ; por 2
	add hl,de			;a148
	ex de,hl			;a149
	pop hl			;a14a
	push hl			;a14b
	ld bc,00108h		;a14c
	add hl,bc			;a14f
	ex de,hl			;a150
	ld b,002h		;a151
	call pinta_varios_caracteres		;a153   ; uno debajo de otro
	pop hl			;a156
	ret			;a157
con_arma:
	push hl			;a158
	ld de,00008h		;a159
	or a			;a15c   ; sin acarreo, para restar
	sbc hl,de		;a15d
	ex de,hl			;a15f
	push de			;a160
	dec a			;a161
	ld de,0aba1h		;a162
	ld l,a			;a165
	ld h,000h		;a166
	push hl			;a168
	call por_dieciseis		;a169   ; HL por dieciseis
	add hl,hl			;a16c   ; por 2
	push hl			;a16d
	pop bc			;a16e
	pop hl			;a16f
	call por_dieciseis		;a170   ; HL por dieciseis
	add hl,bc			;a173
	add hl,de			;a174
	pop de			;a175
	ld b,003h		;a176
	call pinta_varios_caracteres		;a178   ; uno debajo de otro
	pop hl			;a17b
	jr dibuja_el_escudo		;a17c
dibuja_las_piernas:
	push hl			;a17e
	ld de,00200h		;a17f   ; dos filas mas abajo
	add hl,de			;a182
	ex de,hl			;a183
	ld hl,0aa81h		;a184
	call pinta_un_caracter		;a187   ; forma y color
	pop hl			;a18a
	ret			;a18b
pinta_varios_caracteres:		; uno debajo de otro
	push bc			;a18c
	call pinta_un_caracter		;a18d   ; forma y color
	ld bc,00010h		;a190   ; el dibujo siguiente
	add hl,bc			;a193
	ex de,hl			;a194
	ld bc,00100h		;a195   ; una fila mas abajo
	add hl,bc			;a198
	ex de,hl			;a199
	pop bc			;a19a
	djnz pinta_varios_caracteres		;a19b
	ret			;a19d
ficha_de:		; IX, los datos del numero A
	push hl			;a19e
	push bc			;a19f
	cp 00bh		;a1a0
	jr nc,ficha_de_los_demas		;a1a2   ; los otros bichos, de dieciocho
	ld hl,0e8b7h		;a1a4   ; los once primeros, de 40 bytes
	ld de,00028h		;a1a7   ; cuarenta bytes: la ficha siguiente
ficha_de_p1:
	or a			;a1aa
	jr z,ficha_de_p2		;a1ab
	add hl,de			;a1ad
	dec a			;a1ae
	jr ficha_de_p1		;a1af
ficha_de_p2:
	push hl			;a1b1
	pop ix		;a1b2
	pop bc			;a1b4
	pop hl			;a1b5
	ret			;a1b6
ficha_de_los_demas:		; los otros bichos, de dieciocho
	ld hl,0ea6fh		;a1b7   ; las de los demas, de dieciocho
	ld b,00bh		;a1ba
	sub b			;a1bc
	ld de,00012h		;a1bd
	jr ficha_de_p1		;a1c0
borra_los_nombres:		; las diez filas de los nombres
	ld hl,(0f3cbh)		;a1c2   ; la tabla de los dibujos de los caracteres
	ld de,00110h		;a1c5   ; fila 1, punto 16
	add hl,de			;a1c8
	push hl			;a1c9
	ld b,00ah		;a1ca
	ld de,00100h		;a1cc
borra_los_nombres_p1:
	push bc			;a1cf
	ld bc,00078h		;a1d0
	xor a			;a1d3   ; nada
	call 00056h		;a1d4   ; BIOS FILVRM - Fills VRAM with value
	push hl			;a1d7
	push de			;a1d8
	ld de,(0e822h)		;a1d9   ; de la forma a su color, en la VRAM
	add hl,de			;a1dd   ; su color
	ld bc,00078h		;a1de
	ld a,0f0h		;a1e1
	call 00056h		;a1e3   ; BIOS FILVRM - Fills VRAM with value
	pop de			;a1e6
	pop hl			;a1e7
	pop bc			;a1e8
	add hl,de			;a1e9
	djnz borra_los_nombres_p1		;a1ea
	pop hl			;a1ec
	ld de,(0e822h)		;a1ed   ; de la forma a su color, en la VRAM
	add hl,de			;a1f1   ; su color
	ld b,00ah		;a1f2   ; 10 veces
	ld de,00100h		;a1f4
borra_los_nombres_p2:
	push bc			;a1f7
	ld bc,00078h		;a1f8
	xor a			;a1fb   ; nada
	call 00056h		;a1fc   ; BIOS FILVRM - Fills VRAM with value
	pop bc			;a1ff
	add hl,de			;a200
	djnz borra_los_nombres_p2		;a201
	ret			;a203
borra_las_figuras:		; las cinco filas de las figuras
	ld hl,(0f3cbh)		;a204   ; la tabla de los dibujos de los caracteres
	ld de,00c10h		;a207   ; fila 12, punto 16
	add hl,de			;a20a
	push hl			;a20b
	ld b,005h		;a20c   ; 5 veces
	ld de,00100h		;a20e
borra_las_figuras_p1:
	push bc			;a211
	ld bc,00078h		;a212
	xor a			;a215   ; nada
	call 00056h		;a216   ; BIOS FILVRM - Fills VRAM with value
	pop bc			;a219
	add hl,de			;a21a
	djnz borra_las_figuras_p1		;a21b
	pop hl			;a21d
	ld de,(0e822h)		;a21e   ; de la forma a su color, en la VRAM
	add hl,de			;a222   ; su color
	ld b,005h		;a223   ; 5 veces
	ld de,00100h		;a225
borra_las_figuras_p2:
	push bc			;a228
	ld bc,00078h		;a229
	xor a			;a22c   ; nada
	call 00056h		;a22d   ; BIOS FILVRM - Fills VRAM with value
	pop bc			;a230
	add hl,de			;a231
	djnz borra_las_figuras_p2		;a232
	ret			;a234

; ----------------------------------------------------------------------
; DATOS mensaje_a235: un texto vacio
;   0xa235..0xa236  (1 bytes)
DATA_mensaje_a235:
	defb 000h	; a235

; ----------------------------------------------------------------------
; DATOS mensaje_a236: un texto vacio
;   0xa236..0xa23a  (4 bytes)
DATA_mensaje_a236:
	defb 00dh,020h,020h,000h	; a236

; ----------------------------------------------------------------------
; DATOS mensaje_a23a: un texto vacio
;   0xa23a..0xa23f  (5 bytes)
DATA_mensaje_a23a:
	defb 00dh,00dh,020h,020h,000h	; a23a

; ======================================================================
; CODIGO 0xa23f..0xa29d  (94 bytes)
; ======================================================================


ya_esta:		; Z, si hay uno con el mismo nombre
	ld a,(0e8b3h)		;a23f   ; cuantos son en el grupo
	or a			;a242   ; no hay nadie
	jr z,ya_esta_p6		;a243
	ld b,a			;a245
	ld de,0e8dfh		;a246   ; las fichas del grupo, de cuarenta bytes
ya_esta_p1:
	push de			;a249
	ld hl,0e8b7h		;a24a   ; una ficha suelta: la que se hace, se carga o se guarda
ya_esta_p2:
	ld a,(de)			;a24d
	or a			;a24e
	jr z,ya_esta_p3		;a24f
	cp (hl)			;a251   ; una ficha suelta: la que se hace, se carga o se guarda
	jr nz,ya_esta_p4		;a252
	inc hl			;a254
	inc de			;a255
	jr ya_esta_p2		;a256
ya_esta_p3:
	pop de			;a258
	ld a,(hl)			;a259
	or a			;a25a
	ret z			;a25b
	jr ya_esta_p5		;a25c
ya_esta_p4:
	pop de			;a25e
ya_esta_p5:
	ex de,hl			;a25f
	ld de,00028h		;a260   ; cuarenta bytes: la ficha siguiente
	add hl,de			;a263
	ex de,hl			;a264
	djnz ya_esta_p1		;a265
ya_esta_p6:
	call no_es_cero		;a267
	ret			;a26a
no_es_cero:
	ld a,0ffh		;a26b
	or a			;a26d
	ret			;a26e
espera_RETURN_2:
	call 00156h		;a26f   ; BIOS KILBUF - Clears keyboard buffer
espera_RETURN_2_p1:
	call 0009fh		;a272   ; BIOS CHGET - One character input (waiting)
	cp 00dh		;a275
	jr nz,espera_RETURN_2_p1		;a277
	ret			;a279
si_o_no:		; Z, si
	call 00156h		;a27a   ; BIOS KILBUF - Clears keyboard buffer
	call 0009fh		;a27d   ; BIOS CHGET - One character input (waiting)
	cp 079h		;a280   ; ¿"y"?
	ret z			;a282
	cp 059h		;a283   ; ¿"Y"?
	ret z			;a285
	cp 06eh		;a286   ; ¿"n"?
	jr z,si_o_no_p1		;a288
	cp 04eh		;a28a   ; ¿"N"?
	jr z,si_o_no_p1		;a28c
	jr si_o_no		;a28e   ; Z, si
si_o_no_p1:
	call no_es_cero		;a290
	ret			;a293
escribe_hasta_el_cero_2:		; lo escribe
	ld a,(hl)			;a294
	or a			;a295
	ret z			;a296
	call escribe_una_letra		;a297   ; una letra, donde toque
	inc hl			;a29a
	jr escribe_hasta_el_cero_2		;a29b   ; lo escribe

; ----------------------------------------------------------------------
; DATOS mensaje_a29d: "Loading..."
;   0xa29d..0xa2ab  (14 bytes)
DATA_mensaje_a29d:
	defb 014h,020h,020h,04ch,06fh,061h,064h,069h,06eh,067h,02eh,02eh,02eh,000h	; a29d  .  Loading....

; ----------------------------------------------------------------------
; DATOS mensaje_a2ab: "この データは"
;   0xa2ab..0xa2b9  (14 bytes)
DATA_mensaje_a2ab:
	defb 012h,020h,0bah,0c9h,020h,05ch,0c3h,0deh,0b0h,0c0h,05ch,0cah,020h,000h	; a2ab  . .. \....\. .

; ----------------------------------------------------------------------
; DATOS mensaje_a2b9: "の ものです。"
;   0xa2b9..0xa2c2  (9 bytes)
DATA_mensaje_a2b9:
	defb 0c9h,020h,0d3h,0c9h,0c3h,0deh,0bdh,0a1h,000h	; a2b9  . .......

; ----------------------------------------------------------------------
; DATOS mensaje_a2c2: "なかまに くわえますか ? [Y/N]"
;   0xa2c2..0xa2d9  (23 bytes)
DATA_mensaje_a2c2:
	defb 014h,020h,0c5h,0b6h,0cfh,0c6h,020h,0b8h,0dch,0b4h,0cfh,0bdh,0b6h,020h,020h,03fh	; a2c2  . .... ......  ?
	defb 020h,05bh,059h,02fh,04eh,05dh,000h	; a2d2

; ----------------------------------------------------------------------
; DATOS mensaje_a2d9: un texto vacio
;   0xa2d9..0xa2de  (5 bytes)
DATA_mensaje_a2d9:
	defb 014h,020h,020h,020h,000h	; a2d9

; ----------------------------------------------------------------------
; DATOS mensaje_a2de: "は すでに います。"
;   0xa2de..0xa2ea  (12 bytes)
DATA_mensaje_a2de:
	defb 0cah,020h,0bdh,0c3h,0deh,0c6h,020h,0b2h,0cfh,0bdh,0a1h,000h	; a2de  . .... .....

; ----------------------------------------------------------------------
; DATOS mensaje_a2ea: "は ここには いません。"
;   0xa2ea..0xa2f7  (13 bytes)
DATA_mensaje_a2ea:
	defb 0cah,020h,0bah,0bah,0c6h,0cah,020h,0b2h,0cfh,0beh,0ddh,0a1h,000h	; a2ea  . .... ......

; ----------------------------------------------------------------------
; DATOS mensaje_a2f7: "もうひとり くわえますか ? [Y/N]"
;   0xa2f7..0xa30e  (23 bytes)
DATA_mensaje_a2f7:
	defb 016h,020h,0d3h,0b3h,0cbh,0c4h,0d8h,020h,0b8h,0dch,0b4h,0cfh,0bdh,0b6h,020h,03fh	; a2f7  . ..... ...... ?
	defb 020h,05bh,059h,02fh,04eh,05dh,000h	; a307

; ----------------------------------------------------------------------
; DATOS mensaje_a30e: "カセットの じゅんびを してください [RET]"
;   0xa30e..0xa32f  (33 bytes)
DATA_mensaje_a30e:
	defb 014h,020h,020h,05ch,0b6h,0beh,0afh,0c4h,05ch,0c9h,020h,0bch,0deh,0adh,0ddh,0cbh	; a30e  .  \....\. .....
	defb 0deh,0a6h,020h,0bch,0c3h,0b8h,0c0h,0deh,0bbh,0b2h,020h,05bh,052h,045h,054h,05dh	; a31e  .. ....... [RET]
	defb 000h	; a32e

; ----------------------------------------------------------------------
; DATOS mensaje_a32f: "ロード エラーです [ANY KEY]"
;   0xa32f..0xa34a  (27 bytes)
DATA_mensaje_a32f:
	defb 016h,020h,020h,05ch,0dbh,0b0h,0c4h,0deh,020h,0b4h,0d7h,0b0h,05ch,0c3h,0deh,0bdh	; a32f  .  \.... ...\...
	defb 020h,05bh,041h,04eh,059h,020h,04bh,045h,059h,05dh,000h	; a33f   [ANY KEY].

; ======================================================================
; CODIGO 0xa34a..0xa3cc  (130 bytes)
; ======================================================================


borra_la_ficha:
	ld hl,(0f3cbh)		;a34a   ; la tabla de los dibujos de los caracteres
	push hl			;a34d
	ld de,00348h		;a34e   ; fila 3, punto 72
	add hl,de			;a351
	xor a			;a352   ; nada
	ld bc,000a0h		;a353
	call 00056h		;a356   ; BIOS FILVRM - Fills VRAM with value
	pop hl			;a359
	ld de,00828h		;a35a   ; fila 8, punto 40
	add hl,de			;a35d
	ld bc,00008h		;a35e
	xor a			;a361   ; nada
	call 00056h		;a362   ; BIOS FILVRM - Fills VRAM with value
	push hl			;a365
	ld de,(0e822h)		;a366   ; de la forma a su color, en la VRAM
	add hl,de			;a36a   ; su color
	ld bc,00008h		;a36b
	xor a			;a36e   ; nada
	call 00056h		;a36f   ; BIOS FILVRM - Fills VRAM with value
	pop hl			;a372
	ld de,000f8h		;a373   ; una fila mas abajo y un caracter a la izquierda
	add hl,de			;a376
	ld bc,00018h		;a377
	xor a			;a37a   ; nada
	call 00056h		;a37b   ; BIOS FILVRM - Fills VRAM with value
	ld de,00108h		;a37e   ; una fila mas abajo y un caracter a la derecha
	add hl,de			;a381
	ld bc,00008h		;a382
	xor a			;a385   ; nada
	call 00056h		;a386   ; BIOS FILVRM - Fills VRAM with value
	ret			;a389
marco_de_la_ficha:
	call pantalla_en_blanco		;a38a   ; SCREEN 2, todo negro
	ld de,00f0fh		;a38d
	ld c,098h		;a390
	call raya_vertical		;a392   ; una raya, en la columna D
	ld de,0f10fh		;a395
	ld c,098h		;a398
	call raya_vertical		;a39a   ; una raya, en la columna D
	ld de,04828h		;a39d
	ld c,068h		;a3a0
	call raya_vertical		;a3a2   ; una raya, en la columna D
	ld de,00f0fh		;a3a5
	ld c,0f1h		;a3a8
	call raya_horizontal		;a3aa   ; una raya, en la linea E
	ld de,00f28h		;a3ad
	ld c,0f1h		;a3b0
	call raya_horizontal		;a3b2   ; una raya, en la linea E
	ld de,00f68h		;a3b5
	ld c,0f1h		;a3b8
	call raya_horizontal		;a3ba   ; una raya, en la linea E
	ld de,00f90h		;a3bd
	ld c,0f1h		;a3c0
	call raya_horizontal		;a3c2   ; una raya, en la linea E
	ld hl,0a3cch		;a3c5
	call escribe_un_mensaje		;a3c8   ; el primer byte es la fila
	ret			;a3cb

; ----------------------------------------------------------------------
; DATOS mensaje_a3cc: "NAME:"
;   0xa3cc..0xa3d6  (10 bytes)
DATA_mensaje_a3cc:
	defb 003h,020h,020h,020h,04eh,041h,04dh,045h,03ah,000h	; a3cc  .   NAME:.

; ======================================================================
; CODIGO 0xa3d6..0xa485  (175 bytes)
; ======================================================================


teclea_el_nombre:		; hasta diez letras; Z, si ninguna
	call 00156h		;a3d6   ; BIOS KILBUF - Clears keyboard buffer
	call borra_el_mensaje_de_la_ficha		;a3d9   ; limpia las tres filas de abajo
	ld hl,0a485h		;a3dc
	call escribe_un_mensaje		;a3df   ; el primer byte es la fila
	ld hl,0e8b7h		;a3e2   ; una ficha suelta: la que se hace, se carga o se guarda
	xor a			;a3e5   ; a cero
	ld (0e8aeh),a		;a3e6   ; cuantas letras o cifras lleva
teclea_el_nombre_p1:
	call 0009fh		;a3e9   ; BIOS CHGET - One character input (waiting)
	cp 05ch		;a3ec   ; ¿"\"?
	jr z,teclea_el_nombre_p1		;a3ee
	cp 00dh		;a3f0
	jr z,teclea_el_nombre_p2		;a3f2
	cp 008h		;a3f4
	jr z,borra_la_ultima		;a3f6
	cp 07fh		;a3f8
	jr z,borra_la_ultima		;a3fa
	cp 01dh		;a3fc
	jr z,borra_la_ultima		;a3fe
	cp 030h		;a400   ; ¿"0"?
	jr c,teclea_el_nombre_p1		;a402
	ld (hl),a			;a404
	inc hl			;a405
	call escribe_una_letra		;a406   ; una letra, donde toque
	ld a,(0e8aeh)		;a409   ; cuantas letras o cifras lleva
	inc a			;a40c
	ld (0e8aeh),a		;a40d   ; cuantas letras o cifras lleva
	cp 00ah		;a410   ; diez
	jr z,teclea_el_nombre_p2		;a412
	jr teclea_el_nombre_p1		;a414
teclea_el_nombre_p2:
	ld (hl),000h		;a416
	ld a,(0e8aeh)		;a418   ; cuantas letras o cifras lleva
	or a			;a41b   ; no ha escrito nada
	ret z			;a41c
	ld hl,0e8b7h		;a41d   ; una ficha suelta: la que se hace, se carga o se guarda
	ld a,050h		;a420   ; columna 80
	ld (0fcb7h),a		;a422
	ld a,018h		;a425   ; fila 24
	ld (0fcb9h),a		;a427
teclea_el_nombre_p3:
	ld a,(hl)			;a42a   ; una ficha suelta: la que se hace, se carga o se guarda
	or a			;a42b
	jr z,teclea_el_nombre_p4		;a42c
	call escribe_una_letra		;a42e   ; una letra, donde toque
	inc hl			;a431
	jr teclea_el_nombre_p3		;a432
teclea_el_nombre_p4:
	call no_es_cero		;a434
	ret			;a437
borra_la_ultima:
	ld a,(0e8aeh)		;a438   ; cuantas letras o cifras lleva
	or a			;a43b   ; no ha escrito nada
	jr z,teclea_el_nombre_p1		;a43c
	dec a			;a43e
	ld (0e8aeh),a		;a43f   ; cuantas letras o cifras lleva
	push hl			;a442
	call borra_una_letra		;a443
	pop hl			;a446
	dec hl			;a447
	jr teclea_el_nombre_p1		;a448
borra_una_letra:
	ld a,(0fcb9h)		;a44a
	and 0f8h		;a44d
	rrca			;a44f
	rrca			;a450
	rrca			;a451
	ld h,a			;a452
	ld a,(0fcb7h)		;a453
	and 0f8h		;a456
	sub 008h		;a458
	ld (0fcb7h),a		;a45a
	ld l,a			;a45d
	xor a			;a45e   ; nada
	ld bc,00008h		;a45f
	call 00056h		;a462   ; BIOS FILVRM - Fills VRAM with value
	ret			;a465
borra_el_mensaje_de_la_ficha:		; limpia las tres filas de abajo
	ld hl,00e18h		;a466
	ld bc,000d8h		;a469
	xor a			;a46c   ; nada
	call 00056h		;a46d   ; BIOS FILVRM - Fills VRAM with value
	ld hl,00f18h		;a470
	ld bc,000d8h		;a473
	xor a			;a476   ; nada
	call 00056h		;a477   ; BIOS FILVRM - Fills VRAM with value
	ld hl,01018h		;a47a
	ld bc,000d8h		;a47d
	xor a			;a480   ; nada
	call 00056h		;a481   ; BIOS FILVRM - Fills VRAM with value
	ret			;a484

; ----------------------------------------------------------------------
; DATOS mensaje_a485: "なまえを いれて ください (10もじ まで)"
;   0xa485..0xa4a8  (35 bytes)
DATA_mensaje_a485:
	defb 00eh,020h,020h,0c5h,0cfh,0b4h,0a6h,020h,0b2h,0dah,0c3h,020h,0b8h,0c0h,0deh,0bbh	; a485  .  .... ... ....
	defb 0b2h,020h,028h,031h,030h,0d3h,0bch,0deh,020h,0cfh,0c3h,0deh,029h,00dh,00dh,020h	; a495  . (10... ...).. 
	defb 020h,020h,000h	; a4a5

; ----------------------------------------------------------------------
; DATOS mensaje_a4a8: "あたま と ふくを えらんで ください。"
;   0xa4a8..0xa4c2  (26 bytes)
DATA_mensaje_a4a8:
	defb 00fh,020h,020h,0b1h,0c0h,0cfh,020h,0c4h,020h,0cch,0b8h,0a6h,020h,0b4h,0d7h,0ddh	; a4a8  .  ... . ... ...
	defb 0c3h,0deh,020h,0b8h,0c0h,0deh,0bbh,0b2h,0a1h,000h	; a4b8  .. .......

; ----------------------------------------------------------------------
; DATOS mensaje_a4c2: "これで いいですか ? [Y/N]"
;   0xa4c2..0xa4d9  (23 bytes)
DATA_mensaje_a4c2:
	defb 00fh,020h,020h,0bah,0dah,0c3h,0deh,020h,0b2h,0b2h,0c3h,0deh,0bdh,0b6h,020h,03fh	; a4c2  .  .... ...... ?
	defb 020h,05bh,059h,02fh,04eh,05dh,000h	; a4d2

; ======================================================================
; CODIGO 0xa4d9..0xa689  (432 bytes)
; ======================================================================


elige_la_cabeza_y_la_ropa:
	ld a,0ffh		;a4d9   ; FFh: si
	ld (0e8afh),a		;a4db   ; la cabeza escogida
	ld (0e8b0h),a		;a4de   ; la ropa escogida
	xor a			;a4e1   ; a cero
	ld (0e8b1h),a		;a4e2   ; cual se dibuja, o en que fila esta la flecha
	ld (0e8b2h),a		;a4e5   ; el color de la barra, o en que columna esta la flecha
	ld hl,(0f3cdh)		;a4e8   ; la tabla de los sprites
	inc hl			;a4eb
	inc hl			;a4ec
	xor a			;a4ed
	call 0004dh		;a4ee   ; BIOS WRTVRM - Writes data in VRAM
	inc hl			;a4f1
	ld a,00fh		;a4f2
	call 0004dh		;a4f4   ; BIOS WRTVRM - Writes data in VRAM
	inc hl			;a4f7
	ld a,0d0h		;a4f8
	call 0004dh		;a4fa   ; BIOS WRTVRM - Writes data in VRAM
	ld hl,0a689h		;a4fd
	ld de,(0f3cfh)		;a500
	ld bc,00008h		;a504
	call 0005ch		;a507   ; BIOS LDIRVM - Block transfers to VRAM from memory
	ld de,00650h		;a50a
	ld hl,0a691h		;a50d
	call diez_dibujos		;a510   ; diez seguidos
	ld de,00850h		;a513
	call diez_dibujos		;a516   ; diez seguidos
	ld de,00a50h		;a519
	ld hl,0a911h		;a51c
	call diez_dibujos		;a51f   ; diez seguidos
otra_eleccion:
	call borra_el_mensaje_de_la_ficha		;a522   ; limpia las tres filas de abajo
	ld hl,0a4a8h		;a525
	call escribe_un_mensaje		;a528   ; el primer byte es la fila
	call mueve_la_flecha		;a52b   ; otra tecla
	call borra_el_mensaje_de_la_ficha		;a52e   ; limpia las tres filas de abajo
	ld hl,0a4c2h		;a531
	call escribe_un_mensaje		;a534   ; el primer byte es la fila
	call si_o_no		;a537   ; Z, si
	jr z,otra_eleccion_p1		;a53a
	jr otra_eleccion		;a53c
otra_eleccion_p1:
	ret			;a53e
mueve_la_flecha:		; otra tecla
	call pinta_la_flecha		;a53f
	call 0009fh		;a542   ; BIOS CHGET - One character input (waiting)
	cp 00dh		;a545
	jr z,ya_ha_escogido		;a547
	cp 020h		;a549   ; la barra: esa
	call z,escoge_lo_senalado		;a54b
	cp 01eh		;a54e
	jr z,flecha_arriba		;a550
	cp 01ch		;a552
	jr z,flecha_a_la_derecha		;a554
	cp 01fh		;a556
	jr z,flecha_abajo		;a558
	cp 01dh		;a55a
	jr z,flecha_a_la_izquierda		;a55c
	jr mueve_la_flecha		;a55e   ; otra tecla
flecha_arriba:
	ld a,(0e8b1h)		;a560   ; cual se dibuja, o en que fila esta la flecha
	or a			;a563   ; arriba del todo
	jr z,mueve_la_flecha		;a564   ; otra tecla
	dec a			;a566
	ld (0e8b1h),a		;a567   ; cual se dibuja, o en que fila esta la flecha
	jr mueve_la_flecha		;a56a   ; otra tecla
flecha_a_la_derecha:
	ld a,(0e8b2h)		;a56c   ; el color de la barra, o en que columna esta la flecha
	cp 009h		;a56f   ; a la derecha del todo
	jr z,mueve_la_flecha		;a571   ; otra tecla
	inc a			;a573
	ld (0e8b2h),a		;a574   ; el color de la barra, o en que columna esta la flecha
	jr mueve_la_flecha		;a577   ; otra tecla
flecha_abajo:
	ld a,(0e8b1h)		;a579   ; cual se dibuja, o en que fila esta la flecha
	cp 002h		;a57c   ; la fila de la ropa
	jr z,mueve_la_flecha		;a57e   ; otra tecla
	inc a			;a580
	ld (0e8b1h),a		;a581   ; cual se dibuja, o en que fila esta la flecha
	jr mueve_la_flecha		;a584   ; otra tecla
flecha_a_la_izquierda:
	ld a,(0e8b2h)		;a586   ; el color de la barra, o en que columna esta la flecha
	or a			;a589   ; a la izquierda del todo
	jr z,mueve_la_flecha		;a58a   ; otra tecla
	dec a			;a58c
	ld (0e8b2h),a		;a58d   ; el color de la barra, o en que columna esta la flecha
	jr mueve_la_flecha		;a590   ; otra tecla
ya_ha_escogido:
	ld a,(0e8afh)		;a592   ; la cabeza escogida
	inc a			;a595
	jr z,mueve_la_flecha		;a596   ; otra tecla
	ld a,(0e8b0h)		;a598   ; la ropa escogida
	inc a			;a59b
	jr z,mueve_la_flecha		;a59c   ; otra tecla
	ret			;a59e
pinta_la_flecha:
	ld hl,(0f3cdh)		;a59f   ; la tabla de los sprites
	ld a,(0e8b1h)		;a5a2   ; cual se dibuja, o en que fila esta la flecha
	rlca			;a5a5   ; los bits altos, abajo
	rlca			;a5a6
	rlca			;a5a7
	rlca			;a5a8
	add a,038h		;a5a9
	call 0004dh		;a5ab   ; BIOS WRTVRM - Writes data in VRAM
	inc hl			;a5ae
	ld a,(0e8b2h)		;a5af   ; el color de la barra, o en que columna esta la flecha
	rlca			;a5b2   ; los bits altos, abajo
	rlca			;a5b3
	rlca			;a5b4
	rlca			;a5b5
	add a,050h		;a5b6
	call 0004dh		;a5b8   ; BIOS WRTVRM - Writes data in VRAM
	ret			;a5bb
escoge_lo_senalado:
	ld a,(0e8b1h)		;a5bc   ; cual se dibuja, o en que fila esta la flecha
	cp 002h		;a5bf   ; la fila de la ropa
	jr z,escoge_la_ropa		;a5c1
	or a			;a5c3   ; arriba del todo
	ld a,(0e8b2h)		;a5c4   ; el color de la barra, o en que columna esta la flecha
	jr z,escoge_lo_senalado_p1		;a5c7
	add a,00ah		;a5c9
escoge_lo_senalado_p1:
	ld (0e8afh),a		;a5cb   ; la cabeza escogida
	rlca			;a5ce   ; los bits altos, abajo
	rlca			;a5cf
	rlca			;a5d0
	ld l,a			;a5d1
	ld h,000h		;a5d2
	add hl,hl			;a5d4   ; por 2
	ex de,hl			;a5d5
	ld hl,0a691h		;a5d6
	add hl,de			;a5d9   ; el que toca
	ld de,00828h		;a5da
	call pinta_un_caracter		;a5dd   ; forma y color
	ret			;a5e0
escoge_la_ropa:
	ld a,(0e8b2h)		;a5e1   ; el color de la barra, o en que columna esta la flecha
	ld (0e8b0h),a		;a5e4   ; la ropa escogida
	rlca			;a5e7   ; los bits altos, abajo
	rlca			;a5e8
	rlca			;a5e9
	ld l,a			;a5ea
	ld h,000h		;a5eb
	add hl,hl			;a5ed   ; por 2
	ex de,hl			;a5ee
	ld hl,0a911h		;a5ef
	add hl,de			;a5f2   ; el que toca
	ld de,00928h		;a5f3
	call pinta_un_caracter		;a5f6   ; forma y color
	ld hl,0aa51h		;a5f9
	ld de,00920h		;a5fc
	call pinta_un_caracter		;a5ff   ; forma y color
	ld hl,0aa61h		;a602
	ld de,00930h		;a605
	call pinta_un_caracter		;a608   ; forma y color
	ld hl,0aa81h		;a60b
	ld de,00a28h		;a60e
	call pinta_un_caracter		;a611   ; forma y color
	ret			;a614
diez_dibujos:		; diez seguidos
	ld b,00ah		;a615
diez_dibujos_p1:
	push bc			;a617
	push de			;a618
	push hl			;a619
	call pinta_un_caracter		;a61a   ; forma y color
	pop hl			;a61d
	ld de,00010h		;a61e
	add hl,de			;a621
	pop de			;a622
	push hl			;a623
	ld hl,00010h		;a624   ; dos caracteres a la derecha
	add hl,de			;a627
	ex de,hl			;a628
	pop hl			;a629
	pop bc			;a62a
	djnz diez_dibujos_p1		;a62b
	ret			;a62d
pinta_un_caracter:		; forma y color
	push hl			;a62e
	push de			;a62f
	push hl			;a630
	push de			;a631
	ld bc,00008h		;a632
	call 0005ch		;a635   ; BIOS LDIRVM - Block transfers to VRAM from memory
	pop de			;a638
	ld hl,(0e822h)		;a639   ; de la forma a su color, en la VRAM
	add hl,de			;a63c
	ex de,hl			;a63d
	pop hl			;a63e
	push de			;a63f
	ld de,00008h		;a640
	add hl,de			;a643
	pop de			;a644
	ld bc,00008h		;a645
	call 0005ch		;a648   ; BIOS LDIRVM - Block transfers to VRAM from memory
	pop de			;a64b
	pop hl			;a64c
	ret			;a64d
graba_en_la_cinta:
	xor a			;a64e
	push hl			;a64f
	push bc			;a650
	call 000eah		;a651   ; BIOS TAPOON - Turns on the cassette motor and writes the header
	pop bc			;a654
	pop hl			;a655
	jr c,fallo_la_cinta		;a656   ; con acarreo: ha fallado
graba_en_la_cinta_p1:
	push bc			;a658
	push hl			;a659
	ld a,(hl)			;a65a
	call 000edh		;a65b   ; BIOS TAPOUT - Writes data on the tape
	jr c,lee_de_la_cinta_p2		;a65e
	pop hl			;a660
	inc hl			;a661
	pop bc			;a662
	djnz graba_en_la_cinta_p1		;a663
	call 000f0h		;a665   ; BIOS TAPOOF - Stops writing on the tape
	ret			;a668
lee_de_la_cinta:
	push hl			;a669
	push bc			;a66a
	call 000e1h		;a66b   ; BIOS TAPION - Reads the header block after turning the cassette motor on
	pop bc			;a66e
	pop hl			;a66f
	jr c,fallo_la_cinta		;a670   ; con acarreo: ha fallado
lee_de_la_cinta_p1:
	push bc			;a672
	push hl			;a673
	call 000e4h		;a674   ; BIOS TAPIN - Reads data from the tape
	jr c,lee_de_la_cinta_p2		;a677
	pop hl			;a679
	ld (hl),a			;a67a
	inc hl			;a67b
	pop bc			;a67c
	djnz lee_de_la_cinta_p1		;a67d
	call 000e7h		;a67f   ; BIOS TAPIOF - Stops reading from the tape
	ret			;a682
lee_de_la_cinta_p2:
	pop hl			;a683
	pop bc			;a684
fallo_la_cinta:		; con acarreo: ha fallado
	call 000f0h		;a685   ; BIOS TAPOOF - Stops writing on the tape
	ret			;a688

; ----------------------------------------------------------------------
; DATOS flecha: El sprite con el que se escoge la cabeza
;   0xa689..0xa691  (8 bytes)
DATA_flecha:
	defb 000h,010h,038h,054h,092h,010h,010h,010h	; a689  ..8T....

; ----------------------------------------------------------------------
; DATOS cabezas_y_peinados: Cuarenta
;   0xa691..0xa911  (640 bytes)
DATA_cabezas_y_peinados:
	defb 07eh,0ffh,0e3h,0d5h,0c9h,07eh,036h,01ch,041h,041h,04bh,04bh,04bh,0b1h,0b1h,0b1h	; a691  ~....~6.AAKKK...
	defb 07eh,000h,0e3h,0d5h,0c9h,07eh,036h,01ch,061h,016h,06bh,06bh,06bh,0b1h,0b1h,0b1h	; a6a1  ~....~6.a.kkk...
	defb 081h,0c3h,0e3h,0d5h,0c9h,07eh,036h,01ch,041h,041h,04bh,04bh,04bh,0b1h,0b1h,0b1h	; a6b1  .....~6.AAKKK...
	defb 081h,03ch,0e3h,0d5h,0c9h,07eh,036h,01ch,061h,016h,06bh,06bh,06bh,0b1h,0b1h,0b1h	; a6c1  .<...~6.a.kkk...
	defb 076h,09dh,0c1h,0d5h,088h,03eh,036h,01ch,041h,041h,01bh,01bh,01bh,0b1h,0b1h,0b1h	; a6d1  v....>6.AA......
	defb 076h,062h,0c1h,0d5h,088h,03eh,036h,01ch,061h,016h,01bh,01bh,01bh,0b1h,0b1h,0b1h	; a6e1  vb...>6.a.......
	defb 01ch,01ch,0c1h,0d5h,088h,03eh,022h,01ch,041h,041h,01bh,01bh,01bh,0b1h,0b1h,0b1h	; a6f1  .....>".AA......
	defb 01ch,0e3h,0c1h,0d5h,088h,03eh,022h,01ch,061h,016h,01bh,01bh,01bh,0b1h,0b1h,0b1h	; a701  .....>".a.......
	defb 03eh,07fh,0e3h,0d5h,0c9h,07fh,036h,01ch,041h,041h,04bh,04bh,04bh,041h,041h,041h	; a711  >.....6.AAKKKAAA
	defb 03eh,080h,0e3h,0d5h,0c9h,07eh,036h,01ch,061h,016h,06bh,06bh,06bh,061h,061h,061h	; a721  >....~6.a.kkkaaa
	defb 008h,09dh,0c1h,0d5h,0c9h,07fh,036h,01ch,041h,041h,04bh,04bh,04bh,041h,041h,041h	; a731  ......6.AAKKKAAA
	defb 008h,062h,0c1h,0d5h,0c9h,07eh,036h,01ch,061h,016h,06bh,06bh,06bh,061h,061h,061h	; a741  .b...~6.a.kkkaaa
	defb 095h,07fh,0c1h,0d5h,088h,03eh,022h,01ch,041h,041h,04bh,04bh,01bh,0b1h,0b1h,0b1h	; a751  .....>".AAKK....
	defb 095h,080h,0c1h,0d5h,088h,03eh,022h,01ch,061h,016h,06bh,06bh,01bh,0b1h,0b1h,0b1h	; a761  .....>".a.kk....
	defb 03eh,07fh,0e3h,0d5h,088h,0c1h,0c9h,0e3h,041h,041h,04bh,04bh,04bh,04bh,04bh,04bh	; a771  >.......AAKKKKKK
	defb 03eh,080h,0e3h,0d5h,088h,0c1h,0c9h,0e3h,061h,016h,06bh,06bh,06bh,06bh,06bh,06bh	; a781  >.......a.kkkkkk
	defb 049h,03eh,0e3h,0d5h,088h,03eh,022h,01ch,041h,041h,04bh,01bh,01bh,041h,041h,041h	; a791  I>...>".AAK..AAA
	defb 049h,0c1h,0e3h,0d5h,088h,03eh,022h,01ch,061h,016h,06bh,01bh,01bh,061h,061h,061h	; a7a1  I....>".a.k..aaa
	defb 008h,01ch,0c1h,0d5h,088h,03eh,036h,01ch,041h,041h,01bh,01bh,01bh,041h,041h,041h	; a7b1  .....>6.AA...AAA
	defb 008h,0e3h,0c1h,0d5h,088h,03eh,036h,01ch,061h,016h,01bh,01bh,01bh,061h,061h,061h	; a7c1  .....>6.a....aaa
	defb 07eh,0bfh,0e3h,0d5h,0c9h,07eh,036h,01ch,0d1h,0d0h,0dbh,0dbh,0dbh,0b1h,0b1h,0b1h	; a7d1  ~....~6.........
	defb 07eh,0ffh,0e3h,0d5h,0c9h,07eh,036h,01ch,0c1h,0c1h,0cbh,0cbh,0cbh,0b1h,0b1h,0b1h	; a7e1  ~....~6.........
	defb 081h,0c3h,0e3h,0d5h,0c9h,07eh,036h,01ch,0d1h,0d1h,0dbh,0dbh,0dbh,0b1h,0b1h,0b1h	; a7f1  .....~6.........
	defb 081h,0c3h,0e3h,0d5h,0c9h,07eh,036h,01ch,001h,0c1h,0cbh,0cbh,0cbh,0b1h,0b1h,0b1h	; a801  .....~6.........
	defb 076h,09dh,0c1h,0d5h,088h,03eh,036h,01ch,0d1h,0d1h,01bh,01bh,01bh,0b1h,0b1h,0b1h	; a811  v....>6.........
	defb 076h,09dh,0c1h,0d5h,088h,03eh,036h,01ch,0c1h,0c1h,01bh,01bh,01bh,0b1h,0b1h,0b1h	; a821  v....>6.........
	defb 01ch,01ch,0c1h,0d5h,088h,03eh,022h,01ch,0d1h,0d1h,01bh,01bh,01bh,0b1h,0b1h,0b1h	; a831  .....>".........
	defb 01ch,01ch,0c1h,0d5h,088h,03eh,022h,01ch,0c1h,0c1h,01bh,01bh,01bh,0b1h,0b1h,0b1h	; a841  .....>".........
	defb 03eh,07fh,0e3h,0d5h,0c9h,07fh,036h,01ch,0d1h,0d1h,0dbh,0dbh,0dbh,0d1h,0d1h,0d1h	; a851  >.....6.........
	defb 03eh,07fh,0e3h,0d5h,0c9h,07fh,036h,01ch,0c1h,0c1h,0cbh,0cbh,0cbh,0c1h,0c1h,0c1h	; a861  >.....6.........
	defb 008h,09dh,0c1h,0d5h,0c9h,07fh,036h,01ch,0d1h,0d1h,0dbh,0dbh,0dbh,0d1h,0d1h,0d1h	; a871  ......6.........
	defb 008h,09dh,0c1h,0d5h,0c9h,07fh,036h,01ch,0c1h,0c1h,0cbh,0cbh,0cbh,0c1h,0c1h,0c1h	; a881  ......6.........
	defb 095h,07fh,0c1h,0d5h,088h,03eh,022h,01ch,0d1h,0d1h,0dbh,0dbh,01bh,0b1h,0b1h,0b1h	; a891  .....>".........
	defb 095h,07fh,0c1h,0d5h,088h,03eh,022h,01ch,0c1h,0c1h,0cbh,0cbh,01bh,0b1h,0b1h,0b1h	; a8a1  .....>".........
	defb 03eh,07fh,0e3h,0d5h,088h,0c1h,0c9h,0e3h,0d1h,0d1h,0dbh,0dbh,0dbh,0dbh,0dbh,0dbh	; a8b1  >...............
	defb 03eh,07fh,0e3h,0d5h,088h,0c1h,0c9h,0e3h,0c1h,0c1h,0cbh,0cbh,0cbh,0cbh,0cbh,0cbh	; a8c1  >...............
	defb 049h,03eh,0c1h,0d5h,088h,03eh,022h,01ch,0d1h,0d1h,0dbh,01bh,01bh,0d1h,0d1h,0d1h	; a8d1  I>...>".........
	defb 049h,03eh,0e1h,0d5h,088h,03eh,022h,01ch,0c1h,0c1h,0cbh,01bh,01bh,0c1h,0c1h,0c1h	; a8e1  I>...>".........
	defb 008h,01ch,0c1h,0d5h,088h,03eh,036h,01ch,0d1h,0d1h,01bh,01bh,01bh,0d1h,0d1h,0d1h	; a8f1  .....>6.........
	defb 008h,01ch,0c1h,0d5h,088h,03eh,036h,01ch,0c1h,0c1h,01bh,01bh,01bh,0c1h,0c1h,0c1h	; a901  .....>6.........

; ----------------------------------------------------------------------
; DATOS ropas: Veinte
;   0xa911..0xaa51  (320 bytes)
DATA_ropas:
	defb 063h,0fbh,0f7h,0afh,01eh,03eh,03eh,07fh,091h,091h,091h,091h,091h,0c1h,091h,091h	; a911  c....>>.........
	defb 063h,0fbh,0f7h,0afh,01eh,03eh,03eh,07fh,051h,051h,051h,051h,051h,061h,051h,051h	; a921  c....>>.QQQQQaQQ
	defb 063h,0fbh,0f7h,0afh,01eh,03eh,03eh,07fh,031h,031h,031h,031h,031h,0f1h,031h,031h	; a931  c....>>.11111.11
	defb 063h,0fbh,0f7h,0afh,01eh,03eh,03eh,07fh,0e1h,0e1h,0e1h,0e1h,0e1h,091h,0e1h,0e1h	; a941  c....>>.........
	defb 063h,0fbh,0f7h,0afh,01eh,03eh,03eh,07fh,0d1h,0d1h,0d1h,0d1h,0d1h,0a1h,0d1h,0d1h	; a951  c....>>.........
	defb 063h,0ddh,0ebh,0b7h,036h,03eh,036h,07fh,091h,091h,091h,091h,091h,0c1h,091h,091h	; a961  c...6>6.........
	defb 063h,0ddh,0ebh,0b7h,036h,03eh,036h,07fh,051h,051h,051h,051h,051h,061h,051h,051h	; a971  c...6>6.QQQQQaQQ
	defb 063h,0ddh,0ebh,0b7h,036h,03eh,036h,07fh,031h,031h,031h,031h,031h,0f1h,031h,031h	; a981  c...6>6.11111.11
	defb 063h,0ddh,0ebh,0b7h,036h,03eh,036h,07fh,0e1h,0e1h,0e1h,0e1h,0e1h,091h,0e1h,0e1h	; a991  c...6>6.........
	defb 063h,0ddh,0ebh,0b7h,036h,03eh,036h,07fh,0d1h,0d1h,0d1h,0d1h,0d1h,0a1h,0d1h,0d1h	; a9a1  c...6>6.........
	defb 063h,0f7h,0ebh,0b7h,02ah,03eh,03eh,07fh,091h,091h,091h,091h,091h,0c1h,091h,091h	; a9b1  c...*>>.........
	defb 063h,0f7h,0ebh,0b7h,02ah,03eh,03eh,07fh,051h,051h,051h,051h,051h,061h,051h,051h	; a9c1  c...*>>.QQQQQaQQ
	defb 063h,0f7h,0ebh,0b7h,02ah,03eh,03eh,07fh,031h,031h,031h,031h,031h,0f1h,031h,031h	; a9d1  c...*>>.11111.11
	defb 063h,0f7h,0ebh,0b7h,02ah,03eh,03eh,07fh,0e1h,0e1h,0e1h,0e1h,0e1h,091h,0e1h,0e1h	; a9e1  c...*>>.........
	defb 063h,0f7h,0ebh,0b7h,02ah,03eh,03eh,07fh,0d1h,0d1h,0d1h,0d1h,0d1h,0a1h,0d1h,0d1h	; a9f1  c...*>>.........
	defb 063h,0ffh,0ffh,0bfh,03eh,03eh,03eh,07fh,091h,091h,091h,091h,091h,0c1h,091h,091h	; aa01  c...>>>.........
	defb 063h,000h,000h,0bfh,03eh,03eh,03eh,07fh,051h,075h,075h,051h,051h,061h,051h,051h	; aa11  c...>>>.QuuQQaQQ
	defb 063h,0ffh,0ffh,0bfh,03eh,03eh,03eh,07fh,031h,031h,031h,031h,031h,0f1h,031h,031h	; aa21  c...>>>.11111.11
	defb 063h,0ffh,0ffh,0bfh,03eh,03eh,03eh,07fh,0e1h,0e1h,0e1h,0e1h,0e1h,091h,0e1h,0e1h	; aa31  c...>>>.........
	defb 063h,0ffh,0ffh,040h,03eh,03eh,03eh,07fh,0d1h,0d1h,0d1h,01dh,0d1h,0a1h,0d1h,0d1h	; aa41  c..@>>>.........

; ----------------------------------------------------------------------
; DATOS manos_y_piernas: Cuatro
;   0xaa51..0xaa91  (64 bytes)
DATA_manos_y_piernas:
	defb 008h,01ch,00dh,007h,003h,000h,000h,000h,0b1h,0b1h,0b1h,0b1h,0b1h,0b1h,0b1h,001h	; aa51  ................
	defb 000h,080h,0c0h,060h,060h,0c0h,080h,000h,0b1h,0b1h,0b1h,0b1h,0b1h,0b1h,0b1h,071h	; aa61  ...``..........q
	defb 07fh,0ffh,0ffh,0bfh,03eh,03eh,03eh,03eh,0b1h,0b1h,0b1h,0b1h,0b1h,0b1h,0b1h,0b1h	; aa71  ....>>>>........
	defb 036h,033h,033h,063h,066h,066h,077h,000h,0b1h,0b1h,0b1h,0b1h,0b1h,0b1h,0b1h,0b1h	; aa81  633cffw.........

; ----------------------------------------------------------------------
; DATOS armaduras: Siete, de dos caracteres
;   0xaa91..0xab71  (224 bytes)
DATA_armaduras:
	defb 063h,008h,014h,0f7h,0b6h,02ah,036h,077h,081h,018h,018h,081h,081h,0b1h,081h,081h	; aa91  c....*6w........
	defb 06bh,07fh,036h,062h,066h,066h,077h,000h,081h,081h,0b1h,0b1h,0b1h,0b1h,0b1h,071h	; aaa1  k.6bffw........q
	defb 022h,055h,0aah,055h,0aah,03eh,02ah,055h,071h,071h,071h,071h,071h,071h,071h,071h	; aab1  "U.U.>*Uqqqqqqqq
	defb 02ah,055h,036h,062h,066h,066h,077h,000h,071h,071h,0b1h,0b1h,0b1h,0b1h,0b1h,0b1h	; aac1  *U6bffw.qq......
	defb 063h,0ddh,000h,0d5h,0beh,03eh,03eh,055h,071h,075h,015h,071h,051h,071h,051h,071h	; aad1  c....>>Uqu.qQqQq
	defb 07eh,07eh,036h,062h,066h,066h,077h,000h,057h,071h,0b1h,0b1h,0b1h,0b1h,0b1h,071h	; aae1  ~~6bffw.Wq.....q
	defb 063h,0ddh,000h,0d5h,0beh,03eh,07eh,055h,071h,075h,015h,071h,051h,071h,051h,071h	; aaf1  c....>~Uqu.qQqQq
	defb 03eh,081h,076h,076h,066h,066h,077h,000h,057h,047h,041h,071h,051h,071h,071h,071h	; ab01  >.vvffw.WGAqQqqq
	defb 063h,0f7h,0c1h,0f7h,0b6h,03eh,036h,06bh,081h,087h,087h,087h,081h,071h,081h,081h	; ab11  c....>6k.....q..
	defb 0d5h,07eh,07eh,076h,066h,066h,077h,000h,081h,087h,071h,061h,081h,081h,071h,071h	; ab21  .~~vffw...qa..qq
	defb 000h,000h,000h,000h,000h,000h,000h,000h,001h,001h,001h,001h,001h,001h,001h,001h	; ab31  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,001h,001h,001h,001h,001h,001h,001h,001h	; ab41  ................
	defb 063h,0ffh,0f7h,0ffh,0b6h,03eh,036h,03eh,0f1h,0f5h,0f1h,0f1h,0f1h,0a1h,0f1h,0f1h	; ab51  c....>6>........
	defb 077h,07fh,0f7h,07eh,036h,036h,077h,000h,0f1h,0f1h,0f1h,0f1h,0b1h,0b1h,0b1h,071h	; ab61  w..~66w........q

; ----------------------------------------------------------------------
; DATOS cascos: Tres
;   0xab71..0xaba1  (48 bytes)
DATA_cascos:
	defb 02ah,0aah,041h,094h,049h,07fh,049h,0e3h,0b4h,04bh,04bh,04bh,04bh,0b4h,04bh,01bh	; ab71  *.A.I.I..KKKK.K.
	defb 081h,09dh,07eh,0c9h,088h,077h,03eh,01ch,0f1h,0f1h,03fh,0f1h,013h,031h,031h,0b1h	; ab81  ..~..w>...?..11.
	defb 042h,09dh,07eh,0c9h,063h,077h,077h,03eh,0f1h,0f1h,07fh,0f1h,0f1h,071h,071h,071h	; ab91  B.~.cww>.....qqq

; ----------------------------------------------------------------------
; DATOS armas: Nueve, de tres caracteres
;   0xaba1..0xad51  (432 bytes)
DATA_armas:
	defb 000h,000h,000h,000h,000h,000h,008h,008h,0a1h,0a1h,0a1h,0a1h,071h,061h,071h,071h	; aba1  ............qaqq
	defb 008h,008h,01ch,01dh,01fh,00eh,000h,000h,071h,071h,081h,0b1h,0b1h,0b1h,0b1h,081h	; abb1  ........qq......
	defb 000h,000h,000h,000h,000h,000h,000h,000h,001h,001h,001h,001h,001h,001h,001h,001h	; abc1  ................
	defb 000h,000h,000h,008h,01ch,014h,01ch,014h,0a1h,091h,0a1h,0a1h,091h,0a1h,091h,0a1h	; abd1  ................
	defb 01ch,008h,008h,01dh,01fh,00eh,000h,000h,091h,0a1h,091h,0b1h,0b1h,0b1h,0b1h,081h	; abe1  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,001h,001h,001h,001h,001h,001h,001h,001h	; abf1  ................
	defb 000h,000h,000h,02ah,01ch,036h,01ch,02ah,071h,051h,071h,071h,051h,071h,051h,071h	; ac01  ...*.6.*qQqqQqQq
	defb 008h,008h,008h,01dh,01fh,00eh,000h,000h,081h,081h,081h,0b1h,0b1h,0b1h,0b1h,081h	; ac11  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,001h,001h,001h,001h,001h,001h,001h,001h	; ac21  ................
	defb 000h,000h,000h,008h,008h,008h,008h,008h,071h,071h,071h,071h,071h,071h,071h,071h	; ac31  ........qqqqqqqq
	defb 008h,008h,01ch,01dh,01fh,00eh,000h,000h,071h,071h,081h,0b1h,0b1h,0b1h,0b1h,081h	; ac41  ........qq......
	defb 000h,000h,000h,000h,000h,000h,000h,000h,001h,001h,001h,001h,001h,001h,001h,001h	; ac51  ................
	defb 000h,000h,008h,048h,068h,074h,068h,048h,071h,081h,061h,051h,051h,071h,051h,051h	; ac61  ...HhthHq.aQQqQQ
	defb 008h,008h,008h,01dh,01fh,00eh,000h,000h,061h,091h,061h,0b1h,0b1h,0b1h,0b1h,081h	; ac71  ........a.a.....
	defb 000h,000h,000h,000h,000h,000h,000h,000h,001h,001h,001h,001h,001h,001h,001h,001h	; ac81  ................
	defb 008h,008h,008h,008h,008h,008h,008h,008h,071h,071h,071h,071h,061h,091h,061h,091h	; ac91  ........qqqqa.a.
	defb 008h,008h,008h,01dh,01fh,00eh,008h,008h,061h,091h,061h,0b1h,0b1h,0b1h,061h,091h	; aca1  ........a.a...a.
	defb 008h,008h,008h,008h,008h,008h,008h,000h,061h,091h,061h,091h,061h,091h,061h,081h	; acb1  ........a.a.a.a.
	defb 008h,008h,008h,008h,008h,008h,008h,008h,071h,071h,071h,071h,071h,071h,071h,071h	; acc1  ........qqqqqqqq
	defb 008h,008h,01ch,01dh,01fh,00eh,000h,000h,071h,071h,081h,0b1h,0b1h,0b1h,0b1h,081h	; acd1  ........qq......
	defb 000h,000h,000h,000h,040h,000h,000h,000h,001h,001h,001h,001h,001h,001h,001h,001h	; ace1  ....@...........
	defb 080h,080h,040h,040h,020h,020h,010h,010h,071h,071h,071h,071h,071h,071h,071h,071h	; acf1  ..@@  ..qqqqqqqq
	defb 008h,008h,004h,004h,003h,006h,003h,001h,071h,071h,071h,071h,081h,081h,0b1h,0b1h	; ad01  ........qqqq....
	defb 000h,000h,000h,000h,000h,000h,000h,000h,001h,001h,001h,001h,001h,001h,001h,001h	; ad11  ................
	defb 008h,048h,048h,0e8h,0f4h,0f4h,0e8h,048h,091h,051h,091h,051h,071h,071h,051h,091h	; ad21  .HH....H.Q.QqqQ.
	defb 048h,008h,008h,01dh,01fh,00eh,008h,008h,051h,091h,061h,0b1h,0b1h,0b1h,061h,091h	; ad31  H.......Q.a...a.
	defb 008h,008h,008h,008h,008h,008h,008h,000h,061h,091h,061h,091h,061h,091h,061h,001h	; ad41  ........a.a.a.a.

; ----------------------------------------------------------------------
; DATOS escudos: Tres, de dos caracteres
;   0xad51..0xadb1  (96 bytes)
DATA_escudos:
	defb 000h,07ch,044h,054h,054h,044h,07ch,000h,071h,071h,071h,071h,071h,071h,071h,071h	; ad51  .|DTTD|.qqqqqqqq
	defb 000h,000h,000h,000h,000h,000h,000h,000h,001h,001h,001h,001h,001h,001h,001h,001h	; ad61  ................
	defb 01ch,077h,049h,049h,077h,049h,049h,02ah,071h,071h,071h,071h,071h,071h,071h,071h	; ad71  .wIIwII*qqqqqqqq
	defb 014h,008h,000h,000h,000h,000h,000h,000h,071h,071h,071h,001h,091h,0b1h,001h,001h	; ad81  ........qqq.....
	defb 01ch,06bh,055h,055h,055h,063h,055h,055h,071h,071h,071h,071h,071h,071h,071h,071h	; ad91  .kUUUcUUqqqqqqqq
	defb 055h,055h,02ah,014h,008h,000h,000h,000h,071h,071h,071h,071h,071h,0b1h,001h,001h	; ada1  UU*.....qqqqq...

; ----------------------------------------------------------------------
; DATOS relleno: Lo que quedo en la memoria
;   0xadb1..0xaff0  (575 bytes)
DATA_relleno:
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,000h	; adb1  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0ffh	; adc1  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,000h	; add1  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0ffh	; ade1  ................
	defb 000h,0ffh,001h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,000h	; adf1  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0ffh	; ae01  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,000h	; ae11  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0ffh	; ae21  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,000h	; ae31  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0ffh	; ae41  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,000h	; ae51  ................
	defb 0ffh,000h,0ffh,000h,0fbh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0ffh	; ae61  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,000h	; ae71  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0ffh	; ae81  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,000h	; ae91  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0ffh	; aea1  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,000h	; aeb1  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0ffh	; aec1  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,000h	; aed1  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0ffh	; aee1  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,000h	; aef1  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0ffh	; af01  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,000h	; af11  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0ffh	; af21  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,000h	; af31  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0ffh	; af41  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,000h	; af51  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0ffh	; af61  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,000h	; af71  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0ffh	; af81  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,000h	; af91  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0ffh	; afa1  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,000h	; afb1  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0ffh	; afc1  ................
	defb 002h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,000h	; afd1  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; afe1  ...............

; ----------------------------------------------------------------------
; DATOS firma_del_ensamblador: "ASCII HSP Ver1.1". No la lee nadie
;   0xaff0..0xb000  (16 bytes)
DATA_firma_del_ensamblador:
	defb 041h,053h,043h,049h,049h,020h,048h,053h,050h,020h,056h,065h,072h,031h,02eh,031h	; aff0  ASCII HSP Ver1.1

; ----------------------------------------------------------------------
; DATOS muros: Ocho pisos de 16 por 16: dos bits por lado, norte, este, sur y
;   oeste
;   0xb000..0xb800  (2048 bytes)
DATA_muros:
	defb 008h,008h,000h,038h,0b3h,0abh,082h,080h,0a0h,00ah,000h,000h,008h,000h,000h,008h	; b000  ...8............
	defb 080h,0a0h,022h,0bah,033h,0abh,002h,000h,000h,0a0h,00eh,02ch,0aah,002h,020h,082h	; b010  ..".3......,.. .
	defb 000h,038h,023h,08eh,00ch,0ach,002h,000h,008h,028h,000h,000h,0aah,002h,020h,00ah	; b020  .8#......(.... .
	defb 000h,0a8h,022h,0eah,0eah,0eah,002h,020h,0aah,082h,0c0h,0c0h,0a0h,002h,020h,08ah	; b030  ..".... ...... .
	defb 008h,0a8h,002h,080h,0a0h,082h,000h,030h,0bbh,003h,000h,000h,020h,002h,020h,08ah	; b040  .......0.... . .
	defb 088h,088h,00ch,008h,020h,00ah,008h,028h,0aah,00ah,000h,000h,020h,00eh,00ch,088h	; b050  .... ..(.... ...
	defb 0b0h,0abh,0c2h,0a0h,022h,0aah,082h,084h,084h,0a0h,002h,000h,000h,080h,0a0h,082h	; b060  ...."...........
	defb 030h,0abh,00ah,028h,002h,080h,010h,000h,000h,021h,002h,000h,000h,000h,030h,003h	; b070  0..(.....!....0.
	defb 030h,0abh,080h,0a0h,002h,008h,010h,000h,000h,021h,002h,000h,000h,000h,030h,003h	; b080  0........!....0.
	defb 038h,0abh,002h,038h,02bh,0aah,00ah,048h,048h,028h,002h,000h,020h,002h,020h,00ah	; b090  8..8+..HH(.. . .
	defb 082h,0a0h,082h,0a0h,082h,0a0h,082h,0b0h,083h,088h,008h,008h,008h,008h,000h,0a0h	; b0a0  ................
	defb 02ah,02eh,02ah,02eh,02ah,02eh,00ah,028h,022h,0a2h,0bah,08bh,0a0h,0aah,002h,020h	; b0b0  *.*.*..("...... 
	defb 08ah,0cch,080h,0c0h,088h,0ech,082h,0b0h,023h,00ah,082h,0b0h,023h,08ah,000h,020h	; b0c0  ........#...#.. 
	defb 0a2h,0e2h,002h,020h,0a2h,0e2h,00ah,028h,022h,0a2h,00eh,020h,00eh,0a8h,002h,020h	; b0d0  ... ...(".. ... 
	defb 00ah,028h,002h,020h,00ah,028h,082h,0b8h,023h,00ah,0e8h,022h,0eah,082h,000h,020h	; b0e0  .(. .(..#.."... 
	defb 080h,080h,000h,000h,088h,0a8h,00ah,0a8h,00ah,080h,080h,000h,080h,000h,000h,000h	; b0f0  ................
	defb 0aeh,022h,00ah,028h,00ah,028h,022h,02ah,02ah,022h,0aah,0aah,022h,022h,0aeh,0eah	; b100  .".(.("**"..""..
	defb 0cch,000h,088h,08ch,088h,0a0h,022h,0aah,0aah,02eh,0aah,0aah,022h,002h,0cch,088h	; b110  ......"....."...
	defb 0eah,022h,0aeh,0eah,0aeh,022h,022h,082h,0b0h,0f3h,083h,0a0h,022h,022h,0eah,0aeh	; b120  ."..."".....""..
	defb 088h,000h,0cch,088h,0cch,020h,022h,00ah,028h,022h,00ah,028h,022h,00ah,088h,0c8h	; b130  ..... ".(".("...
	defb 0a0h,022h,0eah,0aeh,0eah,022h,022h,082h,0a0h,022h,082h,0a0h,022h,082h,0b0h,083h	; b140  ."...""..".."...
	defb 028h,00ah,088h,0cch,088h,028h,022h,00ah,038h,03bh,00bh,028h,03ah,00bh,028h,00ah	; b150  (....(".8;.(:.(.
	defb 0a0h,082h,0a0h,0e2h,082h,0a0h,002h,084h,084h,0a0h,082h,0b0h,0b3h,083h,0a0h,082h	; b160  ................
	defb 030h,003h,020h,032h,003h,020h,012h,008h,000h,021h,00ah,028h,022h,00ah,028h,002h	; b170  0. 2. ...!.(".(.
	defb 028h,00ah,02ch,022h,00ah,028h,012h,080h,000h,021h,082h,0a0h,022h,082h,0a0h,00eh	; b180  (.,".(...!.."...
	defb 0a0h,0a2h,0e2h,00ah,088h,0a0h,00ah,048h,048h,020h,00ah,038h,03bh,00bh,028h,0c2h	; b190  .......HH .8;.(.
	defb 030h,023h,022h,082h,0a0h,022h,082h,080h,0a0h,02ah,0bah,0b3h,0abh,0b2h,0abh,002h	; b1a0  0#".."...*......
	defb 028h,02eh,022h,00eh,028h,02eh,00ah,00ch,028h,082h,088h,00ch,088h,00ch,0ach,00ah	; b1b0  (.".(...(.......
	defb 082h,0e0h,022h,0cah,088h,0c8h,088h,0c8h,0a0h,022h,082h,0e0h,082h,0e0h,0c2h,0a0h	; b1c0  .."......"......
	defb 00bh,028h,00ah,088h,088h,088h,0a0h,0aah,022h,022h,00ah,028h,00ah,028h,00ah,038h	; b1d0  .(......"".(.(.8
	defb 088h,088h,088h,088h,088h,0ach,022h,0a2h,022h,022h,0aah,0aah,082h,088h,088h,08ch	; b1e0  ......".""......
	defb 088h,0a0h,082h,0b0h,083h,0e0h,022h,022h,022h,022h,0aah,0aah,022h,082h,088h,0cch	; b1f0  ......"""".."...
	defb 022h,022h,022h,022h,082h,088h,088h,088h,088h,028h,002h,0a8h,082h,0a0h,00eh,02ch	; b200  """".....(.....,
	defb 022h,022h,022h,00ah,008h,088h,088h,088h,080h,088h,028h,08ah,020h,022h,0eah,0eah	; b210  """.......(. "..
	defb 028h,00ah,008h,088h,088h,088h,088h,0a0h,002h,088h,088h,0a0h,022h,022h,082h,088h	; b220  (...........""..
	defb 0aeh,082h,088h,0a8h,08eh,088h,0a0h,022h,002h,088h,0a0h,022h,02ah,022h,022h,0aeh	; b230  ......."..."*"".
	defb 0e0h,022h,0bah,083h,0c0h,0a0h,022h,00ah,028h,08ah,028h,00ah,088h,028h,022h,0c2h	; b240  ."....".(.(..(".
	defb 030h,023h,0bah,00bh,008h,028h,022h,082h,088h,088h,0a0h,0aah,0aah,0aah,022h,002h	; b250  0#...(".......".
	defb 028h,002h,088h,088h,088h,088h,028h,006h,084h,0a0h,022h,0aah,0aah,0aah,022h,00ah	; b260  (.....(..."...".
	defb 088h,020h,082h,088h,0a0h,082h,090h,020h,002h,021h,002h,088h,0a0h,0aah,00ah,088h	; b270  . ..... .!......
	defb 0a2h,022h,022h,0aeh,022h,022h,01eh,000h,000h,02dh,022h,0aah,022h,0a2h,0a2h,0a2h	; b280  ."".""...-"."...
	defb 023h,022h,02eh,0eeh,022h,022h,0c2h,060h,042h,0e0h,00ah,0b8h,033h,033h,033h,033h	; b290  #".."".`B...3333
	defb 02ah,022h,0cah,0e8h,00ah,028h,00ah,028h,00ah,028h,000h,000h,02ah,02ah,022h,02ah	; b2a0  *"...(.(.(..**"*
	defb 0a0h,00ah,088h,080h,0a0h,082h,0a0h,082h,088h,088h,088h,080h,088h,0a0h,002h,088h	; b2b0  ................
	defb 022h,082h,088h,028h,002h,028h,00ah,028h,08ah,080h,088h,020h,0a2h,022h,022h,000h	; b2c0  "..(.(.(... ."".
	defb 020h,022h,0a2h,082h,028h,08ah,088h,080h,0a0h,022h,0a2h,00ah,020h,022h,00ah,088h	; b2d0   "..(....".. "..
	defb 022h,022h,022h,022h,08ah,088h,088h,028h,022h,022h,00ah,088h,028h,022h,082h,0a0h	; b2e0  """"...(""..("..
	defb 023h,022h,022h,002h,088h,088h,088h,088h,008h,000h,080h,088h,088h,028h,002h,030h	; b2f0  #""..........(.0
	defb 028h,00ah,00ch,028h,082h,0a0h,022h,082h,000h,0a0h,032h,00bh,028h,002h,028h,00ah	; b300  (..(.."...2.(.(.
	defb 0a0h,082h,0c0h,0a0h,002h,020h,022h,002h,000h,020h,032h,083h,0a0h,022h,082h,088h	; b310  ..... ".. 2.."..
	defb 002h,002h,000h,020h,00eh,028h,02eh,00ah,008h,028h,022h,00ah,028h,022h,022h,0a6h	; b320  ... .(...(".("".
	defb 028h,00ah,008h,028h,0eeh,08ah,0cch,08ch,088h,088h,03ch,08bh,088h,028h,00ah,088h	; b330  (..(......<..(..
	defb 080h,080h,0b0h,08bh,0cch,088h,0e8h,0eeh,082h,0a0h,0e2h,0aah,082h,080h,080h,080h	; b340  ................
	defb 000h,000h,020h,082h,0e0h,08ah,0b8h,0ffh,00bh,028h,02eh,0aah,002h,000h,000h,000h	; b350  .. ......(......
	defb 000h,000h,020h,00ah,008h,0b0h,08bh,0c4h,0b4h,083h,0e0h,0aah,002h,000h,008h,008h	; b360  .. .............
	defb 002h,000h,020h,082h,0a0h,002h,090h,000h,008h,009h,02ch,0aah,002h,020h,0beh,0afh	; b370  .. .......,.. ..
	defb 002h,000h,020h,02ah,022h,00ah,018h,000h,080h,081h,0e0h,0aah,002h,020h,0eah,0eeh	; b380  .. *"........ ..
	defb 000h,000h,020h,082h,080h,0a0h,082h,060h,042h,000h,020h,0aah,002h,000h,080h,0c0h	; b390  .. ....`B. .....
	defb 000h,000h,020h,00ah,00ch,028h,00eh,028h,00ah,008h,028h,0aah,002h,000h,000h,000h	; b3a0  .. ..(.(..(.....
	defb 008h,008h,008h,088h,0c8h,088h,0cch,088h,088h,088h,0ach,0aah,00ah,008h,008h,008h	; b3b0  ................
	defb 0a0h,082h,080h,0a0h,082h,0a0h,0c2h,080h,0a8h,082h,0f0h,083h,0b0h,083h,0b0h,083h	; b3c0  ................
	defb 028h,00ah,00ch,028h,00ah,02ch,002h,020h,0aeh,00ah,028h,00ah,028h,00ah,028h,00ah	; b3d0  (..(.,. ..(.(.(.
	defb 088h,088h,0cch,0a8h,082h,0e0h,00ah,008h,0f8h,08bh,088h,088h,088h,088h,088h,088h	; b3e0  ................
	defb 0a0h,082h,0c0h,0a0h,00ah,038h,083h,088h,088h,088h,0a0h,082h,0a0h,082h,0b0h,083h	; b3f0  .....8..........
	defb 088h,028h,00ah,088h,088h,088h,088h,088h,088h,088h,088h,028h,022h,00ah,088h,0cch	; b400  .(.........("...
	defb 082h,088h,088h,088h,088h,088h,088h,088h,098h,086h,088h,088h,028h,08eh,088h,0ech	; b410  ............(...
	defb 022h,082h,084h,084h,0a0h,082h,0b0h,083h,080h,060h,082h,0a0h,082h,0e0h,082h,0e0h	; b420  "........`......
	defb 022h,012h,000h,000h,021h,00ah,02ch,00ah,008h,02ch,00ah,03ch,00fh,028h,00ah,02ch	; b430  "...!.,..,.<.(.,
	defb 022h,012h,000h,000h,031h,083h,0e0h,082h,080h,0e0h,082h,0f0h,0c3h,0a0h,082h,0e0h	; b440  "...1...........
	defb 022h,00ah,048h,04ch,028h,00eh,028h,00eh,008h,028h,00eh,028h,00ah,028h,00ah,028h	; b450  ".HL(.(..(.(.(.(
	defb 018h,082h,0ach,0e2h,082h,0e0h,000h,004h,004h,020h,0e1h,082h,0a0h,081h,088h,088h	; b460  ......... ......
	defb 0a0h,022h,0e2h,022h,00ah,038h,010h,000h,000h,021h,012h,002h,020h,022h,082h,088h	; b470  .".".8...!.. "..
	defb 028h,022h,022h,032h,083h,0a0h,010h,020h,002h,021h,012h,0aah,020h,022h,022h,082h	; b480  (""2... .!.. "".
	defb 0a8h,028h,00ah,028h,00ah,028h,008h,048h,048h,028h,02dh,00ah,028h,022h,022h,00ah	; b490  .(.(.(.HH(-.("".
	defb 088h,028h,082h,08ch,080h,088h,088h,088h,088h,088h,0e8h,0a0h,082h,018h,00ah,088h	; b4a0  .(..............
	defb 080h,0a2h,022h,000h,022h,000h,000h,000h,000h,000h,000h,020h,022h,0a2h,080h,080h	; b4b0  .."."...... "...
	defb 000h,022h,022h,000h,022h,000h,08ah,088h,088h,088h,088h,0a0h,022h,022h,000h,000h	; b4c0  ."".".......""..
	defb 000h,022h,022h,000h,022h,000h,000h,000h,000h,000h,000h,022h,022h,022h,000h,000h	; b4d0  .""."......"""..
	defb 000h,022h,022h,000h,00ah,088h,088h,088h,088h,0a8h,000h,022h,022h,022h,000h,000h	; b4e0  .""........"""..
	defb 000h,022h,022h,000h,000h,000h,000h,000h,000h,000h,000h,022h,022h,022h,000h,000h	; b4f0  .""........"""..
	defb 030h,00bh,008h,038h,03bh,0bah,0aeh,002h,020h,002h,000h,000h,000h,000h,000h,000h	; b500  0..8;... .......
	defb 020h,082h,088h,0a0h,0fah,0eah,0aeh,002h,020h,002h,000h,008h,008h,000h,000h,000h	; b510   ....... .......
	defb 028h,022h,000h,022h,0eah,0abh,0abh,002h,020h,00ah,028h,082h,0a0h,00ah,008h,008h	; b520  (".".... .(.....
	defb 080h,008h,080h,000h,080h,088h,088h,000h,000h,088h,088h,000h,000h,088h,088h,080h	; b530  ................
	defb 000h,000h,008h,008h,028h,081h,090h,002h,020h,082h,0a0h,00ah,028h,082h,0a0h,022h	; b540  ....(... ...(.."
	defb 008h,028h,082h,080h,0a0h,009h,018h,002h,020h,002h,030h,0bbh,0bbh,003h,020h,00ah	; b550  .(...... .0... .
	defb 080h,0a0h,00ah,008h,02ch,082h,080h,004h,024h,00ah,028h,0b6h,0bbh,00bh,028h,082h	; b560  ....,...$.(...(.
	defb 00ah,020h,082h,0a0h,0e2h,002h,010h,008h,000h,0a1h,082h,088h,0a0h,082h,0a0h,022h	; b570  . ............."
	defb 088h,008h,008h,020h,022h,002h,010h,080h,000h,021h,002h,0a8h,002h,020h,00ah,008h	; b580  ... "....!... ..
	defb 0aeh,0aeh,0beh,02bh,022h,002h,020h,042h,040h,020h,00ah,088h,028h,02ah,0aeh,0aeh	; b590  ...+". B@ ..(*..
	defb 0cch,0cch,0f0h,0abh,022h,002h,020h,002h,000h,000h,080h,080h,080h,0a0h,0fah,0c3h	; b5a0  ....". .........
	defb 0c3h,0f0h,033h,0abh,022h,002h,020h,00ah,008h,000h,042h,090h,000h,020h,0bah,033h	; b5b0  ..3.". ...B.. .3
	defb 00fh,03ch,033h,0bbh,023h,002h,008h,088h,0a0h,002h,009h,024h,000h,020h,0bah,033h	; b5c0  .<3.#......$. .3
	defb 0cch,0cch,03ch,0afh,022h,022h,042h,060h,022h,002h,000h,000h,000h,020h,0bah,00fh	; b5d0  ..<.""B`".... ..
	defb 0eah,0eah,0eah,0eah,022h,022h,006h,024h,022h,002h,000h,042h,090h,020h,0bah,0ebh	; b5e0  ...."".$"..B. ..
	defb 0a0h,082h,080h,0a0h,022h,00ah,088h,080h,020h,002h,000h,009h,024h,000h,080h,080h	; b5f0  ...."... ...$...
	defb 088h,0a0h,002h,000h,0a0h,022h,022h,022h,022h,022h,022h,00ah,028h,00ah,088h,088h	; b600  ....."""""".(...
	defb 088h,020h,022h,022h,022h,022h,022h,022h,03ah,02bh,00ah,088h,0b8h,08bh,088h,088h	; b610  . """""":+......
	defb 088h,020h,022h,022h,022h,022h,022h,00ah,088h,088h,0b8h,0a3h,082h,0a0h,082h,088h	; b620  . """"".........
	defb 0a0h,022h,022h,022h,03ah,02bh,00ah,088h,088h,088h,0ach,00ah,028h,00ah,028h,08eh	; b630  .""":+......(.(.
	defb 022h,022h,022h,00ah,088h,088h,088h,088h,0b0h,0a3h,0cah,088h,088h,088h,0a0h,0e2h	; b640  """.............
	defb 022h,022h,00ah,088h,088h,088h,088h,0ach,02ah,00ah,088h,088h,080h,080h,028h,022h	; b650  ""......*.....("
	defb 002h,000h,088h,088h,088h,0b8h,083h,0c0h,080h,0b0h,08bh,088h,000h,000h,088h,028h	; b660  ...............(
	defb 00ah,008h,088h,088h,088h,0ach,002h,020h,002h,020h,08eh,088h,028h,00ah,088h,0ach	; b670  ....... . ..(...
	defb 088h,0a0h,082h,088h,088h,0e8h,002h,030h,003h,020h,0c2h,088h,0a8h,082h,0a0h,0cah	; b680  .......0. ......
	defb 0a0h,002h,000h,088h,088h,0b8h,00bh,008h,00ch,02ch,022h,082h,0a0h,022h,022h,082h	; b690  .........,".."".
	defb 00ah,000h,000h,088h,088h,088h,0b8h,0a3h,0e2h,0e2h,022h,022h,03ah,02bh,00ah,028h	; b6a0  .........."":+.(
	defb 088h,028h,00ah,088h,088h,088h,0a8h,022h,022h,022h,022h,00ah,0a0h,08eh,088h,088h	; b6b0  .(....."""".....
	defb 088h,088h,088h,088h,0a0h,082h,088h,028h,022h,00ah,000h,080h,028h,0cah,088h,088h	; b6c0  .......("...(...
	defb 088h,088h,088h,0a0h,022h,00ah,080h,080h,028h,082h,000h,020h,0b2h,08bh,088h,088h	; b6d0  ...."...(.. ....
	defb 088h,088h,0a0h,022h,022h,082h,000h,000h,0a0h,022h,022h,022h,022h,08ah,088h,08ch	; b6e0  ...""....""""...
	defb 088h,0a8h,002h,000h,028h,022h,002h,020h,022h,022h,022h,022h,022h,082h,088h,0c8h	; b6f0  ....(". """""...
	defb 000h,000h,000h,008h,000h,000h,000h,000h,000h,000h,020h,000h,000h,000h,000h,000h	; b700  .......... .....
	defb 000h,000h,030h,000h,000h,000h,000h,000h,000h,000h,008h,000h,000h,000h,000h,000h	; b710  ..0.............
	defb 000h,008h,000h,000h,000h,020h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b720  ..... ..........
	defb 000h,000h,000h,000h,000h,00ch,000h,000h,000h,000h,000h,000h,000h,000h,010h,000h	; b730  ................
	defb 020h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,008h,000h,000h,000h	; b740   ...............
	defb 000h,000h,000h,000h,000h,000h,000h,010h,000h,000h,000h,000h,000h,008h,000h,000h	; b750  ................
	defb 000h,000h,004h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,020h	; b760  ............... 
	defb 004h,001h,000h,000h,000h,000h,000h,000h,000h,000h,000h,010h,000h,000h,000h,000h	; b770  ................
	defb 000h,000h,000h,000h,000h,000h,020h,00ch,000h,000h,000h,000h,000h,000h,000h,000h	; b780  ...... .........
	defb 000h,000h,000h,000h,000h,000h,008h,000h,000h,020h,000h,000h,000h,000h,000h,000h	; b790  ......... ......
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,008h,000h,020h,000h,000h	; b7a0  ............. ..
	defb 000h,000h,000h,000h,020h,000h,000h,000h,008h,000h,000h,000h,000h,000h,000h,000h	; b7b0  .... ...........
	defb 010h,000h,000h,000h,008h,000h,000h,000h,030h,000h,000h,000h,000h,000h,000h,000h	; b7c0  ........0.......
	defb 000h,020h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,00ch	; b7d0  . ..............
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,020h,000h,00ch,000h	; b7e0  ............ ...
	defb 000h,000h,000h,020h,000h,000h,000h,000h,000h,00ch,000h,000h,000h,000h,000h,000h	; b7f0  ... ............

; ----------------------------------------------------------------------
; DATOS que_hay_en_cada_casilla: Los mismos: la mitad baja, que casilla es; la
;   alta, quien espera. Se copia a E000h
;   0xb800..0xc000  (2048 bytes)
DATA_que_hay_en_cada_casilla:
	defb 000h,000h,00fh,00fh,00fh,00fh,00fh,005h,005h,000h,00fh,00fh,000h,000h,00fh,000h	; b800  ................
	defb 010h,010h,000h,00fh,00fh,00fh,00fh,005h,005h,00fh,00fh,00fh,000h,000h,000h,010h	; b810  ................
	defb 00fh,00fh,00fh,000h,010h,000h,00fh,00fh,00fh,00fh,000h,000h,000h,000h,000h,010h	; b820  ................
	defb 00fh,010h,000h,000h,000h,000h,00fh,00fh,000h,010h,00fh,01fh,000h,000h,000h,010h	; b830  ................
	defb 00fh,010h,000h,000h,010h,00fh,00fh,00fh,01fh,00fh,00fh,00fh,000h,00fh,00fh,010h	; b840  ................
	defb 000h,000h,00fh,010h,000h,00fh,00fh,00fh,000h,000h,000h,000h,010h,01fh,00fh,000h	; b850  ................
	defb 00fh,010h,00fh,010h,000h,000h,000h,076h,086h,000h,010h,000h,000h,000h,000h,000h	; b860  .......v........
	defb 00fh,010h,010h,010h,00fh,01fh,067h,000h,001h,097h,000h,00fh,000h,000h,00fh,00fh	; b870  ......g.........
	defb 00fh,010h,000h,000h,00fh,01fh,068h,002h,000h,098h,00fh,005h,00fh,000h,00fh,00fh	; b880  ......h.........
	defb 00fh,010h,000h,00fh,00fh,000h,000h,079h,089h,000h,000h,00fh,01fh,01fh,000h,000h	; b890  .......y........
	defb 000h,000h,000h,000h,000h,000h,010h,00fh,00fh,000h,000h,000h,000h,000h,000h,000h	; b8a0  ................
	defb 000h,00fh,000h,00fh,000h,00fh,010h,010h,000h,002h,010h,010h,000h,000h,000h,000h	; b8b0  ................
	defb 000h,00fh,000h,00fh,000h,00fh,010h,00fh,00fh,00fh,00fh,00fh,01fh,000h,000h,000h	; b8c0  ................
	defb 000h,00fh,000h,000h,000h,00fh,010h,010h,000h,010h,00fh,010h,000h,010h,000h,000h	; b8d0  ................
	defb 000h,000h,010h,000h,000h,000h,000h,00fh,00fh,010h,00fh,00fh,010h,000h,000h,000h	; b8e0  ................
	defb 000h,000h,00fh,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,00fh,000h	; b8f0  ................
	defb 010h,000h,010h,010h,010h,010h,000h,004h,004h,000h,000h,000h,000h,000h,000h,010h	; b900  ................
	defb 000h,000h,000h,000h,000h,000h,000h,004h,004h,000h,000h,000h,000h,000h,000h,000h	; b910  ................
	defb 010h,000h,010h,010h,010h,000h,000h,000h,010h,010h,010h,000h,000h,000h,000h,010h	; b920  ................
	defb 000h,000h,000h,000h,000h,000h,010h,010h,000h,000h,000h,010h,000h,000h,000h,000h	; b930  ................
	defb 010h,000h,010h,010h,010h,000h,010h,000h,010h,000h,000h,010h,000h,000h,000h,000h	; b940  ................
	defb 010h,000h,000h,000h,000h,000h,010h,010h,000h,000h,010h,000h,000h,000h,010h,010h	; b950  ................
	defb 000h,010h,000h,000h,000h,010h,000h,076h,086h,010h,010h,010h,000h,010h,010h,010h	; b960  .......v........
	defb 000h,000h,000h,000h,010h,000h,067h,002h,000h,097h,010h,010h,010h,010h,010h,010h	; b970  ......g.........
	defb 010h,010h,010h,000h,000h,010h,068h,001h,000h,098h,010h,016h,010h,010h,010h,000h	; b980  ......h.........
	defb 010h,010h,000h,000h,010h,000h,010h,079h,089h,000h,010h,010h,000h,010h,010h,010h	; b990  .......y........
	defb 000h,000h,000h,000h,010h,000h,010h,010h,010h,012h,010h,000h,010h,000h,010h,000h	; b9a0  ................
	defb 010h,000h,010h,010h,000h,000h,010h,010h,010h,001h,000h,000h,000h,000h,000h,000h	; b9b0  ................
	defb 010h,000h,010h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,010h	; b9c0  ................
	defb 000h,010h,000h,000h,000h,000h,000h,000h,000h,000h,010h,010h,010h,000h,000h,000h	; b9d0  ................
	defb 000h,000h,000h,000h,010h,000h,000h,010h,000h,000h,000h,000h,000h,000h,000h,000h	; b9e0  ................
	defb 000h,000h,010h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b9f0  ................
	defb 000h,000h,000h,000h,000h,000h,010h,010h,000h,000h,000h,010h,000h,000h,000h,000h	; ba00  ................
	defb 000h,000h,000h,000h,000h,000h,000h,010h,000h,000h,000h,010h,000h,000h,010h,010h	; ba10  ................
	defb 000h,000h,000h,010h,000h,010h,000h,000h,000h,000h,000h,010h,000h,000h,000h,000h	; ba20  ................
	defb 010h,000h,010h,002h,010h,000h,000h,010h,000h,000h,000h,000h,010h,000h,000h,010h	; ba30  ................
	defb 000h,000h,010h,000h,010h,010h,010h,000h,000h,010h,000h,000h,000h,000h,000h,000h	; ba40  ................
	defb 000h,000h,010h,000h,000h,010h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; ba50  ................
	defb 000h,000h,000h,000h,010h,000h,000h,076h,086h,000h,000h,000h,000h,000h,000h,010h	; ba60  .......v........
	defb 000h,000h,000h,000h,010h,000h,067h,001h,002h,097h,000h,000h,000h,000h,000h,000h	; ba70  ......g.........
	defb 000h,000h,010h,012h,000h,010h,068h,000h,010h,098h,000h,006h,000h,010h,000h,010h	; ba80  ......h.........
	defb 000h,000h,000h,010h,000h,000h,010h,079h,089h,000h,000h,010h,000h,000h,010h,000h	; ba90  .......y........
	defb 000h,000h,010h,000h,010h,000h,010h,010h,010h,001h,000h,000h,010h,010h,000h,010h	; baa0  ................
	defb 010h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bab0  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,010h,000h,010h,000h,010h,000h,000h,000h	; bac0  ................
	defb 000h,000h,010h,000h,000h,010h,000h,000h,000h,000h,010h,000h,000h,000h,000h,000h	; bad0  ................
	defb 000h,000h,000h,000h,010h,000h,000h,000h,000h,000h,000h,000h,000h,000h,010h,000h	; bae0  ................
	defb 000h,010h,000h,000h,010h,010h,010h,010h,000h,000h,000h,000h,000h,000h,000h,000h	; baf0  ................
	defb 000h,010h,000h,000h,010h,000h,000h,000h,000h,000h,000h,000h,010h,000h,010h,010h	; bb00  ................
	defb 000h,000h,000h,000h,000h,010h,000h,000h,010h,000h,000h,010h,000h,000h,000h,000h	; bb10  ................
	defb 000h,000h,000h,000h,000h,010h,000h,000h,000h,000h,000h,000h,010h,000h,000h,0e8h	; bb20  ................
	defb 000h,010h,000h,001h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bb30  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,010h,000h,003h,000h	; bb40  ................
	defb 000h,010h,000h,000h,000h,010h,000h,010h,000h,010h,000h,000h,000h,010h,000h,010h	; bb50  ................
	defb 000h,000h,010h,010h,000h,000h,000h,0f2h,086h,000h,010h,000h,000h,000h,000h,000h	; bb60  ................
	defb 010h,000h,000h,000h,010h,000h,067h,000h,001h,097h,000h,000h,000h,010h,000h,010h	; bb70  ......g.........
	defb 010h,000h,000h,011h,000h,000h,068h,000h,002h,098h,000h,006h,010h,000h,010h,000h	; bb80  ......h.........
	defb 000h,000h,000h,010h,013h,012h,000h,079h,080h,000h,010h,000h,000h,000h,000h,000h	; bb90  .......y........
	defb 000h,010h,000h,010h,010h,010h,010h,000h,000h,010h,000h,000h,000h,010h,000h,000h	; bba0  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,010h,000h,000h,000h	; bbb0  ................
	defb 010h,010h,000h,010h,010h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bbc0  ................
	defb 000h,000h,010h,000h,000h,010h,000h,000h,000h,010h,000h,010h,000h,010h,000h,010h	; bbd0  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bbe0  ................
	defb 010h,000h,000h,000h,000h,010h,000h,000h,000h,000h,000h,000h,010h,000h,000h,000h	; bbf0  ................
	defb 000h,000h,010h,000h,000h,000h,000h,000h,000h,000h,000h,010h,000h,000h,000h,000h	; bc00  ................
	defb 010h,000h,000h,000h,000h,000h,000h,000h,0a9h,092h,000h,000h,000h,000h,000h,000h	; bc10  ................
	defb 000h,000h,023h,033h,000h,010h,000h,000h,000h,091h,010h,010h,010h,000h,010h,000h	; bc20  ..#3............
	defb 000h,023h,010h,010h,033h,010h,000h,010h,010h,000h,010h,000h,000h,010h,000h,000h	; bc30  .#..3...........
	defb 000h,024h,010h,010h,034h,000h,000h,000h,010h,000h,010h,000h,000h,010h,010h,010h	; bc40  .$..4...........
	defb 000h,000h,024h,034h,000h,000h,010h,010h,000h,010h,000h,010h,010h,010h,000h,010h	; bc50  ..$4............
	defb 091h,000h,010h,000h,010h,000h,000h,076h,086h,000h,0a8h,000h,005h,081h,000h,000h	; bc60  .......v........
	defb 000h,000h,000h,000h,000h,010h,067h,000h,000h,097h,0a6h,000h,000h,000h,000h,010h	; bc70  ......g.........
	defb 000h,000h,000h,000h,000h,000h,068h,002h,001h,098h,0a9h,006h,000h,000h,010h,010h	; bc80  ......h.........
	defb 000h,010h,000h,000h,010h,001h,000h,079h,089h,000h,081h,000h,000h,000h,000h,000h	; bc90  .......y........
	defb 000h,010h,000h,000h,000h,000h,000h,000h,000h,000h,000h,010h,000h,001h,000h,010h	; bca0  ................
	defb 010h,010h,000h,000h,000h,000h,010h,002h,010h,000h,000h,000h,000h,010h,000h,000h	; bcb0  ................
	defb 000h,000h,000h,000h,000h,000h,010h,000h,000h,000h,000h,010h,000h,000h,010h,000h	; bcc0  ................
	defb 000h,000h,000h,010h,000h,000h,000h,000h,000h,000h,010h,000h,010h,000h,000h,000h	; bcd0  ................
	defb 000h,000h,000h,000h,010h,000h,000h,000h,000h,010h,000h,000h,000h,000h,000h,010h	; bce0  ................
	defb 010h,000h,000h,000h,000h,000h,000h,010h,000h,000h,000h,000h,000h,000h,000h,000h	; bcf0  ................
	defb 000h,000h,010h,000h,000h,000h,010h,010h,000h,000h,010h,000h,000h,010h,000h,000h	; bd00  ................
	defb 000h,010h,000h,010h,000h,010h,000h,000h,010h,000h,000h,000h,000h,000h,000h,010h	; bd10  ................
	defb 010h,000h,000h,000h,010h,000h,010h,010h,000h,010h,010h,010h,010h,010h,000h,000h	; bd20  ................
	defb 000h,000h,000h,000h,000h,010h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bd30  ................
	defb 000h,000h,010h,000h,010h,067h,097h,000h,000h,000h,000h,010h,010h,000h,000h,000h	; bd40  .....g..........
	defb 000h,010h,010h,001h,000h,068h,098h,000h,000h,000h,010h,000h,000h,010h,000h,010h	; bd50  .....h..........
	defb 000h,000h,010h,000h,010h,000h,000h,06dh,07dh,000h,000h,0ceh,004h,000h,000h,000h	; bd60  .......m}.......
	defb 010h,000h,010h,000h,000h,000h,054h,002h,000h,07dh,000h,000h,000h,000h,000h,000h	; bd70  ......T..}......
	defb 000h,000h,000h,010h,000h,000h,055h,001h,008h,065h,010h,024h,000h,000h,000h,000h	; bd80  ......U..e.$....
	defb 000h,010h,000h,000h,000h,000h,000h,06eh,07eh,010h,000h,000h,000h,010h,010h,010h	; bd90  .......n~.......
	defb 000h,000h,000h,010h,000h,000h,01dh,010h,010h,000h,000h,000h,000h,010h,000h,000h	; bda0  ................
	defb 010h,010h,000h,010h,000h,01dh,002h,001h,000h,000h,051h,0beh,000h,000h,010h,000h	; bdb0  ..........Q.....
	defb 010h,010h,000h,000h,000h,000h,01dh,000h,000h,010h,0bch,014h,010h,000h,000h,000h	; bdc0  ................
	defb 000h,000h,000h,000h,000h,000h,076h,086h,000h,000h,000h,010h,000h,000h,010h,000h	; bdd0  ......v.........
	defb 000h,010h,000h,010h,000h,000h,079h,089h,010h,000h,000h,0ach,004h,000h,010h,000h	; bde0  ......y.........
	defb 010h,010h,000h,010h,000h,010h,000h,000h,000h,000h,000h,0bch,0b6h,000h,000h,000h	; bdf0  ................
	defb 000h,010h,010h,010h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; be00  ................
	defb 000h,010h,000h,000h,000h,000h,000h,000h,00ah,00bh,000h,000h,00ch,00ah,000h,000h	; be10  ................
	defb 000h,010h,000h,000h,000h,000h,000h,000h,000h,000h,00ch,00bh,000h,000h,000h,000h	; be20  ................
	defb 000h,000h,000h,000h,00bh,00eh,010h,000h,000h,000h,009h,000h,000h,000h,000h,009h	; be30  ................
	defb 000h,000h,000h,010h,000h,000h,000h,000h,009h,00eh,00bh,000h,000h,010h,000h,00ch	; be40  ................
	defb 000h,000h,010h,000h,000h,000h,000h,008h,010h,000h,000h,000h,010h,010h,000h,000h	; be50  ................
	defb 010h,010h,000h,000h,000h,008h,00ch,00eh,000h,009h,008h,000h,010h,010h,000h,000h	; be60  ................
	defb 010h,010h,000h,000h,000h,00dh,000h,001h,010h,000h,00ah,000h,000h,000h,000h,00dh	; be70  ................
	defb 000h,000h,000h,000h,000h,00ch,000h,010h,010h,000h,009h,000h,010h,000h,000h,009h	; be80  ................
	defb 000h,010h,010h,000h,000h,008h,00dh,000h,00bh,00ah,000h,000h,000h,000h,000h,000h	; be90  ................
	defb 000h,010h,010h,000h,000h,000h,00bh,00dh,008h,008h,000h,000h,00dh,00ah,000h,000h	; bea0  ................
	defb 000h,000h,000h,000h,000h,000h,001h,000h,000h,000h,000h,000h,000h,00eh,000h,000h	; beb0  ................
	defb 000h,000h,000h,000h,010h,000h,000h,000h,000h,000h,010h,010h,000h,00dh,000h,000h	; bec0  ................
	defb 000h,000h,000h,000h,000h,000h,010h,010h,000h,000h,010h,010h,00eh,00ah,000h,000h	; bed0  ................
	defb 000h,000h,000h,000h,000h,000h,010h,010h,000h,000h,000h,000h,000h,010h,000h,00ch	; bee0  ................
	defb 000h,000h,010h,010h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,00eh	; bef0  ................
	defb 000h,000h,010h,010h,000h,000h,010h,010h,000h,000h,000h,010h,000h,000h,010h,010h	; bf00  ................
	defb 000h,000h,010h,000h,000h,000h,010h,000h,000h,010h,010h,000h,000h,000h,010h,000h	; bf10  ................
	defb 000h,010h,000h,000h,000h,010h,000h,000h,000h,010h,000h,000h,000h,010h,000h,000h	; bf20  ................
	defb 010h,000h,000h,000h,010h,000h,000h,000h,010h,000h,000h,000h,010h,000h,058h,0f0h	; bf30  ..............X.
	defb 000h,000h,000h,010h,000h,000h,000h,010h,000h,000h,000h,010h,000h,000h,000h,010h	; bf40  ................
	defb 000h,000h,010h,000h,010h,000h,010h,0d8h,000h,000h,010h,000h,000h,000h,010h,000h	; bf50  ................
	defb 000h,010h,0fch,000h,000h,010h,000h,000h,000h,010h,000h,000h,000h,010h,000h,000h	; bf60  ................
	defb 031h,0a6h,000h,000h,010h,000h,000h,000h,012h,000h,000h,01ah,010h,000h,000h,000h	; bf70  1...............
	defb 000h,000h,000h,010h,010h,000h,000h,010h,000h,010h,000h,010h,000h,000h,000h,010h	; bf80  ................
	defb 000h,000h,010h,000h,000h,000h,010h,000h,000h,000h,010h,000h,000h,000h,010h,000h	; bf90  ................
	defb 000h,010h,000h,000h,000h,010h,000h,000h,000h,010h,000h,000h,000h,010h,010h,000h	; bfa0  ................
	defb 010h,000h,000h,000h,010h,000h,000h,000h,010h,000h,000h,000h,010h,000h,000h,000h	; bfb0  ................
	defb 011h,000h,000h,010h,000h,000h,000h,010h,000h,000h,000h,010h,010h,000h,000h,010h	; bfc0  ................
	defb 000h,000h,010h,000h,000h,000h,010h,000h,000h,000h,010h,000h,000h,000h,010h,000h	; bfd0  ................
	defb 010h,000h,000h,000h,010h,000h,000h,000h,010h,000h,000h,000h,010h,000h,000h,000h	; bfe0  ................
	defb 000h,010h,000h,000h,000h,010h,000h,000h,000h,010h,000h,010h,000h,010h,000h,000h	; bff0  ................
