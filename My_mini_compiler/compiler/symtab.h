#ifndef SYMTAB_H
#define SYMTAB_H

typedef enum { TYPE_INT, TYPE_FLOAT, TYPE_STRING } DataType;

typedef struct {
    DataType type;
    union {
        int ival;
        float fval;
        char *sval;
    } value;
} SymValue;

void symtab_init();
void symtab_insert(char *name, SymValue val);
int symtab_lookup(char *name, SymValue *out);

SymValue* symval_create_int(int val);
SymValue* symval_create_float(float val);
SymValue* symval_create_string(char *val);
void symval_free(SymValue* val);

#endif

