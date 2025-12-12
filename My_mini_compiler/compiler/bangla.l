%{
#include <string.h>
#include <stdlib.h>
#include "bangla.tab.h"
#include "symtab.h"
%}

%%

"shuru"        { return SHURU; }
"sesh"         { return SESH; }
"print"        { return PRINT; }
"jodi"         { return JODI; }
"tahole"       { return TAHOLE; }


">"            { return GT; }

[0-9]+\.[0-9]+ { yylval.fval = atof(yytext); return FLOAT; }
[0-9]+         { yylval.ival = atoi(yytext); return NUMBER; }

\"[^\"]*\"     { 
                   char temp[256];
                   strncpy(temp, yytext + 1, strlen(yytext) - 2);
                   temp[strlen(yytext) - 2] = '\0';
                   yylval.sval = strdup(temp);
                   return STRING;
               }

[a-zA-Z_][a-zA-Z0-9_]*  { yylval.sval = strdup(yytext); return ID; }

"="            { return '='; }
"+"            { return '+'; }
"-"            { return '-'; }

[ \t\n]+       ;

.              { return yytext[0]; }

%%
