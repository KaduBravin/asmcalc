.global main

.data
    msg_op: .asciz "Digite a operação:\n" #a+b
    len_msg_op = .-msg_op
    fmt_op: .asciz "%lf"
    op1: .asciz "op 1: %lf"
    len_op1 = .-op1
    operando: .asciz "operando: %lf"
    len_operando = .-operando
    op2: .asciz "op 2: %lf"
    len_op2 = .-op2

.bss
    .lcomm buffer, 1024 # tamanho total do buffer 
.text
main:
    movq $1, %rax # 1 -> write
    movq $1, %rdi # 1 -> stdout
    leaq msg_op(%rip), %rsi
    mov $len_msg_op, %rdx
    syscall

    movq $0, %rax # 0 -> read
    movq $0, %rdi # 0 -> stdin

    leaq buffer(%rip), %rsi
    mov $1024, %rdx
    syscall

    
    // leaq buffer(%rip), %rcx # ponteiro para armazenar a base da pilha 

    // movb 1(%rcx), %al

    // movq $1, %rax          
    // movq $1, %rdi       
    // leaq 1(%rcx), %rsi  
    // movq $1, %rdx
    // syscall

    movq $1, %rax # 1 -> write
    movq $1, %rax # 1 -> stdout

    movq $60, %rax    
    xorq %rdi, %rdi  
    syscall




    