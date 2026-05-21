.global main

.data
    msg_op1: .asciz "Digite o Operando 1: "
    in_sim: .asciz "Digite a operação desejada: "
    msg_op2: .asciz "Digite o Operando 2: " 
    
    fmt_op: .asciz "%lf"
    fmt_sim: .asciz " %c" # precisa ignorar o enter, por isso o espaço
    resultado: .asciz "O resultado da operação é: %lf\n"

.bss
    .lcomm op1, 8 # operador 1
    .lcomm op2, 8 # operador 2
    .lcomm sim, 1 # simbolo da operação
.text

recebe_op2:
    push %rbp
    movq %rsp, %rbp

    # recebe o operando 2 
    movq $msg_op2, %rdi
    call printf
    
    movq $fmt_op, %rdi
    mov $op2, %rsi
    xor %rax, %rax
    call scanf

    mov %rbp, %rsp
    pop %rbp
    ret

soma:
    call recebe_op2

    # soma em double
    movsd op1, %xmm0
    movsd op2, %xmm1
    addsd %xmm1, %xmm0 # resultado

    movq $resultado, %rdi
    call printf

    # finaliza o programa
    pop %rbp
    mov $60, %rax
    mov $0, %rdi
    syscall

subtracao:
    call recebe_op2

    # soma em double
    movsd op1, %xmm0
    movsd op2, %xmm1
    subsd %xmm1, %xmm0 # resultado

    movq $resultado, %rdi
    call printf
    
    # finaliza o programa
    pop %rbp
    mov $60, %rax
    mov $0, %rdi
    syscall

divisao:
    call recebe_op2

    # soma em double
    movsd op1, %xmm0
    movsd op2, %xmm1
    divsd %xmm1, %xmm0 # resultado

    movq $resultado, %rdi
    call printf
    
    # finaliza o programa
    pop %rbp
    mov $60, %rax
    mov $0, %rdi
    syscall

multiplicacao:
    call recebe_op2

    # soma em double
    movsd op1, %xmm0
    movsd op2, %xmm1
    mulsd %xmm1, %xmm0 # resultado

    movq $resultado, %rdi
    call printf
    
    # finaliza o programa
    pop %rbp
    mov $60, %rax
    mov $0, %rdi
    syscall

main: 
    push %rbp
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

    # finaliza o programa
    pop %rbp
    mov $60, %rax
    mov $0, %rdi
    syscall
    










