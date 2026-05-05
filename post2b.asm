; ============================================================
; post2b.asm - Escritura directa en el segmento de video B800h
; Muestra las letras H, O, L, A cada una en una fila distinta
; centradas en la columna 35, con colores diferentes.
; NO usa INT 10h: escribe directamente en B800h.
;
; Compilar: nasm -f bin post2b.asm -o post2b.com
; Ejecutar:  post2b
; ============================================================

ORG 100h

; ------ Constantes de color (byte de atributo) ------
; Formato: [fondo 4 bits][texto 4 bits]
BLANCO_BRILLANTE EQU 0Fh   ; 0000 1111 -> fondo negro, texto blanco brillante
AMARILLO_NEGRO   EQU 0Eh   ; 0000 1110 -> fondo negro, texto amarillo
VERDE_NEGRO      EQU 0Ah   ; 0000 1010 -> fondo negro, texto verde claro
ROJO_NEGRO       EQU 0Ch   ; 0000 1100 -> fondo negro, texto rojo claro

; ------ Constantes de posición ------
; offset = (fila * 80 + columna) * 2
; Columna fija = 35
; Fila 10: (10*80 + 35)*2 = 1670
; Fila 11: (11*80 + 35)*2 = 1830
; Fila 12: (12*80 + 35)*2 = 1990
; Fila 13: (13*80 + 35)*2 = 2150

section .text
start:
    ; Apuntar ES al segmento de video B800h
    mov ax, 0B800h
    mov es, ax

    ; --- 'H' en fila 10, col 35 ---
    mov di, 1670
    mov byte [es:di],   'H'             ; byte de carácter ASCII
    mov byte [es:di+1], BLANCO_BRILLANTE ; byte de atributo

    ; --- 'O' en fila 11, col 35 ---
    mov di, 1830
    mov byte [es:di],   'O'
    mov byte [es:di+1], AMARILLO_NEGRO

    ; --- 'L' en fila 12, col 35 ---
    mov di, 1990
    mov byte [es:di],   'L'
    mov byte [es:di+1], VERDE_NEGRO

    ; --- 'A' en fila 13, col 35 ---
    mov di, 2150
    mov byte [es:di],   'A'
    mov byte [es:di+1], ROJO_NEGRO

    ; Esperar cualquier tecla antes de salir
    mov ah, 07h
    int 21h

    mov ah, 4Ch
    xor al, al
    int 21h
