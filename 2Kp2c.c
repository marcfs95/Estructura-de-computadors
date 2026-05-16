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


/**
 * Constants
 */
#define DIMMATRIX 4      //dimensió de la matriu
#define SIZEMATRIX DIMMATRIX*DIMMATRIX //=16


/**
 * Definició de variables globals
 */
extern  int developer;	 //Variable declarada en assemblador que indica el nom del programador


/**
 * Definició de les funcions de C
 */
void clearscreen_C();
void gotoxyP2_C(int, int);
void printchP2_C(char);
char getchP2_C();

char printMenuP2_C();
void printBoardP2_C();

void  showNumberP2_C(int, int, long);
void  updateBoardP2_C(int[DIMMATRIX][DIMMATRIX], long);
void  copyMatrixP2_C(int[DIMMATRIX][DIMMATRIX], int[DIMMATRIX][DIMMATRIX]);
void  rotateMatrixLRP2_C(int[DIMMATRIX][DIMMATRIX], char);
int   shiftNumbersLP2_C(int[DIMMATRIX][DIMMATRIX]);
int   addPairsLP2_C(int[DIMMATRIX][DIMMATRIX]);

void  insertTileP2_C(int m[DIMMATRIX][DIMMATRIX]);
short checkEndP2_C(int[DIMMATRIX][DIMMATRIX],int[DIMMATRIX][DIMMATRIX],short);
short printMessageP2_C(short);
void  playP2_C(int[DIMMATRIX][DIMMATRIX], int[DIMMATRIX][DIMMATRIX], int[DIMMATRIX][DIMMATRIX]);


/**
 * Definició de les subrutines d'assemblador que es criden des de C.
 */
extern void  showNumberP2(int, int, long);
extern void  updateBoardP2(int[DIMMATRIX][DIMMATRIX], long);
extern void  copyMatrixP2(int[DIMMATRIX][DIMMATRIX], int[DIMMATRIX][DIMMATRIX]);
extern void  rotateMatrixLRP2(int[DIMMATRIX][DIMMATRIX], char);
extern int   shiftNumbersLP2(int[DIMMATRIX][DIMMATRIX]);
extern int   addPairsLP2(int[DIMMATRIX][DIMMATRIX]);
extern short checkEndP2(int[DIMMATRIX][DIMMATRIX],int[DIMMATRIX][DIMMATRIX],short);
extern void  playP2(int[DIMMATRIX][DIMMATRIX], int[DIMMATRIX][DIMMATRIX], int[DIMMATRIX][DIMMATRIX]);


/**
 * Esborrar la pantalla
 * 
 * Variables globals utilitzades:	
 * Cap
 * 
 * Paràmetres d'entrada : 
 * Cap
 *   
 * Paràmetres de sortida: 
 * Cap
 * 
 * Aquesta funció no es crida des d'assemblador
 * i no hi ha definida una subrutina d'assemblador equivalent.
 */
void clearScreen_C(){
	
    printf("\x1B[2J");
    
}


/**
 * Situar el cursor en una fila i una columna de la pantalla
 * en funció de la fila (rowScreen) i de la columna (colScreen) 
 * rebuts com a paràmetre.
 * 
 * Variables globals utilitzades:	
 * Cap
 * 
 * Paràmetres d'entrada : 
 * rdi(edi): (rowScreen): Fila
 * rsi(esi): (colScreen): Columna
 * 
 * Paràmetres de sortida: 
 * Cap
 * 
 * S'ha definit un subrutina en assemblador equivalent 'gotoxyP2' 
 * per a poder cridar aquesta funció guardant l'estat dels registres 
 * del processador. Això es fa perquè les funcions de C no mantenen 
 * l'estat dels registres.
 * El pas de paràmetres és equivalent.
 */
void gotoxyP2_C(int rowScreen, int colScreen){
	
   printf("\x1B[%d;%dH",rowScreen,colScreen);
   
}


/**
 * Mostrar un caràcter (c) a la pantalla, rebut com a paràmetre, 
 * en la posició on està el cursor.
 * 
 * Variables globals utilitzades:	
 * Cap
 * 
 * Paràmetres d'entrada : 
 * rdi(dil): (c): Caràcter que volem mostrar
 * 
 * Paràmetres de sortida: 
 * Cap
 * 
 * S'ha definit un subrutina en assemblador equivalent 'printchP2' 
 * per a cridar aquesta funció guardant l'estat dels registres del 
 * processador. Això es fa perquè les funcions de C no mantenen 
 * l'estat dels registres.
 * El pas de paràmetres és equivalent.
 */
void printchP2_C(char c){
	
   printf("%c",c);
   
}


/**
 * Llegir una tecla i retornar el caràcter associat 
 * sense mostrar-lo per pantalla. 
 * 
 * Variables globals utilitzades:	
 * Cap
 * 
 * Paràmetres d'entrada : 
 * Cap
 * 
 * Paràmetres de sortida: 
 * rax(al): (c): Caràcter llegit de teclat
 * 
 * S'ha definit un subrutina en assemblador equivalent 'getchP2' per a
 * cridar aquesta funció guardant l'estat dels registres del processador.
 * Això es fa perquè les funcions de C no mantenen l'estat dels 
 * registres.
 * El pas de paràmetres és equivalent.
 */
char getchP2_C(){

   int c;   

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
   c=getchar();                 
    
   /*restaurar els paràmetres originals*/
   tcsetattr( STDIN_FILENO, TCSANOW, &oldt);

   /*Retornar el caràcter llegit*/
   return (char)c;
   
}


/**
 * Mostrar a la pantalla el menú del joc i demanar una opció.
 * Només accepta una de les opcions correctes del menú ('0'-'9')
 * 
 * Variables globals utilitzades:	
 * developer:((char *)&developer): variable definida en el codi assemblador.
 * 
 * Paràmetres d'entrada : 
 * Cap
 * 
 * Paràmetres de sortida: 
 * rax(al): (charac) Opció triada del menú, llegida de teclat.
 * 
 * Aquesta funció no es crida des d'assemblador
 * i no hi ha definida una subrutina d'assemblador equivalent.
 */
char printMenuP2_C(){

 	clearScreen_C();
    gotoxyP2_C(1,1);
    printf("                                    \n");
    printf("           Developed by:            \n");
	printf("        ( %s )   \n",(char *)&developer);
    printf(" __________________________________ \n");
    printf("|                                  |\n");
    printf("|         MAIN MENU 2.0            |\n");
    printf("|__________________________________|\n");
    printf("|                                  |\n");
    printf("|         1. ShowNumber            |\n");
    printf("|         2. UpdateBoard           |\n");
    printf("|         3. CopyMatrix            |\n");
    printf("|         4. RotateMatrix          |\n");
    printf("|         5. ShiftNumbers          |\n");
    printf("|         6. AddPairs              |\n");
    printf("|         7. CheckEnd              |\n");
    printf("|         8. Play Game             |\n");
    printf("|         9. Play Game C           |\n");
    printf("|         0. Exit                  |\n");
    printf("|__________________________________|\n");
    printf("|                                  |\n");
    printf("|            OPTION:               |\n");
    printf("|__________________________________|\n"); 

    char charac =' ';
    while (charac < '0' || charac > '9') {
      gotoxyP2_C(21,22);
	  charac = getchP2_C();
	  printchP2_C(charac);
	}
	return charac;
   
}


/**
 * Mostrar el tauler de joc a la pantalla. Les línies del tauler.
 * 
 * Variables globals utilitzades:	
 * Cap
 * 
 * Paràmetres d'entrada : 
 * Cap
 *   
 * Paràmetres de sortida: 
 * Cap
 * 
 * Aquesta funció es crida des de C i des d'assemblador,
 * i no hi ha definida una subrutina d'assemblador equivalent.
 */
void printBoardP2_C(){

   gotoxyP2_C(1,1);                                                  //rowScreen
   printf(" _________________________________________________  \n"); //01
   printf("|                                                  |\n"); //02
   printf("|                  2048 PUZZLE  v2.0               |\n"); //03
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
   printf("| (ESC)Exit (u)Undo (i)Up (j)Left (k)Down (l)Right |\n"); //21
   printf("|__________________________________________________|\n"); //22
   
}


/**
 * Converteix el número de la variable (num) de tipus long de 6 dígits
 * (0 <= num <= 999999), rebuda com a paràmetre,  
 * a caràcters ASCII que representen el seu valor.
 * Si (num) és més petit que 0 canviem el valor a 0, 
 * si és més gran que 999999 canviarem el valor a 999999.
 * S'ha de dividir(/) el valor entre 10,  de forma iterativa, 
 * fins obtenir el 6 dígits.
 * A cada iteració, el residu de la divisió (%) que és un valor
 * entre (0-9) indica el valor del dígit que s'han de convertir
 * a ASCII ('0' - '9') sumant '0' (48 decimal) per a poder-lo mostrar.
 * Quan el quocient sigui 0 mostrarem espais a la part no significativa.
 * Per exemple, si (num)=103 mostrarem "   103" i no "000103".
 * S'han de mostrar els dígits (caràcter ASCII) des de  la posició 
 * indicada per les variables (rowScreen) i (colScreen), rebudes com a 
 * paràmetre, posició de les unitats, cap a l'esquerra.
 * El primer dígit que obtenim són les unitats, després les desenes,
 * ..., per a mostrar el valor s'ha de desplaçar el cursor una posició
 * a l'esquerra a cada iteració.
 * Per a posicionar el cursor es crida a la funció gotoxyP2_C i per a 
 * mostrar els caràcters a la funció printchP2_C.
 * 
 * Variables globals utilitzades:	
 * Cap
 * 
 * Paràmetres d'entrada : 
 * (rowScreen) :rdi(edi): Fila de la pantalla on posicionem el cursor.
 * (colScreen) :rsi(esi): Columna de la pantalla on posicionem el cursor.
 * (num)       :rdx(rdx): Número que volem mostrar.
 * 
 * Paràmetres de sortida: 
 * Cap
 * 
 * Aquesta funció no es crida des d'assemblador.
 * A la subrutina d'assemblador equivalent 'showNumberP2',  
 * el pas de paràmetres és equivalent.
 */
 void showNumberP2_C(int rowScreen, int colScreen, long num) {
	
	char charac;
	int  i;

    if (num < 0) num = 0;
    else if (num > 999999) num = 999999;
	for (i=0;i<6;i++){
	  charac = ' ';
	  if (num > 0) {
		charac = (char)(num%10);   //residu
		num = num/10;              //quocient
		charac = charac + '0';
	  } 
	  gotoxyP2_C(rowScreen, colScreen);
	  printchP2_C(charac);
	  colScreen--;
	}
		
}


/**
 * Actualitzar el contingut del Tauler de Joc amb les dades de la 
 * matriu (m) de 4x4 de tipus int i els punts del marcador 
 * (score), rebut com a paràmetre, que s'han fet.  
 * S'ha de recórrer tota la matriu (m), i per a cada element de la matriu
 * posicionar el cursor a la pantalla i mostrar el número 
 * d'aquella posició de la matriu.
 * Recórrer tota la matriu per files d'esquerra a dreta i de dalt a baix.
 * Per recórrer la matriu en assemblador l'index va de 0 (posició [0][0])
 * a 60 (posició [3][3]) amb increments de 4 perquè les dades son de
 * tipus int(DWORD) 4 bytes.
 * Després, mostrar el marcador (score) a la part inferior del tauler,
 * fila 18, columna 35 cridant la funció showNumberP2_C.
 * Finalment posicionar el cursor a la fila 18, columna 36 cridant la 
 * funció gotoxyP2_C.
 * 
 * Variables globals utilitzades:
 * Cap
 * 
 * Paràmetres d'entrada :
 * (m)     : rdi(edi): Matriu on guardem els nombres del joc.
 * (score) : rsi(esi): Punts acumulats al marcador.
 * 
 * Paràmetres de sortida: 
 * Cap
 *  
 * Aquesta funció no es crida des d'assemblador.
 * A la subrutina d'assemblador equivalent 'updateBoardP2', 
 * el pas de paràmetres és equivalent.
 */
void updateBoardP2_C(int m[DIMMATRIX][DIMMATRIX], long score){

   int i,j;
   int rowScreen, colScreen;
   
   rowScreen = 10;
   for (i=0;i<DIMMATRIX;i++){
	  colScreen = 17;
      for (j=0;j<DIMMATRIX;j++){
         showNumberP2_C(rowScreen,colScreen, (long)m[i][j]);
         colScreen = colScreen + 9;
      }
      rowScreen = rowScreen + 2;
   }
   showNumberP2_C(18, 35, score);   
   gotoxyP2_C(18,36);
   
}


/**
 * Copiar la matriu origen (mOrigin) -segon paràmetre- sobre la matriu 
 * destinació (mDest) -primer paràmetre-.
 * La matriu origen (mOrigin) no s'ha de modificar,
 * els canvis s'ha de fer sobre la matriu destinació (mDest).
 * Recórrer tota la matriu per files d'esquerra a dreta i de dalt a baix.
 * Per recórrer la matriu en assemblador l'index va de 0 (posició [0][0])
 * a 60 (posició [3][3]) amb increments de 4 perquè les dades son de
 * tipus int(DWORD) 4 bytes.
 * Això permetrà copiar dues matrius després d'una rotació 
 * i gestionar l'opció '(u)Undo' del joc.
 * No es mostrar la matriu.
 * 
 * Variables globals utilitzades:
 * Cap
 * 
 * Paràmetres d'entrada : 
 * (mDest)   :rdi(rdi): Adreça de la matriu on guardem els nombres del joc que volem sobreescriure.
 * (mOrigin) :rsi(rsi): Adreça de la matriu on guardem els nombres del joc que volem copiar.
 * 
 * Paràmetres de sortida: 
 * Cap.
 *  
 * Aquesta funció no es crida des d'assemblador.
 * A la subrutina d'assemblador equivalent 'copyMatrixP2', 
 * el pas paràmetres és equivalent
 */
void copyMatrixP2_C(int mDest[DIMMATRIX][DIMMATRIX], int mOrig[DIMMATRIX][DIMMATRIX]) {
	
	int i,j;
	
	for (i=0; i<DIMMATRIX; i++) {
		for (j=0; j<DIMMATRIX; j++) {
			mDest[i][j]=mOrig[i][j];
		}
	}

}


/**
 * Rotar a la dreta o a l'esquerra la matriu (mToRotate) en la direcció 
 * indicada per la variable (dir: 'L' esquerra, 'R' dreta) sobre la 
 * matriu (mRotated), rebuts com a paràmetre.
 * Si es rota a l'esquerra (dir='L') 
 * la primera fila pasa a ser la primera columna,
 * la segunda fila pasa a ser la segona columna,
 * la tercera fila pasa a ser la tercera columna y
 * la quarta fila pasa a ser la quarta columna.
 * Si es rota a la dreta (dir='R') 
 * la primera columna passa a ser la quarta fila, 
 * la segona columna passa a ser la tercera fila, 
 * la tercera columna passa a ser la segona fila i 
 * la quarta columna passa a ser la primera fila.
 * A l'enunciat s'explica en més detall com fer la rotació.
 * NOTA: NO és el mateix que fer la matriu transposada.
 * La matriu (mToRotate) no s'ha de modificar, 
 * els canvis s'han de fer a la matriu (mRotated).
 * Per recórrer la matriu en assemblador l'índex va de 0 (posició [0][0])
 * a 60 (posició [3][3]) amb increments de 4 perquè les dades son de 
 * tipus int(DWORD) 4 bytes.
 * Per a accedir a una posició concreta de la matriu des d'assemblador 
 * cal tindre en compte que l'índex és:(index=(fila*DIMMATRIX+columna)*4),
 * multipliquem per 4 perquè les dades son de tipus int(DWORD) 4 bytes.
 * Un cop s'ha fet la rotació, copiar la matriu (mRotated) a la matriu 
 * (mToRotate) rebudes com a paràmetre cridant la funció copyMatrixP2_C.
 * No s'ha de mostrar la matriu.
 * 
 * Variables globals utilitzades:
 * Cap
 * 
 * Paràmetres d'entrada : 
 * (mToRotate):rdi(rdi): Adreça de la matriu on guardem els nombres del joc que volem rotar.
 * (dir)      :rsi(sil): Direcció de la rotació: 'L' esquerra, 'R' dreta.
 * 
 * Paràmetres de sortida: 
 * Cap
 *  
 * Aquesta funció no es crida des d'assemblador.
 * A la subrutina d'assemblador equivalent 'rotateMatrixRP2', 
 * el pas de paràmetres és equivalent.
 */
void rotateMatrixLRP2_C(int mToRotate[DIMMATRIX][DIMMATRIX], char dir) {
	
   int mRotated[DIMMATRIX][DIMMATRIX];
   int i,j;

   for (i=0; i<DIMMATRIX; i++) {
      for (j=0; j<DIMMATRIX; j++) {
         if(dir=='L') mRotated[DIMMATRIX-1-j][i] = mToRotate[i][j];
         if(dir=='R') mRotated[j][DIMMATRIX-1-i] = mToRotate[i][j];
      }
   }
	
   copyMatrixP2_C(mToRotate, mRotated);
	
}


/**
 * Desplaça els números de cada fila de la matriu (mShift) a l'esquerra
 * rebuda com a paràmetre, mantenint l'ordre dels nombres i posant 
 * els zeros a la dreta si es desplaça.
 * Recórrer la matriu per files d'esquerra a dreta i de dalt a baix.  
 * Per recórrer la matriu en assemblador, l'índex va de la
 * posició 0 (posició [0][0]) a la 60 (posició [3][3]) amb increments
 * de 4 perquè les dades son de tipus int(DWORD) 4 bytes.
 * Per a accedir a una posició concreta de la matriu des d'assemblador 
 * cal tindre en compte que l'índex és:(index=(fila*DIMATRIX+columna)*4),
 * multipliquem per 4 perquè les dades son de tipus int(DWORD) 4 bytes. 
 * A cada fila, si troba un 0, mira si hi ha un número diferent de zero,
 * a la mateixa fila per posar-lo en aquella posició.
 * Si es desplaça un número (NO ELS ZEROS), s'han de comptar els
 * desplaçament incrementant la variable (shifts).
 * Si una fila de la matriu és: [0,2,0,4] i (shifts = 0), quedarà 
 * [2,4,0,0] i (shifts = 2).
 * Retornem el valor de la variable (shifts) per a indicar el número
 * de desplaçaments que s'han fet.
 * Els canvis s'han de fer sobre la mateixa matriu.
 * No s'ha de mostrar la matriu.
 * 
 * Variables globals utilitzades:
 * Cap
 * 
 * Paràmetres d'entrada : 
 * (mShift) :rdi(rdi): Adreça de la matriu on guardem els nombres del joc que volem desplaçar.
 * 
 * Paràmetres de sortida: 
 * (shifts) :rax(eax): Desplaçaments que s'han fet.
 *  
 * Aquesta funció no es crida des d'assemblador.
 * A la subrutina d'assemblador equivalent 'shiftNumbersLP2', 
 * el pas de paràmetres és equivalent.
 */
int shiftNumbersLP2_C(int mShift[DIMMATRIX][DIMMATRIX]) {
	
   int i,j,k;
   int shifts=0;
	
   for (i=0; i<DIMMATRIX; i++) {
		for (j=0; j<DIMMATRIX-1; j++) {
			if (mShift[i][j] == 0) {
				k = j+1;
				while (k<DIMMATRIX && mShift[i][k]==0) k++;
				if (k<DIMMATRIX) {
					mShift[i][j]=mShift[i][k];
					mShift[i][k]= 0; 
					shifts++;
				}
			}		
		}
	}

   return shifts;
	
}
	

/**
 * Aparellar nombres iguals de la matriu (mPairs) cap a l'esquerra, 
 * rebuda com a paràmetre, i acumular els punts al marcador sumant els 
 * punts (p) de les parelles que s'hagin fet.
 * Recórrer la matriu per files d'esquerra a dreta i de dalt a baix.
 * Quan es trobi una parella, dos caselles consecutives de la mateixa 
 * fila amb el mateix número, ajuntem la parella posant la suma de la 
 * parella a la casella de l'esquerra, un 0 a la casella de la dreta i 
 * acumularem aquesta suma a la variable (p) (punts guanyats).
 * Si una fila de la matriu és: [4,4,2,2] quedarà [8,0,4,0] i
 * p = p + (8+4).
 * Retornarem els punts (p) obtinguts de fer les parelles.
 * Per recórrer la matriu en assemblador, l'índex va de la
 * posició 0 (posició [0][0]) a la 60 (posició [3][3]) amb increments
 * de 4 perquè les dades son de tipus int(DWORD) 4 bytes.
 * Per a accedir a una posició concreta de la matriu des d'assemblador 
 * cal tindre en compte que l'índex és:(index=(fila*DIMMATRIX+columna)*4),
 * multipliquem per 4 perquè les dades son de tipus int(DWORD) 4 bytes.
 * Els canvis s'han de fer sobre la mateixa matriu.
 * No s'ha de mostrar la matriu.
 * 
 * Variables globals utilitzades:
 * Cap
 * 
 * Paràmetres d'entrada : 
 * (mPairs) :rdi(edi): Adreça de la matriu on guardem els nombres del joc que volem fer parelles.
 * 
 * Paràmetres de sortida: 
 * (p): rax(eax): Punts  de les parelles que s'hagin fet.
 *  
 * Aquesta funció no es crida des d'assemblador.
 * A la subrutina d'assemblador equivalent 'addPairsLP2', 
 * el pas de paràmetres és equivalent.
 */
int addPairsLP2_C(int mPairs[DIMMATRIX][DIMMATRIX]) {
	
   int i,j;
   int p=0;
	
   for (i=0; i<DIMMATRIX; i++) {
     for (j=0; j<DIMMATRIX-1; j++) {
       if ((mPairs[i][j]!=0) && (mPairs[i][j]==mPairs[i][j+1])) {
         mPairs[i][j]  = mPairs[i][j]*2;
         mPairs[i][j+1]= 0;
         p = p + mPairs[i][j];
         j++;
       }		
     }
   }
   
   return p;
	
}


/**
 * Verificar si s'ha arribat a 2048 o si no es pot fer algun moviment.
 * Si hi ha el nombre 2048 a la matriu (m), canviar 
 * l'estat a 4 (state=4) per indicar que s'ha guanyat (WIN!).
 * Si no hem guanyat, mirar si es pot fer algun moviment, 
 * Si no es pot fer cap moviment canviar  l'estat a 5 (state=5) per a
 * indicar que s'ha perdut (GAME OVER!!!).
 * Recórrer la matriu (m) per files de dreta a esquerra i de baix a dalt
 * comptant les caselles buides i mirant si hi ha el nombre 2048. 
 * Si hi ha el número 2048 posar (status=4) i acabar.
 * Si no hi ha el número 2048 i no hi ha caselles buides mirar si es pot
 * fer algun aparellament en horitzontal o en vertical. Per fer-ho, cal 
 * copiar la matriu (m) sobre la matriu (mAux) cridant la funció 
 * copyMatrixP2_C, fer parelles a la matriu (mAux) per a mirar si es 
 * poden fer parelles en horitzontal cridant la funció addPairsLP2_C i 
 * guardar els punts obtinguts, rotar la matriu (mAux) cridant la
 * funció rotateMatrixLRP2_C i tornar a fer parelles a la matriu (mAux) 
 * per mirar si es poden fer  parelles en vertical cridant la funció 
 * addPairsLP2_C i acumular els punts obtinguts amb els punt 
 * obtinguts abans, si els punts acumulats són 0, vol dir que no es 
 * poden fer parelles i s'ha de posar l'estat del joc a 5 (status=5).
 * No es pot modificar ni la matriu (m), ni la matriu (mUndo).
 * 
 * Variables globals utilitzades:
 * Cap
 * 
 * Paràmetres d'entrada : 
 * (m)       :rdi(rdi): Adreça de la matriu on guardem els nombres del joc.
 * (mAux)    :rsi(rsi): Adreça de la matriu on copiem la matriu (m) per a comprovar-la.
 * (state)   :rdx(di) : Estat del joc.
 * 
 * Paràmetres de sortida: 
 * (state)   :rax(ax) : Estat del joc.
 *  
 * Aquesta funció no es crida des d'assemblador.
 * A la subrutina d'assemblador equivalent 'checkEndP2', 
 * el pas de paràmetres és equivalent.
 */
short checkEndP2_C(int m[DIMMATRIX][DIMMATRIX], int mAux[DIMMATRIX][DIMMATRIX], short state) {
	
	int i,j;
	int zeros=0;
	int pairs=0;
		
	i=DIMMATRIX;
	do {
		i--;
		j=DIMMATRIX;
		do {
			j--;
			if (m[i][j] == 0 ) zeros++;
			if (m[i][j] == 2048) state=4;
		} while ((j>0) && (m[i][j]!=2048));
		
	} while ((i>0) && (m[i][j]!=2048));

	if ((state!= 4) && (zeros == 0)) {
		copyMatrixP2_C(mAux,m);
		pairs = addPairsLP2_C(mAux);
		rotateMatrixLRP2_C(mAux,'R');
		pairs = pairs + addPairsLP2_C(mAux);
		if (pairs==0) state = 5;	
	}
	
	return state;
} 


/**
 * Generar nova fitxa de forma aleatòria.
 * Si hi ha com a mínim una casella buida a la matriu (m) genera una 
 * fila i una columna de forma aleatòria fins que és una de les caselles 
 * buides. 
 * A continuació generar un nombre aleatori per decidir si la nova fitxa 
 * ha de ser un 2 (90% dels casos) o un 4 (10% dels casos).
 * 
 * Variables globals utilitzades:
 * Cap
 * 
 * Paràmetres d'entrada : 
 * (m) :rdi(edi): Adreça de la matriu on guardem els nombres del joc.
 * 
 * Paràmetres de sortida: 
 * Cap
 *  
 * S'ha definit un subrutina en assemblador equivalent 'insertTileP2' per a
 * cridar aquesta funció guardant l'estat dels registres del processador.
 * Això es fa perquè les funcions de C no mantenen l'estat dels 
 * registres.
 * El pas de paràmetres és equivalent.
 */
void insertTileP2_C(int m[DIMMATRIX][DIMMATRIX]) {
	
	int i,j,k,l,r;
	
	i=DIMMATRIX; // Mirem si hi ha una casella buida.
	do {
		i--;
		j=DIMMATRIX;
		do {
			j--;	
		} while ((j>0) && (m[i][j]!=0));
	} while ((i>0) && (m[i][j]!=0));
	
	//Inserim el 2 o el 4 si hi ha com a mínim una casella buida.
	if (m[i][j]==0) { 
		do { // Genera files i columnes aleatòriament fins que troba
			 // una posició buida
			k = rand() % 4; l = rand() % 4; }
		while( m[k][l] != 0 );
		
		//Decidim si posem un 2 o un 4
		r = rand() % 100;
		if( r < 90 ) {
			m[k][l] = 2;
		} else {
			m[k][l] = 4;
		}
	}

}


/**
 * Mostrar un missatge a sota del tauler segons el valor de la variable 
 * (state).
 * state: 0: Hem premut la tecla 'ESC' per a sortir del joc.
 * 		  1: Continuem jugant.
 *        2: Continuem jugant però hi han hagut canvis a la matriu.
 *        3: Desfer últim moviment
 * 		  4: Guanyat, ja tenim la fitxa 2048.
 * 		  5: Perdut, no es pot fer cap moviment.
 * S'espera que es premi una tecla per a continuar.
 * 
 * Si s'ha perdut (state=5) es dona l'opció de fer un darrer 'Undo'
 * prement la tecla 'u' per a recuperar l'estat anterior i provar de 
 * continuar jugant (state=3). Si es prem una altra tecla es surt del joc.
 * 
 * Variables globals utilitzades:
 * Cap
 * 
 * Paràmetres d'entrada : 
 * (state) :rdi(di): Estat del joc.
 * 
 * Paràmetres de sortida: 
 * Cap
 * 
 * S'ha definit un subrutina en assemblador equivalent 'printMessageP2' per a
 * cridar aquesta funció guardant l'estat dels registres del processador.
 * Això es fa perquè les funcions de C no mantenen l'estat dels 
 * registres.
 * El pas de paràmetres és equivalent.
 */
short printMessageP2_C(short state) {

   switch(state){
     case 0:
       gotoxyP2_C(23,12);
       printf("<<<<<< EXIT: (ESC) Pressed >>>>>>");
       getchP2_C();
       break;
     case 4:
       gotoxyP2_C(23,12);
       printf("++++++ 2048!!!  YOU  W I N ++++++");
       getchP2_C();
       break;
     case 5:
       gotoxyP2_C(23,12);
       printf("---- G A M E   O V E R ! ! ! ----");
       gotoxyP2_C(24,12);
       printf("---- (u)Undo  (Any key) EXIT ----");
       char c;
        c = getchP2_C();
		if (c == 'u') {
          gotoxyP2_C(23,12);
          printf("                                  ");
          gotoxyP2_C(24,12);
          printf("                                  ");
          state=3;
       }
       break;
   }
   return state;
}
 

/**
 * Joc del 2048
 * Funció principal del joc
 * Permet jugar al joc del 2048 cridant totes les funcionalitats.
 *
 * Pseudo codi:
 * Inicialitzar estat del joc, (state=1).
 * Mostrar el tauler de joc (cridar la funció printBoardP2_C).
 * Actualitza el contingut del Tauler de Joc i els punts que s'han fet
 * (cridar la funció updateBoardP2_C).
 * Mentre (state==1) fer:
 *   Copiar la matriu (m) sobre la matriu (mAux) cridant la funció 
 *   copyMatrixP2_C i copiar els punts (score) sobre (scoreAux).
 *   Llegir una tecla (c) cridant la funció getchP2_C. 
 *   Segons la tecla llegida cridarem a les funcions corresponents.
 *     ['i' (amunt),'j'(esquerra),'k' (avall) o 'l'(dreta)] 
 *     Rotar la matriu (m) cridant la funció rotateMatrixLRP2_C, per a 
 *     poder fer els desplaçaments dels números a l'esquerra cridant 
 *     la funció shiftNumbersLP2_C i fer les parelles cridant 
 *     la funció addPairsLP2_C que també actualitza els punts (p) que 
 *     s'han de sumar al marcador (score), tornar a desplaçar 
 *     els nombres a l'esquerra cridant la funció shiftNumbersLP2_C 
 *     amb les parelles fetes.
 *     Després, tornar a rotar cridant la funció rotateMatrixLRP1_C
 *     per deixar la matriu en la posició inicial.
 *     Per a la tecla 'j' (esquerra) no cal fer rotacions, 
 *     per a la resta s'han de fer rotacions.
 *     'u'     Posar (state = 3) per a recuperar l'estat anterior.
 *     '<ESC>' (ASCII 27) posar (state ='0) per a sortir del joc.
 *   Si no és cap d'aquestes tecles no fer res.
 *   Actualitzar el marcador (score) amb el punt de les parelles fetes 
 *   (score = score + p)
 *   Si hem desplaçat algun número o hem fet alguna parella 
 *   (((s1>0) || (p>0) || (s2>0))), copiar l'estat del joc que hem 
 *   guardat a (mAux i scoreAux) a (mUndo i scoreUndo) per a poder fer 
 *   l'Undo (recuperar estat anterior) copiant (mAux) sobre (mUndo) 
 *   cridant a la funció copyMatrixP2_C i fent (scoreUndo = scoreAux). 
 *   Generar una nova fitxa cridant la funció insertTileP2_C i posar 
 *   la variable state a 1 (state=1).
 *   Actualitza el contingut del Tauler de Joc i els punts que s'han fet
 *   cridant la funció updateBoardP2_C.
 *   Verificar si s'ha arribat a 2048 o si es poder fer moviments
 *   cridant la funció checkEndP2_C.
 *   Mostrar un missatge a sota del tauler segons el valor de la variable 
 *   (state) cridant la funció printMessageP2_C.
 *   Si hem de recuperar l'estat anterior (state=3), copiar l'estat 
 *   anterior del joc que tenim a (mUndu i scoreUndu) sobre (m i score)
 *   cridant a la funció copyMatrixP2_C i fent (score = scoreUndo), 
 *   posar la variable state a 1 (state=1) i actualitza el contingut 
 *   del Tauler de Joc i els punts que s'han fet cridant la funció 
 *   updateBoardP2_C.
 * Fi mentre.
 * Sortir: 
 * S'acabat el joc.
 * 
 * Variables globals utilitzades:
 * Cap
 * 
 * Paràmetres d'entrada : 
 * (m)     :rdi(rdi): Adreça de la matriu on guardem els nombres del joc.
 * (mAux)  :rsi(rsi): Adreça de la matriu on copiem la matriu (m) per a comprovar-la.
 * (mUndu) :rdx(rdx): Adreça de la matriu on guardem el darrer moviment per poder tornar enrere.
 * 
 * Paràmetres de sortida: 
 * Cap
 */
void playP2_C(int m[DIMMATRIX][DIMMATRIX],int mAux[DIMMATRIX][DIMMATRIX],int mUndo[DIMMATRIX][DIMMATRIX]){
   short state = 1;//0: Sortir, hem premut la tecla 'ESC' per a sortir.
                   //1: Continuem jugant.
                   //2: Continuem jugant però hi han hagut canvis a la matriu.
                   //3: Desfer últim moviment.
	               //4: Guanyat, s'ha obtenido la casilla 2048.
                   //5: Perdut, no es poden fer moviments.
			    	     
   long score     = 290500;
   long scoreAux  = 0;
   long scoreUndo = 1;
   
   int s1, s2, p;
   char c;   			   
   
   printBoardP2_C();
   updateBoardP2_C(m, score);
          
   while (state == 1) {
	 copyMatrixP2_C(mAux,m);  
	 scoreAux = score;

     c = getchP2_C();
     
     s1 = 0;
     p  = 0;
     s2 = 0;
     switch(c){
       case 'i': //i:(105) up
         rotateMatrixLRP2_C(m,'L');
		 
         s1 = shiftNumbersLP2_C(m);
         p  = addPairsLP2_C(m);
         s2 = shiftNumbersLP2_C(m);
                  
         rotateMatrixLRP2_C(m,'R');
		 
       break;
       case 'j': //j:(106) left
         s1 = shiftNumbersLP2_C(m);
         p  = addPairsLP2_C(m);
         s2 = shiftNumbersLP2_C(m);
         
       break;
       case 'k': //k:(107) down
         rotateMatrixLRP2_C(m,'R');
             
         s1 = shiftNumbersLP2_C(m);
         p  = addPairsLP2_C(m);
         s2 = shiftNumbersLP2_C(m);
         
		 rotateMatrixLRP2_C(m,'L');
       break;
       case 'l': //l:(108) right
         rotateMatrixLRP2_C(m,'R');
         rotateMatrixLRP2_C(m,'R');
       
         s1 = shiftNumbersLP2_C(m);
         p  = addPairsLP2_C(m);
         s2 = shiftNumbersLP2_C(m);
         
         rotateMatrixLRP2_C(m,'L');
         rotateMatrixLRP2_C(m,'L');
       
       break;  
	   case 'u': //u:(117) Undu
         state = 3;
	   break;
	   case 27: //ESC:(27) exit
		 state = 0;
	   break;
	 }
	 
	 score = score + (long)p;
	 
     if ( (s1>0) || (p>0) || (s2>0) ) { //(state == 2) {	  
       copyMatrixP2_C(mUndo, mAux);
       scoreUndo = scoreAux;
       insertTileP2_C(m);	  
       state = 1;
	 }
	 
     updateBoardP2_C(m, score);
	 state = checkEndP2_C(m, mAux, state);
	 state = printMessageP2_C(state);
	 
	 if (state == 3) {	 
	   copyMatrixP2_C(m, mUndo);
       score = scoreUndo;
       state = 1;
       updateBoardP2_C(m, score);
	 }     
	 	
  }

}


/**
 * Programa Principal
 * 
 * ATENCIÓ: A cada opció es crida a una subrutina d'assemblador.
 * A sota hi ha comentada la funció en C equivalent que us donem feta 
 * per si voleu veure com funciona, per al joc complet hi ha una opció 
 * per cada cas.
 */
int main(){   
   // Matriu 4x4 on guardarem els números del joc
   // Accés a les matrius en C: utilitzem fila (0..[DIMMATRIX-1]) i 
   // columna(0..[DIMMATRIX-1]) (m[fila][columna]).
   // Accés a les matrius en assemblador: S'hi accedeix com si fos un vector 
   // on indexMat (0..[DIMMATRIX*DIMMATRIX-1]). 
   // indexMat=((fila*DIMMATRIX)+(columna))*4 (4 perquè la matriu és de tipus int).
   // DWORD[M+indexMat] (DWORD perquè és de tipus int) 
   // (indexMat ha de ser un registre de tipus long/QWORD:RAX,RBX,..,RSI,RDI,..,R15).
   int m[DIMMATRIX][DIMMATRIX]        = { {    8,    8,    32,    32},
                                          {    4,   32,   128,    64},
                                          {    0,    0,   256,   128},
                                          {    0,    4,   512,  1024} };

   int mAux[DIMMATRIX][DIMMATRIX]     = { {    0,    0,     0,     0},
                                          {    0,    0,     0,     0},
                                          {    0,    0,     0,     0},
                                          {    0,    0,     0,     0} };
                                    
   int mUndo[DIMMATRIX][DIMMATRIX]    = { {    0,    1,     3,     7},
                                          {   15,   31,    63,   127},
                                          {  255,  511,  1023,  2047},
                                          { 4095, 8191, 16383, 32767},};

   long score     = 123456;
   long scoreAux  = 0;
   long scoreUndo = 1;
   short state = 1;
   
   char op=' ';
   char c;
   
   while (op!='0') {
	  op = printMenuP2_C();
      
      switch(op){
         case '1':// Mostrar punts
            clearScreen_C();  
            printBoardP2_C();   
            gotoxyP2_C(25, 20);
            printf(" Press any key ");
            //=======================================================
            showNumberP2(18, 35, 1000000);       
            ///showNumberP2_C(18, 35 , 1000000);   
            //=======================================================
            getchP2_C();
         break;
         case '2': //Actualitzar el contingut del tauler.
            clearScreen_C();  
            printBoardP2_C(); 
            //=======================================================
            updateBoardP2(m, score);
            ///updateBoardP2_C(m, score); 
            //=======================================================
            gotoxyP2_C(25, 20);
            printf("Press any key ");
            getchP2_C();
         break;
         case '3': //Copiar matriu.
            clearScreen_C();  
            printBoardP2_C(); 
            int scoreUndu = 500;
            //=======================================================
            copyMatrixP2(m, mUndo);
            ///copyMatrixP2_C(m, mUndo);
            //=======================================================
            updateBoardP2_C(m, scoreUndu);
            gotoxyP2_C(25, 20);
			printf("Press any key ");
	        getchP2_C();
         break;
         case '4': //Rotar matriu
            clearScreen_C();  
            printBoardP2_C(); 
            //===================================================
            rotateMatrixLRP2(m,'L');
			///rotateMatrixLRP2_C(m, 'L');
			//===================================================
            updateBoardP2_C(m, score);
            gotoxyP2_C(25, 20);
			printf("Press any key ");
	        getchP2_C();
          break;
          case '5': //Desplaça números
            clearScreen_C();  
            printBoardP2_C(); 
            //===================================================
            shiftNumbersLP2(m);
			///shiftNumbersLP2_C(m);
			//===================================================
            updateBoardP2_C(m, score);
            gotoxyP2_C(25, 20);
			printf("Press any key ");
	        getchP2_C();
          break;
          case '6': //Fer parelles i sumar punts
            clearScreen_C();  
            printBoardP2_C();   
            score = 1000;
            //===================================================
			score = score + addPairsLP2(m);
			///score = score + addPairsLP2_C(m);
			//===================================================
			updateBoardP2_C(m, score);
			gotoxyP2_C(25, 20);
			printf("Press any key ");
	        getchP2_C();
         break;
         case '7': //Verificar si hi ha el 2048 o si es pot fer algun moviment.
            clearScreen_C();        
            printBoardP2_C();       
            updateBoardP2_C(m, score); 
            //===================================================
			state = checkEndP2(m, mAux, state);
			///state = checkEndP2_C(m, mAux, state);
			//===================================================
			state = printMessageP2_C(state);
			if ((state!='4') && (state!='5')) {
			   gotoxyP2_C(25, 20);
			   printf("Press any key ");
	           getchP2_C();
	        }
         break;
         case '8': //Joc complet Assemblador
           clearScreen_C(); 
           //=======================================================
           playP2(m, mAux, mUndo);
           //=======================================================
         break;
         case '9': //Joc complet C 
           clearScreen_C(); 
           //=======================================================
           playP2_C(m, mAux, mUndo);
           //=======================================================
         break;
      }
   }
   printf("\n");
   
   return 0;
   
}
