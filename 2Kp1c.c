/**
 * Implementació en C de la pràctica, per a què tingueu una
 * versió funcional en alt nivell de totes les funcions que heu 
 * d'implementar en assemblador.
 * Des d'aquest codi es fan les crides a les subrutines de assemblador. 
 * AQUEST CODI NO ES POT MODIFICAR I NO S'HA DE LLIURAR.
 **/
 
#include <stdlib.h>
#include <stdio.h>
#include <termios.h>     //termios, TCSANOW, ECHO, ICANON
#include <unistd.h>      //STDIN_FILENO

extern int developer;    //Variable declarada en assemblador que indica el nom del programador

/**
 * Constants
 */
#define DIMMATRIX  4     //dimensió de la matriu
#define SIZEMATRIX DIMMATRIX*DIMMATRIX //=16


/**
 * Definició de variables globals
 */
int  rowScreen;//Fila per a posicionar el cursor a la pantalla.
int  colScreen;//Columna per a posicionar el cursor a la pantalla.
char charac;   //Caràcter llegit de teclat i per a escriure a pantalla.

   
// Matriu 4x4 on guardarem els números del joc
// Accés a les matrius en C: utilitzem fila (0..[DIMMATRIX-1]) i 
// columna(0..[DIMMATRIX-1]) (m[fila][columna]).
// Accés a les matrius en assemblador: S'hi accedeix com si fos un vector 
// on indexMat (0..[DIMMATRIX*DIMMATRIX-1]). 
// indexMat=((fila*DIMMATRIX)+(columna))*4 (4 perquè la matriu és de tipus int).
// DWORD[M+indexMat] (DWORD perquè és de tipus int) 
// (indexMat ha de ser un registre de tipus long/QWORD:RAX,RBX,..,RSI,RDI,..,R15).
int   m[DIMMATRIX][DIMMATRIX]        = { {    8,    8,    32,    32},
                                         {    4,   32,   128,    64},
                                         {    0,    0,   256,   128},
                                         {    0,    4,   512,  1024} };

int   mRotated[DIMMATRIX][DIMMATRIX] = { {    2,    0,     2,     0},
                                         {    2,    2,     4,     4},
                                         {    4,    4,     0,     4},
                                         {    4,    2,     2,     4} };

short state  = 1;    // 0: Sortir, hem premut la tecla 'ESC' per a sortir.
                     // 1: Continuem jugant.
                     // 2: Continuem jugant però s'han fet canvis a la matriu.

long  number;          //Número que volem mostrar.
long  score  = 290500; //Punts acumulats al marcador.                    
char  dir;             //'L' rotació a l'esquerra, 'R' rotació a la dreta.

/**
 * Definició de les funcions de C
 */
void clearscreen_C();
void gotoxyP1_C();
void printchP1_C();
void getchP1_C();

void printMenuP1_C();
void printBoardP1_C();

void showNumberP1_C();
void updateBoardP1_C();
void copyMatrixLRP1_C();
void rotateMatrixRP1_C();
void shiftNumbersRP1_C();
void addPairsRP1_C();

void readKeyP1_C();
void insertTileP1_C();

void printMessageP1_C();
void playP1_C();


/**
 * Definició de les subrutines d'assemblador que es criden des de C.
 */
extern void  showNumberP1();
extern void  updateBoardP1();
extern void  copyMatrixP1();
extern void  rotateMatrixLRP1();
extern void  shiftNumbersLP1();
extern void  addPairsLP1();
extern void  checkEndP1();
extern void  playP1();


/**
 * Esborrar la pantalla
 * 
 * Variables globals utilitzades:	
 * Cap
 * 
 * Aquesta funció no es crida des d'assemblador
 * i no hi ha definida una subrutina d'assemblador equivalent.
 */
void clearScreen_C(){
	
    printf("\x1B[2J");
    
}


/**
 * Situar el cursor a una posició de la pantalla.
 * 
 * Variables globals utilitzades:	
 * (rowScreen) : Fila de la pantalla on es situa el cursor.
 * (colScreen) : Columna de la pantalla on es situa el cursor.
 * 
 * S'ha definit un subrutina en assemblador equivalent 'gotoxyP1' per a 
 * poder cridar aquesta funció guardant l'estat dels registres del 
 * processador.
 * Això es fa perquè les funcions de C no mantenen l'estat dels registres.
 */
void gotoxyP1_C(){
	
   printf("\x1B[%d;%dH",rowScreen,colScreen);
   
}


/**
 * Mostrar un caràcter a la pantalla a la posició del cursor.
 * 
 * Variables globals utilitzades:	
 * (charac) : Caràcter a mostrar.
 * 
 * S'ha definit un subrutina en assemblador equivalent 'printchP1' per a
 * cridar aquesta funció guardant l'estat dels registres del processador.
 * Això es fa perquè les funcions de C no mantenen l'estat dels registres.
 */
void printchP1_C(){

   printf("%c",charac);
   
}


/**
 * Llegir un caràcter des del teclat sense mostrar-lo a la pantalla 
 * i emmagatzemar-lo a la variable (charac).
 * 
 * Variables globals utilitzades:	
 * (charac) : Caràcter llegit des del teclat.
 * 
 * S'ha definit un subrutina en assemblador equivalent 'getchP1' per a
 * cridar aquesta funció guardant l'estat dels registres del processador.
 * Això es fa perquè les funcions de C no mantenen l'estat dels 
 * registres.
 */
void getchP1_C(){

   static struct termios oldt, newt;

   /*tcgetattr obtenir els paràmetres del terminal
   STDIN_FILENO indica que s'escriguin els paràmetres de l'entrada estàndard (STDIN) sobre oldt*/
   tcgetattr( STDIN_FILENO, &oldt);
   /*es copien els paràmetres*/
   newt = oldt;

   /* ~ICANON per a tractar l'entrada de teclat caràcter a caràcter no com a línia sencera acabada amb /n
      ~ECHO per a què no mostri el caràcter llegit*/
   newt.c_lflag &= ~(ICANON | ECHO);          

   /*Fixar els nous paràmetres del terminal per a l'entrada estàndard (STDIN)
   TCSANOW indica a tcsetattr que canvii els paràmetres immediatament. */
   tcsetattr( STDIN_FILENO, TCSANOW, &newt);

   /*Llegir un caràcter*/
   charac = (char) getchar();                 
    
   /*restaurar els paràmetres originals*/
   tcsetattr( STDIN_FILENO, TCSANOW, &oldt);
   
}


/**
 * Mostrar a la pantalla el menú del joc i demana una opció.
 * Només accepta una de les opcions correctes del menú ('0'-'9')
 * 
 * Variables globals utilitzades:   
 * (rowScreen): Fila de la pantalla on posicionem el cursor.
 * (colScreen): Columna de la pantalla on posicionem el cursor.
 * (charac)   : Caràcter que llegim de teclat.
 * (developer): ((char *)&developer): Variable definida en el codi assemblador.
 * 
 * Aquesta funció no es crida des d'assemblador
 * i no hi ha definida una subrutina d'assemblador equivalent.
 */
void printMenuP1_C(){
    clearScreen_C();
    rowScreen = 1;
    colScreen = 1;
    gotoxyP1_C();
    printf("                                    \n");
    printf("           Developed by:            \n");
    printf("        ( %s )   \n",(char *)&developer);
    printf(" __________________________________ \n");
    printf("|                                  |\n");
    printf("|         MAIN MENU 1.0            |\n");
    printf("|__________________________________|\n");
    printf("|                                  |\n");
    printf("|         1. ShowNumber            |\n");
    printf("|         2. UpdateBoard           |\n");
    printf("|         3. CopyMatrix            |\n");
    printf("|         4. RotateMatrix          |\n");
    printf("|         5. ShiftNumbers          |\n");
    printf("|         6. AddPairs              |\n");
    printf("|         7. -(new in P2)-         |\n");
    printf("|         8. Play Game             |\n");
    printf("|         9. Play Game C           |\n");
    printf("|         0. Exit                  |\n");
    printf("|__________________________________|\n");
    printf("|                                  |\n");
    printf("|            OPTION:               |\n");
    printf("|__________________________________|\n"); 

    charac=' ';
    while (charac < '0' || charac > '9') {
      rowScreen = 21;
      colScreen = 22;
      gotoxyP1_C();
      getchP1_C();
      printchP1_C();
   }
   
}


/**
 * Mostrar el tauler de joc a la pantalla. Les línies del tauler.
 * 
 * Variables globals utilitzades:   
 * (rowScreen): Fila de la pantalla on posicionem el cursor.
 * (colScreen): Columna de la pantalla on posicionem el cursor.
 *  
 * Aquesta funció es crida des de C i des d'assemblador,
 * i no hi ha definida una subrutina d'assemblador equivalent.
 */
void printBoardP1_C(){

   rowScreen = 1;
   colScreen = 1;
   gotoxyP1_C();                                                     //rowScreen
   printf(" _________________________________________________  \n"); //01
   printf("|                                                  |\n"); //02
   printf("|                  2048 PUZZLE  v1.0               |\n"); //03
   printf("|                                                  |\n"); //04
   printf("|     Join the numbers and get to the 2048 tile!   |\n"); //05
   printf("|__________________________________________________|\n"); //06
   printf("|                                                  |\n"); //07
   printf("|            0        1        2        3          |\n"); //08
   printf("|        +--------+--------+--------+--------+     |\n"); //09
   printf("|      0 |        |        |        |        |     |\n"); //10
   printf("|        +--------+--------+--------+--------+     |\n"); //11
   printf("|      1 |        |        |        |        |     |\n"); //12
   printf("|        +--------+--------+--------+--------+-    |\n"); //13
   printf("|      2 |        |        |        |        |     |\n"); //14
   printf("|        +--------+--------+--------+--------+     |\n"); //15
   printf("|      3 |        |        |        |        |     |\n"); //16
   printf("|        +--------+--------+--------+--------+     |\n"); //17
   printf("|                   Score:   ______                |\n"); //18
   printf("|__________________________________________________|\n"); //19
   printf("|                                                  |\n"); //20
   printf("|  (ESC)Exit  (i)Up   (j)Left  (k)Down  (l)Right   |\n"); //21
   printf("|__________________________________________________|\n"); //22
   
}


/**
 * Converteix el número de la variable (number) de tipus long de 6 dígits
 * (0 <= number <= 999999) a caràcters ASCII que representen el seu valor.
 * Si (num) és més petit que 0 canviem el valor a 0, 
 * si és més gran que 999999 canviarem el valor a 999999.
 * S'ha de dividir(/) el valor entre 10,  de forma iterativa, 
 * fins obtenir el 6 dígits.
 * A cada iteració, el residu de la divisió (%) que és un valor
 * entre (0-9) indica el valor del dígit que s'han de convertir
 * a ASCII ('0' - '9') sumant '0' (48 decimal) per a poder-lo mostrar.
 * Quan el quocient sigui 0 mostrarem espais a la part no significativa.
 * Per exemple, si (number)=103 mostrarem "   103" i no "000103".
 * S'han de mostrar els dígits (caràcter ASCII) des de  la posició 
 * indicada per les variables (rowScreen) i (colScreen)
 * posició de les unitats, cap a l'esquerra.
 * El primer dígit que obtenim són les unitats, després les desenes,
 * ..., per a mostrar el valor s'ha de desplaçar el cursor una posició
 * a l'esquerra a cada iteració.
 * Per a posicionar el cursor es crida a la funció gotoxyP1_C i per a 
 * mostrar els caràcters a la funció printchP1_C.
 * 
 * Variables globals utilitzades:   
 * (number)   : Número que volem mostrar.
 * (rowScreen): Fila de la pantalla on posicionem el cursor.
 * (colScreen): Columna de la pantalla on posicionem el cursor.
 * (charac)   : Caràcter a escriure a pantalla.
 * 
 * Aquesta funció no es crida des d'assemblador.
 * Hi ha una subrutina en assemblador equivalent 'showNumberP1'. 
 */
 void showNumberP1_C() {
   
   long num = number;
   int i;

   if (num < 0) num = 0;
   if (num > 999999) num = 999999;
   for (i=0;i<6;i++){
     charac = ' ';
     if (num > 0) {
	   charac = (char)(num%10);    //residu
	   num = num/10;               //quocient
	   charac = charac + '0';
	 }
     gotoxyP1_C();
     printchP1_C();
     colScreen--;
   }

}


/**
 * Actualitzar el contingut del Tauler de Joc amb les dades de la 
 * matriu (m) de 4x4 de tipus int i els punts del marcador 
 * (score) que s'han fet.  
 * S'ha de recórrer tota la matriu (m), i per a cada element de la matriu
 * posicionar el cursor a la pantalla i mostrar el nombre d'aquella
 * posició de la matriu.
 * Recórrer tota la matriu per files d'esquerra a dreta i de dalt a baix.
 * Per recórrer la matriu en assemblador l'index va de 0 (posició [0][0])
 * a 60 (posició [3][3]) amb increments de 4 perquè les dades son de
 * tipus int(DWORD) 4 bytes.
 * Després, mostrar el marcador (score) a la part inferior del tauler,
 * fila 18, columna 35 cridant la funció showNumberP1_C.
 * Finalment posicionar el cursor a la fila 18, columna 36 cridant la 
 * funció gotoxyP1_C().
 *  
 * Variables globals utilitzades:   
 * (rowScreen): Fila de la pantalla on posicionem el cursor.
 * (colScreen): Columna de la pantalla on posicionem el cursor.
 * (m)        : Matriu on guardem els nombres del joc.
 * (score)    : Punts acumulats al marcador.
 * (number)   : Número que volem mostrar.
 * 
 * Aquesta funció no es crida des d'assemblador.
 * Hi ha una subrutina en assemblador equivalent 'updateBoardP1'.
 */
void updateBoardP1_C(){

   int i,j;
   int rowScreenAux;
   int colScreenAux;
   
   rowScreenAux = 10;
   for (i=0;i<DIMMATRIX;i++){
     colScreenAux = 17;
      for (j=0;j<DIMMATRIX;j++){
         number = (long)m[i][j];
         rowScreen = rowScreenAux;
         colScreen = colScreenAux;
         showNumberP1_C();
         colScreenAux = colScreenAux + 9;
      }
      rowScreenAux = rowScreenAux + 2;
   }
   
   number = score;
   rowScreen = 18;
   colScreen = 35;
   showNumberP1_C();   
   rowScreen = 18;
   colScreen = 36;
   gotoxyP1_C();
   
}


/**
 * Copiar els valors de la matriu (mRotated) a la matriu (m).
 * La matriu (mRotated) no s'ha de modificar, 
 * els canvis s'han de fer a la matriu (m).
 * Recórrer tota la matriu per files d'esquerra a dreta i de dalt a baix.
 * Per recórrer la matriu en assemblador l'index va de 0 (posició [0][0])
 * a 60 (posició [3][3]) amb increments de 4 perquè les dades son de
 * tipus int(DWORD) 4 bytes.
 * No es mostrar la matriu.
 * 
 * Variables globals utilitzades:   
 * (m)       : Matriu on guardem els nombres del joc.
 * (mRotated): Matriu amb els nombres rotats.
 *
 * Aquesta funció no es crida des d'assemblador.
 * Hi ha una subrutina en assemblador equivalent 'copyMatrixP1'.
 */
void copyMatrixP1_C() {

   int i,j;
   
   for (i=0; i<DIMMATRIX; i++) {
      for (j=0; j<DIMMATRIX; j++) {   
         m[i][j] = mRotated[i][j];
      }
   }
   
}


/**
 * Rotar a la dreta o a l'esquerra la matriu (m) en la direcció 
 * indicada per la variable (dir: 'L' esquerra, 'R' dreta) sobre la 
 * matriu (mRotated).
 * Si es rota a l'esquerra (dir='L') 
 * la primera fila passa a ser la quarta columna, 
 * la segona fila passa a ser la tercera columna, 
 * la tercera fila passa a ser la segona columna i 
 * la quarta fila passa a ser la primera columna.
 * Si es rota a la dreta (dir='R') 
 * la primera columna passa a ser la quarta fila, 
 * la segona columna passa a ser la tercera fila, 
 * la tercera columna passa a ser la segona fila i 
 * la quarta columna passa a ser la primera fila.
 * A l'enunciat s'explica en més detall com fer la rotació.
 * NOTA: NO és el mateix que fer la matriu transposada.
 * La matriu (m) no s'ha de modificar, 
 * els canvis s'han de fer a la matriu (mRotated).
 * Per recórrer la matriu en assemblador l'índex va de 0 (posició [0][0])
 * a 60 (posició [3][3]) amb increments de 4 perquè les dades son de 
 * tipus int(DWORD) 4 bytes.
 * Per a accedir a una posició concreta de la matriu des d'assemblador 
 * cal tindre en compte que l'índex és:(index=(fila*DIMMATRIX+columna)*4),
 * multipliquem per 4 perquè les dades son de tipus int(DWORD) 4 bytes.
 * Un cop s'ha fet la rotació, copiar la matriu (mRotated) a la matriu 
 * (mToRotate) cridant la funció copyMatrixP1_C().
 * No s'ha de mostrar la matriu.
 * 
 * Variables globals utilitzades:   
 * (m)       : Matriu on guardem els nombres del joc.
 * (mRotated): Matriu amb els nombres rotats.
 * (dir)     : Direcció de la rotació: 'L' esquerra, 'R' dreta.
 * 
 * Aquesta funció no es crida des d'assemblador.
 * Hi ha una subrutina en assemblador equivalent 'rotateMatrixLRP1'.
 */
void rotateMatrixLRP1_C() {
   
   int i,j;
   
   for (i=0; i<DIMMATRIX; i++) {
      for (j=0; j<DIMMATRIX; j++) {
         if(dir=='L') mRotated[DIMMATRIX-1-j][i] = m[i][j];
         if(dir=='R') mRotated[j][DIMMATRIX-1-i] = m[i][j];
      }
   }
   
   copyMatrixP1_C();
   
}


/**
 * Desplaça els números de cada fila de la matriu (m) a l'esquerra
 * mantenint l'ordre dels nombres i 
 * posant els zeros a la dreta si es desplaça.
 * Recórrer la matriu per files d'esquerra a dreta i de dalt a baix. 
 * Per recórrer la matriu en assemblador, l'índex va de la
 * posició 0 (posició [0][0]) a la 60 (posició [3][3]) amb increments
 * de 4 perquè les dades son de tipus int(DWORD) 4 bytes.
 * Per a accedir a una posició concreta de la matriu des d'assemblador 
 * cal tindre en compte que l'índex és:(index=(fila*DIMATRIX+columna)*4),
 * multipliquem per 4 perquè les dades son de tipus int(DWORD) 4 bytes. 
 * Si es desplaça un número (NO ELS ZEROS), s'han de comptar els
 * desplaçament incrementant la variable (shifts).
 * A cada fila, si troba un 0, mira si hi ha un número diferent de zero,
 * a la mateixa fila per posar-lo en aquella posició.
 * Si una fila de la matriu és: [0,2,0,4], quedarà 
 * [2,4,0,0] i (state = 2).
 * Els canvis s'han de fer sobre la mateixa matriu.
 * No s'ha de mostrar la matriu.
 * 
 * Variables globals utilitzades:   
 * (m)    : Matriu on guardem els nombres del joc.
 * (state): Estat del joc. (2: S'han fet moviments).
 *
 * Aquesta funció no es crida des d'assemblador.
 * Hi ha una subrutina en assemblador equivalent 'shiftNumbersLP1', 
 */
void shiftNumbersLP1_C() {
   
   int i,j,k;
   
   for (i=0; i<DIMMATRIX; i++) {
	 for (j=0; j<DIMMATRIX-1; j++) {
        if (m[i][j] == 0) {
          k = j+1;           
          while (k<DIMMATRIX && m[i][k]==0) k++;
          if (k<DIMMATRIX) {
            m[i][j]= m[i][k];
            m[i][k]= 0;
            state = 2;      
          }
        }
      }
    }
    
}
   

/**
 * Aparellar nombres de la matriu (m) cap a l'esquerra i acumular els 
 * punts (p) al marcador sumant els punts de les parelles que s'hagin fet.
 * Recórrer la matriu per files de dreta a esquerra i de baix a dalt. 
 * Quan es trobi una parella, dos caselles consecutives de la mateixa 
 * fila amb el mateix número, ajuntem la parella posant la suma de la 
 * parella a la casella de la dreta, un 0 a la casella de l'esquerra i 
 * acumularem aquesta suma a la variable (p) (punts guanyats).
 * Si una fila de la matriu és: : [4,4,2,2] quedarà [8,0,4,0] i
 * p = p + (8+4).
 * Si al final s'ha ajuntat alguna parella (p>0), posarem la variable 
 * (state) a 2 per indicar que s'ha mogut algun nombre i actualitzarem
 * la variable (score) amb els punts obtinguts de fer les parelles.
 * Per recórrer la matriu en assemblador, l'índex va de la
 * posició 0 (posició [0][0]) a la 60 (posició [3][3]) amb increments
 * de 4 perquè les dades son de tipus int(DWORD) 4 bytes.
 * Per a accedir a una posició concreta de la matriu des d'assemblador 
 * cal tindre en compte que l'índex és:(index=(fila*DimMatrix+columna)*4),
 * multipliquem per 4 perquè les dades son de tipus int(DWORD) 4 bytes. 
 * Els canvis s'han de fer sobre la mateixa matriu.
 * No s'ha de mostrar la matriu.
 * 
 * Variables globals utilitzades:   
 * (m)    : Matriu on guardem els nombres del joc.
 * (score): Punts acumulats al marcador.
 * (state): Estat del joc. (2: S'han fet alguna parella).
 *
 * Aquesta funció no es crida des d'assemblador.
 * Hi ha una subrutina en assemblador equivalent 'addPairsLP1'.
 */
void addPairsLP1_C() {
   
   int i,j;
   int p = 0;
   
  for (i=0; i<DIMMATRIX; i++) {
     for (j=0; j<DIMMATRIX-1; j++) {
       if ((m[i][j]!=0) && (m[i][j]==m[i][j+1])) {
         m[i][j]  = m[i][j]*2;
         m[i][j+1]= 0;
         p = p + m[i][j];
         j++;
       }		
     }
   }
   
   if (p > 0) {
      score = score + (long)p;
      state = 2;
   }
   
}


/**
 * Generar nova fitxa de forma aleatòria.
 * Si hi ha com a mínim una casella buida a la matriu (m) genera una  
 * fila i una columna de forma aleatòria fins que és una de les caselles 
 * buides. A continuació posa un 2 a aquella casella.
 * 
 * Variables globals utilitzades:   
 * (m): Matriu on guardem els nombres del joc.
 * 
 * Aquesta funció es crida des de C i des d'assemblador,
 * i no hi ha definida una subrutina d'assemblador equivalent.
 */
void insertTileP1_C() {
   
   int i,j,k,l;
   
   i=DIMMATRIX; // Mirem si hi ha una casella buida.
   do {
      i--;
      j=DIMMATRIX;
      do {
         j--;   
      } while ((j>0) && (m[i][j]!=0));
   } while ((i>0) && (m[i][j]!=0));
   
   //Inserim el 2 si hi ha com a mínim una casella buida.
   if (m[i][j]==0) { 
      do { // Genera files i columnes aleatòriament fins que troba
           // una posició buida
         k = rand() % 4; l = rand() % 4; }
      while( m[k][l] != 0 );
      
      m[k][l] = 2; //Posem un 2
      
   }
      
}


/**
 * Mostra un missatge a sota del tauler, al costat del marcador, segons
 * el valor de la variable (state).
 * state: 0: Hem premut la tecla 'ESC' per a sortir del joc.
 * S'espera que es premi una tecla per a continuar.
 * 
 * Variables globals utilitzades:   
 * (state)    : Estat del joc.
 * (rowScreen): Fila de la pantalla on posicionem el cursor.
 * (colScreen): Columna de la pantalla on posicionem el cursor. 
 *  
 * Aquesta funció es crida des de C i des d'assemblador,
 * i no hi ha definida una subrutina d'assemblador equivalent.
 */
void printMessageP1_C() {

   switch(state){
      case 0:
         rowScreen = 23;
         colScreen = 12;
         gotoxyP1_C();
         printf("<<<<<< EXIT: (ESC) Pressed >>>>>>");
      break;
   }
   getchP1_C();
   
}
 

/**
 * Joc del 2048
 * Funció principal del joc
 * Permet jugar al joc del 2048 cridant totes les funcionalitats.
 *
 * Pseudo codi:
 * Inicialitzar estat del joc, (state=1)
 * Mostrar el tauler de joc (cridar la funció printBoardP1_C).
 * Actualitza el contingut del Tauler de Joc i els punts que s'han fet
 * (cridar la funció updateBoardP1_C).
 * Mentre (state==1) fer
 *   Llegir una tecla (charac) cridant la funció getchP1_C. 
 *   Segons la tecla llegida cridarem a les funcions corresponents.
 *     ['i' (amunt),'j'(esquerra),'k' (avall) o 'l'(dreta)] 
 *     Rotar la matriu (m) cridant la funció rotateMatrixLRP1_C, per a 
 *     poder fer els desplaçaments dels números a l'esquerra cridant la
 *     funció shiftNumbersLP1_C i fer les parelles cridant la funció 
 *     addPairsLP1_C que també actualitza els punts que s'han sumat al 
 *     marcador (score), tornar a desplaçar els nombres a l'esquerra
 *     cridant la funció shiftNumbersLP1_C amb les parelles fetes.
 *     Si s'ha fet algun desplaçament o alguna parella (state=2).
 *     Després, tornar a rotar cridant la funció rotateMatrixLRP1_C
 *     per deixar la matriu en la posició inicial.
 *     Per a la tecla 'j' (esquerra) no cal fer rotacions, 
 *     per a la resta s'han de fer rotacions.
 *     '<ESC>' (ASCII 27) posar (state = 0) per a sortir del joc.
 *   Si no és cap d'aquestes tecles no fer res.
 *   Si s'ha fet algun desplaçament o alguna parella (state==2), generar
 *   una nova fitxa cridant la funció insertTileP1_C i posar 
 *   la variable state a 1 (state=1).
 *   Actualitza el contingut del Tauler de Joc i els punts que s'han fet
 *   cridar la funció updateBoardP1_C.
 * Fi mentre.
 * Mostrar un missatge a sota del tauler segons el valor de la variable 
 * (state) cridant la funció printMessageP1_C.
 * Sortir: 
 * S'acabat el joc.
 * 
 * Variables globals utilitzades:
 * (charac): Caràcter que llegim de teclat.
 * (state) : Estat del joc.
 *           0 : Sortir, hem premut la tecla 'ESC').
 *           1 : Continuem jugant.
 *           2 : Continuem jugant però s'han fet canvis a la matriu.
 * (dir)    : Direcció de la rotació: 'L' esquerra, 'R' dreta.
 * 
 * Aquesta funció no es crida des d'assemblador.
 * Hi ha una subrutina en assemblador equivalent 'playP1'.
 */
void playP1_C(){
   
   state = 1;               
   
   printBoardP1_C();
   updateBoardP1_C();       
   while (state == 1) {
      
     getchP1_C();
      
     switch(charac){
       case 'i': //i:(105) up
         dir = 'L';
         rotateMatrixLRP1_C();
		 
         shiftNumbersLP1_C();
         addPairsLP1_C();
         shiftNumbersLP1_C();
         
         dir = 'R';
         rotateMatrixLRP1_C();
       break;
       case 'j': //j:(106) left
         shiftNumbersLP1_C();
         addPairsLP1_C();
         shiftNumbersLP1_C();
       break;
       case 'k': //k:(107) down
         dir = 'R';
         rotateMatrixLRP1_C();
             
         shiftNumbersLP1_C();
         addPairsLP1_C(m);
         shiftNumbersLP1_C();
         
		 dir = 'L';
         rotateMatrixLRP1_C();
       break;
       case 'l': //l:(108) right
         dir = 'R';
         rotateMatrixLRP1_C();
         rotateMatrixLRP1_C();
       
         shiftNumbersLP1_C();
         addPairsLP1_C(m);
         shiftNumbersLP1_C();
         
         dir = 'L';
         rotateMatrixLRP1_C();
         rotateMatrixLRP1_C();
       break;
	   case 27: //ESC:(27) exit
		 state = 0;
	   break;
	 }
      
     if (state == 2) {     
       insertTileP1_C();    
       state = 1;
     }
     updateBoardP1_C();
   }
   printMessageP1_C();        
   
}


/**
 * Programa Principal
 * 
 * ATENCIÓ: Podeu provar la funcionalitat de les subrutines que s'han de
 * desenvolupar treient els comentaris de la crida a la funció 
 * equivalent implementada en C que hi ha sota a cada opció.
 * Per al joc complet hi ha una opció per la versió en assemblador i 
 * una opció pel joc en C.
 */
int main(void){
   
   while (charac!='0') {
     clearScreen_C();
     printMenuP1_C();    
      
      switch(charac){
         case '1':// Mostrar punts
            clearScreen_C();  
            printBoardP1_C(); 
            rowScreen = 25;
            colScreen = 20;
            gotoxyP1_C();
            printf(" Press any key ");
            rowScreen = 18;
            colScreen = 35;
            number = score;
            //=======================================================
            showNumberP1(); 
            ///showNumberP1_C();   
            //=======================================================
            getchP1_C();
         break;
         case '2': //Actualitzar el contingut del tauler.
            clearScreen_C();  
            printBoardP1_C(); 
            //=======================================================
            updateBoardP1(); 
            ///updateBoardP1_C();  
            //=======================================================
            rowScreen = 25;
            colScreen = 20;
            gotoxyP1_C();
            printf(" Press any key ");
            getchP1_C();
         break;
         case '3': //Copiar matriu mRotated a m
            clearScreen_C(); 
            printBoardP1_C();
            //===================================================
            copyMatrixP1();
            ///copyMatrixP1_C();
            //===================================================
            updateBoardP1_C();
            rowScreen = 25;
            colScreen = 20;
            gotoxyP1_C();
            printf(" Press any key ");
            getchP1_C();
         break;
         case '4': //Rotar matriu
            clearScreen_C();  
            printBoardP1_C();
            dir = 'L'; 
            //===================================================
            rotateMatrixLRP1();
            ///rotateMatrixLRP1_C();
            //===================================================
            updateBoardP1_C();
            rowScreen = 25;
            colScreen = 20;
            gotoxyP1_C();
            printf(" Press any key ");
            getchP1_C();
         break;
         case '5': //Desplaça números
            clearScreen_C();  
            printBoardP1_C();
            //===================================================
            shiftNumbersLP1(); 
            ///shiftNumbersLP1_C(); 
            //===================================================
            updateBoardP1_C(); 
            rowScreen = 25;
            colScreen = 20;
            gotoxyP1_C();
            printf(" Press any key ");
            getchP1_C();
         break;
         case '6': //Fer parelles i sumar punts
            clearScreen_C();  
            printBoardP1_C(); 
            //===================================================
            addPairsLP1();
            ///addPairsLP1_C();
            //===================================================
            updateBoardP1_C();
            rowScreen = 25;
            colScreen = 20;
            gotoxyP1_C();
            printf(" Press any key ");
            getchP1_C();
         break;
         case '8': //Joc complet Assemblador    
            clearScreen_C();
            //=======================================================
            playP1();
            //=======================================================
         break;
         case '9': //Joc complet C    
            clearScreen_C();
            //=======================================================
            playP1_C();
            //=======================================================
         break;
      }
   }
   printf("\n\n");
   
   return 0;
}
