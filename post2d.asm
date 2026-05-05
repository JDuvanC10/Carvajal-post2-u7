; ============================================================
; post2d.asm - Mini editor: INT 16h + escritura directa B800h
; Lee teclas con INT 16h y las muestra en la fila 12 de
; pantalla escribiendo directamente en B800h.
; Backspace borra el último carácter.
; Enter termina el programa.
;
; Compilar: nasm -f bin post2d.asm -o post2d.com
; Ejecutar:  post2d
; ============================================================

ORG 100h

; ------ Constantes ------
VIDEO_SEG   EQU 0B800h
FILA_EDITOR EQU 12          ; fila fija de edición
COL_INI     EQU 0           ; columna inicial
COL_MAX     EQU 79          ; columna máxima (0-79)

ATTR_TEXTO  EQU 0Fh         ; blanco brillante sobre negro
ATTR_CURSOR EQU 70h         ; negro sobre gris (cursor visual)
ESPACIO     EQU 20h         ; ASCII espacio (para borrar)

; Offset base de la fila 12: (12 * 80) * 2 = 1920
FILA_BASE   EQU 1920

section .data
    col_actual  db COL_INI  ; columna donde está el cursor

section .text
start:
    ; Apuntar ES al segmento de video
    mov ax, VIDEO_SEG
    mov es, ax

    ; Limpiar la fila 12 completa con espacios y atributo estándar
    call limpiar_fila

    ; Dibujar cursor inicial en columna 0
    call dibujar_cursor

.leer:
    ; INT 16h / AH=00h: esperar tecla
    mov ah, 00h
    int 16h
    ; AH = scan code,  AL = ASCII

    ; ¿Enter (0Dh)?
    cmp al, 0Dh
    je  .terminar

    ; ¿Tecla extendida (AL=0)?  →  ignorar
    or  al, al
    jz  .leer

    ; ¿Backspace (08h)?
    cmp al, 08h
    je  .borrar

    ; ---- Carácter normal: escribir en pantalla ----
    ; Borrar cursor del lugar actual antes de escribir
    call borrar_cursor

    ; Calcular offset: (FILA_BASE + col_actual * 2)
    movzx bx, byte [col_actual]   ; BX = columna actual
    shl bx, 1                      ; BX = col * 2
    add bx, FILA_BASE              ; BX = offset en B800h

    ; Escribir carácter y atributo
    mov [es:bx],   al
    mov byte [es:bx+1], ATTR_TEXTO

    ; Avanzar columna (sin pasar de COL_MAX)
    mov bl, [col_actual]
    cmp bl, COL_MAX
    jge .dibujar_cur               ; si llegó al borde, no avanzar
    inc byte [col_actual]

.dibujar_cur:
    call dibujar_cursor
    jmp .leer

.borrar:
    ; Retroceder columna si no estamos al inicio
    mov bl, [col_actual]
    cmp bl, COL_INI
    je  .leer                      ; ya en col 0, nada que borrar

    call borrar_cursor
    dec byte [col_actual]

    ; Poner espacio en la posición anterior
    movzx bx, byte [col_actual]
    shl bx, 1
    add bx, FILA_BASE
    mov byte [es:bx],   ESPACIO
    mov byte [es:bx+1], ATTR_TEXTO

    call dibujar_cursor
    jmp .leer

.terminar:
    call borrar_cursor             ; quitar cursor visual al salir
    mov ah, 4Ch
    xor al, al
    int 21h

; ============================================================
; limpiar_fila: rellena la fila FILA_EDITOR con espacios
; ============================================================
limpiar_fila:
    mov di, FILA_BASE
    mov cx, 80                     ; 80 columnas
    mov ax, (ATTR_TEXTO << 8) | ESPACIO  ; AH=attr, AL=espacio
    cld
    rep stosw
    ret

; ============================================================
; dibujar_cursor: marca la columna actual con ATTR_CURSOR
; ============================================================
dibujar_cursor:
    movzx bx, byte [col_actual]
    shl bx, 1
    add bx, FILA_BASE
    mov byte [es:bx+1], ATTR_CURSOR
    ret

; ============================================================
; borrar_cursor: restaura atributo normal en columna actual
; ============================================================
borrar_cursor:
    movzx bx, byte [col_actual]
    shl bx, 1
    add bx, FILA_BASE
    mov byte [es:bx+1], ATTR_TEXTO
    ret
