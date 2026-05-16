%{
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "parser.tab.h"

extern int error_count;
int num_colonne = 1;
%}

%option yylineno
%option noyywrap

DIGIT   [0-9]
ALPHA   [a-zA-Z_]
ALNUM   [a-zA-Z0-9_]

%%

[ \t]+          { num_colonne += yyleng; }
\n              { num_colonne = 1; }
"//".*          { }

"begin"         { return BEGIN_TK; }
"end"           { return END_TK;   }
"int"           { return INT_TK;   }
"write"         { return WRITE;    }
"read"          { return READ;     }
"while"         { return WHILE;    }
"do"            { return DO;       }
"od"            { return OD;       }
"for"           { return FOR;      }
"to"            { return TO;       }
"if"            { return IF;       }
"then"          { return THEN;     }
"else"          { return ELSE;     }
"fi"            { return FI;       }

":="            { return ASSIGN; }
"==="           { return EQQ; }
">="            { return GEQ;  }
"<="            { return LEQ;  }
"!="            { return NEQ;  }
"=="            { return EQ;   }
">"             { return GT;   }
"<"             { return LT;   }

{DIGIT}+        { yylval.num = atoi(yytext); return NUM; }

{ALPHA}{ALNUM}* { yylval.id = strdup(yytext); return ID; }

[+\-*/%^()';'] { return yytext[0]; }

.               {
                    fprintf(stderr,
                        "[Erreur Lexicale] Ligne %d : caractere inconnu '%s'\n",
                        yylineno, yytext);
                    error_count++;
                }

%%