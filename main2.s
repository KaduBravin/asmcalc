.global main

.data
    msg_erro_divisao_zero: .asciz "Não é possivel dividir um número por zero!\n"
    msg_erro_raiz_negativo: .asciz "Não é possível realizar a raiz quadrada com número negativo!\n"
    msg_erro_log: .asciz "Base e/ou logaritmando inválidos!\n"
    msg_erro_neg_ou_frac: .asciz "A operação não aceita operandos negativos ou fracionários\n"
    msg_erro_n_menor_r: .asciz "O valor de 'n' deve ser maior ou igual ao valor de 'r'!\n"

    # teste
    fmt_out: .asciz "%lf\n"


.bss
    .lcomm buffer, 1024
    .lcomm op1, 8 # operador 1

.section .rodata
    const_um: .double 1.0
    const_zero: .double 0.0

.text

# avisar para o montador que essa função está em outro arquivo
.extern soma_func

main:
    push %rbp
    movq %rsp, %rbp

inicio:
    movq $0, %rax  # 0 -> read
    movq $0, %rdi # 0 > stdin
    leaq buffer(%rip), %rsi  
    movq $1024, %rdx 
    syscall

    # separar o op1
    leaq buffer(%rip), %rdi # %rdi aponta para o início da string
    call converte_expressao # %xmm0 -> valor, %rdi -> operador

    # salva o op1 na pilha
    movsd %xmm0, op1(%rip) 

    movzbq (%rdi), %r13 # %r13 -> operador
    incq %rdi
    
    # + -> soma
    cmpb $'+', %r13b
    je soma

    // # - -> subtração
    // cmpb $'-', %r13b
    // je subtracao

    // # / -> divisão
    // cmpb $'/', %r13b
    // je divisao
    
    // # * -> multiplicação
    // cmpb $'*', %r13b
    // je multiplicacao

    // # r -> raiz quadrada
    // cmpb $'r', %r13b
    // je sqrt

    // # i -> inverso
    // cmpb $'i', %r13b
    // je inverso

    // # ^ -> exponenciação 
    // cmpb $'^', %r13b
    // je exponenciacao

    // # ! -> fatorial
    // cmpb $'!', %r13b
    // je fatorial

    // # a -> arranjo
    // cmpb $'a', %r13b
    // je arranjo

    // # c -> combinação
    // cmpb $'c', %r13b
    // je combinacao

    // # p -> próximo primo
    // cmpb $'p', %r13b
    // je prox_primo


    # finaliza o programa, caso não for um símbolo certo
    pop %rbp
    mov $60, %rax
    mov $0, %rdi
    syscall

soma:
    call recebe_op2

    # soma em double
    movsd %xmm0, %xmm1 
    movsd op1, %xmm0
    
    call soma_func

    jmp fim_func_double

recebe_op2:
    pushq %rbp
    movq %rsp, %rbp

    call converte_expressao

    movq %rbp, %rsp
    pop %rbp
    ret

# POSSÍVEIS FINAIS

fim_func_double:
    movq $fmt_out, %rdi
    movq $1, %rax
    call printf
    
    jmp continua

continua:
    # finaliza o programa
    pop %rbp
    mov $60, %rax
    mov $0, %rdi
    syscall

# sai %xmm0 -> double com sinal e %rdi -> ponteiro onde parou de ler, tem q incrementar dps
converte_expressao:
    push %rbp
    mov %rsp, %rbp
    sub $16, %rsp # dois espaços para as variáveis q iremos usar

    xor %rax, %rax # acc = 0
    movq $10, %r8 # constante 10 para multiplicação e divisão
    movq $0, %r14 # flag de negativo -> 0

    cmpb $'-', (%rdi) # compara o - com a posição q o rdi tá apontando
    jne converte_parte_inteira # se n for negativo, n precisa fazer nd
    
    # se for negativo
    movq $1, %r14
    incq %rdi # tava em -, vai para o num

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

    mov %rbp, %rsp
    pop %rbp
    ret

