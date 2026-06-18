.global main

.data
    msg_op1: .asciz "Digite o Operando 1: "
    in_sim: .asciz "Digite a operação desejada: "
    msg_op2: .asciz "Digite o Operando 2: " 
    msg_continua: .asciz "Deseja realizar outra operação? (s/n): "
    msg_erro_divisao_zero: .asciz "Não é possivel dividir um número por zero!\n"
    msg_erro_raiz_negativo: .asciz "Não é possível realizar a raiz quadrada com número negativo!\n"
    msg_erro_inverso_zero: .asciz "Não é possível realizar o inverso de zero!\n"
    msg_erro_log: .asciz "Base e/ou logaritmando inválidos!\n"
    msg_erro_neg_ou_frac: .asciz "A operação não aceita operandos negativos ou fracionários\n"
    msg_erro_n_menor_r: .asciz "O valor de 'n' deve ser maior ou igual ao valor de 'r'!\n"

    fmt_op: .asciz "%lf"
    fmt_sim: .asciz " %c" # precisa ignorar o enter, por isso o espaço
    resul_double: .asciz "O resultado da operação é: %lf\n"
    resul_int: .asciz "O resultado da operação é: %ld\n"
 
.bss
    .lcomm op1, 16 # operador 1
    .lcomm op2, 16 # operador 2
    .lcomm sim, 1 # simbolo da operação

.section .rodata
    const_um: .double 1.0
    const_zero: .double 0.0

.text

recebe_op2:
    pushq %rbp
    movq %rsp, %rbp

    # recebe o operando 2 
    movq $msg_op2, %rdi
    call printf
    
    movq $fmt_op, %rdi
    movq $op2, %rsi
    xor %rax, %rax
    call scanf

    movq %rbp, %rsp
    pop %rbp
    ret

soma:
    call recebe_op2

    # soma em double
    movsd op1, %xmm0
    movsd op2, %xmm1
    addsd %xmm1, %xmm0 # resultado

    movq $resul_double, %rdi
    movq $1, %rax 
    call printf

    jmp continua

subtracao:
    call recebe_op2

    movsd op1, %xmm0
    movsd op2, %xmm1
    subsd %xmm1, %xmm0 # resultado

    movq $resul_double, %rdi
    movq $1, %rax
    call printf
    
    jmp continua

divisao:
    call recebe_op2

    cmpq $0, op2 
    je msg_erro_divisao

    movsd op1, %xmm0
    movsd op2, %xmm1

    call div_func

    jmp fim_func_double

div_func:
    pushq %rbp
    mov %rsp, %rbp

    divsd %xmm1, %xmm0 # resultado

    mov %rbp, %rsp
    pop %rbp
    ret

msg_erro_divisao:
    movq $msg_erro_divisao_zero, %rdi
    xor %rax, %rax
    call printf

    jmp continua

fatorial:
    movsd op1, %xmm0

    ucomisd const_zero, %xmm0
    jb msg_erro_neg_frac

    cvttsd2si %xmm0, %rax # double -> inteiro 
    cvtsi2sd %rax, %xmm1 # inteiro -> double
    ucomisd %xmm1, %xmm0
    jne msg_erro_neg_frac # se n forem iguais, tinha decimal
    
    movq %rax, %rdi

    call fat_func
    jmp fim_func_int

fat_func: 
    pushq %rbp
    movq %rsp, %rbp 

    movq %rdi, %rcx
    movq $1, %rax

fat_loop:
    cmpq $1, %rcx
    jbe fat_fim

    mulq %rcx
    decq %rcx

    jmp fat_loop

fat_fim:
    movq %rbp, %rsp
    pop %rbp
    ret

msg_erro_neg_frac:
    movq $msg_erro_neg_ou_frac, %rdi
    xor %rax, %rax
    call printf
    jmp continua

arranjo:
    call recebe_op2        

    movsd op1, %xmm0
    
    ucomisd const_zero, %xmm0 
    jb msg_erro_neg_frac    

    cvttsd2si %xmm0, %rax  
    cvtsi2sd %rax, %xmm1       
    ucomisd %xmm1, %xmm0       
    jne msg_erro_neg_frac         

    movsd op2, %xmm0
    
    ucomisd const_zero, %xmm0
    jb msg_erro_neg_frac            

    cvttsd2si %xmm0, %rcx   
    cvtsi2sd %rcx, %xmm1
    ucomisd %xmm1, %xmm0
    jne msg_erro_neg_frac  

    # %rax = n, %rcx = r. 
    cmpq %rcx, %rax            
    jl msg_erro_n_r        

    call arranjo_func      

    jmp fim_func_int

msg_erro_n_r: 
    movq $msg_erro_n_menor_r, %rdi
    xor %rax, %rax
    call printf
    jmp continua

arranjo_func:
    pushq %rbp
    movq %rsp, %rbp

    # calcula: n!
    cvttsd2si op1, %rdi    
    call fat_func           
    pushq %rax      

    # calcula: n - r
    cvttsd2si op1, %rax    
    cvttsd2si op2, %rcx   
    subq %rcx, %rax        
    movq %rax, %rdi        

    # calcula: (n-r)!
    call fat_func          
    movq %rax, %rcx       

    # divide e obtem resultado do arranjo
    pop %rax       
    xor %rdx, %rdx         
    divq %rcx              
             
    movq %rbp, %rsp
    pop %rbp
    ret                    

logaritmo: 
    call recebe_op2
    
    movsd op1, %xmm1 # xmm1 = logaritmando
    movsd op2, %xmm0 # xmm0 = base

    ucomisd const_zero, %xmm1 # funciona como cmpq só que para números ponto flutuante de 64 bits
    jbe msg_erro_logaritmo # logaritmando <= 0

    ucomisd const_zero, %xmm0 
    jbe msg_erro_logaritmo # base <= 0
    
    ucomisd const_um, %xmm0 
    je msg_erro_logaritmo # base == 1

    call log_func

    jmp fim_func_double

msg_erro_logaritmo:
    movq $msg_erro_log, %rdi
    call printf

    jmp continua

log_func: 
    pushq %rbp
    mov %rsp, %rbp

    sub $16, %rsp
    movsd %xmm0, 0(%rsp) # salva a base em 0(%rsp)
    movsd %xmm1, 8(%rsp) # salva a base em 8(%rsp)

    fld1 # empilha 1 -> st(0) = 1
    fldl 0(%rsp) # st(0) -> base, st(1) = 1
    fyl2x # st(1) = 1 * log2(base) -> resultado vai ficar em st(0)

    fstpl 0(%rsp) # salva log2(base) na memória
    fld1 # st(0) = 1
    fdivl 0(%rsp) # st(0) = 1.0 / log2(base)

    fldl 8(%rsp) # st(0) = valor, st(1) = 1.0 / log2(base)
    fyl2x # st(1) = (1 / log2(base)) * log2(valor) -> st(0) recebe o resultado log_base(valor)

    fstpl 0(%rsp) # salva o resultado na memória
    movsd 0(%rsp), %xmm0 # move o resultado de volta para o registrador %xmm0

    mov %rbp, %rsp
    pop %rbp
    ret

combinacao:
    call recebe_op2

    movsd op1, %xmm0
    
    ucomisd const_zero, %xmm0 
    jb msg_erro_neg_frac    

    cvttsd2si %xmm0, %rax  
    cvtsi2sd %rax, %xmm1       
    ucomisd %xmm1, %xmm0       
    jne msg_erro_neg_frac         

    movsd op2, %xmm0
    
    ucomisd const_zero, %xmm0
    jb msg_erro_neg_frac            

    cvttsd2si %xmm0, %rcx   
    cvtsi2sd %rcx, %xmm1
    ucomisd %xmm1, %xmm0
    jne msg_erro_neg_frac  

    # %rax = n, %rcx = r. 
    cmpq %rcx, %rax            
    jl msg_erro_n_r     

    call combinacao_func

    jmp fim_func_int

combinacao_func:
    pushq %rbp
    mov %rsp, %rbp

    call arranjo_func
    pushq %rax

    cvttsd2si op2, %rdi
    call fat_func
    movq %rax, %rcx

    pop %rax
    xor %rdx, %rdx
    divq %rcx
    
    mov %rbp, %rsp
    pop %rbp
    ret
    

fim_func_int:
    movq $resul_int, %rdi
    movq %rax, %rsi
    xor %rax, %rax
    call printf

    jmp continua

inverso:
    cmpq $0, op1
    je msg_erro_inverso

    movsd op1, %xmm0

    call inverso_func

    jmp fim_func_double

inverso_func:
    pushq %rbp
    mov %rsp, %rbp

    movsd %xmm0, %xmm1

    movsd const_um, %xmm0

    call div_func

    mov %rbp, %rsp
    pop %rbp
    ret

msg_erro_inverso:
    movq $msg_erro_inverso_zero, %rdi
    call printf

    jmp continua


multiplicacao:
    call recebe_op2

    movsd op1, %xmm0
    movsd op2, %xmm1
    
    call mul_func

    jmp fim_func_double

mul_func:
    pushq %rbp
    mov %rsp, %rbp

    mulsd %xmm1, %xmm0

    mov %rbp, %rsp
    pop %rbp
    ret

exponenciacao:
    call recebe_op2

    call exponenciacao_func

    jmp fim_func_double

exponenciacao_func:
    pushq %rbp
    mov %rsp, %rbp

    cvttsd2si op2, %rcx
    
    xor %r8, %r8 # guardar a flag para saber se é negativo ou não

    cmpq $0, %rcx
    jge prepara_calc # pula se for >= 0

    negq %rcx
    movq $1, %r8 # se for negativo, coloca 1 no reg da flag 

prepara_calc:
    movsd const_um, %xmm0 # acumulador que começa em 1
    movsd op1, %xmm1 # recebe a base

    cmpq $0, %rcx
    je inverte  

loop_exp:
    call mul_func

    decq %rcx
    jnz loop_exp

inverte:
    cmpq $1, %r8
    jne fim_exp

    movsd const_um, %xmm2
    divsd %xmm0, %xmm2
    movsd %xmm2, %xmm0

fim_exp:
    mov %rbp, %rsp
    pop %rbp
    ret

sqrt:
    cmpq $0, op1
    jl msg_erro_raiz

    call sqrt_func

    jmp fim_func_double

sqrt_func: 
    pushq %rbp
    mov %rsp, %rbp

    sqrtsd op1, %xmm0 # resultado

    mov %rbp, %rsp
    pop %rbp
    ret

msg_erro_raiz:
   movq $msg_erro_raiz_negativo, %rdi
   call printf

   jmp continua

eh_primo_func:
    push %rbp
    mov %rsp, %rbp

    movq $1, %r8 # 1 -> considera o número como primo

    cmpq $1, %rdi
    jle nao_primo # um número <= 1 não é primo

    cmpq $2, %rdi
    je primo_fim # 2 é primo

    movq %rdi, %r9 # coloca o numero em r9
    shrq $1, %r9 # divide r9 por 2, deslocando um bit à direita

    movq $2, %rcx # inicia os divisores em 2

primo_loop:
    cmpq %r9, %rcx
    ja primo_fim # rcx > n/2

    movq %rdi, %rax # n -> rax
    xor %rdx, %rdx
    divq %rcx # quociente -> rax, resto -> rdx

    cmpq $0, %rdx 
    je nao_primo # se o resto da divisão for zero, há divisor

    incq %rcx
    jmp primo_loop

nao_primo:
    movq $0, %r8 # sinal que não é primo

primo_fim:
    mov %rbp, %rsp
    pop %rbp
    ret

prox_primo:
    cvttsd2si op1, %rdi

    call prox_primo_func

    jmp fim_func_int

prox_primo_func:
    push %rbp
    mov %rsp, %rbp

prox_primo_loop:
    push %rdi # salvar rdi na pilha

    call eh_primo_func

    pop %rdi

    cmpq $1, %r8
    je achou_primo

    incq %rdi
    jmp prox_primo_loop

achou_primo:
    movq %rdi, %rax

    mov %rbp, %rsp
    pop %rbp
    ret

fim_func_double:
    movq $resul_double, %rdi
    movq $1, %rax
    call printf
    
    jmp continua

continua:
    # pergunta se o usuário deseja continuar
    movq $msg_continua, %rdi
    call printf

    movq $fmt_sim, %rdi # formato caracter
    movq $sim, %rsi
    xor %rax, %rax
    call scanf

    movb sim, %al

    # se for 's', volta para o início do programa
    cmpb $'s', %al
    je inicio

    # finaliza o programa
    pop %rbp
    mov $60, %rax
    mov $0, %rdi
    syscall

main: 
    pushq %rbp
    movq %rsp, %rbp

inicio:
    # recebe o operando 1
    movq $msg_op1, %rdi
    call printf
    movq $fmt_op, %rdi
    movq $op1, %rsi
    xor %rax, %rax
    call scanf

    # recebe o símbolo do operador
    movq $in_sim, %rdi
    call printf
    movq $fmt_sim, %rdi
    movq $sim, %rsi
    xor %rax, %rax
    call scanf

    movb sim, %al

    # + -> soma
    cmpb $'+', %al
    je soma

    # - -> subtração
    cmpb $'-', %al
    je subtracao

    # / -> divisão
    cmpb $'/', %al
    je divisao
    
    # * -> multiplicação
    cmpb $'*', %al
    je multiplicacao

    # r -> raiz quadrada
    cmpb $'r', %al
    je sqrt

    # i -> inverso
    cmpb $'i', %al
    je inverso

    # ^ -> exponenciação 
    cmpb $'^', %al
    je exponenciacao

    # ! -> fatorial
    cmpb $'!', %al
    je fatorial

    # a -> arranjo
    cmpb $'a', %al
    je arranjo

    # c -> combinação
    cmpb $'c', %al
    je combinacao

    # l -> logaritmo
    cmpb $'l', %al
    je logaritmo

    # p -> próximo primo
    cmpb $'p', %al
    je prox_primo



    # finaliza o programa, caso não for um símbolo certo
    pop %rbp
    mov $60, %rax
    mov $0, %rdi
    syscall



    










