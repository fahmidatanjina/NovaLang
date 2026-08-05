
%{
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

void yyerror(const char *s);
int yylex(void);

#define MAX_SYMBOLS 100

struct Symbol {
    char *name;
    int value;
};

struct Symbol symbol_table[MAX_SYMBOLS];
int symbol_count = 0;

void set_variable(char *name, int value) {
    for (int i = 0; i < symbol_count; i++) {
        if (strcmp(symbol_table[i].name, name) == 0) {
            symbol_table[i].value = value;
            free(name);
            return;
        }
    }
    if (symbol_count < MAX_SYMBOLS) {
        symbol_table[symbol_count].name = name;
        symbol_table[symbol_count].value = value;
        symbol_count++;
    }
}

int get_variable(char *name) {
    for (int i = 0; i < symbol_count; i++) {
        if (strcmp(symbol_table[i].name, name) == 0) {
            int val = symbol_table[i].value;
            free(name);
            return val;
        }
    }
    fprintf(stderr, "Error: Undefined variable '%s'\n", name);
    free(name);
    return 0;
}
%}

%union {
    int ival;
    char *sval;
}

%token <sval> IDENTIFIER STRING
%token <ival> NUMBER
%token PRINT LET IF ELSE WHILE FOR INT FLOAT STRING_TYPE VOID RETURN
%token EQ_OP NE_OP LE_OP GE_OP AND_OP OR_OP

%type <ival> expr

%precedence UMINUS

%%

program:
    statement_list
    ;

statement_list:
    statement_list statement
    | statement
    ;

statement:
    PRINT '(' expr ')' ';' { printf("%d\n", $3); }
    | PRINT '(' STRING ')' ';' { printf("%s\n", $3); free($3); }
    | LET IDENTIFIER '=' expr ';' { set_variable($2, $4); printf("Variable %s assigned\n", $2); }
    | IDENTIFIER '=' expr ';' { set_variable($1, $3); printf("Variable %s updated\n", $1); }
    | ';'
    ;

expr:
    NUMBER { $$ = $1; }
    | IDENTIFIER { $$ = get_variable($1); }
    | expr '+' expr { $$ = $1 + $3; }
    | expr '-' expr { $$ = $1 - $3; }
    | expr '*' expr { $$ = $1 * $3; }
    | expr '/' expr { $$ = $1 / $3; }
    | '(' expr ')' { $$ = $2; }
    | '-' expr %prec UMINUS { $$ = -$2; }
    ;

%%

void yyerror(const char *s) {
    fprintf(stderr, "Error: %s\n", s);
}

int main(int argc, char **argv) {
    if (argc > 1) {
        FILE *file = fopen(argv[1], "r");
        if (!file) {
            perror(argv[1]);
            return 1;
        }
        extern FILE *yyin;
        yyin = file;
    }
    yyparse();
    return 0;
}
