%{
    #include <stdio.h>
    #include "cgen.h"
    extern int yylex(void);                 //i synartisi tou lexer pou dinei to epomeno token
 
    extern FILE *yyget_in(void);
    extern int lineNum;                     //i trexousa grammi apo ton lexer
    #define YYERROR_VERBOSE                 //pio analytika minimata syntaktikwn lathwn
 
    int yylex(void);
    FILE * fp;                              //to arxeio pou grafetai o paragomenos C kwdikas
 
    int ca_count = 0; /*counter for compact array loop vars*/
%}
 
%union {                                    //ola ta tokens kai oi kanones exoun timi string
    char* str;
}
 
%token <str> TK_GT                          //tokens gia telestes sygkrisis
%token <str> TK_LT
%token <str> TK_GE
%token <str> TK_LE
%token <str> TK_NEQ
%token <str> TK_EQ                          //apli anathesi
%token <str> TK_EQEQ                        //elegxos isotitas
%token <str> TK_PLUSEQ                      //tokens gia anathesi me praksi
%token <str> TK_MINUSEQ
%token <str> TK_MULEQ
%token <str> TK_DIVEQ
%token <str> TK_MODEQ
%token <str> TK_AND                         //tokens gia logikous telestes
%token <str> TK_OR
%token <str> TK_NOT
%token <str> KW_RSTR                        //tokens gia tis synartiseis eisodou kai eksodou
%token <str> KW_RINT
%token <str> KW_RSCALAR
%token <str> KW_WSTR
%token <str> KW_WINT
%token <str> KW_WSCALAR
%token <str> KW_WRITE
%token <str> TK_PLUS                        //tokens gia arithmitikous telestes
%token <str> TK_MINUS
%token <str> TK_MUL
%token <str> TK_DIV
%token <str> TK_MOD
%token <str> TK_LBRACKET                    //tokens gia agkyles, parentheseis kai diaxwristika
%token <str> TK_RBRACKET
%token <str> TK_LPARENTH
%token <str> TK_RPARENTH
%token <str> TK_COLON
%token <str> TK_DOT
%token <str> TK_COMMA
%token <str> TK_SEMIC
%token <str> TK_ARROW
%token <str> TK_LARROW
 
%token <str> KW_INT                         //tokens gia tous typous dedomenwn kai tis logikes times
%token <str> KW_SCALAR
%token <str> KW_STR
%token <str> KW_BOOL
%token <str> KW_TRUE
%token <str> KW_FALSE
%token <str> KW_CONST                       //tokens gia tis lekseis kleidia
%token <str> KW_IF
%token <str> KW_ELSE
%token <str> KW_ENDIF
%token <str> KW_FOR
%token <str> KW_IN
%token <str> KW_ENDFOR
%token <str> KW_WHILE
%token <str> KW_ENDWHILE
%token <str> KW_BREAK
%token <str> KW_CONT
%token <str> KW_DEF
%token <str> KW_ENDDEF
%token <str> KW_MAIN
%token <str> KW_RETURN
%token <str> KW_COMP
%token <str> KW_ENDCOMP
%token <str> KW_OF
 
%token <str> TK_NUMBER                      //tokens gia arithmous, onomata kai strings
%token <str> TK_ID
%token <str> TK_REAL
%token <str> TK_CONST_STR
%token <str> TK_POW                         //token gia ti dynami
 
 
%start input                                //o arxikos kanonas tis grammatikis
%define parse.error detailed                //to minima lathous leei poio token perimename
 
%type <str> numericallExpr                  //mi termatika symvola - to kathena epistrefei C kwdika se string
%type <str> relationExpr
%type <str> logicExpr
%type <str> statements
%type <str> type
%type <str> expr
%type <str> decl
%type <str> funcDec
%type <str> typesumm
%type <str> args
%type <str> fArgs
%type <str> kW
%type <str> mStatments
%type <str> list
%type <str> defStatments
%type <str> recordDec
%type <str> recordBody
%type <str> compactArray
 
 
/*Operation Priorities*/
%nonassoc TK_SEMIC                          //apo ti mikroteri pros ti megalyteri proteraiotita
%right TK_EQ TK_PLUSEQ TK_MINUSEQ TK_MULEQ TK_DIVEQ TK_MODEQ
%left TK_OR
%left TK_AND
%right TK_NOT
%left TK_EQEQ TK_NEQ
%left TK_GT TK_LT TK_LE TK_GE
%left TK_PLUS TK_MINUS
%left TK_MUL TK_DIV TK_MOD
%right TK_POW
%left TK_LPARENTH TK_LBRACKET TK_DOT
 
%%
input:                                      //olo to programma - mia seira apo list
    %empty
    |input list
    {
        printf("%s\n", $2);                 //typwnoume ton C kwdika stin othoni kai sto arxeio
        fprintf(fp,"%s\n", $2);
    }
    ;
 
list:                                       //oti mporei na emfanistei se katholiko epipedo
    expr TK_SEMIC                           //ekfrasi
        { $$ = template("%s;", $1); }
    |statements                             //entoli
        { $$ = $1; }
    |funcDec                                //synartisi
        { $$ = $1; }
    |recordDec                              //record
        { $$ = $1; }
    |decl TK_SEMIC                          //dilwsi metavlitwn
        { $$ = template("%s;", $1); }
    ;
 
/*----record (comp) declarations----*/
recordDec:                                  //dilwsi record - ginetai typedef struct stin C
    KW_COMP TK_ID TK_COLON recordBody KW_ENDCOMP TK_SEMIC
    {
        /* paragw typedef struct opws zitatai apo tin ekfonisi */
        $$ = template("typedef struct %s {\n%s} %s;\n", $2, $4, $2);
    }
    ;
 
recordBody:                                 //ta periexomena enos record - metavlites kai synartiseis - oi synartiseis ginontai deiktes se synartisi, to swma tous den grafetai ston C kwdika
    %empty
        { $$ = template(""); }
    |recordBody decl TK_SEMIC               //metavliti melos
        { $$ = template("%s    %s;\n", $1, $2); }
    |recordBody KW_DEF TK_ID TK_LPARENTH args TK_RPARENTH TK_ARROW type TK_COLON defStatments KW_RETURN expr TK_SEMIC KW_ENDDEF TK_SEMIC  //synartisi me orismata pou epistrefei timi
        { $$ = template("%s    %s (*%s)(%s);\n", $1, $8, $3, $5); }
    |recordBody KW_DEF TK_ID TK_LPARENTH TK_RPARENTH TK_ARROW type TK_COLON defStatments KW_RETURN expr TK_SEMIC KW_ENDDEF TK_SEMIC  //synartisi xwris orismata pou epistrefei timi
        { $$ = template("%s    %s (*%s)();\n", $1, $7, $3); }
    |recordBody KW_DEF TK_ID TK_LPARENTH args TK_RPARENTH TK_COLON defStatments KW_ENDDEF TK_SEMIC  //synartisi me orismata xwris timi epistrofis
        { $$ = template("%s    void (*%s)(%s);\n", $1, $3, $5); }
    |recordBody KW_DEF TK_ID TK_LPARENTH TK_RPARENTH TK_COLON defStatments KW_ENDDEF TK_SEMIC  //synartisi xwris orismata kai xwris timi epistrofis
        { $$ = template("%s    void (*%s)();\n", $1, $3); }
    ;
 
/*----read/write builtins----*/
 
 
fArgs:                                      //orismata stin klisi synartisis - ekfraseis xwrismenes me komma
    expr
        { $$ = template("%s", $1); }
    |fArgs TK_COMMA expr
        { $$ = template("%s , %s", $1, $3); }
    ;
 
defStatments:                               //to swma mias synartisis - entoles kai dilwseis me opoia seira theloume
    %empty
        { $$ = template(""); }
    |defStatments statements
        { $$ = template("%s %s", $1, $2); }
    |defStatments decl TK_SEMIC
        { $$ = template("%s %s;", $1, $2); }
    ;
 
/*----compact array----*/
compactArray:                               //syntomi dimiourgia pinaka - ginetai malloc kai ena for pou ton gemizei
    TK_ID TK_LARROW TK_LBRACKET expr KW_FOR TK_ID TK_COLON expr TK_RBRACKET TK_COLON type TK_SEMIC  //pinakas apo ekfrasi pou eksartatai apo ti thesi tou stoixeiou
    {
        /*arr <- [expr for elm:size] : type;*/
        $$ = template("%s * %s = (%s*) malloc ( %s * sizeof ( %s ) ) ;\nfor ( int %s = 0 ; %s < %s ; ++%s ) { %s [ %s ] = %s ; }\n",
            $11, $1, $11, $8, $11,          //typos, onoma kai megethos gia to malloc
            $6, $6, $8, $6,                 //metavliti kai orio tou for
            $1, $6, $4);                    //anathesi tis ekfrasis sti thesi tou pinaka
    }
    |TK_ID TK_LARROW TK_LBRACKET expr KW_FOR TK_ID TK_COLON type KW_IN TK_ID KW_OF expr TK_RBRACKET TK_COLON type TK_SEMIC  //neos pinakas apo ta stoixeia enos allou pinaka
    {
        /* arr <- [expr for elm:type in array of size] : newtype; */
        char loopvar[64];                   //monadiko onoma gia ti metavliti tou for wste na min yparxei sygkrousi
        sprintf(loopvar, "%s_i%d", $10, ca_count++);
        $$ = template("%s * %s = (%s*) malloc ( %s * sizeof ( %s ) ) ;\nfor ( int %s = 0 ; %s < %s ; ++%s ) { %s %s = %s [ %s ] ; %s [ %s ] = %s ; }\n",
            $15, $1, $15, $12, $15,         //typos, onoma kai megethos gia to malloc
            loopvar, loopvar, $12, loopvar,
            $8, $6, $10, loopvar,           //to elm pairnei to trexon stoixeio tou paliou pinaka
            $1, loopvar, $4);
    }
    ;
 
/*----function declarations----*/
funcDec:                                    //dilwsi synartisis - enas kanonas gia kathe morfi
    KW_DEF TK_ID TK_LPARENTH args TK_RPARENTH TK_ARROW type TK_COLON defStatments KW_RETURN expr TK_SEMIC KW_ENDDEF TK_SEMIC  //me orismata kai typo epistrofis, to return einai i teleutaia entoli
    {
        $$ = template("%s %s ( %s ) \n{ \n\t %s return %s ;} ", $7, $2, $4, $9, $11);
    }
    |KW_DEF TK_ID TK_LPARENTH args TK_RPARENTH TK_ARROW type TK_COLON defStatments KW_ENDDEF TK_SEMIC  //me orismata kai typo epistrofis, xwris return sto telos
    {
        $$ = template("%s %s ( %s ) \n{ \n\t %s} ", $7, $2, $4, $9);
    }
 
    |KW_DEF TK_ID TK_LPARENTH TK_RPARENTH TK_ARROW type TK_COLON defStatments KW_ENDDEF TK_SEMIC  //xwris orismata alla me typo epistrofis
    {
        $$ = template("%s %s ( ) \n{ \n\t %s} ", $6, $2, $8);
    }
    |KW_DEF TK_ID TK_LPARENTH args TK_RPARENTH TK_COLON defStatments KW_ENDDEF TK_SEMIC  //me orismata xwris typo epistrofis - ginetai void
    {
        $$ = template("void %s ( %s ) \n{ \n\t %s} ", $2, $4, $7);
    }
    |KW_DEF TK_ID TK_LPARENTH TK_RPARENTH TK_COLON defStatments KW_ENDDEF TK_SEMIC  //xwris orismata kai xwris typo epistrofis - ginetai void
    {
        $$ = template("void %s ( ) \n{ \n\t %s} ", $2, $6);
    }
    |KW_DEF KW_MAIN TK_LPARENTH TK_RPARENTH TK_COLON defStatments KW_ENDDEF TK_SEMIC  //i main tou programmatos
    {
        $$ = template("int main(int argc, char *argv[]) { \n %s \n} ", $6);
    }
    ;
 
args:                                       //orismata sti dilwsi synartisis
    TK_ID TK_LBRACKET TK_RBRACKET TK_COLON type  //pinakas xwris megethos - ginetai deiktis
    {
        $$ = template("%s * %s", $5, $1);
    }
    |TK_ID TK_LBRACKET TK_NUMBER TK_RBRACKET TK_COLON type  //pinakas me megethos - kai auto ginetai deiktis
    {
        $$ = template("%s * %s", $6, $1);
    }
    |TK_ID TK_COLON type                    //apli metavliti
    {
        $$ = template("%s %s", $3, $1);
    }
    |args TK_COMMA args                     //perissotera orismata me komma
    {
        $$ = template("%s , %s", $1, $3);
    }
    ;
 
kW:                                         //entoles return, continue kai break
    KW_RETURN expr TK_SEMIC
        { $$ = template("return %s ;", $2); free($2); }
    |KW_RETURN TK_SEMIC
        { $$ = template("return ;"); }
    |KW_CONT TK_SEMIC
        { $$ = template("continue ;"); }
    |KW_BREAK TK_SEMIC
        { $$ = template("break ;"); }
    ;
 
mStatments:                                 //entoles mesa se if, for kai while - mporei na einai kai keno
    %empty
        { $$ = template(""); }
    |mStatments statements
        { $$ = template("%s %s", $1, $2); }
    |mStatments compactArray
        { $$ = template("%s %s", $1, $2); }
    ;
 
 
 
statements:                                 //oles oi entoles tis glwssas
    kW
        { $$ = $1; }
    |TK_ID TK_EQ expr TK_SEMIC              //anathesi timis kai anathesi me praksi
        { $$ = template("%s = %s ;", $1, $3); }
    |TK_ID TK_PLUSEQ expr TK_SEMIC
        { $$ = template("%s += %s ;", $1, $3); }
    |TK_ID TK_MINUSEQ expr TK_SEMIC
        { $$ = template("%s -= %s ;", $1, $3); }
    |TK_ID TK_MULEQ expr TK_SEMIC
        { $$ = template("%s *= %s ;", $1, $3); }
    |TK_ID TK_DIVEQ expr TK_SEMIC
        { $$ = template("%s /= %s ;", $1, $3); }
    |TK_ID TK_MODEQ expr TK_SEMIC
        { $$ = template("%s %%= %s ;", $1, $3); }
    |TK_ID TK_LBRACKET expr TK_RBRACKET TK_EQ expr TK_SEMIC  //anathesi se stoixeio pinaka
        { $$ = template("%s [ %s ] = %s ;", $1, $3, $6); }
    |KW_IF TK_LPARENTH expr TK_RPARENTH TK_COLON mStatments KW_ENDIF TK_SEMIC  //if xwris else
        { $$ = template("if ( %s ) \n{ \n\t%s } ", $3, $6); }
    |KW_IF TK_LPARENTH expr TK_RPARENTH TK_COLON mStatments KW_ELSE TK_COLON mStatments KW_ENDIF TK_SEMIC  //if me else
        { $$ = template("if ( %s ) \n{ \n\t%s } else \n{ \n\t%s } ", $3, $6, $9); }
    |KW_FOR TK_ID KW_IN TK_LBRACKET expr TK_COLON expr TK_RBRACKET TK_COLON mStatments KW_ENDFOR TK_SEMIC  //for me vima 1 - to telos perilamvanetai
        { $$ = template("for ( int %s = %s ; %s <= %s ; ++%s ) \n{ \n\t%s } ", $2, $5, $2, $7, $2, $10); }
    |KW_FOR TK_ID KW_IN TK_LBRACKET expr TK_COLON expr TK_COLON expr TK_RBRACKET TK_COLON mStatments KW_ENDFOR TK_SEMIC  //for me vima pou dinei o xristis
        { $$ = template("for ( int %s = %s ; %s <= %s ; %s += %s ) \n{ \n\t%s } ", $2, $5, $2, $7, $2, $9, $12); }
    |KW_WHILE TK_LPARENTH expr TK_RPARENTH TK_COLON mStatments KW_ENDWHILE TK_SEMIC  //vroxos while
        { $$ = template("while ( %s ) { %s } ", $3, $6); }
    |TK_ID TK_EQ KW_TRUE TK_SEMIC           //anathesi logikis timis - True ginetai 1 kai False ginetai 0
        { $$ = template("%s = 1 ;", $1); }
    |TK_ID TK_EQ KW_FALSE TK_SEMIC
        { $$ = template("%s = 0 ;", $1); }
    |compactArray                           //dimiourgia pinaka me compact array
        { $$ = $1; }
    |KW_WSTR TK_LPARENTH expr TK_RPARENTH TK_SEMIC  //entoles ektypwsis
        { $$ = template("%s ( %s ) ;", $1, $3); }
    |KW_WINT TK_LPARENTH expr TK_RPARENTH TK_SEMIC
        { $$ = template("%s ( %s ) ;", $1, $3); }
    |KW_WSCALAR TK_LPARENTH expr TK_RPARENTH TK_SEMIC
        { $$ = template("%s ( %s ) ;", $1, $3); }
    |KW_WRITE TK_LPARENTH fArgs TK_RPARENTH TK_SEMIC
        { $$ = template("write ( %s ) ;", $3); }
    |TK_ID TK_LPARENTH TK_RPARENTH TK_SEMIC  //klisi synartisis xwris orismata
        { $$ = template("%s ( ) ;", $1); }
    |TK_ID TK_LPARENTH fArgs TK_RPARENTH TK_SEMIC  //klisi synartisis me orismata
        { $$ = template("%s ( %s ) ;", $1, $3); }
    ;
 
decl:                                       //dilwseis metavlitwn - stin C o typos grafetai prwtos
    TK_ID TK_LBRACKET TK_NUMBER TK_RBRACKET TK_COLON type  //pinakas me stathero megethos
        { $$ = template("%s %s [ %s ]", $6, $1, $3); }
    |TK_ID TK_COLON type                    //apli metavliti
        { $$ = template("%s %s", $3, $1); }
    |TK_ID TK_LBRACKET TK_RBRACKET TK_COLON type  //pinakas xwris megethos - ginetai deiktis
        { $$ = template("%s * %s", $5, $1); }
    |TK_ID TK_COMMA decl                    //polles metavlites idiou typou - vgainoun me anapodi seira stin C
        { $$ = template("%s , %s", $3, $1); }
    |KW_CONST TK_ID TK_EQ expr TK_COLON type  //stathera
        { $$ = template("const %s %s = %s", $6, $2, $4); }
    ;
 
expr:                                       //mia ekfrasi einai logiki, arithmitiki i sygkrisi
    logicExpr
        { $$ = $1; }
    |numericallExpr
        { $$ = $1; }
    |relationExpr
        { $$ = $1; }
    ;
 
relationExpr:                               //ekfraseis sygkrisis
    expr TK_GE expr
        { $$ = template("%s >= %s", $1, $3); }
    |expr TK_GT expr
        { $$ = template("%s > %s", $1, $3); }
    |expr TK_LE expr
        { $$ = template("%s <= %s", $1, $3); }
    |expr TK_LT expr
        { $$ = template("%s < %s", $1, $3); }
    |expr TK_NEQ expr
        { $$ = template("%s != %s", $1, $3); }
    |expr TK_EQEQ expr
        { $$ = template("%s == %s", $1, $3); }
    ;
 
logicExpr:                                  //logikes ekfraseis - and, or, not ginontai &&, ||, !
    expr TK_AND expr
        { $$ = template("%s && %s", $1, $3); }
    |expr TK_OR expr
        { $$ = template("%s || %s", $1, $3); }
    |TK_NOT expr
        { $$ = template("! %s", $2); }
    ;
 
numericallExpr:                             //arithmitikes ekfraseis
    typesumm
        { $$ = $1; }
    |expr TK_PLUS expr
        { $$ = template("%s + %s", $1, $3); }
    |expr TK_MINUS expr
        { $$ = template("%s - %s", $1, $3); }
    |expr TK_MUL expr
        { $$ = template("%s * %s", $1, $3); }
    |expr TK_DIV expr
        { $$ = template("%s / %s", $1, $3); }
    |expr TK_MOD expr
        { $$ = template("%s %% %s", $1, $3); }
    |expr TK_POW expr                       //i C den exei telesti dynamis opote xrisimopoioume tin pow
        { $$ = template("pow ( %s , %s )", $1, $3); }
    |TK_LPARENTH expr TK_RPARENTH           //ekfrasi se parenthesi
        { $$ = template("( %s )", $2); }
    |TK_MINUS expr                          //arnitiko prosimo
        { $$ = template("- %s", $2); }
    ;
 
typesumm:                                   //ta aplousta stoixeia mias ekfrasis - statheres, metavlites kai kliseis
    TK_NUMBER    { $$ = $1; }
    |TK_ID       { $$ = $1; }
    |TK_REAL     { $$ = $1; }
    |KW_TRUE     { $$ = $1; }
    |KW_FALSE    { $$ = $1; }
    |TK_CONST_STR { $$ = $1; }
    |TK_ID TK_LBRACKET expr TK_RBRACKET     //stoixeio pinaka
        { $$ = template("%s [ %s ]", $1, $3); }
    |TK_ID TK_DOT TK_ID                     //melos record
        { $$ = template("%s . %s", $1, $3); }
    |TK_ID TK_DOT TK_ID TK_LPARENTH TK_RPARENTH  //klisi synartisis record xwris i me orismata
        { $$ = template("%s . %s ( )", $1, $3); }
    |TK_ID TK_DOT TK_ID TK_LPARENTH fArgs TK_RPARENTH
        { $$ = template("%s . %s ( %s )", $1, $3, $5); }
    |TK_ID TK_LPARENTH TK_RPARENTH          //klisi synartisis xwris i me orismata
        { $$ = template("%s ( )", $1); }
    |TK_ID TK_LPARENTH fArgs TK_RPARENTH
        { $$ = template("%s ( %s )", $1, $3); }
    |KW_RSTR TK_LPARENTH TK_RPARENTH        //synartiseis eisodou
        { $$ = template("%s ( )", $1); }
    |KW_RSCALAR TK_LPARENTH TK_RPARENTH
        { $$ = template("%s ( )", $1); }
    |KW_RINT TK_LPARENTH TK_RPARENTH
        { $$ = template("%s ( )", $1); }
    |KW_WSTR TK_LPARENTH expr TK_RPARENTH   //synartiseis eksodou
        { $$ = template("%s ( %s )", $1, $3); }
    |KW_WINT TK_LPARENTH expr TK_RPARENTH
        { $$ = template("%s ( %s )", $1, $3); }
    |KW_WSCALAR TK_LPARENTH expr TK_RPARENTH
        { $$ = template("%s ( %s )", $1, $3); }
    |KW_WRITE TK_LPARENTH fArgs TK_RPARENTH
        { $$ = template("write ( %s )", $3); }
    ;
 
type:                                       //antistoixia twn typwn tis kappa me typous tis C
    KW_SCALAR  { $$ = template("double"); }
    |KW_INT    { $$ = template("int"); }
    |KW_STR    { $$ = template("StringType"); }
    |KW_BOOL   { $$ = template("int"); }
    |TK_ID     { $$ = template("%s", $1); }  //typos pou orise o xristis, p.x. record
    ;
 
%%
int main ()                                 //kyrio programma tou compiler - diavazei apo tin kanoniki eisodo
{
    fp = fopen("parser.c","w");             //anoigoume to arxeio eksodou kai vazoume prwta tin kappalib
    fprintf(fp, "#include \"kappalib.h\"\n");
    int result = yyparse();                 //i yyparse epistrefei 0 an to programma einai syntaktika swsto
    if ( result == 0 )
        printf("Accepted!\n");
    else
        printf("Rejected!\n");
 
    fclose(fp);                             //kleinoume to arxeio eksodou
    return result;
}
 
