; ============================================================
; post2c.asm - Limpiar pantalla con REP STOSW en B800h
; Rellena las 2000 celdas (80x25) con fondo azul oscuro y
; luego imprime "HOLA DESDE B800h" en blanco brillante
; centrado en la fila 12 (columna 30).
;
; Compilar: nasm -f bin post2c.asm -o post2c.com
; Ejecutar:  post2c
; ============================================================

ORG 100h

; ------ Constantes ------
VIDEO_SEG   EQU 0B800h      ; Segmento de video modo texto
TOTAL_CELDAS EQU 2000       ; 80 columnas x 25 filas

; Byte de atributo del fondo: 17h = 0001 0111b
;   fondo  = 0001 → azul oscuro (color 1)
;   texto  = 0111 → gris claro / blanco (color 7)
ATTR_FONDO  EQU 17h

; Atributo del mensaje: 0Fh = blanco brillante sobre negro
ATTR_MSG    EQU 0Fh

; Offset del centro: fila 12, col 30 → (12*80 + 30)*2 = 1980
OFFSET_MSG  EQU 1980

section .text
start:
    ; ----- Paso 1: rellenar toda la pantalla con fondo azul -----
    mov ax, VIDEO_SEG
    mov es, ax

    ; AX = palabra a almacenar con STOSW
    ;   AH = atributo (color)
    ;   AL = carácter ASCII (20h = espacio)
    mov ax, (ATTR_FONDO << 8) | 20h    ; 1720h

    xor di, di              ; DI = 0 (inicio del buffer de video)
    mov cx, TOTAL_CELDAS    ; repetir 2000 veces
    cld                     ; dirección hacia adelante (DF = 0)
    rep stosw               ; ES:DI ← AX, DI += 2, CX--

    ; ----- Paso 2: escribir mensaje en el centro -----
    ; DI ya apunta al final; lo reposicionamos
    mov di, OFFSET_MSG
    mov si, titulo          ; DS:SI → cadena terminada en 0

.bucle:
    lodsb                   ; AL = [DS:SI],  SI++
    or  al, al              ; ¿fin de cadena (0)?
    jz  .fin

    mov ah, ATTR_MSG        ; atributo: blanco brillante
    stosw                   ; ES:DI ← AX (AL=char, AH=attr),  DI += 2
    jmp .bucle

.fin:
    ; Esperar tecla antes de salir
    mov ah, 07h
    int 21h

    mov ah, 4Ch
    xor al, al
    int 21h

; ------ Datos ------
titulo db "HOLA DESDE B800h", 0
