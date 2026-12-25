//kappalib.h-standard library for kappa language
// This code was written by Prof. Vasilis Samoladas
#ifndef KAPPALIB_H
#define KAPPALIB_H
 
#include <math.h>
#include <stdarg.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
 
typedef char* StringType;                   //o typos text tis kappa stin C
 
#define writeText(x)    printf("%s", (x))   //macros gia ektypwsi string, akeraiou kai pragmatikou
#define writeInt(x)     printf("%d", (x))
#define writeReal(x)    printf("%g", (x))
 
void write(char const* pat, ...) {          //ektypwsi me morfi printf
    va_list arg;
    va_start(arg, pat);
    vfprintf(stdout, pat, arg);
    va_end(arg);
}
 
char* strdup(const char*);                  //dilwsi tis strdup
 
#define BUFSIZE 1024                        //megisto mikos grammis pou diavazoume
char* readText() {                          //diavazei mia grammi apo tin eisodo kai tin epistrefei san string
    char buffer[BUFSIZE];
    buffer[0] = '\0';
    fgets(buffer, BUFSIZE, stdin);          //diavazoume to poly BUFSIZE-1 xaraktires
    int blen = strlen(buffer);              //vgazoume tin allagi grammis apo to telos
    if (blen > 0 && buffer[blen-1] == '\n') buffer[blen-1] = '\0';
    return strdup(buffer);                  //antigrafo giati o buffer xanetai otan teleiwsei i synartisi
}
#undef BUFSIZE
 
int readInt() { return atoi(readText()); }  //diavazei akeraio
double readReal() { return atof(readText()); }  //diavazei pragmatiko arithmo
 
#endif
 
