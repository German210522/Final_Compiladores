# Verificador de Líneas de Código — Flex + Bison

**Examen Final — Compiladores — UMG 2026**

Verificador de sintaxis de código basado en **Flex** (análisis léxico) y **Bison** (análisis sintáctico + semántico).

---

## ¿Qué hace?

Analiza líneas de código y detecta:

- **Errores léxicos** — caracteres ilegales (`@`, `#`), números malformados
- **Errores sintácticos** — falta de `;`, paréntesis sin cerrar, expresiones incompletas
- **Errores semánticos** — variables no declaradas, tipos incompatibles, redeclaración de variables
- **Advertencias** — división por cero

También muestra la **tabla de símbolos** al terminar.

---

## Requisitos

- **GCC** instalado y en el PATH (Dev-Cpp, TDM-GCC o MinGW)
- Las herramientas Flex y Bison ya están incluidas en la carpeta `tools/`

---

## Compilar

Doble clic en `compilar.bat`  
*(o ejecutar desde cmd en la carpeta del proyecto)*

---

## Ejecutar

```
verificador.exe                   <- modo interactivo
verificador.exe test_cases.txt    <- analizar un archivo
```

---

## Estructura del proyecto

```
ExamenFinal/
├── lexer.l          <- Analizador léxico (Flex)
├── parser.y         <- Analizador sintáctico y semántico (Bison)
├── compilar.bat     <- Script de compilación
├── test_cases.txt   <- Casos de prueba
└── tools/
    ├── win_flex.exe
    └── win_bison.exe
```

---

## Ejemplo de salida

```
====================================
  VERIFICADOR DE LINEAS DE CODIGO
  Flex + Bison  |  Compiladores
  UMG 2026
====================================

Analizando archivo: test_cases.txt

[ERROR LEXICO]    Linea 33: caracter ilegal '@'
[ERROR SEMANTICO] Linea 36: variable 'noExiste' no fue declarada
[ERROR SEMANTICO] Linea 39: tipo incompatible, no se puede asignar cadena a variable numerica
[ERROR SEMANTICO] Linea 42: variable 'edad' ya fue declarada
[ERROR SINTACTICO] Linea 48: syntax error
[ADVERTENCIA]     Linea 51: posible division por cero

=== Analisis completado ===
Resultado: SE ENCONTRARON 5 ERROR(ES)

--- TABLA DE SIMBOLOS ---
NOMBRE               TIPO
edad                 int
precio               float
nombre               string
resultado            int
```
