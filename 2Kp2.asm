section .note.GNU-stack noalloc noexec nowrite progbits
section .data               
;Canviar Nom i Cognom per les vostres dades.
developer db "_Nom_ _Cognom1_",0

;Constants que també estan definides en C.
DIMMATRIX    equ 4      
SIZEMATRIX   equ DIMMATRIX*DIMMATRIX ;=16

section .text            

;Variables definides en Assemblador.
global developer  

;Subrutines d'assemblador que es criden des de C.
global showNumberP2, updateBoardP2, copyMatrixP2,
global rotateMatrixLRP2, shiftNumbersLP2, addPairsLP2
global checkEndP2, playP2

;Variables definides en C.
extern m, mUndo, state

;Funcions de C que es criden des de assemblador.
extern clearScreen_C,  gotoxyP2_C, getchP2_C, printchP2_C
extern printBoardP2_C, insertTileP2_C, printMessageP2_C   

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
;; Les subrutines en assemblador que s'han de modificar per adaptar  
;; la seva funcionalitat i implementar el pas de paràmetres són:
;;   showNumberP2, updateBoardP2, copyMatrixP2, 
;;   rotateMatrixLRP2, shiftNumbersLP2, addPairsLP2
;; La subrutina que s'ha d'implementar és:
;;   checkEndP2
;;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;


;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Aquesta subrutina es dóna feta. NO LA PODEU MODIFICAR.
; Situar el cursor en una fila i una columna de la pantalla
; en funció de la fila (edi) i de la columna (esi) rebuts com 
; a paràmetre cridant a la funció gotoxyP2_C.
; 
; Variables globals utilitzades:	
; Cap
; 
; Paràmetres d'entrada : 
; (rowScreen): rdi(edi) : Fila de la pantalla on es situa el cursor.
; (colScreen): rsi(esi) : Columna de la pantalla on es situa el cursor.
;
; Paràmetres de sortida: 
; Cap
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
gotoxyP2:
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

   ; Quan cridem la funció gotoxyP2_C(int row_num, int row_num) des d'assemblador 
   ; el primer paràmetre (row_num) s'ha de passar pel registre rdi(edi), i
   ; el segon  paràmetre (col_num) s'ha de passar pel registre rsi(esi).	
   call gotoxyP2_C
 
   ;restaurar l'estat dels registres que s'han guardat a la pila.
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


;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Aquesta subrutina es dóna feta. NO LA PODEU MODIFICAR.
; Mostrar un caràcter (dil) a la pantalla, rebut com a paràmetre, 
; en la posició on està el cursor cridant la funció printchP2_C.
; 
; Variables globals utilitzades:	
; Cap
; 
; Paràmetres d'entrada : 
; (c) : rdi(dil) : Caràcter a mostrar.
; 
; Paràmetres de sortida: 
; Cap
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
printchP2:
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

   ; Quan cridem la funció printchP2_C(char c) des d'assemblador, 
   ; el paràmetre (c) s'ha de passar pel registre rdi(dil).
   call printchP2_C
 
   ;restaurar l'estat dels registres que s'han guardat a la pila.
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
   

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Aquesta subrutina es dóna feta. NO LA PODEU MODIFICAR.
; Llegir una tecla i retornar el caràcter associat (al) sense 
; mostrar-lo per pantalla, cridant la funció getchP2_C.
; 
; Variables globals utilitzades:	
; Cap
; 
; Paràmetres d'entrada : 
; Cap
; 
; Paràmetres de sortida: 
; (c) : rax(al) : Caràcter llegit des del teclat.
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
getchP2:
   push rbp
   mov  rbp, rsp
   ;guardem l'estat dels registres del processador perquè
   ;les funcions de C no mantenen l'estat dels registres.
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
   
   mov rax, 0
   ; Quan cridem la funció getchP2_C des d'assemblador, 
   ; retorna sobre el registre rax(al) el caràcter llegit
   call getchP2_C
 
   ;restaurar l'estat dels registres que s'han guardat a la pila.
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
   
   mov rsp, rbp
   pop rbp
   ret 


;;;;;
; Converteix el número de la variable (num) de tipus long de 6 dígits
; (0 <= num <= 999999), rebuda com a paràmetre,  
; a caràcters ASCII que representen el seu valor.
; Si (num) és més petit que 0 canviem el valor a 0, 
; si és més gran que 999999 canviarem el valor a 999999.
; S'ha de dividir(/) el valor entre 10,  de forma iterativa, 
; fins obtenir el 6 dígits.
; A cada iteració, el residu de la divisió (%) que és un valor
; entre (0-9) indica el valor del dígit que s'han de convertir
; a ASCII ('0' - '9') sumant '0' (48 decimal) per a poder-lo mostrar.
; Quan el quocient sigui 0 mostrarem espais a la part no significativa.
; Per exemple, si (num)=103 mostrarem "   103" i no "000103".
; S'han de mostrar els dígits (caràcter ASCII) des de  la posició 
; indicada per les variables (rowScreen) i (colScreen), rebudes com a 
; paràmetre, posició de les unitats, cap a l'esquerra.
; El primer dígit que obtenim són les unitats, després les desenes,
; ..., per a mostrar el valor s'ha de desplaçar el cursor una posició
; a l'esquerra a cada iteració.
; Per a posicionar el cursor es crida a la subrutina gotoxyP2 i per a 
; mostrar els caràcters a la subrutina printchP2.
; 
; Variables globals utilitzades:	
; Cap
; 
; Paràmetres d'entrada : 
; (rowScreen) :rdi(edi): Fila de la pantalla on posicionem el cursor.
; (colScreen) :rsi(esi): Columna de la pantalla on posicionem el cursor.
; (num)       :rdx(rdx): Número que volem mostrar.
; 
; Paràmetres de sortida: 
; Cap
;;;;;
showNumberP2:
   push rbp
   mov  rbp, rsp

   ; Guardam registres que modificam.
   push rax
   push rbx
   push rcx
   push rdx
   push rdi
   push rsi

   ; rdi = rowScreen
   ; rsi = colScreen
   ; rdx = num

   ; Agafam num dins rax per poder dividir.
   mov rax, rdx

   ; Limitam num al rang [0..999999]
   cmp rax, 0
   jge sn_check_max
   xor rax, rax
   jmp sn_start

sn_check_max:
   cmp rax, 999999
   jle sn_start
   mov rax, 999999

sn_start:
   ; Pintam sempre 6 caràcters.
   mov rcx, 6

sn_loop:
   ; Per defecte pintam espai.
   mov bl, ' '

   ; Si encara queda número, calculam el dígit.
   cmp rax, 0
   jle sn_print

   xor rdx, rdx
   mov rbx, 10
   div rbx              ; rax = quocient, rdx = residu
   add dl, '0'
   mov bl, dl

sn_print:
   ; gotoxyP2(rowScreen, colScreen)
   ; rdi i rsi ja tenen fila i columna.
   call gotoxyP2

   ; printchP2(charac)
   ; el caràcter s'ha de passar per dil.
   mov dil, bl
   call printchP2

   ; columna cap a l'esquerra
   dec esi

   loop sn_loop

sn_end:
   pop rsi
   pop rdi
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
; (score), rebut com a paràmetre, que s'han fet.  
; S'ha de recórrer tota la matriu (m), i per a cada element de la matriu
; posicionar el cursor a la pantalla i mostrar el número 
; d'aquella posició de la matriu.
; Recórrer tota la matriu per files d'esquerra a dreta i de dalt a baix.
; Per recórrer la matriu en assemblador l'index va de 0 (posició [0][0])
; a 60 (posició [3][3]) amb increments de 4 perquè les dades son de
; tipus int(DWORD) 4 bytes.
; Després, mostrar el marcador (score) a la part inferior del tauler,
; fila 18, columna 35 cridant la subrutina showNumberP2.
; Finalment posicionar el cursor a la fila 18, columna 36 cridant la 
; subrutina gotoxyP2.
; 
; Variables globals utilitzades:
; Cap
; 
; Paràmetres d'entrada :
; (m)     : rdi(rdi): Adreça de la matriu on guardem els nombres del joc.
; (score) : rsi(rsi): Punts acumulats al marcador.
; 
; Paràmetres de sortida: 
; Cap
;;;;;  
updateBoardP2:
   push rbp
   mov  rbp, rsp

   ; Guardam registres.
   push rax
   push rbx
   push rcx
   push rdx
   push rsi
   push rdi
   push r8
   push r9

   ; rdi = adreça matriu m
   ; rsi = score

   mov r8, rdi     ; guardam punter matriu
   mov r9, rsi     ; guardam score

   xor rcx, rcx    ; index = 0

ub_loop:

   ; fila = index / 16
   mov rax, rcx
   xor rdx, rdx
   mov rbx, 16
   div rbx

   ; rax = fila
   ; rdx = residu dins fila

   ; rowScreen = 10 + fila*2
   mov rdi, rax
   imul rdi, 2
   add rdi, 10

   ; col = residu / 4
   mov rax, rdx
   xor rdx, rdx
   mov rbx, 4
   div rbx

   ; colScreen = 17 + col*9
   mov rsi, rax
   imul rsi, 9
   add rsi, 17

   ; number = m[index]
   mov edx, DWORD [r8 + rcx]

   ; mostrar número
   call showNumberP2

   ; següent element
   add rcx, 4
   cmp rcx, 64
   jl ub_loop

   ; Mostrar score a fila 18 col 35
   mov rdi, 18
   mov rsi, 35
   mov rdx, r9
   call showNumberP2

   ; Cursor final a (18,36)
   mov rdi, 18
   mov rsi, 36
   call gotoxyP2

ub_end:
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
; Copiar la matriu origen (mOrigin) -segon paràmetre- sobre la matriu 
; destinació (mDest) -primer paràmetre-.
; La matriu origen (mOrigin) no s'ha de modificar,
; els canvis s'ha de fer sobre la matriu destinació (mDest).
; Recórrer tota la matriu per files d'esquerra a dreta i de dalt a baix.
; Per recórrer la matriu en assemblador l'index va de 0 (posició [0][0])
; a 60 (posició [3][3]) amb increments de 4 perquè les dades son de
; tipus int(DWORD) 4 bytes.
; Això permetrà copiar dues matrius després d'una rotació 
; i gestionar l'opció '(u)Undo' del joc.
; No es mostrar la matriu.
; 
; Variables globals utilitzades:
; Cap
; 
; Paràmetres d'entrada : 
; (mDest)   :rdi(rdi): Adreça de la matriu on guardem els nombres del joc que volem sobreescriure.
; (mOrigin) :rsi(rsi): Adreça de la matriu on guardem els nombres del joc que volem copiar.
; 
; Paràmetres de sortida: 
; Cap
;;;;;  
copyMatrixP2:
   push rbp
   mov  rbp, rsp

   ; Guardam registres que modificam.
   push rax
   push rbx
   push rdi
   push rsi

   ; rdi = mDest
   ; rsi = mOrigin

   xor rax, rax          ; index = 0

cm_loop:
   mov ebx, DWORD [rsi + rax]   ; llegim mOrigin[index]
   mov DWORD [rdi + rax], ebx   ; escrivim mDest[index]

   add rax, 4
   cmp rax, SIZEMATRIX*4
   jl cm_loop

cm_end:
   pop rsi
   pop rdi
   pop rbx
   pop rax

   mov rsp, rbp
   pop rbp
   ret
   

;;;;;      
; Rotar a la dreta o a l'esquerra la matriu (mToRotate) en la direcció 
; indicada per la variable (dir: 'L' esquerra, 'R' dreta) sobre la 
; matriu (mRotated), rebuts com a paràmetre.
; Si es rota a l'esquerra (dir='L') 
; la primera fila pasa a ser la primera columna,
; la segunda fila pasa a ser la segona columna,
; la tercera fila pasa a ser la tercera columna y
; la quarta fila pasa a ser la quarta columna.
; Si es rota a la dreta (dir='R') 
; la primera columna passa a ser la quarta fila, 
; la segona columna passa a ser la tercera fila, 
; la tercera columna passa a ser la segona fila i 
; la quarta columna passa a ser la primera fila.
; A l'enunciat s'explica en més detall com fer la rotació.
; NOTA: NO és el mateix que fer la matriu transposada.
; La matriu (mToRotate) no s'ha de modificar, 
; els canvis s'han de fer a la matriu (mRotated).
; Per recórrer la matriu en assemblador l'índex va de 0 (posició [0][0])
; a 60 (posició [3][3]) amb increments de 4 perquè les dades son de 
; tipus int(DWORD) 4 bytes.
; Per a accedir a una posició concreta de la matriu des d'assemblador 
; cal tindre en compte que l'índex és:(index=(fila*DIMMATRIX+columna)*4),
; multipliquem per 4 perquè les dades son de tipus int(DWORD) 4 bytes.
; Un cop s'ha fet la rotació, copiar la matriu (mRotated) a la matriu 
; (mToRotate) rebudes com a paràmetre cridant la subrutina copyMatrixP2.
; No s'ha de mostrar la matriu.
; 
; Variables globals utilitzades:
; Cap
; 
; Paràmetres d'entrada : 
; (mToRotate) :rdi(rdi): Adreça de la matriu on guardem els nombres del joc que volem rotar.
; (dir)       :rsi(sil): Direcció de la rotació: 'L' esquerra, 'R' dreta.
; 
; Paràmetres de sortida: 
; Cap
;;;;;  
rotateMatrixLRP2:
   push rbp
   mov  rbp, rsp
   sub  rsp, SIZEMATRIX*4

   ; Guardam registres.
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

   ; rdi = m
   ; sil = dir ('L' o 'R')

   mov r8, rdi        ; r8 = punter a m
   mov r9b, sil       ; r9b = direcció

   xor ecx, ecx       ; i = fila

rm_i_loop:
   xor edx, edx       ; j = columna

rm_j_loop:
   ; index origen = (i*4 + j)*4
   mov eax, ecx
   imul eax, DIMMATRIX
   add eax, edx
   shl eax, 2
   movsxd rax, eax

   mov ebx, DWORD [r8 + rax]   ; valor m[i][j]

   ; Si dir == 'L'
   cmp r9b, 'L'
   jne rm_right

   ; esquerra:
   ; filaDest = 3 - j
   ; colDest  = i
   mov r10d, DIMMATRIX-1
   sub r10d, edx
   mov r11d, ecx
   jmp rm_store

rm_right:
   ; dreta:
   ; filaDest = j
   ; colDest  = 3 - i
   mov r10d, edx
   mov r11d, DIMMATRIX-1
   sub r11d, ecx

rm_store:
   ; index destí = (filaDest*4 + colDest)*4
   mov eax, r10d
   imul eax, DIMMATRIX
   add eax, r11d
   shl eax, 2
   movsxd rax, eax

   mov DWORD [rbp - SIZEMATRIX*4 + rax], ebx

   inc edx
   cmp edx, DIMMATRIX
   jl rm_j_loop

   inc ecx
   cmp ecx, DIMMATRIX
   jl rm_i_loop

   ; Copiam matriu temporal local -> m
   mov rdi, r8
   lea rsi, [rbp - SIZEMATRIX*4]
   call copyMatrixP2

rm_end:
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
; Desplaça els números de cada fila de la matriu (mShift) a l'esquerra
; rebuda com a paràmetre, mantenint l'ordre dels nombres i posant 
; els zeros a la dreta si es desplaça.
; Recórrer la matriu per files d'esquerra a dreta i de dalt a baix.  
; Per recórrer la matriu en assemblador, l'índex va de la
; posició 0 (posició [0][0]) a la 60 (posició [3][3]) amb increments
; de 4 perquè les dades son de tipus int(DWORD) 4 bytes.
; Per a accedir a una posició concreta de la matriu des d'assemblador 
; cal tindre en compte que l'índex és:(index=(fila*DIMATRIX+columna)*4),
; multipliquem per 4 perquè les dades son de tipus int(DWORD) 4 bytes. 
; A cada fila, si troba un 0, mira si hi ha un número diferent de zero,
; a la mateixa fila per posar-lo en aquella posició.
; Si es desplaça un número (NO ELS ZEROS), actualitzem la variables (state=2)
; (state=2) per indicar-ho.
; Si una fila de la matriu és: [0,2,0,4] i (shifts = 0), quedarà 
; [2,4,0,0] i (shifts = 2).
; Retornem el valor de la variable (shifts) per a indicar el número
; de desplaçaments que s'han fet.
; Els canvis s'han de fer sobre la mateixa matriu.
; No s'ha de mostrar la matriu.
; Variables globals utilitzades:
; Cap
; 
; Paràmetres d'entrada : 
; (mShift) :rdi(rdi): Adreça de la matriu on guardem els nombres del joc que volem desplaçar.
; 
; Paràmetres de sortida: 
; (shifts) :rax(eax): Desplaçaments que s'han fet.
;;;;;  
shiftNumbersLP2:
   push rbp
   mov  rbp, rsp

   ; Guardam registres.
   push rbx
   push rcx
   push rdx
   push rsi
   push r8
   push r9
   push r10
   push r11

   ; rdi = mShift

   xor r11d, r11d     ; shifts = 0
   xor r8d, r8d       ; i = 0

sh_row_loop:
   cmp r8d, DIMMATRIX
   jge sh_end

   xor r9d, r9d       ; j = 0

sh_col_loop:
   cmp r9d, DIMMATRIX-1
   jge sh_next_row

   ; index j = (i*4 + j)*4
   mov eax, r8d
   imul eax, DIMMATRIX
   add eax, r9d
   shl eax, 2
   movsxd rax, eax

   ; si m[i][j] != 0, següent columna
   mov ecx, DWORD [rdi + rax]
   test ecx, ecx
   jne sh_next_col

   ; k = j + 1
   mov r10d, r9d
   inc r10d

sh_search:
   cmp r10d, DIMMATRIX
   jge sh_next_col

   ; index k = (i*4 + k)*4
   mov edx, r8d
   imul edx, DIMMATRIX
   add edx, r10d
   shl edx, 2
   movsxd rdx, edx

   mov esi, DWORD [rdi + rdx]
   test esi, esi
   jne sh_move

   inc r10d
   jmp sh_search

sh_move:
   ; m[i][j] = m[i][k]
   ; m[i][k] = 0
   mov DWORD [rdi + rax], esi
   mov DWORD [rdi + rdx], 0

   inc r11d           ; shifts++

sh_next_col:
   inc r9d
   jmp sh_col_loop

sh_next_row:
   inc r8d
   jmp sh_row_loop

sh_end:
   mov eax, r11d      ; retorn shifts

   pop r11
   pop r10
   pop r9
   pop r8
   pop rsi
   pop rdx
   pop rcx
   pop rbx

   mov rsp, rbp
   pop rbp
   ret


;;;;;  
; Aparellar nombres iguals de la matriu (mPairs) cap a l'esquerra,
; rebuda com a paràmetre, i acumular els punts al marcador sumant els 
; punts (p) de les parelles que s'hagin fet.
; Recórrer la matriu per files d'esquerra a dreta i de dalt a baix. 
; Quan es trobi una parella, dos caselles consecutives de la mateixa 
; fila amb el mateix número, ajuntem la parella posant la suma de la 
; parella a la casella de l'esquerra, un 0 a la casella de la dreta i 
; acumularem aquesta suma a la variable (p) (punts guanyats).
; Si una fila de la matriu és: [4,4,2,2] quedarà [8,0,4,0] i
; p = p + (8+4).
; Retornarem els punts (p) obtinguts de fer les parelles.
; PPer recórrer la matriu en assemblador, l'índex va de la
; posició 0 (posició [0][0]) a la 60 (posició [3][3]) amb increments
; de 4 perquè les dades son de tipus int(DWORD) 4 bytes.
; Per a accedir a una posició concreta de la matriu des d'assemblador 
; cal tindre en compte que l'índex és:(index=(fila*DIMATRIX+columna)*4),
; multipliquem per 4 perquè les dades son de tipus int(DWORD) 4 bytes. 
; Els canvis s'han de fer sobre la mateixa matriu.
; No s'ha de mostrar la matriu.
; 
; Variables globals utilitzades:
; Cap
; 
; Paràmetres d'entrada : 
; (mPairs) :rdi(edi): Adreça de la matriu on guardem els nombres del joc que volem fer parelles.
; 
; Paràmetres de sortida: 
; (p): rax(eax): Punts  de les parelles que s'hagin fet.
;;;;;  
addPairsLP2:
   push rbp
   mov  rbp, rsp

   ; Guardam registres.
   push rbx
   push rcx
   push rdx
   push rsi
   push r8
   push r9

   ; rdi = mPairs

   xor r8d, r8d       ; p = 0
   xor ecx, ecx       ; i = 0

ap_i_loop:
   xor edx, edx       ; j = 0

ap_j_loop:
   cmp edx, DIMMATRIX-1
   jge ap_next_i

   ; index j = (i*4 + j)*4
   mov eax, ecx
   imul eax, DIMMATRIX
   add eax, edx
   shl eax, 2
   movsxd rax, eax

   mov ebx, DWORD [rdi + rax]   ; m[i][j]
   test ebx, ebx
   jz ap_inc_j

   ; index j+1 = (i*4 + j+1)*4
   mov esi, ecx
   imul esi, DIMMATRIX
   lea esi, [esi + edx + 1]
   shl esi, 2
   movsxd rsi, esi

   cmp ebx, DWORD [rdi + rsi]
   jne ap_inc_j

   ; Fusió:
   ; m[i][j] = m[i][j] * 2
   ; m[i][j+1] = 0
   shl ebx, 1
   mov DWORD [rdi + rax], ebx
   mov DWORD [rdi + rsi], 0

   ; p += m[i][j]
   add r8d, ebx

   ; j++ extra per no reutilitzar la casella fusionada
   add edx, 2
   jmp ap_j_loop

ap_inc_j:
   inc edx
   jmp ap_j_loop

ap_next_i:
   inc ecx
   cmp ecx, DIMMATRIX
   jl ap_i_loop

   ; retorn p
   mov eax, r8d

ap_end:
   pop r9
   pop r8
   pop rsi
   pop rdx
   pop rcx
   pop rbx

   mov rsp, rbp
   pop rbp
   ret


;;;;;  
; Verificar si s'ha arribat a 2048 o si no es pot fer algun moviment.
; Si hi ha el nombre 2048 a la matriu (m), canviar 
; l'estat a 4 (state=4) per indicar que s'ha guanyat (WIN!).
; Si no hem guanyat, mirar si es pot fer algun moviment, 
; Si no es pot fer cap moviment canviar  l'estat a 5 (state=5) per a
; indicar que s'ha perdut (GAME OVER!!!).
; Recórrer la matriu (m) per files de dreta a esquerra i de baix a dalt
; comptant les caselles buides i mirant si hi ha el nombre 2048. 
; Si hi ha el número 2048 posar (status=4) i acabar.
; Si no hi ha el número 2048 i no hi ha caselles buides mirar si es pot
; fer algun aparellament en horitzontal o en vertical. Per fer-ho, cal 
; copiar la matriu (m) sobre la matriu (mAux) cridant la subrutina
; copyMatrixP2, fer parelles a la matriu (mAux) per a mirar si es 
; poden fer parelles en horitzontal cridant la subrutina addPairsLP2 i 
; guardar els punts obtinguts, rotar la matriu (mAux) cridant la
; subrutina rotateMatrixLRP2 i tornar a fer parelles a la matriu (mAux) 
; per mirar si es poden fer  parelles en vertical cridant la subrutina 
; addPairsLP2 i acumular els punts obtinguts amb els punt 
; obtinguts abans, si els punts acumulats són 0, vol dir que no es 
; poden fer parelles i s'ha de posar l'estat del joc a 5 (status=5).
; No es pot modificar ni la matriu (m), ni la matriu (mUndo).
; 
; Variables globals utilitzades:
; Cap
; 
; Paràmetres d'entrada : 
; (m)       :rdi(rdi): Adreça de la matriu on guardem els nombres del joc.
; (mAux)    :rsi(rsi): Adreça de la matriu on copiem la matriu (m) per a comprovar-la.
; (state)   :rdx(dx) : Estat del joc.
; 
; Paràmetres de sortida: 
; (state)   :rax(ax) : Estat del joc.
;;;;;  
checkEndP2:
   push rbp
   mov  rbp, rsp

   ; Guardam registres.
   push rbx
   push rcx
   push rdx
   push rsi
   push rdi
   push r8
   push r9
   push r10

   ; rdi = m
   ; rsi = mAux
   ; dx  = state

   mov r8, rdi          ; r8 = m
   mov r9, rsi          ; r9 = mAux
   mov ax, dx           ; ax = state

   xor r10d, r10d       ; zeros = 0
   xor ecx, ecx         ; index = 0

ce_loop:
   cmp ecx, SIZEMATRIX*4
   jge ce_after_scan

   mov ebx, DWORD [r8 + rcx]

   cmp ebx, 0
   jne ce_check_2048
   inc r10d             ; zeros++

ce_check_2048:
   cmp ebx, 2048
   jne ce_next

   mov ax, 4            ; state = 4
   jmp ce_end

ce_next:
   add ecx, 4
   jmp ce_loop

ce_after_scan:
   ; Si state == 4, sortim.
   cmp ax, 4
   je ce_end

   ; Si hi ha zeros, encara es pot jugar.
   cmp r10d, 0
   jne ce_end

   ; No hi ha zeros: comprovam si encara hi ha parelles possibles.
   ; copyMatrixP2(mAux, m)
   mov rdi, r9
   mov rsi, r8
   call copyMatrixP2

   ; pairs = addPairsLP2(mAux)
   mov rdi, r9
   call addPairsLP2
   mov r10d, eax        ; pairs

   ; rotateMatrixLRP2(mAux, 'R')
   mov rdi, r9
   mov sil, 'R'
   call rotateMatrixLRP2

   ; pairs += addPairsLP2(mAux)
   mov rdi, r9
   call addPairsLP2
   add r10d, eax

   ; Si pairs == 0 => game over
   cmp r10d, 0
   jne ce_end

   mov ax, 5            ; state = 5

ce_end:
   ; retorn short per ax
   pop r10
   pop r9
   pop r8
   pop rdi
   pop rsi
   pop rdx
   pop rcx
   pop rbx

   mov rsp, rbp
   pop rbp
   ret


;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Aquesta subrutina es dóna feta. NO LA PODEU MODIFICAR.
; Mostrar un missatge a sota del tauler segons el valor de la variable 
; (state), cridant la funció printMessageP2_C.
; 
; Variables globals utilitzades:
; Cap
; 
; Paràmetres d'entrada : 
; (state) :rdi(di): Estat del joc.
; 
; Paràmetres de sortida: 
; Cap
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
printMessageP2:
   push rbp
   mov  rbp, rsp
   ;guardem l'estat dels registres del processador perquè
   ;les funcions de C no mantenen l'estat dels registres.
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
   
   ;Cridem la funció printMessageP2_C des d'assemblador.
   call printMessageP2_C

   ;restaurar l'estat dels registres que s'han guardat a la pila.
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
   
   mov rsp, rbp
   pop rbp
   ret 
   
   
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Aquesta subrutina es dóna feta. NO LA PODEU MODIFICAR.
; Generar nova fitxa de forma aleatòria.
; Si hi ha com a mínim una casella buida a la matriu (m) genera una 
; fila i una columna de forma aleatòria fins que és una de les caselles 
; buides. A continuació generar un nombre aleatori per decidir si la 
; nova fitxa ha de ser un 2 (90% dels casos) o un 4 (10% dels casos),
; cridant la funció insertTileP2_C.
; 
; Variables globals utilitzades:	
; Cap
; 
; Paràmetres d'entrada : 
; Cap
; 
; Paràmetres de sortida: 
; Cap
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
insertTileP2:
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
   
   ; Cridem la funció insertTileP2_C des d'assemblador.
   call insertTileP2_C
  
   ;restaurar l'estat dels registres que s'han guardat a la pila.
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
; Aquesta subrutina es dóna feta. NO ES POT MODIFICAR.
; Joc del 2048
; Subrutina principal del joc
; Permet jugar al joc del 2048 cridant totes les funcionalitats.
;
; Pseudo codi:
; Inicialitzar estat del joc, (state=1).
; Mostrar el tauler de joc (cridar la subrutina printBoardP2).
; Actualitza el contingut del Tauler de Joc i els punts que s'han fet
; (cridar la subrutina updateBoardP2).
; Mentre (state==1) fer:
;   Copiar la matriu (m) sobre la matriu (mAux) (cridant la subrutina 
;   copyMatrixP2) i copiar els punts (score) sobre (scoreAux).
;   Llegir una tecla (c) cridant la subrutina getchP2. 
;   Segons la tecla llegida cridarem a les subrutina corresponents.
;     ['i' (amunt),'j'(esquerra),'k' (avall) o 'l'(dreta)] 
;     Desplaçar els números i fer les parelles segons la direcció triada.
;     Segons la tecla premuda, rotar la matriu (m) cridant la subrutina
;     rotateMatrixLRP2,  per a poder fer els desplaçaments dels 
;     números cridant la subrutina shiftNumbersLP2 i fer les parelles 
;     cridant la subrutina addPairsLP2 que retorna els punts que hem de
;     sumar al marcador (score).
;     Tornar a desplaçar els nombres cridant la subrutina shiftNumbersLP2
;     amb les parelles fetes.
;     Si s'ha fet algun desplaçament o alguna parella
;     indicar-ho posant (state=2).
;     Després, tornar a rotant cridant la subrutina rotateMatrixLRP2 
;     per deixar la matriu en la posició inicial. 
;     Per a la tecla 'j' (esquerra) i no cal fer rotacions, 
;     per a la resta s'han de fer rotacions.
;     'u'                Posar (state = 3) per a recuperar l'estat anterior.
;     '<ESC>' (ASCII 27) posar (state = 0) per a sortir del joc.
;   Si no és cap d'aquestes tecles no fer res.
;   Actualitzar el marcador (score) amb el punt de les parelles fetes 
;   (score = score + p)
;   Si hem desplaçat algun número o hem fet alguna parella 
;   (((s1>0) || (p>0) || (s2>0))), copiar l'estat del joc que hem 
;   guardat a (mAux i scoreAux) a (mUndo i scoreUndo) per a poder fer 
;   l'Undo (recuperar estat anterior) copiant (mAux) sobre (mUndo) 
;   cridant a la subrutina copyMatrixP2 i fent (scoreUndo = scoreAux). 
;   Generar una nova fitxa cridant la subrutina insertTileP2 i posar 
;   la variable state a 1 (state=1).
;   Actualitza el contingut del Tauler de Joc i els punts que s'han fet
;   cridant la subrutina updateBoardP2.
;   Verificar si s'ha arribat a 2048 o si es poder fer moviments
;   cridant la subrutina CheckEndP2.
;   Mostrar un missatge a sota del tauler segons el valor de la variable 
;   (state) cridant la subrutina printMessageP2
;   Si hem de recuperar l'estat anterior (state=3), copiar l'estat 
;   anterior del joc que tenim a (mUndu i scoreUndu) sobre (m i score)
;   cridant a la subrutina copyMatrixP2 i fent (score = scoreUndo), 
;   posar la variable state a 1 (state=1) i actualitza el contingut 
;   del Tauler de Joc i els punts que s'han fet cridant la subrutina 
;   updateBoardP2.
; Fi mentre.
; Sortir: 
; S'acabat el joc.
; 
; Variables globals utilitzades:
; Cap
; 
; Paràmetres d'entrada : 
; (m)     :rdi(rdi): Adreça de la matriu on guardem els nombres del joc.
; (mAux)  :rsi(rsi): Adreça de la matriu on copiem la matriu (m) per a comprovar-la.
; (mUndu) :rdx(rdx): Adreça de la matriu on guardem el darrer moviment per poder tornar enrere.
; 
; Paràmetres de sortida: 
; Cap
;;;;;  
playP2:
   push rbp
   mov  rbp, rsp
   ;guardar l'estat dels registres que es modifiquen en aquesta 
   ;subrutina i que no s'utilitzen per retornar valors.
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
   
   push rdi
   push rsi
   push rdx
   call printBoardP2_C        ;printBoardP2_C();
   pop  rdx
   pop  rsi
   pop  rdi
   
   mov  bx, 1                 ;state = 1;
   
   mov  r8, rdi               ;m
   mov  r9, rsi               ;mAux
   mov  r10, 290500           ;int score     = 290500;
   mov  r11, 0                ;int scoreAux  = 0;
   mov  r12, 1                ;int scoreUndu = 1;
   
   mov  rsi, r10
   call updateBoardP2         ;updateBoardP2_C(m, score);

   p_loop:                    ;while  {  
   cmp  bx, 1                 ;(state == 1)
   jne  p_endloop
      
     mov  rdi, r9
     mov  rsi, r8  
     call copyMatrixP2        ;copyMatrixP2_C(mAux,m);
     mov  r11, r10            ;scoreAux = score
        
     call getchP2             ;getchP2_C();
     
     mov  r13, 0              ;s1 = 0;
     mov  r14, 0              ;p  = 0;
     mov  r15, 0              ;s2 = 0;
     
     p_i:
     cmp al, 'i'              ;i:(105) up
     jne  p_j
       mov  rdi, r8
       mov  sil, 'L'
       call rotateMatrixLRP2   ;rotateMatrixLRP2_C(m,'L');
      
       call shiftNumbersLP2   ;s1 = shiftNumbersLP2_C(m);
       mov  r13d, eax
       call addPairsLP2       ;p  = addPairsLP2_C(m);
       mov  r14d, eax
       call shiftNumbersLP2   ;s2 = shiftNumbersLP2_C(m);
       mov  r15d, eax           
      
       mov  sil, 'R'
       call rotateMatrixLRP2   ;rotateMatrixLRP2_C(m,'R');
       jmp  p_moved
      
     p_j:
     cmp al, 'j'              ;j:(106) left
     jne  p_k
       mov  rdi, r8
       call shiftNumbersLP2   ;s1 = shiftNumbersLP2_C(m);
       mov  r13d, eax
       call addPairsLP2       ;p  = addPairsLP2_C(m);
       mov  r14d, eax
       call shiftNumbersLP2   ;s2 = shiftNumbersLP2_C(m);
       mov  r15d, eax           
      
      jmp  p_moved
   
     p_k:
     cmp al, 'k'              ;k:(107) down
     jne  p_l
       mov  rdi, r8
       mov  sil, 'R'
       call rotateMatrixLRP2   ;rotateMatrixLRP2_C(m,'R');
      
       call shiftNumbersLP2   ;s1 = shiftNumbersLP2_C(m);
       mov  r13d, eax
       call addPairsLP2       ;p  = addPairsLP2_C(m);
       mov  r14d, eax
       call shiftNumbersLP2   ;s2 = shiftNumbersLP2_C(m);
       mov  r15d, eax           
      
       mov  sil, 'L'
       call rotateMatrixLRP2   ;rotateMatrixLRP2_C(m,'L');
       jmp  p_moved
      
     p_l:
     cmp al, 'l'              ;l:(108) right
     jne  p_u
       mov  rdi, r8
       mov  sil, 'R'
       call rotateMatrixLRP2   ;rotateMatrixLRP2_C(m,'R');
       call rotateMatrixLRP2   ;rotateMatrixLRP2_C(m,'R');
      
       call shiftNumbersLP2   ;s1 = shiftNumbersLP2_C(m);
       mov  r13d, eax
       call addPairsLP2       ;p  = addPairsLP2_C(m);
       mov  r14d, eax
       call shiftNumbersLP2   ;s2 = shiftNumbersLP2_C(m);
       mov  r15d, eax           
      
       mov  sil, 'L'
       call rotateMatrixLRP2   ;rotateMatrixLRP2_C(m,'L');
       call rotateMatrixLRP2   ;rotateMatrixLRP2_C(m,'L');
       jmp  p_moved
      
     p_u:
     cmp al, 'u'              ;u:(117) Undu
     jne  p_ESC
       mov bx, 3              ;state = 3;
       jmp  p_moved
   
     p_ESC:
     cmp al, 27               ;ESC:(27) exit
     jne p_moved
       mov bx, 0              ;state=0;d 

     p_moved:
     movsxd r14, r14d         ;score = score + (long)p;
     add r10, r14
   
     cmp  r13d, 0             ;if ( (s1>0) || 
     jg  p_status2
       cmp  r14d, 0           ;(p>0) || 
       jg  p_status2
         cmp r15d, 0          ;(s2>0) ) 
         jle p_endifstatus2
           p_status2:
           mov  rdi, rdx
           mov  rsi, r9
           call copyMatrixP2  ;copyMatrixP2_C(mUndo,mAux);
           mov  r12, r11      ;scoreUndo = scoreAux
           mov  rdi, r8
           call insertTileP2  ;insertTileP2_C(m); 
           mov  bx, 1         ;state = 1;
     p_endifstatus2:   
   
     mov  rdi, r8
     mov  rsi, r10
     call updateBoardP2       ;updateBoardP2_C(m, score);
     mov  rsi, r9
     push rdx
     mov  dx, bx
     call checkEndP2          ;state = checkEndP2_C(m, mAux, state);
     mov  bx, ax
     pop  rdx
     mov  di, ax
     call printMessageP2      ;state = printMessageP2_C(state);
     mov  bx, ax
     
     cmp bx, 3                ;(state == 3) 
     jne p_endifstatus3
       mov  rdi, r8
       mov  rsi, rdx
       call copyMatrixP2      ;copyMatrixP2_C(m,mUndo);
       mov  r10, r12          ;score = scoreUndo;
       mov  bx, 1             ;state = 1;
       mov  rdi, r8
       mov  rsi, r10 
       call updateBoardP2     ;updateBoardP2_C(m, score);
     p_endifstatus3:
   
     jmp p_loop
   p_endloop:
   
   p_end:       
   ;restaurar l'estat dels registres que s'han guardat a la pila.
   pop r15
   pop r14
   pop r13
   pop r12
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
