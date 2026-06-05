mul_func:
    push %rbp
    mov %rsp, %rbp

    mulsd %xmm1, %xmm0

    mov %rbp, %rsp
    pop %rbp
    ret

exponenciacao:
    call recebe_op2

    cvttsd2si op2, %rcx
    
    movsd const_um, %xmm0 # acumulador que começa em 1
    movsd op1, %xmm1 # recebe a base

    cmpq $0, %rcx
    je fim_func

loop_exp:
    call mul_func

    decq %rcx
    jnz loop_exp

fim_func:
    movq $resultado, %rdi
    movq $1, %rax
    call printf
    
    jmp continua
