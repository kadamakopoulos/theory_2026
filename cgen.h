#ifndef CGEN_H //prostasia gia na min ginei include dyo fores to idio arxeio
#define CGEN_H
 
/*
	String streams are handy for using standard C-library
	functions to produce formatted strings.
*/
typedef struct sstream//domi gia string stream sti mnimi
{
	char *buffer;                           //o xwros pou grafetai to string
	size_t bufsize;                         //to megethos twn dedomenwn sto buffer
	FILE* stream;                           //to stream pou grafei mesa sto buffer
} sstream;
 
void ssopen(sstream* S);                    //anoigei to stream
char* ssvalue(sstream* S);                  //epistrefei to string pou exei graftei mexri twra
void ssclose(sstream* S);                   //kleinei to stream
 
char *replaceChar(char* const source,  char toBeReplaced, char replacer);//antikathista enan xaraktira me allon mesa sto string
 
/*
 	This function takes the same arguments as printf,
 	but returns a new string with the output value in it.
 */
char* template(const char* pat, ...);//ftiaxnei neo string me morfi printf
 
/*
	This is the function used to report errors in the translation.
*/
void yyerror(char const* pat, ...);//typwnei minima sfalmatos me ti grammi tou
 
/*
	This is set to the number of calls to yyerror
 */
extern int yyerror_count;//plithos lathwn
 
 
/* This is output at the head of a c program. */
extern const char* c_prologue;//i arxi tou paragomenou C arxeiou
 
 
#endif
 
