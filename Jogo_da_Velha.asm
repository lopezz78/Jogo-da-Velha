TITLE Jogo da Velha
LER_CARAC MACRO
    MOV AH, 1
    INT 21H
ENDM

INI_DS MACRO
    MOV AX, @DATA
    MOV DS, AX
ENDM

FIM_PROG MACRO
    MOV AH, 4CH
    INT 21H
ENDM

IMP_STRING MACRO MSG
    PUSH_ALL     
    MOV AH, 9
    LEA DX, MSG
    INT 21H
    POP_ALL
ENDM

IMP_TABULEIRO MACRO

ENDM

LIMPA_TELA MACRO
    PUSH_ALL
    MOV AH, 06h       ; Função 06h: scroll up (rolar para cima)
    MOV AL, 00h       ; 0 = limpa todas as linhas
    MOV BH, 07h       ; Atributo da cor (texto cinza, fundo preto)
    MOV CX, 0000h     ; Canto superior esquerdo (linha 0, coluna 0)
    MOV DX, 184Fh     ; Canto inferior direito (linha 24, coluna 79)
    INT 10h           ; Chama a interrupção de vídeo

    ; Reposiciona o cursor no canto superior esquerdo
    MOV AH, 02h       ; Função 02h: posicionar cursor
    MOV BH, 00h       ; Página 0
    MOV DH, 00h       ; Linha 0
    MOV DL, 00h       ; Coluna 0
    INT 10h
    POP_ALL
ENDM

PUSH_ALL MACRO
    PUSH AX ; SALVAR OS REGISTRADORES NA PILHA
    PUSH BX
    PUSH CX
    PUSH DX
    PUSH SI
ENDM

POP_ALL MACRO
    POP SI ; RESTAURO OS REGISTRADORES
    POP DX
    POP CX
    POP BX
    POP AX
ENDM
.model SMALL
.STACK 100H

.DATA
    TABULEIRO DB '1', '2', '3','4','5','6' ,'7', '8', '9'
    MSG_ENFEITE DB '=---------------------------------------------------------------------------=$'
    MSG_JOGO db "                                 Jogo da Velha", 10,13,'$'
    MODO_JOGO db "Selecione o modo de jogo:",10,13,'$'
    ERRO DB 'Opcao Invalida!',10,13,'(Pressione Qualquer Tecla para Retornar)$'
    JogXJog db "1 - Jogador vs Jogador",10,13,'$'
    JogXComp db "2 - Jogador vs Computador",10,13,'$'
    JOGADORXJOGADOR DB '                        --> Jogador x Jogador <--$'
    JOGADORXCOMPUTADOR DB'                       --> Jogador x Computador <--$'
    SAIR_PROGRAMA DB '3 - Sair$'
    TURNO_CIRCULO DB 'TURNO DO CIRCULO: $'
    TURNO_XIS DB  'TURNO DO XIS: $'
    quebralinha db 10,13,'$'
    LINHAS   DB '+---+---+---+$'
    INVALIDO DB 'Casa Invalida! (Escolha entre 1-9)',10,13,'(Pressione Qualquer Tecla para Retornar)$'
    REPETIDA DB 'Esta Casa ja foi selecionada',10,13,'(Pressione Qualquer Tecla para Retornar)$'
    SouN DB '(S/N)$'
    VELHA DB 'Deu Velha!$'
    VITORIA_XIS DB 'VITORIA DO XIS!!!$'
    VITORIA_CIRCULO DB 'VITORIA DO CIRCULO!!!$'
    SAIR DB '(Pressione ESC para sair)$'
    RETORNAA DB '(Pressione Qualquer Tecla para continuar)$'
    TURNO_COMP DB 'Turno do Computador (O)...$',10,13,'$'
    ORDEM_COMP DB 4,0,2,6,8,1,3,5,7
    MSG_JXC DB '     Voce jogara como XIS',10,13,'     Venca se puder ;)$'
    MSG_JXJ DB '     Primeiro a jogar sera o XIS!',10,13,10,13,'     Sempre bom lembrar:',10,13,'          1- Vence quem completar uma lacuna primeiro ',10,13,'          (horizontal, vertical ou diagonal)',10,13,'          2- Se isso nao acontecer, quer dizer que deu velha (empate)$'
    ; 1 = Jogador x Jogador, 2 = Jogador x Computador
    MODO_ATUAL      DB 0

    ; Placar JxJ
    CONTADOR_X_JXJ  DW 0
    CONTADOR_O_JXJ  DW 0

    ; Placar JxC (Jogador vs Computador)
    CONTADOR_X_JXC  DW 0    ; vitórias do jogador (X)
    CONTADOR_O_JXC  DW 0    ; vitórias do computador (O)

    MSG_PLACAR_JXJ_X DB 'Placar - X: $'
    MSG_PLACAR_JXJ_O DB '  O: $'

    MSG_PLACAR_JXC_X DB 'Placar - Jogador(X): $'
    MSG_PLACAR_JXC_O DB '  Computador(O): $'

.CODE
MAIN PROC  

    INI_DS

TELA_INICIAL:

; INTERFACE DA TELA INICIAL
    LIMPA_TELA
    IMP_STRING MSG_ENFEITE
    IMP_STRING MSG_JOGO
    IMP_STRING MSG_ENFEITE
    IMP_STRING quebralinha

    IMP_STRING MODO_JOGO
    IMP_STRING quebralinha
    IMP_STRING JogXJog
    IMP_STRING JogXComp
    IMP_STRING quebralinha
    IMP_STRING SAIR

    LER_CARAC
    CMP AL, '1'
    JE JXJ 
    CMP AL, '2'
    JE JXC
    CMP AL, 27
    JE EXIT

; SE NAO OBEDECER NENHUMA DAS CONDICOES ACIMA, RETORNA PARA A PAGINA INICIAL
    LIMPA_TELA
    IMP_STRING ERRO
    LER_CARAC
    LIMPA_TELA
    JMP TELA_INICIAL

; CRIAMOS MODO DE JOGO PARA IMPLEMENTAR PLACAR EM CADA MODO, PARA NAO MISTURAREM 
; NOS INSPIRAMOS NO JOGO DA VELHA DO GOOGLE
JXJ:
    MOV MODO_ATUAL, 1           ; 1 = Jogador x Jogador
    CALL JOGADOR_X_JOGADOR
    JMP TELA_INICIAL


JXC:
    MOV MODO_ATUAL, 2           ; 2 = Jogador x Computador
    CALL JOGADOR_X_COMPUTADOR
    JMP TELA_INICIAL

EXIT:

    FIM_PROG
    
MAIN ENDP



JOGADOR_X_JOGADOR PROC ;(Jogador x Jogador)
    LIMPA_TELA
    IMP_STRING quebralinha
    IMP_STRING MSG_ENFEITE
    IMP_STRING quebralinha
    IMP_STRING MSG_JXJ ; MENSAGEM ANTES DE INICIALIZAR O JOGO
    IMP_STRING quebralinha
    IMP_STRING MSG_ENFEITE
    MOV AH,1
    INT 21H
    PUSH_ALL

INICIALIZADOR: ; TODA VEZ QUE INICIAR O JOGO, IRA RESETAR O TABULEIRO E O CONTADOR DE RODADAS
    CALL RESET_TABULEIRO
    MOV CX, 9 ; IRA VERIFICAR SE O JOGO DEU EMPATE (NUMERO DE JOGADAS TOTAIS)

; SEPARADO EM TURNOS DE CADA JOGADOR
RODADA_XIS:
    MOV DL, 'X' ; INDICO AO PROC LER JOGADA QUE A RODADA É DO XIS
    CALL LER_JOGADA
    JNZ VOLTA
    LIMPA_TELA
    CALL IMPRIME_TAB
    CALL WIN_CHECK ; VERIFICA SE HOUVE VENCEDOR
    JNZ RESTART ; SE ZF=1, JOGO ACABA E É RENICIADO
    DEC CX
    CMP CX, 0 ; SE 0, SIGNIFICA QUE TODAS AS RODADAS FORAM JOGADAS
    JE DRAW 
    JMP RODADA_CIRCULO


VOLTA:
    JMP VOLTAR


RODADA_CIRCULO:
    MOV DL, 'O' ; INDICO AO PROC LER JOGADA QUE A RODADA É DO CIRCULO
    CALL LER_JOGADA
    JNZ VOLTAR ; SE ZF=1, JOGO ACABA E É RENICIADO
    LIMPA_TELA
    CALL IMPRIME_TAB
    CALL WIN_CHECK ; VERIFICA SE HOUVE VENCEDOR
    JNZ RESTART
    DEC CX
    CMP CX, 0 ; SE CHEGAR A 0, SIGNIFICA QUE O JOGO DEU VELHA
    JE DRAW
    JMP RODADA_XIS

; AQUI MOSTRARA A OPCAO DE JOGAR NOVAMENTE OU ESCOLHER OUTRO MODO
; (VOLTAR PAGINA INICIAL)
RESTART:
    MOV AH, 1
    INT 21H

    JMP INICIALIZADOR

DRAW:
    IMP_STRING VELHA
    IMP_STRING quebralinha
    IMP_STRING RETORNAA
    MOV AH,1 
    INT 21H ; APENAS PARA PARAR A TELA NO LUGAR

    JMP INICIALIZADOR


VOLTAR:
    POP_ALL
    RET
JOGADOR_X_JOGADOR ENDP






JOGADOR_X_COMPUTADOR PROC ;(Jogador x Computador)

    LIMPA_TELA
    IMP_STRING quebralinha
    IMP_STRING MSG_ENFEITE
    IMP_STRING quebralinha
    IMP_STRING MSG_JXC ; MENSAGEM ANTES DE INICIALIZAR O JOGO
    IMP_STRING quebralinha
    IMP_STRING MSG_ENFEITE
    MOV AH,1
    INT 21H

    PUSH_ALL


INICIAL_PC:
    CALL RESET_TABULEIRO    ; MESMA ESTRATEGIA DO JOG X JOG
    MOV CX, 9          ; NUMERO MAXIMO DE RODADAS

TURNO_JOGADOR:
    MOV DL, 'X'
    CALL LER_JOGADA
    JNZ SAIR_TELA_INICIAL ; ESC PRESSIONADO, VOLTA AO MENU - MESMA ESTRATEGIA DO WIN E NO WIN, USANDO ZF
    JMP CONTINUAR     

; PARA ARRUMAR RELATIVE JUMP OF RANGE
SAIR_TELA_INICIAL:
    JMP SAIR_PC

CONTINUAR:
    LIMPA_TELA
    CALL IMPRIME_TAB
    CALL WIN_CHECK
    JNZ FIM_PARTIDA_PCC ; ALGUEM VENCEU
    DEC CX
    CMP CX, 0
    JE VELHA_PC
    JMP TURNO_COMPUTADOR

FIM_PARTIDA_PCC:
    JMP FIM_PARTIDA_PC

TURNO_COMPUTADOR:

    IMP_STRING quebralinha
    IMP_STRING TURNO_COMP

    CALL COMPUTADOR_JOGA ; ARMAZENARA A JOGADA DO COMPUTADOR NA MEMORIA

; MESMA IDEIA DO JXJ
    LIMPA_TELA  
    CALL IMPRIME_TAB
    CALL WIN_CHECK
    JNZ FIM_PARTIDA_PC
    DEC CX
    CMP CX, 0
    JE VELHA_PC

    JMP TURNO_JOGADOR

VELHA_PC:
    IMP_STRING VELHA
    IMP_STRING quebralinha
    IMP_STRING RETORNAA
    MOV AH, 1
    INT 21H             ; espera uma tecla
    JMP INICIAL_PC      ; recomeça outra partida nesse modo

FIM_PARTIDA_PC:
    ; WIN_CHECK já mostrou quem ganhou
    MOV AH, 1
    INT 21H             ; espera uma tecla
    JMP INICIAL_PC      ; começa nova partida

SAIR_PC:
    POP_ALL
    RET
JOGADOR_X_COMPUTADOR ENDP



; COMPUTADOR_JOGA
; Faz o computador jogar como 'O' seguindo ORDEM_COMP
; IA FACIL

COMPUTADOR_JOGA PROC
    PUSH_ALL

    LEA BX, TABULEIRO      ; BASE DO TABULEIRO
    LEA SI, ORDEM_COMP     ; PONTEIRO PARA O .DATA COM A ORDEM DE JOGADA
    MOV CX, 9              ; ATÉ NOVE CASAS POSSIVEIS ( NUMERO MAX DE TURNOS )

; NESSE CASO AQUI, TRATAMOS O TABULEIRO COMO POSICOES DAS CASAS(1-9) , NAO MAIS COMO MATRIZ
ESCOLHE_CASA:
    MOV AL, [SI]           ; AL = índice 0..8
    INC SI                 ; PROXIMA ITERAÇÃO ( SE NECESSÁRIO )

    XOR AH, AH
    MOV DI, AX             ; DI = INDICE DA CASA

; USAMOS O DI COMO SE FOSSE O SI ANTERIORMENTE
    MOV DL, [BX+DI]        ; lê conteúdo da casa
    CMP DL, '9'            ; se > '9', é 'X' ou 'O' (ocupada)
    JA  PROXIMA ; SE JA TIVER SIDO JOGADA, JUMP PARA O LOOP, ONDE ESCOLHE A PROXIMA SEQUENCIA

    ; casa livre → computador joga aqui
    MOV BYTE PTR [BX+DI], 'O' ; OUTRO METODO MAIS PRÁTICO DE ARMAZENAR NA MEMORIA DO TABULEIRO, USANDO DI COM O INDICE
    JMP FIM_COMP

PROXIMA:
    LOOP ESCOLHE_CASA      ; tenta próximo índice de prioridade

FIM_COMP:
    POP_ALL
    RET
COMPUTADOR_JOGA ENDP






IMPRIME_TAB PROC
    ; IMPRIME A MATRIZ DO TABULEIRO
    ; ENTRADA - BX O OFFSET DA MATRIZ, CH NUMERO DE LINHAS E DH NUMERO DE COLUNAS
    ; SAIDA - MATRIZ IMPRESSA COM AS JOGADAS FEITAS

    PUSH_ALL

    MOV AH,2 ; COMANDO IMPRESSÃO

    LEA BX, TABULEIRO
    MOV DH, 3 ;  PARAMETROS DO TABULEIRO
    MOV CH, 3 ; # LINHA
    XOR BX,BX ; INDICE COLUNA

    CMP MODO_ATUAL, 1 ; DEFININDO O MODO, A INTERFACE MOSTRARA QUAL MODO DE JOGO O USUARIO ESTA NO MOMENTO
    JNE COMP 

JOG_APENAS:
    IMP_STRING MSG_ENFEITE
    IMP_STRING MSG_JOGO
    IMP_STRING JOGADORXJOGADOR
    IMP_STRING quebralinha
    IMP_STRING MSG_ENFEITE
    IMP_STRING quebralinha
    JMP COLUNA

COMP:
    IMP_STRING MSG_ENFEITE
    IMP_STRING MSG_JOGO
    IMP_STRING JOGADORXCOMPUTADOR
    IMP_STRING quebralinha
    IMP_STRING MSG_ENFEITE
    IMP_STRING quebralinha

COLUNA: ; IMPRIME UMA COLUNA
    MOV CL,DH ; # COLUNA
    XOR SI,SI ; INDICE LINHA
    IMP_STRING LINHAS
    IMP_STRING quebralinha

LINHA: ; IMPIRME UMA LINHA
    MOV DL,'|' ; SEPARADOR DE CASAS
    INT 21H ; IMPRIMO
    MOV DL, ' ' ; ESPAÇO PROXIMO CARACTER
    INT 21H ; IMPRIMO   
    MOV DL,[BX][SI] ; LEIO ELEMENTO DA MATRIZ
    INT 21H ; IMPRIMO
    MOV DL, ' ' ; ESPAÇO PROXIMO CARACTER
    INT 21H ; IMPRIMO
    INC SI ; PROXIMA COLUNA
    DEC CL
    JNZ LINHA

    MOV DL,'|' ;BARREIRA DIREITA TAB
    INT 21H ; IMPRIMO 
    MOV DL, 10
    INT 21H
    ADD BX,3 ; PROXIMA LINHA
    DEC CH
    JNZ COLUNA

    IMP_STRING LINHAS
    IMP_STRING quebralinha


; MOSTRA O PLACAR DO MODO ATUAL
    CMP MODO_ATUAL, 1
    JE PLACAR_JXJ
    CMP MODO_ATUAL, 2
    JE PLACAR_JXC
    JMP FIM_PLACAR          ; SE DER ALGUM PROBLEMA, NAO MOSTRA NADA

PLACAR_JXJ:
    IMP_STRING MSG_PLACAR_JXJ_X
    MOV AX, CONTADOR_X_JXJ
    CALL IMP_NUM

    IMP_STRING MSG_PLACAR_JXJ_O
    MOV AX, CONTADOR_O_JXJ ; MOV NECESSARIO PARA ENTRAR EM IMP_NUM
    CALL IMP_NUM
    JMP FIM_PLACAR

PLACAR_JXC:
    IMP_STRING MSG_PLACAR_JXC_X
    MOV AX, CONTADOR_X_JXC
    CALL IMP_NUM

    IMP_STRING MSG_PLACAR_JXC_O
    MOV AX, CONTADOR_O_JXC
    CALL IMP_NUM

FIM_PLACAR:
    IMP_STRING quebralinha
    IMP_STRING SAIR
    IMP_STRING quebralinha
    IMP_STRING quebralinha
    IMP_STRING quebralinha
    POP_ALL

    RET
IMPRIME_TAB ENDP

;-------------------------------------------------
; IMP_NUM
; Entrada: AX = número (0..65535)
; Saída:  imprime o número em decimal
;-------------------------------------------------
IMP_NUM PROC
    PUSH AX
    PUSH BX
    PUSH CX
    PUSH DX

    CMP AX, 0 
    JNE IN_NUM ; INICIALIZA OS PARAMETROS PARA O EXEC

    ; SE FOR ZERO, SO IMPRIME '0'
    MOV DL, '0'
    MOV AH, 2
    INT 21h
    JMP IMP_NUM_RET

IN_NUM:
    XOR CX, CX        ; CONTADOR DE DIGITOS
    MOV BX, 10 ; DIVISOR

DIV_LOOP:
    XOR DX, DX
    DIV BX           ; AX = AX / 10, DX = resto
    PUSH DX          ; EMPILHA RESTO (dígito) DE TRAZ PRA FRENTE, PARA SER USADO NA HORA DE PRINTAR
    INC CX ; ADICIONANDO QUANTO MAIS DIGITOS
    CMP AX, 0
    JNE DIV_LOOP

PRINT_LOOP:
    POP DX  ; É IMPRESSO NA ORDEM CORRETA POR CAUSA DO FUNCIONAMENTO DA PILHA
    ADD DL, '0'
    MOV AH, 2
    INT 21h
    LOOP PRINT_LOOP ; QUANDO CX=0, TODOS OS CARACTERES FORAM IMPRESSOS

IMP_NUM_RET:
    POP DX
    POP CX
    POP BX
    POP AX
    RET
IMP_NUM ENDP








LER_JOGADA PROC
; LE A JOGADA DO USUARIO E ATUALIZA A MATRIZ
    PUSH_ALL

TURNO:
    MOV AH, 1
    LIMPA_TELA
    CALL IMPRIME_TAB

    CMP DL, 'X'
    JE RODADA_X

RODADA_O:
    IMP_STRING TURNO_CIRCULO
    INT 21H
    JMP VALIDA_1a9_ESC

RODADA_X:
    IMP_STRING TURNO_XIS
    INT 21H

; VERIFICA SE O INPUT ESTÁ ENTRE O CARACTERE '1' E '9'
VALIDA_1a9_ESC:
    CMP AL, 27 ; VERIFICA SE OS JOGADORES DESEJAM RETORNAR À TELA INICIAL 
    JE RETORNA
    CMP AL, '1'
    JB  CASA_INVALIDA
    CMP AL, '9'
    JA  CASA_INVALIDA
    JMP EXECUCAO

CASA_INVALIDA:
    IMP_STRING quebralinha
    IMP_STRING quebralinha
    IMP_STRING INVALIDO
    INT 21H ; TRAVA A TELA PARA O USUARIO VISUALIZAR A MENSAGEM DE ERRO
    JMP TURNO

RETORNA:
    JMP RETORNAR

EXECUCAO:
    LEA BX, TABULEIRO
    SUB AL, '1' ; TRANSFORMA O INPUT EM INDICE DA CASA
    XOR AH, AH ; RESETA PARA DIVISAO

    MOV BL,3 ; DEFINE O DIVIDENDO
    DIV BL
    MOV SI, AX
    SHR SI, 8 ; INDICE DA COLUNA CONCLUIDO

    MUL BL ; MULTIPLICO PARA RESULTAR EM INDICE DA LINHA
    MOV BX, AX ; INDICE DA LINHA CONCLUIDO

; VALIDA SE JA FOI JOGADA
    MOV AL, [BX][SI]
    CMP AL, '9'
    JA REPETIDO
    JMP FIM_DA_RODADA

; INDICA AOS JOGADDORES QUE JA FOI JOGADA A CASA SELECIONADA
REPETIDO:
    IMP_STRING quebralinha
    IMP_STRING quebralinha
    IMP_STRING REPETIDA
    MOV AH,1 
    INT 21H
    JMP TURNO ; RETORNA

FIM_DA_RODADA:
    XCHG DL, [BX][SI] 
    POP_ALL
    XOR AX, AX
    CMP AX, AX ; RETORNA AO PROGRAMA QUE O USUARIO QUER CONTINUAR POR FLAG
    RET 

RETORNAR:
    MOV AX, 1
    CMP AX, 0 ; RETORNA AO PROGRAMA QUE O USUARIO SAIRA DO PROGRAMA POR FLAG
    POP_ALL
    RET

LER_JOGADA ENDP







WIN_CHECK PROC
    PUSH_ALL
    LEA BX, TABULEIRO
    XOR SI,SI

; NESSE CHECK, O PROGRAMA CHECA AS POSIÇÕES HORIZONTAIS, VERTICAIS E DIAGONAIS DO TABULEIRO
; INDICANDO SE HOUVE VENCEDOR OU NAO
TEST_123: ; VERIFICA HORIZONTAL
    MOV AL, [BX][SI]       
    MOV DL, [BX][SI+1]     
    CMP AL, DL             
    JNE TEST_456
    MOV AL, [BX][SI+1]       
    MOV DL, [BX][SI+2]     
    CMP AL, DL 
    JNE TEST_456
    JMP WINNER

TEST_456: ; VERIFICA HORIZONTAL
    MOV AL, [BX+3][SI]       
    MOV DL, [BX+3][SI+1] 
    CMP AL, DL   
    JNE TEST_789
    MOV AL, [BX+3][SI+1]       
    MOV DL, [BX+3][SI+2] 
    CMP AL, DL
    JNE TEST_789
    JMP WINNER   

TEST_789: ; VERIFICA HORIZONTAL
    MOV AL, [BX+6][SI]       
    MOV DL, [BX+6][SI+1]     
    CMP AL, DL 
    JNE TEST_147
    MOV AL, [BX+6][SI+1]       
    MOV DL, [BX+6][SI+2]      
    CMP AL, DL 
    JE WIN

TEST_147: ; VERIFICA VERTICAL
    MOV AL, [BX][SI]       
    MOV DL, [BX+3][SI]     
    CMP AL, DL
    JNE TEST_258
    MOV AL, [BX+3][SI]       
    MOV DL, [BX+6][SI]     
    CMP AL, DL
    JE WIN  

TEST_258: ; VERIFICA VERTICAL
    MOV AL, [BX][SI+1]       
    MOV DL, [BX+3][SI+1] 
    CMP AL, DL   
    JNE TEST_369
    MOV AL, [BX+3][SI+1]       
    MOV DL, [BX+6][SI+1] 
    CMP AL, DL
    JE WIN 

TEST_369: ; VERIFICA VERTICAL
    MOV AL, [BX+2][SI]       
    MOV DL, [BX+3][SI+2] 
    CMP AL, DL   
    JNE TEST_159
    MOV AL, [BX+3][SI+2]       
    MOV DL, [BX+6][SI+2] 
    CMP AL, DL
    JE WIN 


TEST_159: ; VERIFICA DIAGONAL
    MOV AL, [BX][SI]       
    MOV DL, [BX+3][SI+1]     
    CMP AL, DL 
    JNE TEST_357
    MOV AL, [BX+3][SI+1]       
    MOV DL, [BX+6][SI+2]     
    CMP AL, DL 
    JE WIN

TEST_357: ; VERIFICA DIAGONAL
    MOV AL, [BX][SI+2]       
    MOV DL, [BX+3][SI+1]     
    CMP AL, DL 
    JNE NO_WIN
    MOV AL, [BX+3][SI+1]       
    MOV DL, [BX+6][SI]     
    CMP AL, DL 
    JE WIN

NO_WIN:
    POP_ALL
    XOR AX, AX
    CMP AX, AX      ; ZF=1 (não houve vitória)
    RET

WINNER:
WIN:
    ; Houve vitória. DL deve conter 'X' ou 'O'
    CMP DL, 'X'
    JE VIT_X

; Vitória do O
VIT_O:
    ; Escolhe qual contador incrementar com base no modo
    CMP MODO_ATUAL, 1
    JE VIT_O_JXJ
    CMP MODO_ATUAL, 2
    JE VIT_O_JXC
    JMP IMPRIME_VIT_O        ; fallback, se algo der errado

VIT_O_JXJ:
    INC CONTADOR_O_JXJ
    JMP IMPRIME_VIT_O

VIT_O_JXC:
    INC CONTADOR_O_JXC

IMPRIME_VIT_O:
    IMP_STRING VITORIA_CIRCULO
    IMP_STRING quebralinha
    IMP_STRING RETORNAA
    MOV AX, 1
    CMP AX, 0                ; ZF=0 (houve vitória)
    POP_ALL
    RET   

; Vitória do X
VIT_X:
    CMP MODO_ATUAL, 1
    JE VIT_X_JXJ
    CMP MODO_ATUAL, 2
    JE VIT_X_JXC
    JMP IMPRIME_VIT_X

VIT_X_JXJ:
    INC CONTADOR_X_JXJ
    JMP IMPRIME_VIT_X

VIT_X_JXC:
    INC CONTADOR_X_JXC

IMPRIME_VIT_X:
    IMP_STRING VITORIA_XIS
    IMP_STRING quebralinha
    IMP_STRING RETORNAA
    MOV AX, 1
    CMP AX, 0                ; ZF=0
    POP_ALL
    RET


WIN_CHECK ENDP


; RESETA PARA O TABULEIRO INICIAL
RESET_TABULEIRO PROC
    PUSH_ALL

    XOR AX, AX ; ONDE SERA DEFINIDO O CARACTERE DA CASA
    XOR BX, BX
    XOR SI, SI ; RESETA OS RESGISTRADORES QUE MANIPULAM A MATRIZ
    XOR CX, CX ; CONTADOR

    LEA BX, TABULEIRO   ; endereço da matriz

    MOV AL, '1' ; PRIMEIRO CARACTERE
    MOV CH, 3 ; NUMERO DE LINHAS 

LINHAAA:       
    MOV CL, 3  ; NUMERO DE COLUNAS       

RESET_LOOP:
    MOV [BX][SI], AL
    INC AL              ; próximo número ('2','3',...)
    INC SI             ; próxima posição na matriz
    DEC CL          ; SIGNIFICA QUE DEFINIU UMA COLUNA
    JNZ RESET_LOOP    ; SE TODAS AS COLUNAS DA LINHA FOR RESETADA, CONTINUA PARA A PROXIMA LINHA

    ADD BX, 3
    XOR SI, SI
    DEC CH
    JNZ LINHAAA 

    POP_ALL

    RET
RESET_TABULEIRO ENDP


; COMENTÁRIOS GERAIS DO CÓDIGO:
;   O nosso foco dentro desse projeto foi criar uma interface onde o usuário possa entender exatamente como interagir 
; com o programa, com tela de inicio, de modo de jogo e dentro dos modos de jogo, todas elas com instruções claras de funcionamento. Deixamos o jogo prático já que ele renicia todas vez que
; o iniciamos. Além disso, pela questão desse reset, pusemos um placar para mostrar quantas vitórias cada jogador tem.
;   Porém, pela questão do tempo, tivemos que deixar o modo de jogo jog x comp com um nível fraco (jogadas pré-definidas), mas ainda sim funcional

END MAIN