# Carvajal-post2-u7

**Arquitectura de Computadores – Unidad 7: Manejo de Pantalla y Teclado**  
**Post-Contenido 2**  
**Estudiante:** Duvan Carvajal  
**GitHub:** [JDuvanC10](https://github.com/JDuvanC10)  
**Universidad Francisco de Paula Santander – 2026**

---

## Objetivo

Implementar programas en ensamblador x86 que:
- Leen el teclado mediante **INT 16h**, distinguiendo *scan codes* y caracteres ASCII.
- Escriben directamente en el **segmento de video B800h** para controlar texto y color en pantalla, sin usar INT 10h.
- Se compilan con **NASM** y ejecutan en **DOSBox**.

---

## Requisitos

| Software | Versión mínima |
|---|---|
| DOSBox | 0.74 |
| NASM | cualquier versión disponible en DOSBox |

---

## Estructura del repositorio

```
Carvajal-post2-u7/
├── post2a.asm      # Checkpoint 1: lectura de teclado con INT 16h
├── post2b.asm      # Checkpoint 2: escritura directa en B800h
├── post2c.asm      # Checkpoint 3: REP STOSW para limpiar pantalla
├── post2d.asm      # Checkpoint 4: mini editor INT 16h + B800h
├── capturas/       # Capturas de pantalla de la ejecución en DOSBox
└── README.md
```

---

## Conceptos clave

### Segmento de video B800h

En modo texto 80×25, el adaptador VGA mapea el buffer visible en `B800h:0000`.  
Cada celda ocupa **2 bytes consecutivos**:

| Byte | Contenido |
|---|---|
| `[offset]` | Código ASCII del carácter |
| `[offset + 1]` | Byte de atributo (color) |

**Fórmula de offset:**
```
offset = (fila × 80 + columna) × 2
```

**Byte de atributo:**
```
Bits 7-4: color de fondo  (4 bits)
Bits 3-0: color de texto  (4 bits)
```

Colores usados en este laboratorio:

| Valor | Descripción |
|---|---|
| `0Fh` | Blanco brillante sobre negro |
| `0Eh` | Amarillo sobre negro |
| `0Ah` | Verde claro sobre negro |
| `0Ch` | Rojo claro sobre negro |
| `17h` | Texto blanco sobre fondo azul |
| `70h` | Negro sobre gris (cursor visual) |

### INT 16h – Servicios de teclado BIOS

| AH | Función | Retorno |
|---|---|---|
| `00h` | Leer tecla (bloquea hasta pulsar) | `AH` = scan code, `AL` = ASCII |
| `01h` | Verificar si hay tecla disponible | `ZF=1` si no hay |
| `02h` | Leer flags del teclado | `AL` = estado Shift/Ctrl/Alt/CapsLock |

Cuando `AL = 0`, la tecla es **extendida** (F1–F12, cursores, etc.) y `AH` contiene el scan code.

**Scan codes de teclas comunes:**

| Tecla | Scan code | Tecla | Scan code |
|---|---|---|---|
| Esc | `01h` | Enter | `1Ch` |
| F1 | `3Bh` | F10 | `44h` |
| Flecha ↑ | `48h` | Flecha ↓ | `50h` |
| Flecha ← | `4Bh` | Flecha → | `4Dh` |
| Insert | `52h` | Delete | `53h` |
| Home | `47h` | Backspace | `0Eh` |

---

## Compilación y ejecución

Dentro de DOSBox (con NASM disponible en el PATH):

```dos
nasm -f bin post2a.asm -o post2a.com
nasm -f bin post2b.asm -o post2b.com
nasm -f bin post2c.asm -o post2c.com
nasm -f bin post2d.asm -o post2d.com
```

Ejecutar cada programa:

```dos
post2a
post2b
post2c
post2d
```

---

## Descripción de cada programa

### post2a – Lectura de teclado con INT 16h

**Archivo:** `post2a.asm`

Lee teclas en bucle y muestra el scan code y el código ASCII en hexadecimal.  
Al presionar **Escape** (scan code `01h`) el programa termina.  
Las teclas especiales (cursores, F1–F12) muestran `ASCII = 00`.

**Checkpoint:** el programa muestra correctamente `Scan: XX  ASCII: YY` por cada tecla pulsada.

---

### post2b – Escritura directa en B800h

**Archivo:** `post2b.asm`

Apunta `ES` al segmento `B800h` y calcula manualmente el offset de cada celda para escribir las letras **H, O, L, A** en cuatro filas consecutivas (10–13), columna 35, cada una con un color diferente. No usa `INT 10h` en ningún momento.

**Checkpoint:** se ven las letras H, O, L, A centradas, cada una en su propio color.

---

### post2c – Limpieza de pantalla con REP STOSW

**Archivo:** `post2c.asm`

Usa `REP STOSW` para rellenar las 2000 celdas de la pantalla (80 × 25) con fondo azul oscuro (`17h`) en una sola instrucción repetida.  
Luego escribe el mensaje **"HOLA DESDE B800h"** en blanco brillante centrado en la fila 12.

**Checkpoint:** la pantalla completa cambia a fondo azul sin parpadeo y el mensaje aparece centrado.

---

### post2d – Mini editor: INT 16h + B800h

**Archivo:** `post2d.asm`

Integra `INT 16h` con escritura directa en `B800h` para simular un editor de una línea:
- Cada carácter tipeado aparece en la fila 12, avanzando el cursor.
- **Backspace** borra el último carácter.
- Un cursor visual (atributo invertido `70h`) indica la posición actual.
- **Enter** termina el programa.

**Checkpoint:** el texto tipeado aparece en tiempo real en la fila 12 sin pasar por `INT 10h`.

---

## Capturas de pantalla

Las capturas de cada checkpoint se encuentran en la carpeta `capturas/`.

---

## Autoevaluación frente a la rúbrica

| Criterio | Nivel esperado | Evidencia |
|---|---|---|
| Implementación (40%) | Excelente | Todos los archivos acceden a `B800h` con `ES:DI`, calculan offsets correctamente y usan `INT 16h` |
| Funcionalidad (25%) | Excelente | Caracteres en posición exacta con atributo correcto; distinción de teclas extendidas en post2a y post2d |
| Documentación (20%) | Excelente | Cada bloque de código tiene comentarios explicando fórmulas y atributos; README detallado |
| Estilo y convenciones (15%) | Excelente | Constantes con `EQU` para `B800h`, atributos y offsets; sin valores mágicos sin explicar |
