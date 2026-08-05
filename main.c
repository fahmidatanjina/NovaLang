#include <stdio.h>

extern FILE *yyin;
int yyparse(void);

int main(int argc, char **argv) {
    if (argc > 1) {
        FILE *file = fopen(argv[1], "r");
        if (!file) {
            perror("Could not open file");
            return 1;
        }
        yyin = file;
    } else {
        printf("Usage: ./nova <filename.nova>\n");
        return 1;
    }
    
    printf("--- NovaLang Engine Starting ---\n");
    yyparse();
    printf("--- Execution Finished ---\n");
    return 0;
}