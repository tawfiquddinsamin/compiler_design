%{
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <malloc.h>
#include "symtab.h"

extern int yylex();
extern FILE *yyin;

void yyerror(const char *s) {
    printf("Parse error: %s\n", s);
}
%}

%union {
    int ival;
    float fval;
    char *sval;
    void *pval;
}

%token SHURU SESH PRINT
%token <ival> NUMBER
%token <fval> FLOAT
%token <sval> ID STRING
%token JODI TAHOLE
%token GT   /* '>' */

%type <pval> expr
%type <ival> condition

%%

program:
      SHURU stmt_list SESH
    ;

stmt_list:
      stmt
    | stmt_list stmt
    ;

stmt:
      PRINT expr               { 
                                   SymValue *v = (SymValue *)$2;
                                   if (v->type == TYPE_INT)
                                        printf("%d\n", v->value.ival);
                                   else if (v->type == TYPE_FLOAT)
                                        printf("%f\n", v->value.fval);
                                   else if (v->type == TYPE_STRING)
                                        printf("%s\n", v->value.sval);
                                   symval_free(v);
                               }
    | ID '=' expr              { 
                                   SymValue *v = (SymValue *)$3;
                                   SymValue val = *v;
                                   symtab_insert($1, val);
                                   symval_free(v);
                               }
    | JODI condition TAHOLE stmt_list SESH
                                { if ($2) { /* execute inner */ } }
    ;

condition:
      expr GT expr             { 
                                   SymValue *v1 = (SymValue *)$1;
                                   SymValue *v3 = (SymValue *)$3;
                                   float f1 = (v1->type == TYPE_FLOAT) ? v1->value.fval : v1->value.ival;
                                   float f3 = (v3->type == TYPE_FLOAT) ? v3->value.fval : v3->value.ival;
                                   $$ = (f1 > f3);
                                   symval_free(v1);
                                   symval_free(v3);
                               }
    ;

expr:
      expr '+' expr            { 
                                   SymValue *v1 = (SymValue *)$1;
                                   SymValue *v3 = (SymValue *)$3;
                                   SymValue *result = NULL;
                                   
                                   if (v1->type == TYPE_INT && v3->type == TYPE_INT) {
                                        result = symval_create_int(v1->value.ival + v3->value.ival);
                                   } else if (v1->type == TYPE_FLOAT || v3->type == TYPE_FLOAT) {
                                        float f1 = (v1->type == TYPE_FLOAT) ? v1->value.fval : v1->value.ival;
                                        float f3 = (v3->type == TYPE_FLOAT) ? v3->value.fval : v3->value.ival;
                                        result = symval_create_float(f1 + f3);
                                   } else if (v1->type == TYPE_STRING || v3->type == TYPE_STRING) {
                                        char *s1 = (v1->type == TYPE_STRING) ? v1->value.sval : "";
                                        char *s3 = (v3->type == TYPE_STRING) ? v3->value.sval : "";
                                        char *temp = malloc(strlen(s1) + strlen(s3) + 1);
                                        strcpy(temp, s1);
                                        strcat(temp, s3);
                                        result = symval_create_string(temp);
                                        free(temp);
                                   }
                                   symval_free(v1);
                                   symval_free(v3);
                                   $$ = (void *)result;
                               }
    | expr '-' expr            { 
                                   SymValue *v1 = (SymValue *)$1;
                                   SymValue *v3 = (SymValue *)$3;
                                   SymValue *result = NULL;
                                   
                                   if (v1->type == TYPE_INT && v3->type == TYPE_INT) {
                                        result = symval_create_int(v1->value.ival - v3->value.ival);
                                   } else {
                                        float f1 = (v1->type == TYPE_FLOAT) ? v1->value.fval : v1->value.ival;
                                        float f3 = (v3->type == TYPE_FLOAT) ? v3->value.fval : v3->value.ival;
                                        result = symval_create_float(f1 - f3);
                                   }
                                   symval_free(v1);
                                   symval_free(v3);
                                   $$ = (void *)result;
                               }
    | NUMBER                   { $$ = (void *)symval_create_int($1); }
    | FLOAT                    { $$ = (void *)symval_create_float($1); }
    | STRING                   { $$ = (void *)symval_create_string($1); }
    | ID                       {
                                   SymValue val;
                                   if (symtab_lookup($1, &val)) {
                                        SymValue *v = malloc(sizeof(SymValue));
                                        *v = val;
                                        $$ = (void *)v;
                                   } else {
                                        printf("Error: undefined variable %s\n", $1);
                                        $$ = (void *)symval_create_int(0);
                                   }
                               }
    | '(' expr ')'             { $$ = $2; }
    ;

%%

