.global main

.data
    msg_op1: .asciz "Digite o Operando 1: "
    in_sim: .asciz "Digite a operação desejada: "
    msg_op2: .asciz "Digite o Operando 2: " 
    msg_continua: .asciz "Deseja realizar outra operação? (s/n): "

    fmt_op: .asciz "%lf"
    fmt_sim: .asciz " %c" # precisa ignorar o enter, por isso o espaço
    resul_double: .asciz "O resultado da operação é: %lf\n"
    resul_int: .asciz "O resultado da operação é: %ld\n"
 
.bss
    .lcomm op1, 8 # operador 1
    .lcomm op2, 8 # operador 2
    .lcomm sim, 1 # simbolo da operação

.section .rodata
    const_um: .double 1.0

.text

recebe_op2:
    push %rbp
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

    movsd op1, %xmm0
    movsd op2, %xmm1

    call div_func

    jmp fim_func_double

div_func:
    push %rbp
    mov %rsp, %rbp

    divsd %xmm1, %xmm0 # resultado

    mov %rbp, %rsp
    pop %rbp
    ret

fatorial:
    cvttsd2si op1, %rdi

    call fat_func

    jmp fim_func_int

fat_func: 
    push %rbp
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


arranjo:
    # recebe r
    call recebe_op2        

    call arranjo_func      

    jmp fim_func_int

arranjo_func:
    push %rbp
    movq %rsp, %rbp

    #Calcula: n!
    cvttsd2si op1, %rdi    
    call fat_func           
    push %rax      

    #Calcula: n - r
    cvttsd2si op1, %rax    
    cvttsd2si op2, %rcx   
    subq %rcx, %rax        
    movq %rax, %rdi        

    # Calcula: (n-r)!
    call fat_func          
    movq %rax, %rcx       

    #Divide e obtem resultado do arranjo
    pop %rax       
    xor %rdx, %rdx         
    divq %rcx              
             
    movq %rbp, %rsp
    pop %rbp
    ret                    
    
combinacao:
    # recebe r
    call recebe_op2

    call combinacao_func

    jmp fim_func_int

combinacao_func:
    push %rbp
    mov %rsp, %rbp

    call arranjo_func
    push %rax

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
    movsd op1, %xmm0

    call inverso_func

    jmp fim_func_double

inverso_func:
    push %rbp
    mov %rsp, %rbp

    movsd %xmm0, %xmm1

    movsd const_um, %xmm0

    call div_func

    mov %rbp, %rsp
    pop %rbp
    ret


multiplicacao:
    call recebe_op2

    movsd op1, %xmm0
    movsd op2, %xmm1
    
    call mul_func

    movq $resul_double, %rdi
    movq $1, %rax
    call printf
    
    jmp continua

mul_func:
    push %rbp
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
    cvttsd2si op2, %rcx
    
    movsd const_um, %xmm0 # acumulador que começa em 1
    movsd op1, %xmm1 # recebe a base

    cmpq $0, %rcx
    je fim_func     

loop_exp:
    call mul_func

    decq %rcx
    jnz loop_exp


raiz_quadrada:
    sqrtsd op1, %xmm0 # resultado

    jmp fim_func_double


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
    push %rbp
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
    je raiz_quadrada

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


    # finaliza o programa, caso não for um símbolo certo
    pop %rbp
    mov $60, %rax
    mov $0, %rdi
    syscall



    










