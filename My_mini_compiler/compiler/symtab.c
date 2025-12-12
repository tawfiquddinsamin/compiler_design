#include <string.h>
#include <stdio.h>
#include <stdlib.h>
#include "symtab.h"

typedef struct {
    char name[100];
    SymValue val;
} Entry;

static Entry table[100];
static int count = 0;

void symtab_init() {
    count = 0;
}

void symtab_insert(char *name, SymValue val) {
    for (int i = 0; i < count; i++) {
        if (strcmp(table[i].name, name) == 0) {
            /* Free old string if it exists */
            if (table[i].val.type == TYPE_STRING && table[i].val.value.sval) {
                free(table[i].val.value.sval);
            }
            /* Copy the new value, deep-copying strings */
            table[i].val = val;
            if (val.type == TYPE_STRING && val.value.sval) {
                table[i].val.value.sval = strdup(val.value.sval);
            }
            return;
        }
    }
    strcpy(table[count].name, name);
    table[count].val = val;
    /* Deep copy strings */
    if (val.type == TYPE_STRING && val.value.sval) {
        table[count].val.value.sval = strdup(val.value.sval);
    }
    count++;
}

int symtab_lookup(char *name, SymValue *out) {
    for (int i = 0; i < count; i++) {
        if (strcmp(table[i].name, name) == 0) {
            *out = table[i].val;
            return 1;
        }
    }
    return 0;
}

SymValue* symval_create_int(int val) {
    SymValue *v = malloc(sizeof(SymValue));
    v->type = TYPE_INT;
    v->value.ival = val;
    return v;
}

SymValue* symval_create_float(float val) {
    SymValue *v = malloc(sizeof(SymValue));
    v->type = TYPE_FLOAT;
    v->value.fval = val;
    return v;
}

SymValue* symval_create_string(char *val) {
    SymValue *v = malloc(sizeof(SymValue));
    v->type = TYPE_STRING;
    v->value.sval = strdup(val);
    return v;
}

void symval_free(SymValue* val) {
    if (val) {
        if (val->type == TYPE_STRING && val->value.sval) {
            free(val->value.sval);
        }
        free(val);
    }
}

