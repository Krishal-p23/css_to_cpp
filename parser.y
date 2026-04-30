%{
/*
 * parser.y — Bison Grammar for CSS → C++ Compiler
 *
 * Grammar:
 *   stylesheet  : rule*
 *   rule        : selector_list '{' declaration_list '}'
 *   selector_list : selector (',' selector)*
 *   declaration : PROPERTY ':' value ';'
 *   value       : one or more value tokens
 */

#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <string>
#include <vector>

#include "symbol_table.h"

/* ── Forward declarations ──────────────────────────────────────── */
extern int  yylex();
extern int  yylineno;
extern FILE *yyin;

void yyerror(const char *msg);

/* ── Global symbol table (filled during parsing) ──────────────── */
SymbolTable gSymbolTable;

/* ── Temporaries used while parsing a single rule ─────────────── */
static std::vector<std::pair<std::string,SelectorType>> gCurrentSelectors;
static std::vector<CSSProperty>                          gCurrentProps;
static std::string                                       gCurrentValue;

/* helper: flush selectors × props into the symbol table */
static void commitRule() {
    for (const auto &sel : gCurrentSelectors) {
        CSSRule rule;
        rule.selector = sel.first;
        rule.type     = sel.second;
        rule.props    = gCurrentProps;
        gSymbolTable.insert(rule);
    }
    gCurrentSelectors.clear();
    gCurrentProps.clear();
    gCurrentValue.clear();
}
%}

/* ── Token semantic types ──────────────────────────────────────── */
%union {
    char *str;
}

/* ── Terminal tokens (declared with their semantic type) ────────── */
%token <str> CLASS_SEL ID_SEL IDENT_TOK
%token <str> PROPERTY
%token <str> VALUE_PX VALUE_PCT VALUE_EM VALUE_REM VALUE_VH VALUE_VW
%token <str> NUMBER HEX_COLOR QUOTED_STR
%token LBRACE RBRACE COLON SEMI COMMA

/* ── Destructor: free heap strings when tokens are discarded ────── */
%destructor { free($$); } <str>

%%

/* ═══════════════════════════════════════════════════════════════ */
/*  Top-level: zero or more CSS rules                              */
/* ═══════════════════════════════════════════════════════════════ */

stylesheet
    : /* empty */
    | stylesheet rule
    ;

/* ── One CSS rule block ─────────────────────────────────────────── */
rule
    : selector_list LBRACE declaration_list RBRACE
        { commitRule(); }
    | selector_list LBRACE RBRACE
        {
            /* empty block — commitRule will create empty props list;
               optimizer will remove it */
            commitRule();
        }
    | error RBRACE
        {
            /* error recovery: skip to next '}' and continue */
            yyerror("Skipping malformed rule block");
            gCurrentSelectors.clear();
            gCurrentProps.clear();
            yyerrok;
        }
    ;

/* ── Selector list: one or more selectors separated by commas ──── */
selector_list
    : selector
    | selector_list COMMA selector
    ;

selector
    : CLASS_SEL
        {
            gCurrentSelectors.push_back({$1, SelectorType::CLASS});
            free($1);
        }
    | ID_SEL
        {
            gCurrentSelectors.push_back({$1, SelectorType::ID});
            free($1);
        }
    | IDENT_TOK
        {
            gCurrentSelectors.push_back({$1, SelectorType::ELEMENT});
            free($1);
        }
    ;

/* ── Zero or more declarations inside a block ──────────────────── */
declaration_list
    : /* empty */
    | declaration_list declaration
    ;

/* ── One property: value pair ───────────────────────────────────── */
declaration
    : PROPERTY COLON value_seq SEMI
        {
            CSSProperty p;
            p.name  = $1;
            p.value = gCurrentValue;
            gCurrentProps.push_back(p);
            gCurrentValue.clear();
            free($1);
        }
    | PROPERTY COLON value_seq
        {
            /* missing semicolon — warn but continue */
            fprintf(stderr,
                "[Syntax Warning] Line %d: Missing ';' after value of '%s'\n",
                yylineno, $1);
            CSSProperty p;
            p.name  = $1;
            p.value = gCurrentValue;
            gCurrentProps.push_back(p);
            gCurrentValue.clear();
            free($1);
        }
    | error SEMI
        {
            fprintf(stderr,
                "[Syntax Warning] Line %d: Skipping malformed declaration\n",
                yylineno);
            gCurrentValue.clear();
            yyerrok;
        }
    ;

/* ── A value may be a sequence of tokens (e.g. "1px solid red") ── */
value_seq
    : value_token
    | value_seq value_token
    ;

value_token
    : VALUE_PX    { if (!gCurrentValue.empty()) gCurrentValue += " "; gCurrentValue += $1; free($1); }
    | VALUE_PCT   { if (!gCurrentValue.empty()) gCurrentValue += " "; gCurrentValue += $1; free($1); }
    | VALUE_EM    { if (!gCurrentValue.empty()) gCurrentValue += " "; gCurrentValue += $1; free($1); }
    | VALUE_REM   { if (!gCurrentValue.empty()) gCurrentValue += " "; gCurrentValue += $1; free($1); }
    | VALUE_VH    { if (!gCurrentValue.empty()) gCurrentValue += " "; gCurrentValue += $1; free($1); }
    | VALUE_VW    { if (!gCurrentValue.empty()) gCurrentValue += " "; gCurrentValue += $1; free($1); }
    | NUMBER      { if (!gCurrentValue.empty()) gCurrentValue += " "; gCurrentValue += $1; free($1); }
    | HEX_COLOR   { if (!gCurrentValue.empty()) gCurrentValue += " "; gCurrentValue += $1; free($1); }
    | QUOTED_STR  { if (!gCurrentValue.empty()) gCurrentValue += " "; gCurrentValue += $1; free($1); }
    | IDENT_TOK   { if (!gCurrentValue.empty()) gCurrentValue += " "; gCurrentValue += $1; free($1); }
    ;

%%

/* ── yyerror ────────────────────────────────────────────────────── */
void yyerror(const char *msg) {
    fprintf(stderr, "[Syntax Error] Line %d: %s\n", yylineno, msg);
}
