%{

#include "parser.tab.h"                     //ta tokens kai to yylval pou paragei o bison
 
#include <stdio.h>
#include <string.h>
#include <stdlib.h>
 
int lineNum = 1;                            //metritis grammis - ton xrisimopoiei kai i yyerror gia ta minimata sfalmatos
 
/*----@def table----*/
#define MAX_DEFS 100                        //megisto plithos apo @def pou mporoume na apothikeusoume
char def_names[MAX_DEFS][256];              //pinakas me ta onomata twn @def
char def_values[MAX_DEFS][1024];            //pinakas me tis times twn @def (idia thesi me to onoma)
int  def_count = 0;                         //posa @def exoume apothikeusei mexri twra
 
void add_def(char *name, char *val) {       //voithitiki synartisi gia prosthiki enos @def ston pinaka
    /* check if already exists and update */
    for(int i = 0; i < def_count; i++) {    //an yparxei idi to onoma apla allazoume tin timi tou
        if(strcmp(def_names[i], name) == 0) {
            strcpy(def_values[i], val);
            return;
        }
    }
    strcpy(def_names[def_count], name);     //alliws to vazoume stin epomeni keni thesi
    strcpy(def_values[def_count], val);
    def_count++;
}
 
char *find_def(char *name) {   //voithitiki synartisi gia anazitisi enos @def me vasi to onoma tou - epistrefei tin timi tou i NULL an den uparxei
    for(int i = def_count-1; i >= 0; i--) {
        if(strcmp(def_names[i], name) == 0)
            return def_values[i];
    }
    return NULL;
}
 
/* stack for @def expansions */
#define MAX_STACK 50                        //megisto vathos gia @def pou periexoun alla @def
YY_BUFFER_STATE buf_stack[MAX_STACK];       //stoiva me tous buffers pou prepei na synexisoume otan teleiwsei to anaptigma
int stack_top = 0;                          //i prwti keni thesi tis stoivas
 
%}
 
/*********************DEFINITIONS*************************/
 
    //onoma metavlitis i synartisis - ksekinaei panta me gramma
ID              [a-zA-Z][0-9a-zA-Z_]*
    //ena psifio
DIGIT           [0-9]
    //akeraios arithmos
NUMBER          {DIGIT}{DIGIT}*
    //akeraio meros pragmatikou - xwris midenika stin arxi
INTPART         (0|[1-9]{DIGIT}*)
    //dekadiko meros
FRACPART        "."{DIGIT}+
    //ekthetis, p.x. e-10
EXPPART         ([eE][+-]?{INTPART})
    //pragmatikos arithmos - akeraio kai dekadiko meros, proairetika ekthetis
REAL            {INTPART}{FRACPART}{EXPPART}?
    //stathero string mesa se eisagwgika, dexetai kai escape xaraktires
CONST_STR       \"([^"\\\n]|\\.)*\"
    //melos enos record, p.x. #x
MEMBER          "#"{ID}
 
    //den xreiazetai yywrap giati exoume mono ena arxeio eisodou
%option noyywrap
    //o flex krataei kai diko tou metriti grammwn
%option yylineno
 
/*********************RULES*************************/
%%
 
"@def"[ \t]+{ID}[ \t]+[^\n]+ {              /*kanonas gia ta @def-apothikeuei onoma kai timi, den epistrefei token*/
    /* handle @def macros */
    char *p = yytext + 4; /* skip @def */
    while(*p == ' ' || *p == '\t') p++;     //prospername ta kena prin to onoma
    char name[256];                         //antigrafoume to onoma mexri to prwto keno
    int i = 0;
    while(*p && *p != ' ' && *p != '\t') name[i++] = *p++;
    name[i] = '\0';
    while(*p == ' ' || *p == '\t') p++;     //prospername ta kena prin tin timi
    /* trim trailing whitespace */
    char val[1024];
    strcpy(val, p);
    int len = strlen(val);
    while(len > 0 && (val[len-1]=='\n'||val[len-1]=='\r'||val[len-1]==' '||val[len-1]=='\t'))
        val[--len] = '\0';
    add_def(name, val);                     //apothikeusi ston pinaka twn @def
}
 
"readText"                  {yylval.str = strdup(yytext); return KW_RSTR;}  /*synartiseis eisodou kai eksodou tis glwssas*/
"readInt"                   {yylval.str = strdup(yytext); return KW_RINT;}
"readReal"                  {yylval.str = strdup(yytext); return KW_RSCALAR;}
"writeText"                 {yylval.str = strdup(yytext); return KW_WSTR;}
"writeInt"                  {yylval.str = strdup(yytext); return KW_WINT;}
"writeReal"                 {yylval.str = strdup(yytext); return KW_WSCALAR;}
"write"                     {yylval.str = strdup(yytext); return KW_WRITE;}
"int"                       {yylval.str = strdup("int"); return KW_INT;}  /*typoi dedomenwn - to yylval pairnei kateutheian ton antistoixo typo tis C*/
"real"                      {yylval.str = strdup("double"); return KW_SCALAR;}
"text"                      {yylval.str = strdup("StringType"); return KW_STR;}
"bool"                      {yylval.str = strdup("int"); return KW_BOOL;}
"True"                      {yylval.str = strdup("1"); return KW_TRUE;}  /*logikes stathres - stin C ginontai 1 kai 0*/
"False"                     {yylval.str = strdup("0"); return KW_FALSE;}
"const"                     {yylval.str = strdup(yytext); return KW_CONST;}  /*dilwsi statheras*/
"if"                        {yylval.str = strdup(yytext); return KW_IF;}  /*lekseis kleidia gia tin entoli if*/
"else"                      {yylval.str = strdup(yytext); return KW_ELSE;}
"fi"                        {yylval.str = strdup(yytext); return KW_ENDIF;}
"for"                       {yylval.str = strdup(yytext); return KW_FOR;}  /*lekseis kleidia gia tous vroxous for kai while*/
"in"                        {yylval.str = strdup(yytext); return KW_IN;}
"rof"                       {yylval.str = strdup(yytext); return KW_ENDFOR;}
"while"                     {yylval.str = strdup(yytext); return KW_WHILE;}
"od"                        {yylval.str = strdup(yytext); return KW_ENDWHILE;}
"break"                     {yylval.str = strdup(yytext); return KW_BREAK;}  /*entoles elegxou mesa se vroxo*/
"continue"                  {yylval.str = strdup(yytext); return KW_CONT;}
"not"                       {yylval.str = strdup(yytext); return TK_NOT;}  /*logikoi telestes*/
"and"                       {yylval.str = strdup(yytext); return TK_AND;}
"or"                        {yylval.str = strdup(yytext); return TK_OR;}
"fun"                       {yylval.str = strdup(yytext); return KW_DEF;}  /*lekseis kleidia gia synartiseis*/
"nuf"                       {yylval.str = strdup(yytext); return KW_ENDDEF;}
"main"                      {yylval.str = strdup(yytext); return KW_MAIN;}
"return"                    {yylval.str = strdup(yytext); return KW_RETURN;}
"record"                    {yylval.str = strdup(yytext); return KW_COMP;}  /*lekseis kleidia gia record*/
"drocer"                    {yylval.str = strdup(yytext); return KW_ENDCOMP;}
"of"                        {yylval.str = strdup(yytext); return KW_OF;}  /*xrisimopoieitai mono sto compact array*/
 
{CONST_STR}                 { yylval.str = strdup(yytext); return TK_CONST_STR; }  /*statheres - pername to keimeno opws einai ston parser*/
{REAL}                      { yylval.str = strdup(yytext); return TK_REAL; }
{NUMBER}                    { yylval.str = strdup(yytext); return TK_NUMBER; }
 
{MEMBER}                    {               /*melos record - afairoume to # kai to stelnoume san aplo ID*/
    /* member variable like #x -> pass as identifier without # */
    yylval.str = strdup(yytext+1);
    return TK_ID;
}
 
{ID}                        {               /*ID - prwta elegxoume an einai @def, alliws einai kanoniko onoma*/
    /* check if it's a @def macro */
    char *val = find_def(yytext);
    if(val != NULL) {
        if(stack_top < MAX_STACK) {         //swzoume ton twrino buffer kai diavazoume tin timi tou @def san eisodo
            buf_stack[stack_top++] = YY_CURRENT_BUFFER;
            yy_scan_string(val);
        }
    } else {
        yylval.str = strdup(yytext);        //den einai @def opote epistrefoume to onoma ston parser
        return TK_ID;
    }
}
 
"<-"                        {yylval.str = strdup(yytext); return TK_LARROW;}  /*velakia gia compact array kai typo epistrofis synartisis*/
"->"                        {yylval.str = strdup(yytext); return TK_ARROW;}
"**"                        {yylval.str = strdup(yytext); return TK_POW;}  /*dynami*/
"+="                        {yylval.str = strdup(yytext); return TK_PLUSEQ;}  /*telestes anathesis me praksi*/
"-="                        {yylval.str = strdup(yytext); return TK_MINUSEQ;}
"*="                        {yylval.str = strdup(yytext); return TK_MULEQ;}
"/="                        {yylval.str = strdup(yytext); return TK_DIVEQ;}
"%="                        {yylval.str = strdup(yytext); return TK_MODEQ;}
"=="                        {yylval.str = strdup(yytext); return TK_EQEQ;}  /*telestes sygkrisis*/
"<"                         {yylval.str = strdup(yytext); return TK_LT;}
">"                         {yylval.str = strdup(yytext); return TK_GT;}
"<="                        {yylval.str = strdup(yytext); return TK_LE;}
">="                        {yylval.str = strdup(yytext); return TK_GE;}
"!="                        {yylval.str = strdup(yytext); return TK_NEQ;}
"+"                         {yylval.str = strdup(yytext); return TK_PLUS;}  /*arithmitikoi telestes*/
"-"                         {yylval.str = strdup(yytext); return TK_MINUS;}
"*"                         {yylval.str = strdup(yytext); return TK_MUL;}
"/"                         {yylval.str = strdup(yytext); return TK_DIV;}
"%"                         {yylval.str = strdup(yytext); return TK_MOD;}
"["                         {yylval.str = strdup(yytext); return TK_LBRACKET;}  /*agkyles, parentheseis kai diaxwristika*/
"]"                         {yylval.str = strdup(yytext); return TK_RBRACKET;}
"("                         {yylval.str = strdup(yytext); return TK_LPARENTH;}
")"                         {yylval.str = strdup(yytext); return TK_RPARENTH;}
":"                         {yylval.str = strdup(yytext); return TK_COLON;}
"."                         {yylval.str = strdup(yytext); return TK_DOT;}
","                         {yylval.str = strdup(yytext); return TK_COMMA;}
";"                         {yylval.str = strdup(yytext); return TK_SEMIC;}
"="                         {yylval.str = strdup(yytext); return TK_EQ;}  /*apli anathesi*/
 
"--"[^\n]*                                  /*sxolia tis kappa - ta agnooume mexri to telos tis grammis*/
 
[ \r\t]+                                    /*agnooume ta kena*/
\n                          ++lineNum;      /*allagi grammis - auksanoume ton metriti*/
 
<<EOF>> {
    if(stack_top > 0) {                     //telos eisodou - an imastan mesa se @def gyrname ston proigoumeno buffer - alliws teleiwnei i analysi
        yy_delete_buffer(YY_CURRENT_BUFFER);
        yy_switch_to_buffer(buf_stack[--stack_top]);
    } else {
        yyterminate();
    }
}
 
.                           { printf("Line %d Lexical Error: Unrecognized literal %s\n", lineNum, yytext); }  /*opoiosdipote allos xaraktiras einai lektiko lathos*/
%%
