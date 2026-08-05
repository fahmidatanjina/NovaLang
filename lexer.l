%{
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "parser.tab.h"
%}

%%

[ \t\n]+          ; // Ignore whitespace
"print"           { return PRINT; }
"let"             { return LET; }
"if"              { return IF; }
"else"            { return ELSE; }
"while"           { return WHILE; }
"for"             { return FOR; }
"int"             { return INT; }
"float"           { return FLOAT; }
"string"          { return STRING_TYPE; }
"void"            { return VOID; }
"return"          { return RETURN; }

"=="              { return EQ_OP; }
"!="              { return NE_OP; }
"<="              { return LE_OP; }
">="              { return GE_OP; }
"&&"              { return AND_OP; }
"||"              { return OR_OP; }

[a-zA-Z_][a-zA-Z0-9_]* { 
    yylval.sval = strdup(yytext); 
    return IDENTIFIER; 
}

[0-9]+ { 
    yylval.ival = atoi(yytext); 
    return NUMBER; 
}

\"[^\"]*\" {
    yytext[yyleng - 1] = '\0';
    yylval.sval = strdup(yytext + 1);
    return STRING;
}

[-+*/()=;<>{},] { return yytext[0]; }

. { printf("Unknown character: %s\n", yytext); }

%%

int yywrap(void) {
    return 1;
}