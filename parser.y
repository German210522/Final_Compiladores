/* ================================================
   parser.y - Analizador Sintactico y Semantico
   Verificador de Lineas de Codigo
   Compiladores - UMG 2026
   ================================================ */

%{
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

extern int num_linea;
extern int yylex(void);
void yyerror(const char *msg);

/* ── Tabla de simbolos simple ── */
#define MAX_SIMBOLOS 100

typedef struct {
    char nombre[64];
    int  tipo;   /* 1=int, 2=float, 3=string, 4=bool */
} Simbolo;

Simbolo tabla[MAX_SIMBOLOS];
int num_simbolos = 0;

/* Busca un simbolo. Retorna el indice o -1 si no existe */
int buscar_simbolo(const char *nombre) {
    int i;
    for (i = 0; i < num_simbolos; i++)
        if (strcmp(tabla[i].nombre, nombre) == 0)
            return i;
    return -1;
}

/* Inserta un simbolo. Retorna 0 si ya existe (redeclaracion) */
int insertar_simbolo(const char *nombre, int tipo) {
    if (buscar_simbolo(nombre) != -1)
        return 0; /* ya existe */
    if (num_simbolos >= MAX_SIMBOLOS) {
        printf("[ERROR] Tabla de simbolos llena\n");
        return -1;
    }
    strncpy(tabla[num_simbolos].nombre, nombre, 63);
    tabla[num_simbolos].tipo = tipo;
    num_simbolos++;
    return 1;
}

/* Imprime la tabla de simbolos */
void imprimir_tabla() {
    int i;
    printf("\n--- TABLA DE SIMBOLOS ---\n");
    printf("%-20s %-10s\n", "NOMBRE", "TIPO");
    printf("%-20s %-10s\n", "------", "----");
    for (i = 0; i < num_simbolos; i++) {
        const char *tipo_str = "desconocido";
        if (tabla[i].tipo == 1) tipo_str = "int";
        else if (tabla[i].tipo == 2) tipo_str = "float";
        else if (tabla[i].tipo == 3) tipo_str = "string";
        else if (tabla[i].tipo == 4) tipo_str = "bool";
        printf("%-20s %-10s\n", tabla[i].nombre, tipo_str);
    }
    printf("-------------------------\n\n");
}

/* Contador de errores */
int errores = 0;

/* Tipo del ultimo tipo declarado */
int tipo_actual = 0;

%}

/* Valor semantico de los tokens */
%union {
    int   ival;
    float fval;
    char *str;
}

/* Tokens de tipos */
%token TK_INT TK_FLOAT TK_STRING TK_BOOL TK_VOID
/* Tokens de control */
%token TK_IF TK_ELSE TK_WHILE TK_FOR TK_RETURN TK_PRINT
/* Literales */
%token TK_TRUE TK_FALSE
%token <ival> LIT_ENTERO
%token <fval> LIT_FLOTANTE
%token <str>  LIT_CADENA IDENTIFICADOR
/* Operadores */
%token OP_IGUAL OP_DIF OP_MENORIG OP_MAYOIG
%token OP_AND OP_OR OP_INC OP_DEC

/* Tipos de retorno */
%type <ival> tipo expresion

/* Precedencia (de menor a mayor) */
%right '='
%left OP_OR
%left OP_AND
%left OP_IGUAL OP_DIF
%left '<' '>' OP_MENORIG OP_MAYOIG
%left '+' '-'
%left '*' '/' '%'
%right '!'
%left OP_INC OP_DEC

/* Resolver conflicto dangling else */
%nonassoc SIN_ELSE
%nonassoc TK_ELSE

%start programa

%%

/* ── PROGRAMA ── */
programa
    : lista_sentencias
        {
            printf("\n=== Analisis completado ===\n");
            if (errores == 0)
                printf("Resultado: CODIGO VALIDO - sin errores\n");
            else
                printf("Resultado: SE ENCONTRARON %d ERROR(ES)\n", errores);
            imprimir_tabla();
        }
    | /* vacio */
        {
            printf("Programa vacio.\n");
        }
    ;

/* ── LISTA DE SENTENCIAS ── */
lista_sentencias
    : lista_sentencias sentencia
    | sentencia
    ;

/* ── SENTENCIA ── */
sentencia
    : declaracion ';'
    | asignacion ';'
    | sentencia_if
    | sentencia_while
    | sentencia_for
    | sentencia_return ';'
    | sentencia_print ';'
    | bloque
    | incremento ';'
    | ';'
    | error ';'
        {
            /* recuperacion de errores: continua al siguiente ';' */
            yyerrok;
        }
    ;

/* ── TIPOS DE DATO ── */
tipo
    : TK_INT    { $$ = 1; tipo_actual = 1; }
    | TK_FLOAT  { $$ = 2; tipo_actual = 2; }
    | TK_STRING { $$ = 3; tipo_actual = 3; }
    | TK_BOOL   { $$ = 4; tipo_actual = 4; }
    | TK_VOID   { $$ = 0; tipo_actual = 0; }
    ;

/* ── DECLARACION ── */
declaracion
    : tipo IDENTIFICADOR
        {
            if (!insertar_simbolo($2, $1)) {
                printf("[ERROR SEMANTICO] Linea %d: variable '%s' ya fue declarada\n",
                       num_linea, $2);
                errores++;
            }
            free($2);
        }
    | tipo IDENTIFICADOR '=' expresion
        {
            /* Verificar tipo incompatible basico (cadena a int/float) */
            if (!insertar_simbolo($2, $1)) {
                printf("[ERROR SEMANTICO] Linea %d: variable '%s' ya fue declarada\n",
                       num_linea, $2);
                errores++;
            }
            free($2);
        }
    | tipo IDENTIFICADOR '=' LIT_CADENA
        {
            if ($1 == 1 || $1 == 2) {
                printf("[ERROR SEMANTICO] Linea %d: tipo incompatible, no se puede asignar cadena a variable numerica\n",
                       num_linea);
                errores++;
            }
            insertar_simbolo($2, $1);
            free($2); free($4);
        }
    ;

/* ── ASIGNACION ── */
asignacion
    : IDENTIFICADOR '=' expresion
        {
            if (buscar_simbolo($1) == -1) {
                printf("[ERROR SEMANTICO] Linea %d: variable '%s' no fue declarada\n",
                       num_linea, $1);
                errores++;
            }
            free($1);
        }
    | IDENTIFICADOR '=' LIT_CADENA
        {
            int idx = buscar_simbolo($1);
            if (idx == -1) {
                printf("[ERROR SEMANTICO] Linea %d: variable '%s' no fue declarada\n",
                       num_linea, $1);
                errores++;
            } else if (tabla[idx].tipo == 1 || tabla[idx].tipo == 2) {
                printf("[ERROR SEMANTICO] Linea %d: tipo incompatible para '%s'\n",
                       num_linea, $1);
                errores++;
            }
            free($1); free($3);
        }
    ;

/* ── INCREMENTO / DECREMENTO ── */
incremento
    : IDENTIFICADOR OP_INC
        {
            if (buscar_simbolo($1) == -1) {
                printf("[ERROR SEMANTICO] Linea %d: variable '%s' no declarada\n",
                       num_linea, $1);
                errores++;
            }
            free($1);
        }
    | IDENTIFICADOR OP_DEC
        {
            if (buscar_simbolo($1) == -1) {
                printf("[ERROR SEMANTICO] Linea %d: variable '%s' no declarada\n",
                       num_linea, $1);
                errores++;
            }
            free($1);
        }
    ;

/* ── EXPRESIONES ── */
expresion
    : expresion '+' expresion   { $$ = $1 + $3; }
    | expresion '-' expresion   { $$ = $1 - $3; }
    | expresion '*' expresion   { $$ = $1 * $3; }
    | expresion '/' expresion
        {
            if ($3 == 0)
                printf("[ADVERTENCIA] Linea %d: posible division por cero\n", num_linea);
            $$ = ($3 != 0) ? $1 / $3 : 0;
        }
    | expresion '%' expresion   { $$ = $1 % $3; }
    | expresion OP_IGUAL expresion  { $$ = ($1 == $3); }
    | expresion OP_DIF  expresion   { $$ = ($1 != $3); }
    | expresion '<' expresion       { $$ = ($1 < $3);  }
    | expresion '>' expresion       { $$ = ($1 > $3);  }
    | expresion OP_MENORIG expresion { $$ = ($1 <= $3); }
    | expresion OP_MAYOIG  expresion { $$ = ($1 >= $3); }
    | expresion OP_AND expresion    { $$ = $1 && $3; }
    | expresion OP_OR  expresion    { $$ = $1 || $3; }
    | '!' expresion                 { $$ = !$2; }
    | '-' expresion                 { $$ = -$2; }
    | '(' expresion ')'             { $$ = $2;  }
    | LIT_ENTERO                    { $$ = $1;  }
    | LIT_FLOTANTE                  { $$ = (int)$1; }
    | TK_TRUE                       { $$ = 1;   }
    | TK_FALSE                      { $$ = 0;   }
    | IDENTIFICADOR
        {
            if (buscar_simbolo($1) == -1) {
                printf("[ERROR SEMANTICO] Linea %d: variable '%s' no fue declarada\n",
                       num_linea, $1);
                errores++;
            }
            $$ = 0;
            free($1);
        }
    | IDENTIFICADOR '(' lista_args ')'  { $$ = 0; free($1); }
    | IDENTIFICADOR '(' ')'            { $$ = 0; free($1); }
    ;

/* ── LISTA DE ARGUMENTOS ── */
lista_args
    : lista_args ',' expresion
    | lista_args ',' LIT_CADENA  { free($3); }
    | expresion
    | LIT_CADENA                 { free($1); }
    ;

/* ── BLOQUE { } ── */
bloque
    : '{' lista_sentencias '}'
    | '{' '}'
    ;

/* ── IF / ELSE ── */
sentencia_if
    : TK_IF '(' expresion ')' sentencia_cuerpo %prec SIN_ELSE
    | TK_IF '(' expresion ')' sentencia_cuerpo TK_ELSE sentencia_cuerpo
    | TK_IF '(' error ')' sentencia_cuerpo
        {
            printf("[ERROR SINTACTICO] Linea %d: condicion del 'if' invalida\n",
                   num_linea);
            errores++;
            yyerrok;
        }
    ;

sentencia_cuerpo
    : bloque
    | sentencia
    ;

/* ── WHILE ── */
sentencia_while
    : TK_WHILE '(' expresion ')' sentencia_cuerpo
    | TK_WHILE '(' error ')' sentencia_cuerpo
        {
            printf("[ERROR SINTACTICO] Linea %d: condicion del 'while' invalida\n",
                   num_linea);
            errores++;
            yyerrok;
        }
    ;

/* ── FOR ── */
sentencia_for
    : TK_FOR '(' init_for ';' expresion ';' paso_for ')' sentencia_cuerpo
    | TK_FOR '(' error ')' sentencia_cuerpo
        {
            printf("[ERROR SINTACTICO] Linea %d: encabezado del 'for' invalido\n",
                   num_linea);
            errores++;
            yyerrok;
        }
    ;

init_for
    : declaracion
    | asignacion
    | /* vacio */
    ;

paso_for
    : asignacion
    | incremento
    | /* vacio */
    ;

/* ── RETURN ── */
sentencia_return
    : TK_RETURN expresion
    | TK_RETURN LIT_CADENA  { free($2); }
    | TK_RETURN
    ;

/* ── PRINT ── */
sentencia_print
    : TK_PRINT '(' expresion ')'
    | TK_PRINT '(' LIT_CADENA ')'      { free($3); }
    | TK_PRINT '(' LIT_CADENA ',' lista_args ')' { free($3); }
    | TK_PRINT '(' ')'
    ;

%%

/* ── Funcion de error de Bison ── */
void yyerror(const char *msg) {
    printf("[ERROR SINTACTICO] Linea %d: %s\n", num_linea, msg);
    errores++;
}

/* ── MAIN ── */
int main(int argc, char *argv[]) {
    extern FILE *yyin;

    printf("====================================\n");
    printf("  VERIFICADOR DE LINEAS DE CODIGO  \n");
    printf("  Flex + Bison  |  Compiladores    \n");
    printf("  UMG 2026                         \n");
    printf("====================================\n\n");

    if (argc == 2) {
        /* Modo archivo */
        yyin = fopen(argv[1], "r");
        if (!yyin) {
            printf("Error: no se puede abrir '%s'\n", argv[1]);
            return 1;
        }
        printf("Analizando archivo: %s\n\n", argv[1]);
        yyparse();
        fclose(yyin);
    } else {
        /* Modo interactivo */
        printf("Modo interactivo. Ingrese codigo (Ctrl+D para terminar):\n\n");
        yyparse();
    }

    return (errores > 0) ? 1 : 0;
}
