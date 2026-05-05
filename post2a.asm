; ============================================================
; post2a.asm - Lectura de teclado con INT 16h
; Muestra el scan code y ASCII de cada tecla pulsada.
; Termina al presionar Escape (scan code 01h).
;
; Compilar: nasm -f bin post2a.asm -o post2a.com
; Ejecutar:  post2a
; ============================================================

ORG 100h

; ------ Constantes ------
ESC_SCAN    EQU 01h         ; Scan code de Escape

section .data
    prompt  db "Pulse una tecla (ESC para salir): $"
    msgScan db " Scan: $"
    msgAscii db " ASCII: $"
    crlf    db 0Dh, 0Ah, "$"

section .text
start:
    ; Mostrar prompt inicial
    mov ah, 09h
    mov dx, prompt
    int 21h

.leer:
    ; INT 16h / AH=00h: esperar y leer tecla
    ; Retorna: AH = scan code, AL = ASCII (0 si tecla extendida)
    mov ah, 00h
    int 16h

    mov bl, ah              ; BL = scan code
    mov bh, al              ; BH = codigo ASCII

    ; ¿Presionó Escape?
    cmp bl, ESC_SCAN
    je  .fin

    ; --- Mostrar etiqueta "Scan: " ---
    mov ah, 09h
    mov dx, msgScan
    int 21h

    ; Imprimir scan code como 2 dígitos hexadecimales
    mov al, bl
    call impHex

    ; --- Mostrar etiqueta " ASCII: " ---
    mov ah, 09h
    mov dx, msgAscii
    int 21h

    ; Imprimir ASCII como 2 dígitos hexadecimales
    mov al, bh
    call impHex

    ; Nueva línea
    mov ah, 09h
    mov dx, crlf
    int 21h

    jmp .leer

.fin:
    mov ah, 4Ch
    xor al, al
    int 21h

; ============================================================
; Subrutina impHex
; Entrada: AL = byte a imprimir en hexadecimal (2 dígitos)
; Destruye: AX, DX
; ============================================================
impHex:
    push ax
    ; --- Nibble alto ---
    shr al, 4               ; AL = nibble alto
    call nibbleToChar
    mov dl, al
    mov ah, 02h             ; INT 21h / AH=02h: imprimir DL
    int 21h

    ; --- Nibble bajo ---
    pop ax
    and al, 0Fh             ; AL = nibble bajo
    call nibbleToChar
    mov dl, al
    mov ah, 02h
    int 21h
    ret

; ============================================================
; Subrutina nibbleToChar
; Entrada: AL = valor 0-15
; Salida:  AL = carácter ASCII ('0'-'9' o 'A'-'F')
; ============================================================
nibbleToChar:
    cmp al, 9
    jle .digit
    add al, 37h             ; 'A' - 10 = 55 = 37h  →  A-F
    ret
.digit:
    add al, 30h             ; '0' = 48 = 30h  →  0-9
    ret
