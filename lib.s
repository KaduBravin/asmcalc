.section .rodata
    const_um: .double 1.0
    const_zero: .double 0.0

.text

# soma de dois numeros em ponto flutuante
# entrada: xmm0 - primeiro operando, xmm1 - segundo operando
# saida: xmm0 - resultado da soma
.global soma_func
.type soma_func, @function # diretiva function
soma_func:
    pushq %rbp         
    movq %rsp, %rbp
    
    addsd %xmm1, %xmm0 # %xmm0 = %xmm0 + %xmm1 
    
    movq %rbp, %rsp  
    popq %rbp
    ret

# subtracao de dois numeros em ponto flutuante
# entrada: xmm0 - minuendo, xmm1 - subtraendo
# saida: xmm0 - resultado da subtracao (xmm0 - xmm1)
.global sub_func
.type sub_func, @function
sub_func:
    pushq %rbp
    movq %rsp, %rbp
    
    subsd %xmm1, %xmm0 # %xmm0 = %xmm0 - %xmm1
    
    movq %rbp, %rsp
    popq %rbp
    ret

# multiplicacao de dois numeros em ponto flutuante
# entrada: xmm0 - primeiro fator, xmm1 - segundo fator
# saida: xmm0 - resultado da multiplicacao
.global mul_func
.type mul_func, @function
mul_func:
    pushq %rbp
    movq %rsp, %rbp
    
    mulsd %xmm1, %xmm0 # %xmm0 = %xmm0 * %xmm1
    
    movq %rbp, %rsp
    popq %rbp
    ret

# divisao de dois numeros em ponto flutuante
# entrada: xmm0 - dividendo, xmm1 - divisor
# saida: xmm0 - resultado da divisao (xmm0 / xmm1)
# obs: nao trata divisor zero, a verificacao e feita antes da chamada
.global div_func
.type div_func, @function
div_func:
    pushq %rbp
    movq %rsp, %rbp
    
    divsd %xmm1, %xmm0 # %xmm0 = %xmm0 / %xmm1
    
    movq %rbp, %rsp
    popq %rbp
    ret

# fatorial de um numero inteiro
# entrada: rdi - numero inteiro nao negativo
# saida: rax - resultado do fatorial
# obs: valores acima de 20 estouram o limite de 64 bits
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
    popq %rbp
    ret

# inverso multiplicativo de um numero (1 / x)
# entrada: xmm0 - numero a inverter
# saida: xmm0 - resultado (1.0 / xmm0)
# obs: reaproveita div_func para fazer a divisao
.global inverso_func
.type inverso_func, @function
inverso_func:
    pushq %rbp
    movq %rsp, %rbp

    movsd %xmm0, %xmm1

    movsd const_um(%rip), %xmm0

    call div_func

    movq %rbp, %rsp
    popq %rbp
    ret

# raiz quadrada de um numero em ponto flutuante
# entrada: xmm0 - numero nao negativo
# saida: xmm0 - resultado da raiz quadrada
.global sqrt_func
.type sqrt_func, @function
sqrt_func: 
    pushq %rbp
    movq %rsp, %rbp

    sqrtsd %xmm0, %xmm0 # resultado

    movq %rbp, %rsp
    popq %rbp
    ret

# exponenciacao (base elevada a um expoente inteiro)
# entrada: xmm0 - base, xmm1 - expoente
# saida: xmm0 - resultado da potencia
# obs: suporta expoente negativo, invertendo o resultado no final
.global exponenciacao_func
.type exponenciacao_func, @function
exponenciacao_func:
    pushq %rbp
    movq %rsp, %rbp
    
    # passagem do parametro por registrador em vez de 'op2'
    cvttsd2si %xmm1, %rcx
    movsd %xmm0, %xmm1 # base para ser usado no mul_func
    
    xorq %r8, %r8 # guardar a flag para saber se é negativo ou não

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
    movq %rbp, %rsp
    popq %rbp
    ret

# logaritmo de um valor em uma base qualquer
# entrada: xmm0 - base, xmm1 - logaritmando
# saida: xmm0 - resultado (log na base dada)
# obs: usa a fpu e a identidade log_base(x) = log2(x) / log2(base)
.global log_func
.type log_func, @function
log_func: 
    pushq %rbp
    movq %rsp, %rbp

    subq $16, %rsp
    movsd %xmm0, -16(%rbp) # salva a base em -16(%rbp)
    movsd %xmm1, -8(%rbp) # salva o logaritmando em -8(%rbp)

    fld1 # empilha 1 -> st(0) = 1
    fldl -16(%rbp) # st(0) -> base, st(1) = 1
    fyl2x # st(1) = 1 * log2(base) -> resultado vai ficar em st(0)

    fstpl -16(%rbp) # salva log2(base) na memória
    fld1 # st(0) = 1
    fdivl -16(%rbp) # st(0) = 1.0 / log2(base)

    fldl -8(%rbp) # st(0) = valor, st(1) = 1.0 / log2(base)
    fyl2x # st(1) = (1 / log2(base)) * log2(valor) -> st(0) recebe o resultado log_base(valor)

    fstpl -16(%rbp) # salva o resultado na memória
    movsd -16(%rbp), %xmm0 # move o resultado de volta para o registrador %xmm0

    movq %rbp, %rsp
    popq %rbp
    ret

# arranjo de n elementos tomados r a r
# entrada: rdi - n, rsi - r
# saida: rax - resultado do arranjo n! / (n - r)!
.global arranjo_func
.type arranjo_func, @function
arranjo_func:
    pushq %rbp
    movq %rsp, %rbp
    # salvando os registradores callee-saved
    pushq %rbx
    pushq %r12

    movq %rdi, %rbx # %rbx = n
    movq %rsi, %r12 # %r12 = r
  
    call fat_func           
    pushq %rax   

    # calcula: n - r
    movq %rbx, %rdi        
    subq %r12, %rdi        

    # calcula: (n-r)!
    call fat_func          
    movq %rax, %rcx       

    # divide e obtem resultado do arranjo
    popq %rax       
    xorq %rdx, %rdx         
    divq %rcx              
    
    # restaura os registradores callee-saved na ordem inversa
    popq %r12
    popq %rbx

    movq %rbp, %rsp
    popq %rbp
    ret     

# combinacao de n elementos tomados r a r
# entrada: rdi - n, rsi - r
# saida: rax - resultado da combinacao n! / (r! * (n - r)!)
# obs: reaproveita arranjo_func e divide pelo fatorial de r
.global combinacao_func
.type combinacao_func, @function
combinacao_func:
    pushq %rbp
    movq %rsp, %rbp
    pushq %r12
    subq $8, %rsp # realinha em 16 antes dos calls

    movq %rsi, %r12 

    call arranjo_func
    pushq %rax

    movq %r12, %rdi
    call fat_func
    movq %rax, %rcx

    popq %rax
    xorq %rdx, %rdx
    divq %rcx
    
    addq $8, %rsp
    
    # restaura registrador callee-saved
    popq %r12
    movq %rbp, %rsp
    popq %rbp
    ret

# verifica se um numero inteiro é primo
# entrada: rdi - numero a testar
# saida: r8 = 1 se for primo, 0 se nao for
.type eh_primo_func, @function
eh_primo_func:
    pushq %rbp
    movq %rsp, %rbp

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
    xorq %rdx, %rdx
    divq %rcx # quociente -> rax, resto -> rdx

    cmpq $0, %rdx 
    je nao_primo # se o resto da divisão for zero, há divisor

    incq %rcx
    jmp primo_loop

nao_primo:
    movq $0, %r8 # sinal que não é primo

primo_fim:
    movq %rbp, %rsp
    popq %rbp
    ret

# encontra o proximo numero primo a partir de um valor
# entrada: rdi - valor inicial
# saida: rax - primeiro primo maior ou igual ao valor inicial
# obs: chama eh_primo_func em loop ate encontrar um primo
.global prox_primo_func
.type prox_primo_func, @function
prox_primo_func:
    pushq %rbp
    movq %rsp, %rbp

prox_primo_loop:
    pushq %rdi # salvar rdi na pilha

    call eh_primo_func

    popq %rdi

    cmpq $1, %r8
    je achou_primo

    incq %rdi
    jmp prox_primo_loop

achou_primo:
    movq %rdi, %rax

    movq %rbp, %rsp
    popq %rbp
    ret

# FUNÇÕES DE VALIDAÇÃO
# retorno: %rax = 1 representa o estado válido e o 0 inválido

# finaliza a validação atual retornando falha
# entrada: nenhuma
# saida: rax = 0 (indica estado inválido)
.type estado_invalido, @function
estado_invalido:
    movq $0, %rax

    movq %rbp, %rsp
    popq %rbp
    ret

# verifica se o operando em ponto flutuante é igual a zero
# entrada: xmm0 - número em ponto flutuante a ser verificado
# saida: rax = 1 se for diferente de zero, ou salta para estado_invalido (rax = 0) se for igual a zero
.global verifica_zero
.type verifica_zero, @function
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
.global verifica_negativo
.type verifica_negativo, @function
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
.global verifica_inteiro
.type verifica_inteiro, @function
verifica_inteiro:
    pushq %rbp
    movq %rsp, %rbp

    cvttsd2si %xmm0, %rax # double -> inteiro
    cvtsi2sd %rax, %xmm1 # inteiro -> double
    ucomisd %xmm1, %xmm0
    jne estado_invalido # se n forem iguais, tinha decimal
    movq $1, %rax

    movq %rbp, %rsp
    popq %rbp
    ret

# verifica se o valor de 'n' é maior ou igual ao valor de 'r' para arranjos/combinações
# entrada: rdi - valor inteiro de 'n', rsi - valor inteiro de 'r'
# saida: rax = 1 se n >= r, ou salta para estado_invalido (rax = 0) se n < r
.global verifica_n_maior_r
.type verifica_n_maior_r, @function
verifica_n_maior_r:
    pushq %rbp
    movq %rsp, %rbp

    cmpq %rsi, %rdi # compara com: %rdi - %rsi
    jl estado_invalido
    movq $1, %rax

    movq %rbp, %rsp
    popq %rbp
    ret

# verifica se o logaritmando ou a base do logaritmo são estritamente maiores que zero
# entrada: xmm0 - número em ponto flutuante a ser verificado
# saida: rax = 1 se for maior que zero, ou salta para estado_invalido (rax = 0) se for menor ou igual a zero
.global verifica_logaritmo
.type verifica_logaritmo, @function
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
.global verifica_base_log
.type verifica_base_log, @function
verifica_base_log:
    pushq %rbp
    movq %rsp, %rbp

    ucomisd const_um(%rip), %xmm0
    je estado_invalido
    movq $1, %rax

    movq %rbp, %rsp
    popq %rbp
    ret
