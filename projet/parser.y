%{
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

extern int yylex();
extern int yylineno;
extern char *yytext;

int error_count = 0;

void yyerror(const char *s);

static void report_error(const char *type, const char *detail) {
    fprintf(stderr, "[Erreur - %s] Ligne %d : %s\n", type, yylineno, detail);
    error_count++;
}
%}

%union {
    int num;
    char *id;
}

%token BEGIN_TK END_TK INT_TK WRITE READ WHILE DO OD
%token FOR TO IF THEN ELSE FI
%token EQQ GEQ LEQ NEQ GT LT EQ
%token ASSIGN
%token <num> NUM
%token <id> ID

%nonassoc THEN
%nonassoc ELSE

%%

programme:
      BEGIN_TK listinstr END_TK
        {
            if (error_count == 0)
                printf("Analyse syntaxique terminee sans erreur.\n");
            else
                printf("Analyse terminee avec %d erreur(s).\n", error_count);
        }
    | error END_TK
        { report_error("Programme", "Structure begin...end incorrecte"); yyerrok; }
    ;

listinstr:
      instr
    | instr listinstr
    | error ';'
        {
            fprintf(stderr, "[Erreur - Instruction] Ligne %d : instruction invalide, reprise apres ';'\n", yylineno);
            error_count++;
            yyerrok;
        }
    ;

instr:
      INT_TK ID ';'
    | INT_TK error ';'
        { report_error("Declaration", "identifiant attendu apres 'int'"); yyerrok; }

    | ID ASSIGN expression ';'
    | ID ASSIGN error ';'
        { report_error("Affectation", "expression invalide a droite de ':='"); yyerrok; }
    | ID error ';'
        { report_error("Affectation", "':=' attendu apres l'identifiant"); yyerrok; }

    | WRITE expression ';'
    | WRITE error ';'
        { report_error("Write", "expression invalide apres 'write'"); yyerrok; }

    | READ '(' ID ')' ';'
    | READ '(' error ')' ';'
        { report_error("Read", "identifiant attendu dans 'read(...)'"); yyerrok; }
    | READ error ';'
        { report_error("Read", "parenthese manquante apres 'read'"); yyerrok; }

    | WHILE '(' condition ')' DO listinstr OD ';'
    | WHILE '(' error ')' DO listinstr OD ';'
        { report_error("While", "condition invalide dans 'while(...)'"); yyerrok; }
    | WHILE error DO listinstr OD ';'
        { report_error("While", "parentheses manquantes autour de la condition"); yyerrok; }

    | FOR ID ASSIGN expression TO expression DO listinstr OD ';'
    | FOR ID ASSIGN error TO expression DO listinstr OD ';'
        { report_error("For", "expression de debut invalide"); yyerrok; }
    | FOR error DO listinstr OD ';'
        { report_error("For", "en-tete de boucle 'for' invalide"); yyerrok; }

    | IF condition THEN listinstr FI ';'
    | IF condition THEN listinstr ELSE listinstr FI ';'
    | IF error THEN listinstr FI ';'
        { report_error("If", "condition invalide dans 'if'"); yyerrok; }
    ;

expression:
      expression '+' term
    | expression '-' term
    | term
    ;

term:
      term '*' factor
    | term '/' factor
    | term '%' factor
    | factor
    ;

factor:
      base '^' factor
    | base
    ;

base:
      '(' expression ')'
    | '(' error ')'
        { report_error("Expression", "expression invalide entre parentheses"); yyerrok; }
    | NUM
    | ID
    ;

condition:
      expression GT  expression
    | expression LT  expression
    | expression GEQ expression
    | expression LEQ expression
    | expression NEQ expression
    | expression EQ  expression
    | expression EQQ expression
    ;

%%

void yyerror(const char *s) {
    fprintf(stderr, "[Erreur Syntaxique] Ligne %d, token '%s' : %s\n",
        yylineno, yytext, s);
    error_count++;
}

int main() {
    printf("=== Debut de l'analyse ===\n");
    yyparse();
    printf("=== Fin de l'analyse (%d erreur(s)) ===\n", error_count);
    return (error_count > 0) ? 1 : 0;
}