%{
#include "parser.tab.h"
#include <string.h>

int num_ligne = 1;
%}

%%

"begin"     { return BEGIN_TK; }
"end"       { return END_TK;   }
"int"       { return INT_TK;   }
"write"     { return WRITE;    }
"read"      { return READ;     }
"while"     { return WHILE;    }
"do"        { return DO;       }
"od"        { return OD;       }

":="        { return ASSIGN;   }
"==="       { return EQQ;      }
">="        { return GE;       }
"<="        { return LE;       }
"!="        { return NE;       }
"=="        { return EQ;       }
">"         { return GT;       }
"<"         { return LT;       }

[0-9]+      { yylval.num = atoi(yytext); return NUM; }

[a-zA-Z][a-zA-Z0-9]* { yylval.id = strdup(yytext); return ID; }

\n          { num_ligne++; }
[ \t]       { /* ignorer espaces */ }
.           { return yytext[0]; }

%%

int yywrap() { return 1; }