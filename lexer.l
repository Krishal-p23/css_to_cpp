%{
/*
 * lexer.l - Flex Lexical Analyzer for CSS to C++ Compiler
 */

#include "parser.tab.h"
#include <string.h>
#include <stdio.h>

static char *xdup(const char *s) {
    char *p = (char *)malloc(strlen(s) + 1);
    strcpy(p, s);
    return p;
}
%}

%option noyywrap
%option yylineno
%x VALUE_CTX

DIGIT   [0-9]
IDENT   [a-zA-Z_\-][a-zA-Z0-9_\-]*
NUM     {DIGIT}+("."{DIGIT}+)?
WS      [ \t\r]+
NL      \n

%%

{WS}                        { }
{NL}                        { }
"/*"([^*]|\*+[^*/])*\*+"/"  { }
"//"[^\n]*                  { }

"{"     { return LBRACE; }
"}"     { BEGIN(INITIAL); return RBRACE; }
":"     { BEGIN(VALUE_CTX); return COLON; }
";"     { return SEMI; }
","     { return COMMA; }

"."{IDENT}  { yylval.str = xdup(yytext+1); return CLASS_SEL; }
"#"{IDENT}  { yylval.str = xdup(yytext+1); return ID_SEL; }

"color"             { yylval.str = xdup(yytext); return PROPERTY; }
"background"        { yylval.str = xdup(yytext); return PROPERTY; }
"background-color"  { yylval.str = xdup(yytext); return PROPERTY; }
"background-image"  { yylval.str = xdup(yytext); return PROPERTY; }
"border"            { yylval.str = xdup(yytext); return PROPERTY; }
"border-color"      { yylval.str = xdup(yytext); return PROPERTY; }
"border-radius"     { yylval.str = xdup(yytext); return PROPERTY; }
"border-width"      { yylval.str = xdup(yytext); return PROPERTY; }
"border-style"      { yylval.str = xdup(yytext); return PROPERTY; }
"margin"            { yylval.str = xdup(yytext); return PROPERTY; }
"margin-top"        { yylval.str = xdup(yytext); return PROPERTY; }
"margin-bottom"     { yylval.str = xdup(yytext); return PROPERTY; }
"margin-left"       { yylval.str = xdup(yytext); return PROPERTY; }
"margin-right"      { yylval.str = xdup(yytext); return PROPERTY; }
"padding"           { yylval.str = xdup(yytext); return PROPERTY; }
"padding-top"       { yylval.str = xdup(yytext); return PROPERTY; }
"padding-bottom"    { yylval.str = xdup(yytext); return PROPERTY; }
"padding-left"      { yylval.str = xdup(yytext); return PROPERTY; }
"padding-right"     { yylval.str = xdup(yytext); return PROPERTY; }
"width"             { yylval.str = xdup(yytext); return PROPERTY; }
"height"            { yylval.str = xdup(yytext); return PROPERTY; }
"max-width"         { yylval.str = xdup(yytext); return PROPERTY; }
"min-width"         { yylval.str = xdup(yytext); return PROPERTY; }
"max-height"        { yylval.str = xdup(yytext); return PROPERTY; }
"min-height"        { yylval.str = xdup(yytext); return PROPERTY; }
"font-size"         { yylval.str = xdup(yytext); return PROPERTY; }
"font-family"       { yylval.str = xdup(yytext); return PROPERTY; }
"font-weight"       { yylval.str = xdup(yytext); return PROPERTY; }
"font-style"        { yylval.str = xdup(yytext); return PROPERTY; }
"line-height"       { yylval.str = xdup(yytext); return PROPERTY; }
"text-align"        { yylval.str = xdup(yytext); return PROPERTY; }
"text-decoration"   { yylval.str = xdup(yytext); return PROPERTY; }
"display"           { yylval.str = xdup(yytext); return PROPERTY; }
"position"          { yylval.str = xdup(yytext); return PROPERTY; }
"top"               { yylval.str = xdup(yytext); return PROPERTY; }
"bottom"            { yylval.str = xdup(yytext); return PROPERTY; }
"left"              { yylval.str = xdup(yytext); return PROPERTY; }
"right"             { yylval.str = xdup(yytext); return PROPERTY; }
"z-index"           { yylval.str = xdup(yytext); return PROPERTY; }
"opacity"           { yylval.str = xdup(yytext); return PROPERTY; }
"overflow"          { yylval.str = xdup(yytext); return PROPERTY; }
"cursor"            { yylval.str = xdup(yytext); return PROPERTY; }
"visibility"        { yylval.str = xdup(yytext); return PROPERTY; }
"flex"              { yylval.str = xdup(yytext); return PROPERTY; }
"flex-direction"    { yylval.str = xdup(yytext); return PROPERTY; }
"align-items"       { yylval.str = xdup(yytext); return PROPERTY; }
"justify-content"   { yylval.str = xdup(yytext); return PROPERTY; }
"gap"               { yylval.str = xdup(yytext); return PROPERTY; }
"grid"              { yylval.str = xdup(yytext); return PROPERTY; }
"transition"        { yylval.str = xdup(yytext); return PROPERTY; }
"transform"         { yylval.str = xdup(yytext); return PROPERTY; }
"box-shadow"        { yylval.str = xdup(yytext); return PROPERTY; }
"letter-spacing"    { yylval.str = xdup(yytext); return PROPERTY; }
"white-space"       { yylval.str = xdup(yytext); return PROPERTY; }
"list-style"        { yylval.str = xdup(yytext); return PROPERTY; }

{IDENT}  { yylval.str = xdup(yytext); return IDENT_TOK; }

.   { fprintf(stderr, "[Lexer Error] Line %d: Unexpected '%s'\n", yylineno, yytext); }

<VALUE_CTX>{WS}     { }
<VALUE_CTX>{NL}     { }

<VALUE_CTX>";"      { BEGIN(INITIAL); return SEMI; }
<VALUE_CTX>"}"      { BEGIN(INITIAL); return RBRACE; }

<VALUE_CTX>"#"[0-9a-fA-F]{3,8}  { yylval.str = xdup(yytext); return HEX_COLOR; }

<VALUE_CTX>{NUM}"px"   { yylval.str = xdup(yytext); return VALUE_PX;  }
<VALUE_CTX>{NUM}"%"    { yylval.str = xdup(yytext); return VALUE_PCT; }
<VALUE_CTX>{NUM}"em"   { yylval.str = xdup(yytext); return VALUE_EM;  }
<VALUE_CTX>{NUM}"rem"  { yylval.str = xdup(yytext); return VALUE_REM; }
<VALUE_CTX>{NUM}"vh"   { yylval.str = xdup(yytext); return VALUE_VH;  }
<VALUE_CTX>{NUM}"vw"   { yylval.str = xdup(yytext); return VALUE_VW;  }
<VALUE_CTX>{NUM}       { yylval.str = xdup(yytext); return NUMBER;    }

<VALUE_CTX>\"[^\"]*\"  { yytext[yyleng-1]='\0'; yylval.str = xdup(yytext+1); return QUOTED_STR; }
<VALUE_CTX>\'[^\']*\'  { yytext[yyleng-1]='\0'; yylval.str = xdup(yytext+1); return QUOTED_STR; }

<VALUE_CTX>{IDENT}"("[^)]*")"  { yylval.str = xdup(yytext); return QUOTED_STR; }

<VALUE_CTX>{IDENT}  { yylval.str = xdup(yytext); return IDENT_TOK; }

<VALUE_CTX>.  { fprintf(stderr, "[Lexer Warning] Line %d: Unexpected '%s' in value\n", yylineno, yytext); }

%%
