%{
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

extern int num_ligne;
void yyerror(const char *s);
int yylex();
%}

%union {
    int num;
    char *id;
}

%token BEGIN_TK END_TK INT_TK WRITE READ WHILE DO OD
%token ASSIGN GE LE NE EQ EQQ GT LT
%token <num> NUM
%token <id>  ID

%left '-' '+'
%left '*' '/' '%'
%right '^'

%%

program:
    BEGIN_TK listinstr END_TK
    {
        printf("\n Programme syntaxiquement correct!\n");
    }
;

listinstr:
    instr listinstr
  | instr
;

instr:
    INT_TK ID
    {
        printf(" Declaration : variable '%s'\n", $2);
    }

  | ID ASSIGN expr
    {
        printf(" Affectation : %s := ...\n", $1);
    }

  | WRITE expr
    {
        printf(" Instruction : write\n");
    }

  | READ '(' ID ')'
    {
        printf(" Instruction : read(%s)\n", $3);
    }

  | WHILE '(' cond ')' DO listinstr OD
    {
        printf(" Boucle : while terminee\n");
    }
;

expr:
    expr '+' expr
  | expr '-' expr
  | expr '*' expr
  | expr '/' expr
  | expr '%' expr
  | expr '^' expr
  | ID
  | NUM
  | '(' expr ')'
;

cond:
    expr condsymb expr
;

condsymb:
    GT
  | LT
  | GE
  | LE
  | NE
  | EQ
  | EQQ
;

%%

void yyerror(const char *s) {
    fprintf(stderr, "\n Erreur syntaxique ligne %d : %s\n", num_ligne, s);
}

int main() {
    printf("=== Analyseur Syntaxique ===\n");
    printf("Entrez votre programme (Ctrl+D pour terminer):\n\n");
    yyparse();
    return 0;
}