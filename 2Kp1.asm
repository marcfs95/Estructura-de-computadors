section .note.GNU-stack noalloc noexec nowrite progbits
section .data               
;Canviar Nom i Cognom per les vostres dades.
developer db "_Marc_ _Frau_",0

;Constants que també estan definides en C.
DIMMATRIX    equ 4      
SIZEMATRIX   equ DIMMATRIX*DIMMATRIX ;=16

section .text        
;Variables definides en Assemblador.
global developer                        

;Subrutines d'assemblador que es criden des de C.
global showNumberP1, updateBoardP1, copyMatrixP1;, Eliminam sa coma perquè NASM dona warning
global rotateMatrixLRP1, shiftNumbersLP1, addPairsLP1
global playP1

;Variables globales definides en C.
extern rowScreen, colScreen, charac, state
extern m, mRotated, number, score, dir

;Funcions de C que es criden des de assemblador
extern clearScreen_C, gotoxyP1_C, getchP1_C, printchP1_C
extern printBoardP1_C, insertTileP1_C, printMessageP1_C


;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;; ATENCIÓ: Recordeu que en assemblador les variables i els paràmetres 
;;   de tipus 'char' s'han d'assignar a registres de tipus  
;;   BYTE (1 byte): al, ah, bl, bh, cl, ch, dl, dh, sil, dil, ..., r15b
;;   les de tipus 'short' s'han d'assignar a registres de tipus 
;;   WORD (2 bytes): ax, bx, cx, dx, si, di, ...., r15w
;;   les de tipus 'int' s'han d'assignar a registres de tipus 
;;   DWORD (4 bytes): eax, ebx, ecx, edx, esi, edi, ...., r15d
;;   les de tipus 'long' s'han d'assignar a registres de tipus 
;;   QWORD (8 bytes): rax, rbx, rcx, rdx, rsi, rdi, ...., r15
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;
;; Les subrutines en assemblador que heu d'implementar són:
;;   showNumberP1, updateBoardP1, copyMatrixP1,  
;;   rotateMatrixLRP1, shiftNumbersLP1, addPairsLP1.
;;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;


;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Aquesta subrutina es dóna feta. NO LA PODEU MODIFICAR.
; Situar el cursor a la fila indicada per la variable (rowScreen) i a 
; la columna indicada per la variable (colScreen) de la pantalla,
; cridant la funció gotoxyP1_C.
; 
; Variables globals utilitzades:   
; (rowScreen): Fila de la pantalla on posicionem el cursor.
; (colScreen): Columna de la pantalla on posicionem el cursor.
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
gotoxyP1:
   push rbp
   mov  rbp, rsp
   ;guardem l'estat dels registres del processador perquè
   ;les funcions de C no mantenen l'estat dels registres.
   push rax
   push rbx
   push rcx
   push rdx
   push rsi
   push rdi
   push r8
   push r9
   push r10
   push r11
   push r12
   push r13
   push r14
   push r15

   call gotoxyP1_C
 
   ;restaurar l'estat dels registres que s'han guradat a la pila.
   pop r15
   pop r14
   pop r13
   pop r12
   pop r11
   pop r10
   pop r9
   pop r8
   pop rdi
   pop rsi
   pop rdx
   pop rcx
   pop rbx
   pop rax

   mov rsp, rbp
   pop rbp
   ret


;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Aquesta subrutina es dóna feta. NO LA PODEU MODIFICAR.
; Mostrar un caràcter guardat a la variable (charac) a la pantalla, 
; en la posició on està el cursor, cridant la funció printchP1_C.
; 
; Variables globals utilitzades:   
; (charac): Caràcter que volem mostrar.
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
printchP1:
   push rbp
   mov  rbp, rsp
   ;guardem l'estat dels registres del processador perquè
   ;les funcions de C no mantenen l'estat dels registres.
   push rax
   push rbx
   push rcx
   push rdx
   push rsi
   push rdi
   push r8
   push r9
   push r10
   push r11
   push r12
   push r13
   push r14
   push r15

   call printchP1_C
 
   ;restaurar l'estat dels registres que s'han guradat a la pila.
   pop r15
   pop r14
   pop r13
   pop r12
   pop r11
   pop r10
   pop r9
   pop r8
   pop rdi
   pop rsi
   pop rdx
   pop rcx
   pop rbx
   pop rax

   mov rsp, rbp
   pop rbp
   ret
   

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Aquesta subrutina es dóna feta. NO LA PODEU MODIFICAR.
; Llegir una tecla i guarda el caràcter associat a la variable (charac)
; sense mostrar-la per pantalla, cridant la funció getchP1_C. 
; 
; Variables globals utilitzades:   
; (charac): Caràcter que llegim de teclat.
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
getchP1:
   push rbp
   mov  rbp, rsp
   ;guardem l'estat dels registres del processador perquè
   ;les funcions de C no mantenen l'estat dels registres.
   push rax
   push rbx
   push rcx
   push rdx
   push rsi
   push rdi
   push r8
   push r9
   push r10
   push r11
   push r12
   push r13
   push r14
   push r15

   call getchP1_C
 
   ;restaurar l'estat dels registres que s'han guradat a la pila.
   pop r15
   pop r14
   pop r13
   pop r12
   pop r11
   pop r10
   pop r9
   pop r8
   pop rdi
   pop rsi
   pop rdx
   pop rcx
   pop rbx
   pop rax
   
   mov rsp, rbp
   pop rbp
   ret 
   

;;;;;
; Converteix el número de la variable (number) de tipus long de 6 dígits
; (0 <= number <= 999999) a caràcters ASCII que representen el seu valor.
; Si (num) és més petit que 0 canviem el valor a 0, 
; si és més gran que 999999 canviarem el valor a 999999.
; S'ha de dividir(/) el valor entre 10,  de forma iterativa, 
; fins obtenir el 6 dígits.
; A cada iteració, el residu de la divisió (%) que és un valor
; entre (0-9) indica el valor del dígit que s'han de convertir
; a ASCII ('0' - '9') sumant '0' (48 decimal) per a poder-lo mostrar.
; Quan el quocient sigui 0 mostrarem espais a la part no significativa.
; Per exemple, si (number)=103 mostrarem "   103" i no "000103".
; S'han de mostrar els dígits (caràcter ASCII) des de  la posició 
; indicada per les variables (rowScreen) i (colScreen)
; posició de les unitats, cap a l'esquerra.
; El primer dígit que obtenim són les unitats, després les desenes,
; ..., per a mostrar el valor s'ha de desplaçar el cursor una posició
; a l'esquerra a cada iteració.
; Per a posicionar el cursor es crida a la subrutina gotoxyP1 i per a 
; mostrar els caràcters a la subrutina printchP1.
; 
; Variables globals utilitzades:   
; (number)   : Número que volem mostrar.
; (rowScreen): Fila de la pantalla on posicionem el cursor.
; (colScreen): Columna de la pantalla on posicionem el cursor.
; (charac)   : Caràcter a escriure a pantalla.
;;;;;
showNumberP1:
   push rbp
   mov  rbp, rsp
   ;Guardam l'estat dels registres que modificam dins aquesta subrutina,
   ;per no rompre res quan tornam al codi que l'ha cridada.
   push rax
   push rbx
   push rcx
   push rdx

   ;PAS 1)
   ;Agafam es numero global que hem de mostrar.
   ;Aquesta rutina sempre pinta 6 caràcters, així que primer el deixam
   ;dins el rang valid [0..999999].
   mov rax, QWORD[number] ;numero que volem pintar
   cmp rax, 0
   jge sn_check_max
   xor rax, rax ;si surt negatiu, el deixam a 0
   jmp sn_start
sn_check_max:
   cmp rax, 999999
   jle sn_start
   mov rax, 999999 ;si es massa gros, topall a 999999

sn_start:
   ;PAS 2)
   ;Sempre pintam 6 posicions.
   ;Si es numero té menys digits, es llocs de l'esquerra seran espais.
   mov rcx, 6 ;6 digits fixes
sn_loop:
   ;PAS 3)
   ;Per defecte posam espai.
   ;Només si encara queden digits (rax > 0) feim divisió per 10 i
   ;agafam es residu com a digit actual.
   mov BYTE[charac], ' '   ;d'entrada posam espai
   cmp rax, 0
   jle sn_print
   xor rdx, rdx
   mov rbx, 10
   ;es residu (rdx) es es digit actual (unitats, desenes...)
   div rbx  ;queda quocient a rax i residu a rdx
   add dl, '0' ;ho passam a ASCII per imprimir es caràcter
   mov BYTE[charac], dl
sn_print:
   call gotoxyP1  ;col·locam es cursor
   call printchP1 ;pintam es caracter
   dec DWORD[colScreen] ;una columna cap a s'esquerra
   loop sn_loop

   sn_end: 
   ;Restauram l'estat dels registres que hem guardat a la pila.
   pop rdx
   pop rcx
   pop rbx
   pop rax
   
   mov rsp, rbp
   pop rbp
   ret


;;;;;
; Actualitzar el contingut del Tauler de Joc amb les dades de la 
; matriu (m) de 4x4 de tipus int i els punts del marcador 
; (score) que s'han fet.  
; S'ha de recórrer tota la matriu (m), i per a cada element de la matriu
; posicionar el cursor a la pantalla i mostrar el nombre d'aquella
; posició de la matriu.
; Recórrer tota la matriu per files d'esquerra a dreta i de dalt a baix.
; Per recórrer la matriu en assemblador l'index va de 0 (posició [0][0])
; a 60 (posició [3][3]) amb increments de 4 perquè les dades son de
; tipus int(DWORD) 4 bytes.
; Després, mostrar el marcador (score) a la part inferior del tauler,
; fila 18, columna 35 cridant la subrutina showNumberP1.
; Finalment posicionar el cursor a la fila 18, columna 36 cridant la 
; subrutina gotoxyP1.
;  
; Variables globals utilitzades:   
; (rowScreen): Fila de la pantalla on posicionem el cursor.
; (colScreen): Columna de la pantalla on posicionem el cursor.
; (m)        : Matriu on guardem els nombres del joc.
; (score)    : Punts acumulats al marcador.
; (number)   : Número que volem mostrar.
;;;;;  
updateBoardP1:
   push rbp
   mov  rbp, rsp
   ;Guardam es registres que modificam dins sa subrutina
   ;i que no s'empren per tornar valors.
   push rax
   push rbx
   push rcx
   push rdx

   ;rowScreenAux = 10 (primera fila des tauler)
   mov ecx, 10
   ;indexMat = 0 (índex lineal de sa matriu m)
   xor r8d, r8d
ub_row_loop:
   ;colScreenAux = 17 (primera columna visible)
   mov edx, 17
   ;Comptador de columnes (4)
   mov ebx, DIMMATRIX
ub_col_loop:
   ;Llegim m[indexMat]
   mov eax, DWORD [m+r8]
   ;Convertim int -> long per mostrar-lo amb showNumberP1
   movsxd rax, eax
   mov QWORD [number], rax

   ;Posició de pantalla on mostrarem es número
   mov DWORD[rowScreen], ecx
   mov DWORD[colScreen], edx
   call showNumberP1

   ;Següent columna visual i següent element de sa matriu
   add edx, 9
   add r8d, 4

   ;Repetim fins acabar ses 4 columnes
   dec ebx
   jnz ub_col_loop

   ;Següent fila visual
   add ecx, 2
   ;Si encara no hem recorregut tota sa matriu, continuam
   cmp r8d, SIZEMATRIX*4
   jl ub_row_loop

   ;Mostram s'score
   mov rax, QWORD[score]
   mov QWORD[number], rax
   mov DWORD[rowScreen], 18
   mov DWORD[colScreen], 35
   call showNumberP1

   ;Deixam es cursor a sa posició final
   mov DWORD[rowScreen], 18
   mov DWORD[colScreen], 36
   call gotoxyP1

   ub_end:
   ;Restauram registres
   pop rdx
   pop rcx
   pop rbx
   pop rax

   mov rsp, rbp
   pop rbp
   ret


;;;;;  
; Copiar els valors de la matriu (mRotated) a la matriu (m).
; La matriu (mRotated) no s'ha de modificar, 
; els canvis s'han de fer a la matriu (m).
; Recórrer tota la matriu per files d'esquerra a dreta i de dalt a baix.
; Per recórrer la matriu en assemblador l'index va de 0 (posició [0][0])
; a 60 (posició [3][3]) amb increments de 4 perquè les dades son de
; tipus int(DWORD) 4 bytes.
; No es mostrar la matriu.
; 
; Variables globals utilitzades:   
; (m)       : Matriu on guardem els nombres del joc.
; (mRotated): Matriu amb els nombres rotats.
;;;;;  
copyMatrixP1:
   push rbp
   mov  rbp, rsp
   ;Guardam l'estat dels registres que modificam dins aquesta subrutina.
   push rax
   push rbx

   ;Idea senzilla:
   ;1) recorrem tota sa matriu amb un index lineal (0..60 de 4 en 4)
   ;2) per cada posició, copiam mRotated[index] dins m[index]
   ;Això deixa m exactament igual que mRotated.
   xor rax, rax ;començam per s'inici
cm_loop:
   mov ebx, DWORD[mRotated+rax] ;llegim de mRotated
   mov DWORD[m+rax], ebx        ;guardam a m
   add rax, 4
   cmp rax, SIZEMATRIX*4
   jl cm_loop

   cm_end:
   ;Restauram l'estat dels registres que hem guardat a la pila.
   pop rbx
   pop rax
   
   mov rsp, rbp
   pop rbp
   ret


;;;;;      
; Rotar a la dreta o a l'esquerra la matriu (m) en la direcció 
; indicada per la variable (dir: 'L' esquerra, 'R' dreta) sobre la 
; matriu (mRotated).
; Si es rota a l'esquerra (dir='L') 
; la primera fila passa a ser la quarta columna, 
; la segona fila passa a ser la tercera columna, 
; la tercera fila passa a ser la segona columna i 
; la quarta fila passa a ser la primera columna.
; Si es rota a la dreta (dir='R') 
; la primera columna passa a ser la quarta fila, 
; la segona columna passa a ser la tercera fila, 
; la tercera columna passa a ser la segona fila i 
; la quarta columna passa a ser la primera fila.
; A l'enunciat s'explica en més detall com fer la rotació.
; NOTA: NO és el mateix que fer la matriu transposada.
; La matriu (m) no s'ha de modificar, 
; els canvis s'han de fer a la matriu (mRotated).
; Per recórrer la matriu en assemblador l'índex va de 0 (posició [0][0])
; a 60 (posició [3][3]) amb increments de 4 perquè les dades son de 
; tipus int(DWORD) 4 bytes.
; Per a accedir a una posició concreta de la matriu des d'assemblador 
; cal tindre en compte que l'índex és:(index=(fila*DIMMATRIX+columna)*4),
; multipliquem per 4 perquè les dades son de tipus int(DWORD) 4 bytes.
; Un cop s'ha fet la rotació, copiar la matriu (mRotated) a la matriu 
; (m) cridant la subrutina copyMatrixP1.
; No s'ha de mostrar la matriu.
; 
; Variables globals utilitzades:   
; (m)       : Matriu on guardem els nombres del joc.
; (mRotated): Matriu amb els nombres rotats.
; (dir)     : Direcció de la rotació: 'L' esquerra, 'R' dreta.
;;;;;  
rotateMatrixLRP1:
   push rbp
   mov  rbp, rsp
   ;Guardam l'estat dels registres que modificam dins aquesta subrutina.
   push rax
   push rbx
   push rcx
   push rdx
   push rsi
   push rdi

   ;Ho feim com si fossin dos for de C:
   ;for (i=0; i<4; i++)
   ;  for (j=0; j<4; j++)
   ;Per cada casella origen [i][j], calculam on ha d'anar a mRotated
   ;segons si giram a esquerra ('L') o dreta ('R').
   xor ecx, ecx ;i = fila
rm_i_loop:
   xor edx, edx  ;j = columna
rm_j_loop:
   ;index origen = (i*4 + j)*4
   mov eax, ecx ;index origen
   imul eax, DIMMATRIX
   add eax, edx
   shl eax, 2
   movsxd rax, eax
   mov ebx, DWORD[m+rax] ;valor actual

   ;Si dir == 'L' feim formula d'esquerra.
   ;Si no, aplicam sa formula de dreta.
   cmp BYTE[dir], 'L'
   jne rm_right
   mov esi, DIMMATRIX-1
   sub esi, edx ;esquerra: fila desti = 3-j
   mov edi, ecx ;esquerra: columna desti = i
   jmp rm_store
rm_right:
   mov esi, edx ;dreta: fila desti = j
   mov edi, DIMMATRIX-1
   sub edi, ecx ;dreta: columna desti = 3-i
rm_store:
   ;Ara passam fila/columna desti a index lineal d'assemblador:
   ;index = (filaDest*4 + colDest)*4
   mov eax, esi ;calcul index desti
   imul eax, DIMMATRIX
   add eax, edi
   shl eax, 2
   movsxd rax, eax
   mov DWORD[mRotated+rax], ebx ;guardam es valor rotat

   inc edx
   cmp edx, DIMMATRIX
   jl rm_j_loop
   inc ecx
   cmp ecx, DIMMATRIX
   jl rm_i_loop

   call copyMatrixP1

   rm_end:
   ;Restauram l'estat dels registres que hem guardat a la pila.
   pop rdi
   pop rsi
   pop rdx
   pop rcx
   pop rbx
   pop rax
   
   mov rsp, rbp
   pop rbp
   ret


;;;;;  
; Desplaça els números de cada fila de la matriu (m) a l'esquerra
; mantenint l'ordre dels nombres i 
; posant els zeros a la dreta si es desplaça.
; Recórrer la matriu per files d'esquerra a dreta i de dalt a baix.  
; Per recórrer la matriu en assemblador, l'índex va de la
; posició 0 (posició [0][0]) a la 60 (posició [3][3]) amb increments
; de 4 perquè les dades son de tipus int(DWORD) 4 bytes.
; Per a accedir a una posició concreta de la matriu des d'assemblador 
; cal tindre en compte que l'índex és:(index=(fila*DIMATRIX+columna)*4),
; multipliquem per 4 perquè les dades son de tipus int(DWORD) 4 bytes. 
; Si es desplaça un número (NO ELS ZEROS), s'han de comptar els
; desplaçament incrementant la variable (shifts).
; A cada fila, si troba un 0, mira si hi ha un número diferent de zero,
; a la mateixa fila per posar-lo en aquella posició.
; Si una fila de la matriu és: [0,2,0,4], quedarà 
; [2,4,0,0] i (state = 2).
; Els canvis s'han de fer sobre la mateixa matriu.
; No s'ha de mostrar la matriu.
;
; Variables globals utilitzades:   
; (m)    : Matriu on guardem els nombres del joc.
; (state): Estat del joc. (2: S'han fet moviments).
;;;;;  
shiftNumbersLP1:
   push rbp
   mov  rbp, rsp
   ;Guardam l'estat dels registres que modificam dins aquesta subrutina.
   push rax
   push rbx
   push rcx
   push rdx
   push rsi

   ;Estratègia (mateixa que en C):
   ;- anam casella per casella dins cada fila.
   ;- si trobam un 0 a posició j, cercam cap a la dreta (k=j+1..3)
   ;  fins trobar un numero no-zero.
   ;- quan el trobam, el movem a j i deixam un 0 a k.
   ;- si hi ha hagut moviment, state = 2.
   xor ecx, ecx ;i = fila
sh_i_loop:
   xor edx, edx ;j = columna
sh_j_loop:
   cmp edx, DIMMATRIX-1
   jge sh_next_i
   mov eax, ecx
   imul eax, DIMMATRIX
   add eax, edx
   shl eax, 2
   movsxd rax, eax
   cmp DWORD[m+rax], 0  ;si no es zero, no hem de fer res
   jne sh_inc_j

   mov esi, edx
   inc esi ;k mira cap a la dreta
sh_find_k:
   cmp esi, DIMMATRIX
   jge sh_inc_j
   mov eax, ecx
   imul eax, DIMMATRIX
   add eax, esi
   shl eax, 2
   movsxd rax, eax
   cmp DWORD[m+rax], 0      ;seguim fins trobar qualque numero
   jne sh_move
   inc esi
   jmp sh_find_k

sh_move:
   mov eax, ecx                 ;idx j
   imul eax, DIMMATRIX
   add eax, edx
   shl eax, 2
   movsxd rax, eax
   ;(aquesta lectura de j no és imprescindible per sa lògica final,
   ;però la deixam perquè fa més fàcil seguir es càlcul de posicions)
   mov ebx, DWORD[m+rax] ;llegim sa posició j (després la sobreescriurem)
   mov eax, ecx                 ;idx k
   imul eax, DIMMATRIX
   add eax, esi
   shl eax, 2
   movsxd rax, eax
   mov ebx, DWORD[m+rax]
   mov eax, ecx                 ;idx j
   imul eax, DIMMATRIX
   add eax, edx
   shl eax, 2
   movsxd rax, eax
   mov DWORD[m+rax], ebx    ;col·locam es valor a sa posició buida
   mov eax, ecx                 ;idx k
   imul eax, DIMMATRIX
   add eax, esi
   shl eax, 2
   movsxd rax, eax
   mov DWORD[m+rax], 0 ;sa posicio antiga queda buida
   mov BYTE[state], 2  ;hem fet moviment

sh_inc_j:
   inc edx
   jmp sh_j_loop
sh_next_i:
   inc ecx
   cmp ecx, DIMMATRIX
   jl sh_i_loop

   shn_end:
   ;Restauram l'estat dels registres que hem guardat a la pila.
   pop rsi
   pop rdx
   pop rcx
   pop rbx
   pop rax
   
   mov rsp, rbp
   pop rbp
   ret
      

;;;;;  
; Aparellar nombres de la matriu (m) cap a l'esquerra i acumular els 
; punts (p) al marcador sumant els punts de les parelles que s'hagin fet.
; Recórrer la matriu per files d'esquerra a dreta i de dalt a baix. 
; Quan es trobi una parella, dos caselles consecutives de la mateixa 
; fila amb el mateix número, ajuntem la parella posant la suma de la 
; parella a la casella de la dreta, un 0 a la casella de l'esquerra i 
; acumularem aquesta suma a la variable (p) (punts guanyats).
; Si una fila de la matriu és: : [4,4,2,2] quedarà [8,0,4,0] i
; p = p + (8+4).
; Si al final s'ha ajuntat alguna parella (p>0), posarem la variable 
; (state) a 2 per indicar que s'ha mogut algun nombre i actualitzarem
; la variable (score) amb els punts obtinguts de fer les parelles.
; Per recórrer la matriu en assemblador, en aquest cas, l'índex va de la
; posició 0 (posició [0][0]) a la 60 (posició [3][3]) amb increments de
; 4 perquè les dades son de tipus int(DWORD) 4 bytes.
; Per a accedir a una posició concreta de la matriu des d'assemblador 
; cal tindre en compte que l'índex és:(index=(fila*DimMatrix+columna)*4),
; multipliquem per 4 perquè les dades son de tipus int(DWORD) 4 bytes. 
; Els canvis s'han de fer sobre la mateixa matriu.
; No s'ha de mostrar la matriu.
;
; Variables globals utilitzades:   
; (m)    : Matriu on guardem els nombres del joc.
; (score): Punts acumulats al marcador.
; (state): Estat del joc. (2: S'han fet moviments).
;;;;;  
addPairsLP1:
   push rbp
   mov  rbp, rsp
   ;Guardam l'estat dels registres que modificam dins aquesta subrutina.
   push rax
   push rbx
   push rcx
   push rdx
   push rsi

   ;p (esi) acumula es punts guanyats en aquesta passada.
   ;Després, si p > 0, els sumam a score i marcam state=2.
   xor esi, esi ;p = punts guanyats dins aquesta passada
   xor ecx, ecx ;i = fila
ap_i_loop:
   xor edx, edx ;j = columna
ap_j_loop:
   cmp edx, DIMMATRIX-1
   jge ap_next_i
   mov eax, ecx                 ;idx j
   imul eax, DIMMATRIX
   add eax, edx
   shl eax, 2
   movsxd rax, eax
   mov ebx, DWORD[m+rax] ;valor actual
   test ebx, ebx         ;si es 0, no pot fer parella
   jz ap_inc_j
   mov eax, ecx                 ;idx j+1
   imul eax, DIMMATRIX
   lea eax, [eax+edx+1]
   shl eax, 2
   movsxd rax, eax
   ;Si j i j+1 són iguals, feim sa fusió.
   cmp ebx, DWORD[m+rax] ;miram si j i j+1 son iguals
   jne ap_inc_j

   ;Fusió:
   ;- a j deixam es doble
   ;- a j+1 deixam 0
   ;- sumam es valor fusionat a p
   shl ebx, 1 ;fusionam, queda x2
   mov eax, ecx                 ;idx j
   imul eax, DIMMATRIX
   add eax, edx
   shl eax, 2
   movsxd rax, eax
   mov DWORD[m+rax], ebx ;a j deixam es doble
   mov eax, ecx                 ;idx j+1
   imul eax, DIMMATRIX
   lea eax, [eax+edx+1]
   shl eax, 2
   movsxd rax, eax
   mov DWORD[m+rax], 0   ;a j+1 buidam
   add esi, ebx ;sumam punts de sa fusio
   add edx, 2
   jmp ap_j_loop

ap_inc_j:
   inc edx
   jmp ap_j_loop
ap_next_i:
   inc ecx
   cmp ecx, DIMMATRIX
   jl ap_i_loop

   test esi, esi
   jle ap_end
   movsxd rax, esi       ;passam punts a 64 bits
   add QWORD[score], rax ;sumam an es marcador
   mov BYTE[state], 2    ;hi ha hagut canvis

   ap_end:                         
   ;Restauram l'estat dels registres que hem guardat a la pila.
   pop rsi
   pop rdx
   pop rcx
   pop rbx
   pop rax

   mov rsp, rbp
   pop rbp
   ret
   

;;;;;
; Joc del 2048
; Subrutina principal del joc
; Permet jugar al joc del 2048 cridant totes les funcionalitats.
; Aquesta subrutina es dóna feta. NO ES POT MODIFICAR.
;
; Pseudo codi:
; Inicialitzar estat del joc, (state=1)
; Mostrar el tauler de joc (cridar la funció printBoardP1).
; Actualitza el contingut del Tauler de Joc i els punts que s'han fet
; (cridar la subrutina updateBoardP1).
; Mentre (state==1) fer
;   Llegir una tecla (charac) cridant la subrutina getchP1. 
;   Segons la tecla llegida cridarem a les subrutines corresponents.
;     ['i' (amunt),'j'(esquerra),'k' (avall) o 'l'(dreta)] 
;     Rotar la matriu (m) cridant la subrutina rotateMatrixLRP1, per a 
;     poder fer els desplaçaments dels números a l'esquerra cridant la
;     subrutina shiftNumbersLP1 i fer les parelles cridant la subrutina 
;     addPairsLP1 que també actualitza els punts que s'han sumat al 
;     marcador (score), tornar a desplaçar els nombres a l'esquerra
;     cridant la subrutina shiftNumbersLP1 amb les parelles fetes.
;     Si s'ha fet algun desplaçament o alguna parella (state=2).
;     Després, tornar a rotar cridant la subrutina rotateMatrixLRP1
;     per deixar la matriu en la posició inicial.
;     Per a la tecla 'j' (esquerra) no cal fer rotacions, 
;     per a la resta s'han de fer rotacions.
;     '<ESC>' (ASCII 27) posar (state = 0) per a sortir del joc.
;   Si no és cap d'aquestes tecles no fer res.
;   Si s'ha fet algun desplaçament o alguna parella (state==2), generar
;   una nova fitxa cridant la subrutina insertTileP1_C i posar 
;   la variable state a 1 (state=1).
;   Actualitza el contingut del Tauler de Joc i els punts que s'han fet
;   cridar la subrutina updateBoardP1.
; Fi mentre.
; Mostrar un missatge a sota del tauler segons el valor de la variable 
; (state) cridant la funció printMessageP1_C.
; Sortir: 
; S'acabat el joc.
; 
; Variables globals utilitzades:
; (charac): Caràcter que llegim de teclat.
; (state) : Estat del joc.
;           0 : Sortir, hem premut la tecla 'ESC').
;           1 : Continuem jugant.
;           2 : Continuem jugant però s'han fet canvis a la matriu.
; (dir)   : Direcció de la rotació: 'L' esquerra, 'R' dreta.
;;;;;  
playP1:
   push rbp
   mov  rbp, rsp
   ;guardar l'estat dels registres que es modifiquen en aquesta 
   ;subrutina i que no s'utilitzen per retornar valors.
   ;push rax ;IMPORTANT: aquí NO feim push/pop de rax. Ho deixam així perquè amb push/pop de rax en aquesta rutina ens estava donant problemes en execució.
   
   mov BYTE[state], 1         ;state = 1;    
   
   call printBoardP1_C        ;printBoardP1_C();
   call updateBoardP1         ;updateBoardP1_C(); 

   playP1_Loop:               ;while    
   cmp  BYTE[state], 1        ;(state == '1') {
   jne  playP1_End
      
     call getchP1             ;getchP1_C();
     mov al, BYTE[charac] 
     p_i:
     cmp al, 'i'              ;i:(105) up
     jne  p_j
       mov  BYTE[dir], 'L'    ;dir = 'L';
       call rotateMatrixLRP1  ;rotateMatrixLRP1_C();
      
       call shiftNumbersLP1   ;shiftNumbersLP1_C();
       call addPairsLP1       ;addPairsLP1_C();
       call shiftNumbersLP1   ;shiftNumbersLP1_C();
       
       mov  BYTE[dir], 'R'    ;dir = 'R';
       call rotateMatrixLRP1  ;rotateMatrixLRP1_C();
       jmp  p_moved           ;break;
      
     p_j:
     cmp al, 'j'              ;j:(106) left
     jne  p_k
       call shiftNumbersLP1   ;shiftNumbersLP1_C();
       call addPairsLP1       ;addPairsLP1_C();
       call shiftNumbersLP1   ;shiftNumbersLP1_C();
       jmp  p_moved           ;break;
   
     p_k:
     cmp al, 'k'              ;k:(107) down
     jne  p_l
       mov  BYTE[dir], 'R'    ;dir = 'R';
       call rotateMatrixLRP1  ;rotateMatrixLRP1_C();
      
       call shiftNumbersLP1   ;shiftNumbersLP1_C();
       call addPairsLP1       ;addPairsLP1_C();
       call shiftNumbersLP1   ;shiftNumbersLP1_C();
       
       mov  BYTE[dir], 'L'    ;dir = 'L';
       call rotateMatrixLRP1  ;rotateMatrixLRP1_C();
       jmp  p_moved           ;break;
      
     p_l:
     cmp al, 'l'              ;l:(108) right
     jne  p_ESC
       mov  BYTE[dir], 'R'    ;dir = 'R';
       call rotateMatrixLRP1  ;rotateMatrixLRP1_C();
       call rotateMatrixLRP1  ;rotateMatrixLRP1_C();
      
       call shiftNumbersLP1   ;shiftNumbersLP1_C();
       call addPairsLP1       ;addPairsLP1_C();
       call shiftNumbersLP1   ;shiftNumbersLP1_C();
       
       mov  BYTE[dir], 'L'    ;dir = 'L';
       call rotateMatrixLRP1  ;rotateMatrixLRP1_C();
       call rotateMatrixLRP1  ;rotateMatrixLRP1_C();
       jmp  p_moved           ;break;
      
     p_ESC:
     cmp al, 27               ;ESC:(27) exit
     jne p_moved
       mov BYTE[state], 0     ;state=0; 

     p_moved:

     cmp BYTE[state], 2       ;if(state == 2);
     jne playP1_Next 
       call insertTileP1_C    ;insertTileP1_C(); 
       mov BYTE[state], 1     ;state = '1';
     playP1_Next:
     call updateBoardP1      ;updateBoardP1_C();
      
   jmp playP1_Loop
   
   call printMessageP1_C      ;printMessageP1_C();
   
   playP1_End:
   ;restaurar l'estat dels registres que s'han guardat a la pila.
   ;pop rax ;

   mov rsp, rbp
   pop rbp
   ret
