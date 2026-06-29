.section .rodata
    const_um: .double 1.0

.text

# função global
.global soma_func
.type soma_func, @function # diretiva function
soma_func:
    push %rbp         
    mov %rsp, %rbp
    
    addsd %xmm1, %xmm0 # %xmm0 = %xmm0 + %xmm1 
    
    mov %rbp, %rsp  
    pop %rbp
    ret

.global sub_func
.type sub_func, @function
sub_func:
    push %rbp
    mov %rsp, %rbp
    
    subsd %xmm1, %xmm0 # %xmm0 = %xmm0 - %xmm1
    
    mov %rbp, %rsp
    pop %rbp
    ret

.global mul_func
.type mul_func, @function
mul_func:
    push %rbp
    mov %rsp, %rbp
    
    mulsd %xmm1, %xmm0 # %xmm0 = %xmm0 * %xmm1
    
    mov %rbp, %rsp
    pop %rbp
    ret

.global div_func
.type div_func, @function
div_func:
    push %rbp
    mov %rsp, %rbp
    
    divsd %xmm1, %xmm0 # %xmm0 = %xmm0 / %xmm1
    
    mov %rbp, %rsp
    pop %rbp
    ret

.global fat_func
.type fat_func, @function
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

.global inverso_func
.type inverso_func, @function
inverso_func:
    pushq %rbp
    mov %rsp, %rbp

    movsd %xmm0, %xmm1

    movsd const_um(%rip), %xmm0

    call div_func

    mov %rbp, %rsp
    pop %rbp
    ret

.global sqrt_func
.type sqrt_func, @function
sqrt_func: 
    pushq %rbp
    mov %rsp, %rbp

    sqrtsd %xmm0, %xmm0 # resultado

    mov %rbp, %rsp
    pop %rbp
    ret

.global exponenciacao_func
.type exponenciacao_func, @function
exponenciacao_func:
    pushq %rbp
    mov %rsp, %rbp
    
    # passagem do parametro por registrador em vez de 'op2'
    cvttsd2si %xmm1, %rcx
    movsd %xmm0, %xmm1 # base para ser usado no mul_func
    
    xor %r8, %r8 # guardar a flag para saber se é negativo ou não

    cmpq $0, %rcx
    jge prepara_calc # pula se for >= 0

    negq %rcx
    movq $1, %r8 # se for negativo, coloca 1 no reg da flag 

prepara_calc:
    movsd const_um(%rip), %xmm0 # acumulador que começa em 1

    cmpq $0, %rcx
    je inverte  

loop_exp:
    call mul_func # xmm0 = xmm0 * xmm1

    decq %rcx
    jnz loop_exp

inverte:
    cmpq $1, %r8
    jne fim_exp

    movsd const_um(%rip), %xmm2
    divsd %xmm0, %xmm2
    movsd %xmm2, %xmm0

fim_exp:
    mov %rbp, %rsp
    pop %rbp
    ret

.global log_func
.type log_func, @function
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

.global arranjo_func
.type arranjo_func, @function
arranjo_func:
    pushq %rbp
    movq %rsp, %rbp
    # salvando os registradores callee-saved
    pushq %rbx
    pushq %r12

    movq %rdi, %rbx # %rbx = n
    movq %rsi, %r12 # %r12 = n
  
    call fat_func           
    pushq %rax   

    # calcula: n - r
    movq %rbx, %rdi        
    subq %r12, %rdi        

    # calcula: (n-r)!
    call fat_func          
    movq %rax, %rcx       

    # divide e obtem resultado do arranjo
    pop %rax       
    xor %rdx, %rdx         
    divq %rcx              
    
    # restaura os registradores callee-saved na ordem inversa
    popq %r12
    popq %rbx

    movq %rbp, %rsp
    pop %rbp
    ret     

.global combinacao_func
.type combinacao_func, @function
combinacao_func:
    pushq %rbp
    mov %rsp, %rbp
    pushq %r12
    subq $8, %rsp # realinha em 16 antes dos calls

    movq %rsi, %r12 

    call arranjo_func
    pushq %rax

    movq %r12, %rdi
    call fat_func
    movq %rax, %rcx

    pop %rax
    xor %rdx, %rdx
    divq %rcx
    
    addq $8, %rsp
    
    # restaura registrador callee-saved
    pop %r12
    mov %rbp, %rsp
    pop %rbp
    ret

.type eh_primo_func, @function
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

.global prox_primo_func
.type prox_primo_func, @function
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