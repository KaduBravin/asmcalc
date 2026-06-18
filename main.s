.global main

.data
    msg_op1: .asciz "Digite o Operando 1: "
    in_sim: .asciz "Digite a operação desejada: "
    msg_op2: .asciz "Digite o Operando 2: " 
    msg_continua: .asciz "Deseja realizar outra operação? (s/n): "
    msg_erro_divisao_zero: .asciz "Não é possivel dividir um número por zero!\n"
    msg_erro_raiz_negativo: .asciz "Não é possível realizar a raiz quadrada com número negativo!\n"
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

# MENSAGENS DE ERRO
msg_erro_divisao:
    movq $msg_erro_divisao_zero, %rdi
    xor %rax, %rax
    call printf

    jmp continua

msg_erro_neg_frac:
    movq $msg_erro_neg_ou_frac, %rdi
    xor %rax, %rax
    call printf
    jmp continua

msg_erro_n_r: 
    movq $msg_erro_n_menor_r, %rdi
    xor %rax, %rax
    call printf
    jmp continua

               
msg_erro_logaritmo:
    movq $msg_erro_log, %rdi
    xor %rax, %rax
    call printf

    jmp continua

fim_func_int:
    movq $resul_int, %rdi
    movq %rax, %rsi
    xor %rax, %rax
    call printf

    jmp continua

msg_erro_raiz:
   movq $msg_erro_raiz_negativo, %rdi
   xor %rax, %rax
   call printf

   jmp continua

# POSSÍVEIS FINAIS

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

# SWITCH CASE DAS OPERAÇÕES
soma:
    call recebe_op2

    # soma em double
    movsd op1, %xmm0
    movsd op2, %xmm1
    
    call soma_func

    jmp fim_func_double

subtracao:
    call recebe_op2

    movsd op1, %xmm0
    movsd op2, %xmm1

    call sub_func

    jmp fim_func_double

divisao:
    call recebe_op2

    movsd op1, %xmm0
    movsd op2, %xmm1

    ucomisd const_zero, %xmm1
    je msg_erro_divisao

    call div_func

    jmp fim_func_double

multiplicacao:
    call recebe_op2

    movsd op1, %xmm0
    movsd op2, %xmm1
    
    call mul_func

    jmp fim_func_double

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

inverso:
    movsd op1, %xmm0
    
    ucomisd const_zero, %xmm0
    je msg_erro_divisao

    call inverso_func

    jmp fim_func_double

sqrt:
    movsd op1, %xmm0

    ucomisd const_zero, %xmm0
    jl msg_erro_raiz

    call sqrt_func

    jmp fim_func_double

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

exponenciacao:
    call recebe_op2

    movsd op1, %xmm0
    movsd op2, %xmm1

    call exponenciacao_func

    jmp fim_func_double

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

    movq %rax, %rdi # 1 parametro -> n
    movq %rcx, %rsi # 2 parametro -> r

    call arranjo_func      

    jmp fim_func_int
    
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

    movq %rax, %rdi # 1 parametro -> n
    movq %rcx, %rsi # 2 parametro -> r
    
    call combinacao_func

    jmp fim_func_int

prox_primo:
    cvttsd2si op1, %rdi

    call prox_primo_func

    jmp fim_func_int








