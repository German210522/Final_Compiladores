%{
#include <stdio.h>
#include <string.h>
#include "parser.tab.h"

int num_linea = 1;
int num_columna = 1;

#define YY_USER_ACTION num_columna += yyleng;
%}

DIGITO      [0-9]
LETRA       [a-zA-Z_]
ID          {LETRA}({LETRA}|{DIGITO})*
ENTERO      {DIGITO}+
FLOTANTE    {DIGITO}+"."{DIGITO}+
CADENA      \"[^\"]*\"
ESPACIO     [ \t\r]+

%option noyywrap

%%

"int"       { return TK_INT; }
"float"     { return TK_FLOAT; }
"string"    { return TK_STRING; }
"bool"      { return TK_BOOL; }
"void"      { return TK_VOID; }
"if"        { return TK_IF; }
"else"      { return TK_ELSE; }
"while"     { return TK_WHILE; }
"for"       { return TK_FOR; }
"return"    { return TK_RETURN; }
"print"     { return TK_PRINT; }
"true"      { return TK_TRUE; }
"false"     { return TK_FALSE; }

{FLOTANTE}  { yylval.fval = atof(yytext); return LIT_FLOTANTE; }
{ENTERO}    { yylval.ival = atoi(yytext); return LIT_ENTERO; }
{CADENA}    { yylval.str = strdup(yytext); return LIT_CADENA; }
{ID}        { yylval.str = strdup(yytext); return IDENTIFICADOR; }

"=="        { return OP_IGUAL; }
"!="        { return OP_DIF; }
"<="        { return OP_MENORIG; }
">="        { return OP_MAYOIG; }
"<"         { return '<'; }
">"         { return '>'; }
"&&"        { return OP_AND; }
"||"        { return OP_OR; }
"!"         { return '!'; }
"++"        { return OP_INC; }
"--"        { return OP_DEC; }
"+"         { return '+'; }
"-"         { return '-'; }
"*"         { return '*'; }
"/"         { return '/'; }
"%"         { return '%'; }
"="         { return '='; }
"("         { return '('; }
")"         { return ')'; }
"{"         { return '{'; }
"}"         { return '}'; }
";"         { return ';'; }
","         { return ','; }

"\n"        { num_linea++; num_columna = 1; }
{ESPACIO}   { }
"//"[^\n]*  { }

.           {
                printf("[ERROR LEXICO] Linea %d: caracter ilegal '%s'\n",
                       num_linea, yytext);
            }

%%
