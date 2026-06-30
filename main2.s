.global main

.data
    msg_erro_divisao_zero: .asciz "Não é possivel dividir um número por zero!\n"
    len_erro_div = .- msg_erro_divisao_zero
    msg_erro_raiz_negativo: .asciz "Não é possível realizar a raiz quadrada com número negativo!\n"
    len_erro_raiz_negativo = .- msg_erro_raiz_negativo
    msg_erro_log: .asciz "Base e/ou logaritmando inválidos!\n"
    len_erro_log = .- msg_erro_log
    msg_erro_neg_ou_frac: .asciz "A operação não aceita operandos negativos ou fracionários\n"
    len_erro_neg_ou_frac = .- msg_erro_neg_ou_frac
    msg_erro_n_menor_r: .asciz "O valor de 'n' deve ser maior ou igual ao valor de 'r'!\n"
    len_erro_n_menor_r = .- msg_erro_n_menor_r

    ponto: .ascii "."
    quebra_linha: .ascii "\n"
    sinal_menos: .ascii "-"

.bss
    .lcomm buffer, 1024

    .lcomm formulas, 832 # buffer que armazena variáveis e funções

    .lcomm char_x, 1 # letra do parametro f(a) -> a
    .lcomm valor_x, 8 # guarda o valor do parametro f(12) -> 12


.section .rodata
    const_um: .double 1.0
    const_zero: .double 0.0
    const_dez: .double 10.0

.text

# avisar para o montador que essa função está em outro arquivo
.extern soma_func
.extern sub_func
.extern mul_func
.extern div_func
.extern fat_func
.extern inverso_func
.extern sqrt_func
.extern exponenciacao_func
.extern log_func
.extern arranjo_func
.extern combinacao_func
.extern prox_primo_func

# imprime uma string na saida padrao via syscall write
# entrada: rsi - ponteiro para a string, rdx - tamanho em bytes
# saida: string impressa na tela
print_string:
    push %rbp 
    mov %rsp, %rbp         

    mov $1, %rax
    movq $1, %rdi
    syscall

    mov %rbp, %rsp
    pop %rbp               
    ret

# converte um inteiro de 64 bits para texto e imprime na tela
# entrada: rax - numero inteiro com sinal
# saida: numero impresso na tela
# obs: trata numeros negativos imprimindo o sinal e usando o valor absoluto
print_int:
    push %rbp
    mov %rsp, %rbp
    sub $32, %rsp

    testq %rax, %rax # testa o valor de %rax
    jns converte_int_inicio # se for positivo ou zero (Jump if Not Sign), pula

    # chegou aqui é negativo
    pushq %rax # coloca o número na pilha


    mov $1, %rax 
    mov $1, %rdi
    leaq sinal_menos(%rip), %rsi
    mov $1, %rdx
    syscall

    popq %rax # restaura o número
    negq %rax # inverte o sinal

converte_int_inicio:

    movq $10, %rcx # divisor base 10
    movq %rbp, %rsi # ponteiro para o final do buffer
    decq %rsi
    movb $0, (%rsi)

    # tratamento para o número 0
    testq %rax, %rax
    jnz converte_int_loop
    decq %rsi
    movb $'0', (%rsi)
    jmp imprime_int_buffer


converte_int_loop:
    testq %rax, %rax
    jz imprime_int_buffer

    xor %rdx, %rdx
    divq %rcx          
    addb $'0', %dl      

    decq %rsi # move ponteiro pra trás
    movb %dl, (%rsi) # salva o char
    jmp converte_int_loop

imprime_int_buffer: 
    # calcular tamanho da string gerada
    movq %rbp, %rdx
    subq %rsi, %rdx
    decq %rdx # retirando o nulo

    movq $1, %rax
    movq $1, %rdi
    syscall

    mov %rbp, %rsp
    pop %rbp
    ret

# imprime um numero em ponto flutuante com 4 casas decimais
# entrada: xmm0 - numero a imprimir
# saida: numero impresso na tela no formato inteiro.fracionario
# obs: trata sinal negativo e preserva r12 (callee) e xmm0 (caller) nas chamadas
print_double:
    push %rbp
    mov %rsp, %rbp
    sub $16, %rsp

    ucomisd const_zero(%rip), %xmm0
    jae print_double_positivo # xmm0 >= 0.0

    # num negativo: imprime o sinal e segue com o valor absoluto
    mov $1, %rax
    mov $1, %rdi
    leaq sinal_menos(%rip), %rsi
    mov $1, %rdx
    syscall

    movsd const_zero(%rip), %xmm1
    subsd %xmm0, %xmm1
    movsd %xmm1, %xmm0

print_double_positivo:
    movsd %xmm0, -16(%rbp)

    # pega a parte inteira e imprime
    cvttsd2si %xmm0, %rax
    movq %rax, -8(%rbp)  # salva a parte inteira para subtrair depois
    call print_int 

    leaq ponto(%rip), %rsi
    movq $1, %rdx
    call print_string

    movsd -16(%rbp), %xmm0 # restaura xmm0

    cvtsi2sd -8(%rbp), %xmm1
    subsd %xmm1, %xmm0

    movq $4, %r8  # contador 

fracionaria_loop:
    mulsd const_dez(%rip), %xmm0  # multiplica por 10
    cvttsd2si %xmm0, %rax         # pega o novo inteiro (o dígito)
    movq %rax, -8(%rbp)

    movsd %xmm0, -16(%rbp)  # salvar %xmm0 antes do call
    call print_int
    movsd -16(%rbp), %xmm0  # restaurar %xmm0 após o call

    cvtsi2sd -8(%rbp), %xmm1
    subsd %xmm1, %xmm0

    decq %r8
    jnz fracionaria_loop

    mov %rbp, %rsp
    pop %rbp
    ret

# ponto de entrada do programa, monta o registro de ativacao
# entrada: nenhuma
# saida: nenhuma (cai direto em continua)
main:
    push %rbp
    movq %rsp, %rbp

# le uma linha do usuario e decide se e expressao, atribuicao, definicao ou chamada de funcao
# entrada: nenhuma
# saida: salta para a rotina adequada conforme o conteudo da linha
continua:
    # limpa a variável de parâmetro da rodada anterior
    movb $0, char_x(%rip)

    movq $0, %rax  # 0 -> read
    movq $0, %rdi # 0 > stdin
    leaq buffer(%rip), %rsi  
    movq $1024, %rdx 
    syscall

    # separar o op1
    leaq buffer(%rip), %rdi # %rdi aponta para o início da string

    # verifica se é de 'a' a 'z'
    movzbq (%rdi), %rcx
    cmpb $'a', %cl
    jb avalia_matematica # se n for letra     
    cmpb $'z', %cl
    ja avalia_matematica

    # atribuição
    cmpb $'=', 1(%rdi)
    je atribuir

    # chamada ou definição
    cmpb $'(', 1(%rdi)
    jne avalia_matematica # não é chamada de função
    #TODO: verifica atribuição

    # "letra(letra)
    movzbq 2(%rdi), %r8 # verifica dentro do parenteses
    cmpb $'a', %r8b
    jb executa_funcao  # ex: a(12)
    cmpb $'z', %r8b
    ja executa_funcao

    cmpb $'=', 4(%rdi)
    jne executa_funcao

    # aqui iremos salvar uma função
    jmp salva_funcao          

# avalia o primeiro operando, le o operador e despacha para a operacao correspondente
# entrada: rdi - ponteiro para a expressao
# saida: xmm2 - primeiro operando, salta para a rotina da operacao
avalia_matematica:
    call converte_expressao # %xmm0 -> valor, %rdi -> operador

    movsd %xmm0, %xmm2

    movzbq (%rdi), %r13 # %r13 -> operador
    incq %rdi

    cmpb $10, %r13b  # (\n), apenas imprime o operando
    je fim_func_double

    # + -> soma
    cmpb $'+', %r13b
    je soma

    # - -> subtração
    cmpb $'-', %r13b
    je subtracao

    # / -> divisão
    cmpb $'/', %r13b
    je divisao
    
    # * -> multiplicação
    cmpb $'*', %r13b
    je multiplicacao

    # r -> raiz quadrada
    cmpb $'r', %r13b
    je sqrt

    # i -> inverso
    cmpb $'i', %r13b
    je inverso

    # ^ -> exponenciação 
    cmpb $'^', %r13b
    je exponenciacao

    # ! -> fatorial
    cmpb $'!', %r13b
    je fatorial

    # a -> arranjo
    cmpb $'a', %r13b
    je arranjo

    # c -> combinação
    cmpb $'c', %r13b
    je combinacao

    # l -> logaritmo
    cmpb $'l', %r13b
    je logaritmo

    # p -> próximo primo
    cmpb $'p', %r13b
    je prox_primo

    jmp continua

# avalia o segundo operando a partir da posicao atual da expressao
# entrada: rdi - ponteiro para o segundo operando
# saida: xmm0 - valor do segundo operando, rdi - ponteiro atualizado
recebe_op2:
    pushq %rbp
    movq %rsp, %rbp

    call converte_expressao

    movq %rbp, %rsp
    pop %rbp
    ret

# MENSAGENS DE ERRO

# imprime o erro de divisao por zero e volta ao menu
# entrada: nenhuma
# saida: mensagem impressa, salta para continua
msg_erro_divisao:
    leaq msg_erro_divisao_zero(%rip), %rsi
    movq $len_erro_div, %rdx
    call print_string

    jmp continua

# imprime o erro de operando negativo ou fracionario e volta ao menu
# entrada: nenhuma
# saida: mensagem impressa, salta para continua
msg_erro_neg_frac:
    leaq msg_erro_neg_ou_frac(%rip), %rsi
    movq $len_erro_neg_ou_frac, %rdx
    call print_string

    jmp continua

# imprime o erro de n menor que r e volta ao menu
# entrada: nenhuma
# saida: mensagem impressa, salta para continua
msg_erro_n_r: 
    leaq msg_erro_n_menor_r(%rip), %rsi
    movq $len_erro_n_menor_r, %rdx
    call print_string

    jmp continua

               
msg_erro_logaritmo:
    leaq msg_erro_log(%rip), %rsi
    movq $len_erro_log, %rdx
    call print_string

    jmp continua

# imprime o erro de raiz de numero negativo e volta ao menu
# entrada: nenhuma
# saida: mensagem impressa, salta para continua
msg_erro_raiz:
    leaq msg_erro_raiz_negativo(%rip), %rsi
    movq $len_erro_raiz_negativo, %rdx
    call print_string

    jmp continua


# FUNÇÕES DE VALIDAÇÃO
# retorno: %rax = 1 representa o estado válido e o 0 inválido

# finaliza a validação atual retornando falha 
# entrada: nenhuma
# saida: rax = 0 (indica estado inválido)

estado_invalido:
    movq $0, %rax

    movq %rbp, %rsp     
    popq %rbp
    ret

# verifica se o operando em ponto flutuante é igual a zero
# entrada: xmm0 - número em ponto flutuante a ser verificado
# saida: rax = 1 se for diferente de zero, ou salta para estado_invalido (rax = 0) se for igual a zero
verifica_zero:
    pushq %rbp
    movq %rsp, %rbp

    ucomisd const_zero(%rip), %xmm0
    je estado_invalido
    movq $1, %rax
    
    movq %rbp, %rsp
    popq %rbp
    ret

# verifica se o operando em ponto flutuante é negativo
# entrada: xmm0 - número em ponto flutuante a ser verificado
# saida: rax = 1 se for maior ou igual a zero, ou salta para estado_invalido (rax = 0) se for menor que zero
verifica_negativo:
    pushq %rbp
    movq %rsp, %rbp

    ucomisd const_zero(%rip), %xmm0
    jb estado_invalido
    movq $1, %rax
    
    movq %rbp, %rsp
    popq %rbp
    ret

# verifica se o operando em ponto flutuante possui parte fracionária
# entrada: xmm0 - número em ponto flutuante a ser verificado
# saida: rax = 1 se for um número inteiro, ou salta para estado_invalido (rax = 0) se tiver decimais
verifica_inteiro:
    pushq %rbp
    movq %rsp, %rbp

    cvttsd2si %xmm0, %rax  # double -> inteiro 
    cvtsi2sd %rax, %xmm1   # inteiro -> double
    ucomisd %xmm1, %xmm0       
    jne estado_invalido    # se n forem iguais, tinha decimal
    movq $1, %rax
    
    movq %rbp, %rsp
    popq %rbp
    ret

# verifica se o valor de 'n' é maior ou igual ao valor de 'r' para arranjos/combinações
# entrada: rax - valor inteiro de 'n', rcx - valor inteiro de 'r'
# saida: rax = 1 se n >= r, ou salta para estado_invalido (rax = 0) se n < r
verifica_n_maior_r:
    pushq %rbp
    movq %rsp, %rbp

    cmpq %rcx, %rax    
    jl estado_invalido      
    movq $1, %rax
    
    movq %rbp, %rsp
    popq %rbp
    ret


# verifica se o logaritmando ou a base do logaritmo são estritamente maiores que zero
# entrada: xmm0 - número em ponto flutuante a ser verificado
# saida: rax = 1 se for maior que zero, ou salta para estado_invalido (rax = 0) se for menor ou igual a zero
verifica_logaritmo:
    pushq %rbp
    movq %rsp, %rbp

    ucomisd const_zero(%rip), %xmm0 
    jbe estado_invalido      
    movq $1, %rax
    
    movq %rbp, %rsp
    popq %rbp
    ret

# verifica se a base do logaritmo é igual a 1 (base inválida)
# entrada: xmm0 - número em ponto flutuante representando a base
# saida: rax = 1 se a base for diferente de 1, ou salta para estado_invalido (rax = 0) se for igual a 1
verifica_base_log:
    pushq %rbp
    movq %rsp, %rbp

    ucomisd const_um(%rip), %xmm0 
    je estado_invalido      
    movq $1, %rax
    
    movq %rbp, %rsp
    pop %rbp
    ret

# le o segundo operando e soma os dois
# entrada: xmm2 - primeiro operando
# saida: xmm0 - resultado da soma, salta para fim_func_double
soma:

    call recebe_op2

    # soma em double
    movsd %xmm0, %xmm1 #op2
    movsd %xmm2, %xmm0
    
    call soma_func

    jmp fim_func_double


# le o segundo operando e subtrai o segundo do primeiro
# entrada: xmm2 - primeiro operando
# saida: xmm0 - resultado da subtracao, salta para fim_func_double
subtracao:
    call recebe_op2

    movsd %xmm0, %xmm1
    movsd %xmm2, %xmm0

    call sub_func

    jmp fim_func_double

# le o segundo operando e divide o primeiro pelo segundo
# entrada: xmm2 - primeiro operando
# saida: xmm0 - resultado da divisao, salta para fim_func_double
# obs: verifica divisor zero antes de chamar div_func
divisao:
    call recebe_op2

    call verifica_zero
    cmpq $0, %rax
    je msg_erro_divisao

    movsd %xmm0, %xmm1
    movsd %xmm2, %xmm0
    call div_func

    jmp fim_func_double

# le o segundo operando e multiplica os dois
# entrada: xmm2 - primeiro operando
# saida: xmm0 - resultado da multiplicacao, salta para fim_func_double
multiplicacao:
    call recebe_op2

    movsd %xmm0,  %xmm1
    movsd %xmm2, %xmm0
    
    call mul_func

    jmp fim_func_double

# calcula o fatorial do primeiro operando
# entrada: xmm2 - numero a calcular
# saida: rax - resultado do fatorial, salta para fim_func_int
# obs: valida que o operando e inteiro e nao negativo antes de chamar
fatorial:
    movsd %xmm2, %xmm0

    call verifica_negativo
    cmpq $0, %rax
    je msg_erro_neg_frac

  
    movsd %xmm2, %xmm0

    call verifica_inteiro
    cmpq $0, %rax
    je msg_erro_neg_frac
    
    cvttsd2si %xmm0, %rdi # double -> inteiro 
    call fat_func

    jmp fim_func_int

# calcula o inverso multiplicativo do primeiro operando (1 / x)
# entrada: xmm2 - numero a inverter
# saida: xmm0 - resultado do inverso, salta para fim_func_double
# obs: verifica operando zero antes de chamar inverso_func
inverso:
    movsd %xmm2, %xmm0

    call verifica_zero
    cmpq $0, %rax
    je msg_erro_divisao

    movsd %xmm2, %xmm0
    call inverso_func

    jmp fim_func_double

# calcula a raiz quadrada do primeiro operando
# entrada: xmm2 - numero a calcular
# saida: xmm0 - resultado da raiz, salta para fim_func_double
# obs: verifica operando negativo antes de chamar sqrt_func
sqrt:
    movsd %xmm2, %xmm0

    call verifica_negativo
    cmpq $0, %rax
    je msg_erro_raiz

    movsd %xmm2, %xmm0
    call sqrt_func

    jmp fim_func_double

# le o segundo operando e calcula o logaritmo
# entrada: xmm2 - logaritmando, xmm0 (apos recebe_op2) - base
# saida: xmm0 - resultado do logaritmo, salta para fim_func_double
# obs: valida logaritmando > 0, base > 0 e base diferente de 1
logaritmo: 
    call recebe_op2
    movsd %xmm0, %xmm3 #salva temporariamente para não perder

    # verifica base
    call verifica_logaritmo # base <= 0
    cmpq $0, %rax
    je msg_erro_logaritmo

    movsd %xmm3, %xmm0
    call verifica_base_log  # base == 1
    cmpq $0, %rax
    je msg_erro_logaritmo



    # verifica logaritmando
    movsd %xmm2, %xmm0 
    call verifica_logaritmo # logaritmando <= 0
    cmpq $0, %rax
    je msg_erro_logaritmo

    movsd %xmm3, %xmm0 # xmm0 = base
    movsd %xmm2, %xmm1 # xmm1 = logaritmando
    call log_func

    jmp fim_func_double

# le o segundo operando e calcula base elevada ao expoente
# entrada: xmm2 - base, xmm0 (apos recebe_op2) - expoente
# saida: xmm0 - resultado da potencia, salta para fim_func_double
exponenciacao:
    call recebe_op2

    movsd %xmm0, %xmm1
    movsd %xmm2, %xmm0

    call exponenciacao_func

    jmp fim_func_double

# le o segundo operando e calcula o arranjo de n elementos tomados r a r
# entrada: xmm2 - n, xmm0 (apos recebe_op2) - r
# saida: rax - resultado do arranjo, salta para fim_func_int
# obs: valida que n e r sao inteiros nao negativos e que n >= r
arranjo:
    call recebe_op2    
    movsd %xmm0, %xmm3 # salva temporariamente

    # verifica n
    movsd %xmm2, %xmm0
    call verifica_negativo  
    cmpq $0, %rax
    je msg_erro_neg_frac

    movsd %xmm2, %xmm0
    call verifica_inteiro
    cmpq $0, %rax
    je msg_erro_neg_frac

    # verifica r
    movsd %xmm3, %xmm0
    call verifica_negativo  
    cmpq $0, %rax
    je msg_erro_neg_frac

    movsd %xmm3, %xmm0
    call verifica_inteiro
    cmpq $0, %rax
    je msg_erro_neg_frac

    # verifica se n >= r
    cvttsd2si %xmm2, %rax # %rax = n
    cvttsd2si %xmm3, %rcx # %rcx = r
    call verifica_n_maior_r
    cmpq $0, %rax
    je msg_erro_n_r

    cvttsd2si %xmm2, %rdi # %rdi = n
    cvttsd2si %xmm3, %rsi # %rsi = r
    call arranjo_func      

    jmp fim_func_int
    
# le o segundo operando e calcula a combinacao de n elementos tomados r a r
# entrada: xmm2 - n, xmm0 (apos recebe_op2) - r
# saida: rax - resultado da combinacao, salta para fim_func_int
# obs: valida que n e r sao inteiros nao negativos e que n >= r
combinacao:
    call recebe_op2
    movsd %xmm0, %xmm3 # salva temporariamente

    # verifica n
    movsd %xmm2, %xmm0
    call verifica_negativo  
    cmpq $0, %rax
    je msg_erro_neg_frac

    movsd %xmm2, %xmm0
    call verifica_inteiro
    cmpq $0, %rax
    je msg_erro_neg_frac

    # verifica r
    movsd %xmm3, %xmm0
    call verifica_negativo  
    cmpq $0, %rax
    je msg_erro_neg_frac

    movsd %xmm3, %xmm0
    call verifica_inteiro
    cmpq $0, %rax
    je msg_erro_neg_frac

    # verifica se n >= r
    cvttsd2si %xmm2, %rax # %rax = n
    cvttsd2si %xmm3, %rcx # %rcx = r
    call verifica_n_maior_r
    cmpq $0, %rax
    je msg_erro_n_r

    cvttsd2si %xmm2, %rdi # %rdi = n
    cvttsd2si %xmm3, %rsi # %rsi = r
    call combinacao_func

    jmp fim_func_int

# encontra o proximo primo a partir do primeiro operando
# entrada: xmm2 - valor inicial
# saida: rax - proximo primo, salta para fim_func_int
prox_primo:
    cvttsd2si %xmm2, %rdi

    call prox_primo_func

    jmp fim_func_int


# POSSÍVEIS FINAIS

# imprime o resultado de uma operacao com retorno em ponto flutuante e volta ao menu
# entrada: xmm0 - resultado da operacao
# saida: resultado impresso, salta para continua
fim_func_double:
    call print_double

    leaq quebra_linha(%rip), %rsi
    movq $1, %rdx
    call print_string
    
    jmp continua

# imprime o resultado de uma operacao com retorno inteiro e volta ao menu
# entrada: rax - resultado da operacao
# saida: resultado impresso, salta para continua
fim_func_int:
    call print_int

    leaq quebra_linha(%rip), %rsi
    movq $1, %rdx
    call print_string
    
    jmp continua

# guarda uma variavel simples na tabela de formulas (ex: a=10)
# entrada: rcx - letra da variavel, rdi - ponteiro para a definicao
# saida: variavel armazenada, segue para copia_loop
atribuir:
    subb $'a', %cl
    imulq $32, %rcx
    leaq formulas(%rip), %rsi
    addq %rcx, %rsi  

    movb (%rdi), %al # salva a letra do parâmetro
    movb %al, (%rsi)
    incq %rsi

    addq $2, %rdi
    jmp copia_loop

# guarda a definicao de uma funcao na tabela de formulas (ex: f(x)=x*2)
# entrada: rcx - letra da funcao, rdi - ponteiro para a definicao
# saida: funcao armazenada, segue para copia_loop
salva_funcao:
    # (letra - 'a') * 32
    subb $'a', %cl
    imulq $32, %rcx
    leaq formulas(%rip), %rsi
    addq %rcx, %rsi  

    movb 2(%rdi), %al # salva a letra do parâmetro
    movb %al, (%rsi)
    incq %rsi

    addq $5, %rdi # pula até o '='

# copia a formula caractere a caractere ate a quebra de linha
# entrada: rdi - origem, rsi - destino na tabela
# saida: formula copiada, salta para continua ao encontrar o fim
copia_loop:
    movb (%rdi), %al 

    movb %al, (%rsi) 
    cmpb $10, %al
    je continua

    incq %rdi
    incq %rsi
    jmp copia_loop

# executa uma funcao salva, avaliando o argumento e a formula correspondente
# entrada: rcx - letra da funcao, rdi - ponteiro para a chamada
# saida: char_x e valor_x preenchidos, rdi aponta para a formula, salta para avalia_matematica
executa_funcao:
    # o offset da função chamada
    subb $'a', %cl
    imulq $32, %rcx
    pushq %rcx # guarda o offset na pilha

    # resgata qual a letra do parâmtetro dessa função
    leaq formulas(%rip), %r8
    addq %rcx, %r8
    movzbq (%r8), %r9 # pega o byte 0 do slot (a letra do parâmetro)
    movb %r9b, char_x(%rip) # salva em char_x

    # pegando o número da chamada
    addq $2, %rdi             
    call converte_expressao  
    movsd %xmm0, valor_x(%rip)# Salva o 12.0 pronto na variável 'valor_x'
    incq %rdi                 # Pula o ')'

    # redirecionar a leitura para a fórmula salva na memória
    popq %rcx # pega o offset de volta
    leaq formulas(%rip), %rdi 
    addq %rcx, %rdi           
    incq %rdi # pula o byte do parâmetro e e vai na fórmula

    # devolve o controle para o avaliador principal
    jmp avalia_matematica



# sai %xmm0 -> double com sinal e %rdi -> ponteiro onde parou de ler, tem q incrementar dps
converte_expressao:
    push %rbp
    mov %rsp, %rbp
    sub $16, %rsp # dois espaços para as variáveis q iremos usar

    xor %rax, %rax # acc = 0
    movq $10, %r8 # constante 10 para multiplicação e divisão
    movq $0, %r11 # flag de negativo -> 0

    cmpb $'-', (%rdi) # compara o - com a posição q o rdi tá apontando
    jne verifica_variavel_dinamica # se n for negativo, n precisa fazer nd
    
    # se for negativo
    movq $1, %r11
    incq %rdi # tava em -, vai para o num

verifica_variavel_dinamica:
    movzbq (%rdi), %r10
    cmpb char_x(%rip), %r10b # a letra atual é o parâmetro
    je carrega_parametro # se for, vai para o carrega_parametro

    # se n for parametro e nem letra
    cmpb $'a', %r10b
    jb converte_parte_inteira
    cmpb $'z', %r10b
    ja converte_parte_inteira

    # se for uma letra
    movq %r10, %rcx
    subb $'a', %cl
    imulq $32, %rcx
    leaq formulas(%rip), %r9
    addq %rcx, %r9

    pushq %r11 # preserva o sinal
    pushq %rdi # preserva o ponteiro atual

    leaq 1(%r9), %rdi 
    call converte_expressao

    popq %rdi
    popq %r11
    incq %rdi

    movsd %xmm0, -8(%rbp)
    fldl -8(%rbp) 
    jmp fim_conversao

# acumula a parte inteira do numero, digito a digito
# entrada: rdi - ponteiro para o digito atual, rax - acumulador
# saida: rax - parte inteira acumulada, salta para verifica_ponto ao terminar
converte_parte_inteira:
    movzbq (%rdi), %rcx # pega o byte do digito e armazena em rcx
    
    # verificando se eh um número
    cmpb $'0', %cl
    jb verifica_ponto
    cmpb $'9', %cl
    ja verifica_ponto

    andb $0x0F, %cl # ascii para decimal
    mulq %r8 # acc *= 10
    addq %rcx, %rax # acc += digito
    
    incq %rdi
    jmp converte_parte_inteira

# carrega o valor do parametro da funcao no lugar da letra
# entrada: valor_x - valor do parametro
# saida: xmm0 e fpu carregados com o valor, salta para fim_conversao
carrega_parametro: 
    # se for a letra for o parametro
    movsd valor_x(%rip), %xmm0
    movsd %xmm0, -8(%rbp)
    fldl -8(%rbp) 
    
    incq %rdi # pula a letra do parâmetro
    jmp fim_conversao # vai direto pro final

# passa a parte inteira para a fpu e verifica se ha parte fracionaria
# entrada: rax - parte inteira, rdi - ponteiro para o caractere atual
# saida: parte inteira na fpu, segue para a parte fracionaria ou para o fim
verifica_ponto:
    # passa o q tá em acc para a fpu (no primeiro slot)
    movq %rax, -8(%rbp) # n dá pra passar direto, tem que colocar na pilha primeiro
    fildq -8(%rbp)        

    # vericica ponto do decimal
    cmpb $'.', %cl
    jne fim_conversao

    incq %rdi
    movq $1, %r9 # %r9 vai ser o divisor

# acumula a parte fracionaria do numero usando a fpu
# entrada: rdi - ponteiro para o digito atual, r9 - divisor acumulado
# saida: parte fracionaria somada ao valor na fpu
converte_parte_fracionaria:
    # verifica se é número
    movzbq (%rdi), %rcx
    cmpb $'0', %cl
    jb fim_conversao  
    cmpb $'9', %cl
    ja fim_conversao

    # multiplica o nosso divisor atual por 10
    movq %r9, %rax
    mulq %r8
    movq %rax, %r9 # %r9 = %r9 * 10

    # processa o dígito como ponto flutuante
    andb $0x0F, %cl
    movq %r9, -16(%rbp) # segundo slot
    fildq -16(%rbp) # empilha o divisor: st(0)=divisor, st(1)=acumulador

    movq %rcx, -16(%rbp)
    fildq -16(%rbp) # empilha o dígito na FPU: st(0)=digito st=(1)=divisor, st(2)=acumulador
    
    fdivp # st(0) = digito / divisor
    faddp # st(0) = acumulador + st(0)

    incq %rdi
    jmp converte_parte_fracionaria

# aplica o sinal negativo ao resultado, se necessario
# entrada: r14 - flag de negativo, fpu - valor acumulado
# saida: valor na fpu com o sinal correto
fim_conversao:
   # verifica o sinal
    cmpq $1, %r11            
    jne desempilha
    
    fchs # inverte o sinal do st(0)

# move o resultado da fpu para xmm0 e encerra a conversao
# entrada: fpu - valor final
# saida: xmm0 - valor convertido, r14 restaurado
desempilha:
    # coloca em %xmm0
    fstpl -8(%rbp)            
    movsd -8(%rbp), %xmm0     

    mov %rbp, %rsp
    pop %rbp
    ret

