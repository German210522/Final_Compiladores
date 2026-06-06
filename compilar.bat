@echo off
REM ============================================
REM  compilar.bat - Script de compilacion
REM  Verificador de Codigo - Compiladores UMG
REM
REM  PORTÁTIL: funciona en cualquier PC que
REM  tenga GCC instalado (Dev-Cpp, TDM-GCC,
REM  MinGW, etc.)
REM ============================================

REM Ruta relativa a las herramientas (incluidas en el proyecto)
SET TOOLS=%~dp0tools
SET WIN_FLEX=%TOOLS%\win_flex.exe
SET WIN_BISON=%TOOLS%\win_bison.exe

REM Verificar que las herramientas existen
IF NOT EXIST "%WIN_FLEX%" (
    echo ERROR: No se encontro win_flex.exe en la carpeta tools\
    echo Asegurese de que la carpeta tools\ este junto a este .bat
    pause
    exit /b 1
)

REM Verificar que GCC esta disponible
WHERE gcc >nul 2>&1
IF %ERRORLEVEL% NEQ 0 (
    echo ERROR: GCC no encontrado en el PATH.
    echo Instale Dev-Cpp, TDM-GCC o MinGW y asegurese
    echo de que gcc.exe este en las variables de entorno.
    pause
    exit /b 1
)

echo.
echo ====================================
echo  COMPILANDO VERIFICADOR DE CODIGO
echo ====================================
echo.

REM Paso 1: Bison genera el parser
echo [1/3] Ejecutando Bison...
"%WIN_BISON%" -d parser.y -o parser.tab.c
if %ERRORLEVEL% NEQ 0 (
    echo ERROR en Bison
    pause
    exit /b 1
)
echo       OK

REM Paso 2: Flex genera el lexer
echo [2/3] Ejecutando Flex...
"%WIN_FLEX%" --nounistd --outfile=lex.yy.c lexer.l
if %ERRORLEVEL% NEQ 0 (
    echo ERROR en Flex
    pause
    exit /b 1
)
echo       OK

REM Paso 3: Compilar con GCC
echo [3/3] Compilando con GCC...
gcc -std=c99 -o verificador.exe parser.tab.c lex.yy.c -I. -lm
if %ERRORLEVEL% NEQ 0 (
    echo ERROR en GCC
    pause
    exit /b 1
)
echo       OK

echo.
echo Compilacion exitosa!
echo.
echo Uso:
echo   verificador.exe              (modo interactivo)
echo   verificador.exe archivo.txt  (analizar archivo)
echo.
pause
