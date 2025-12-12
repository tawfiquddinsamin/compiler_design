#include <stdio.h>
#include "symtab.h"

extern int yyparse();
extern FILE *yyin;

int yywrap(void) { return 1; }

int main(int argc, char *argv[]) {
    symtab_init();
    if (argc > 1)
        yyin = fopen(argv[1], "r");
    yyparse();
    return 0;
}
