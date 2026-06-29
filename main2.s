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

print_string:
    push %rbp 
    mov %rsp, %rbp         

    mov $1, %rax
    movq $1, %rdi
    syscall

    mov %rbp, %rsp
    pop %rbp               
    ret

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

print_double:
    push %rbp
    mov %rsp, %rbp
    sub $32, %rsp

    movq %r12, -24(%rbp) # salva r12

    ucomisd const_zero(%rip), %xmm0
    jae double_positivo     # Se %xmm0 >= 0.0, pula direto

    mov $1, %rax
    mov $1, %rdi
    leaq sinal_menos(%rip), %rsi
    mov $1, %rdx
    syscall

    # inverte o sinal
    movsd const_zero(%rip), %xmm1
    subsd %xmm0, %xmm1
    movsd %xmm1, %xmm0

double_positivo:
    movsd %xmm0, -16(%rbp)  # salva o xmm0 (já positivado) 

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

    movq $4, %r12  # contador 

fracionaria_loop:
    mulsd const_dez(%rip), %xmm0  # multiplica por 10
    cvttsd2si %xmm0, %rax # pega o novo inteiro (o dígito)
    movq %rax, -8(%rbp)

    movsd %xmm0, -16(%rbp)  # salvar %xmm0 antes do call
    call print_int
    movsd -16(%rbp), %xmm0  # restaurar %xmm0 após o call

    cvtsi2sd -8(%rbp), %xmm1
    subsd %xmm1, %xmm0

    decq %r12
    jnz fracionaria_loop

    movq -24(%rbp), %r12 # restaura o r12
    mov %rbp, %rsp
    pop %rbp
    ret

main:
    push %rbp
    movq %rsp, %rbp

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

recebe_op2:
    pushq %rbp
    movq %rsp, %rbp

    call converte_expressao

    movq %rbp, %rsp
    pop %rbp
    ret

# MENSAGENS DE ERRO
msg_erro_divisao:
    leaq msg_erro_divisao_zero(%rip), %rsi
    movq $len_erro_div, %rdx
    call print_string

    jmp continua

msg_erro_neg_frac:
    leaq msg_erro_neg_ou_frac(%rip), %rsi
    movq $len_erro_neg_ou_frac, %rdx
    call print_string

    jmp continua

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

msg_erro_raiz:
    leaq msg_erro_raiz_negativo(%rip), %rsi
    movq $len_erro_raiz_negativo, %rdx
    call print_string

    jmp continua

soma:

    call recebe_op2

    # soma em double
    movsd %xmm0, %xmm1 #op2
    movsd %xmm2, %xmm0
    
    call soma_func

    jmp fim_func_double


subtracao:
    call recebe_op2

    movsd %xmm0, %xmm1
    movsd %xmm2, %xmm0

    call sub_func

    jmp fim_func_double

divisao:
    call recebe_op2

    movsd %xmm0, %xmm1
    movsd %xmm2, %xmm0

    ucomisd const_zero(%rip), %xmm1
    je msg_erro_divisao

    call div_func

    jmp fim_func_double

multiplicacao:
    call recebe_op2

    movsd %xmm0,  %xmm1
    movsd %xmm2, %xmm0
    
    call mul_func

    jmp fim_func_double

fatorial:
    movsd %xmm2, %xmm0

    ucomisd const_zero(%rip), %xmm0
    jb msg_erro_neg_frac

    cvttsd2si %xmm0, %rax # double -> inteiro 
    cvtsi2sd %rax, %xmm1 # inteiro -> double
    ucomisd %xmm1, %xmm0
    jne msg_erro_neg_frac # se n forem iguais, tinha decimal
    
    movq %rax, %rdi

    call fat_func
    jmp fim_func_int

inverso:
    movsd %xmm2, %xmm0
    
    ucomisd const_zero(%rip), %xmm0
    je msg_erro_divisao

    call inverso_func

    jmp fim_func_double

sqrt:
    movsd %xmm2, %xmm0

    ucomisd const_zero(%rip), %xmm0
    jl msg_erro_raiz

    call sqrt_func

    jmp fim_func_double

logaritmo: 
    call recebe_op2
    
    movsd %xmm0, %xmm1 # xmm1 = logaritmando
    movsd %xmm2, %xmm0 # xmm0 = base

    ucomisd const_zero(%rip), %xmm1 # funciona como cmpq só que para números ponto flutuante de 64 bits
    jbe msg_erro_logaritmo # logaritmando <= 0

    ucomisd const_zero(%rip), %xmm0 
    jbe msg_erro_logaritmo # base <= 0
    
    ucomisd const_um(%rip), %xmm0
    je msg_erro_logaritmo # base == 1

    call log_func

    jmp fim_func_double

exponenciacao:
    call recebe_op2

    movsd %xmm0, %xmm1
    movsd %xmm2, %xmm0

    call exponenciacao_func

    jmp fim_func_double

arranjo:
    call recebe_op2        

    
    ucomisd const_zero(%rip), %xmm2 
    jb msg_erro_neg_frac    

    cvttsd2si %xmm2, %rax  
    cvtsi2sd %rax, %xmm1       
    ucomisd %xmm1, %xmm2       
    jne msg_erro_neg_frac         

    
    ucomisd const_zero(%rip), %xmm0
    jb msg_erro_neg_frac            

    cvttsd2si %xmm0, %rcx   
    cvtsi2sd %rcx, %xmm1
    ucomisd %xmm1, %xmm0
    jne msg_erro_neg_frac  

    # %rax = n, %rcx = r. 
    cmpq %rcx, %rax            
    jl msg_erro_n_r        

    movq %rax, %rdi # 1 parametro -> n
    movq %rcx, %rsi # 2 parametro -> r

    call arranjo_func      

    jmp fim_func_int
    
combinacao:
    call recebe_op2

    
    ucomisd const_zero(%rip), %xmm2
    jb msg_erro_neg_frac    

    cvttsd2si %xmm2, %rax  
    cvtsi2sd %rax, %xmm1       
    ucomisd %xmm1, %xmm2       
    jne msg_erro_neg_frac         

    ucomisd const_zero(%rip), %xmm0
    jb msg_erro_neg_frac            

    cvttsd2si %xmm0, %rcx   
    cvtsi2sd %rcx, %xmm1
    ucomisd %xmm1, %xmm0
    jne msg_erro_neg_frac  

    # %rax = n, %rcx = r. 
    cmpq %rcx, %rax            
    jl msg_erro_n_r     

    movq %rax, %rdi # 1 parametro -> n
    movq %rcx, %rsi # 2 parametro -> r

    call combinacao_func

    jmp fim_func_int

prox_primo:
    cvttsd2si %xmm2, %rdi

    call prox_primo_func

    jmp fim_func_int


# POSSÍVEIS FINAIS

fim_func_double:
    call print_double

    leaq quebra_linha(%rip), %rsi
    movq $1, %rdx
    call print_string
    
    jmp continua

fim_func_int:
    call print_int

    leaq quebra_linha(%rip), %rsi
    movq $1, %rdx
    call print_string
    
    jmp continua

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

copia_loop:
    movb (%rdi), %al 

    movb %al, (%rsi) 
    cmpb $10, %al
    je continua

    incq %rdi
    incq %rsi
    jmp copia_loop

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
    sub $32, %rsp

    movq %r14, -24(%rbp)

    xor %rax, %rax # acc = 0
    movq $10, %r8 # constante 10 para multiplicação e divisão
    movq $0, %r14 # flag de negativo -> 0   

    cmpb $'-', (%rdi) # compara o - com a posição q o rdi tá apontando
    jne verifica_variavel_dinamica # se n for negativo, n precisa fazer nd
    
    # se for negativo
    movq $1, %r14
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

    pushq %r14 # preserva o sinal
    pushq %rdi # preserva o ponteiro atual

    leaq 1(%r9), %rdi 
    call converte_expressao

    popq %rdi
    popq %r14
    incq %rdi

    movsd %xmm0, -8(%rbp)
    fldl -8(%rbp) 
    jmp fim_conversao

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

carrega_parametro: 
    # se for a letra for o parametro
    movsd valor_x(%rip), %xmm0
    movsd %xmm0, -8(%rbp)
    fldl -8(%rbp) 
    
    incq %rdi # pula a letra do parâmetro
    jmp fim_conversao # vai direto pro final

verifica_ponto:
    # passa o q tá em acc para a fpu (no primeiro slot)
    movq %rax, -8(%rbp) # n dá pra passar direto, tem que colocar na pilha primeiro
    fildq -8(%rbp)        

    # vericica ponto do decimal
    cmpb $'.', %cl
    jne fim_conversao

    incq %rdi
    movq $1, %r9 # %r9 vai ser o divisor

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

fim_conversao:
   # verifica o sinal
    cmpq $1, %r14             
    jne desempilha
    
    fchs # inverte o sinal do st(0)

desempilha:
    # coloca em %xmm0
    fstpl -8(%rbp)            
    movsd -8(%rbp), %xmm0     

    movq -24(%rbp), %r14 # restaurar r14 callee-saved
    mov %rbp, %rsp
    pop %rbp
    ret

