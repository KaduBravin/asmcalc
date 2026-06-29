.global main

.data
    msg_op1: .asciz "Digite o Operando 1: "
    in_sim: .asciz "Digite a Operação desejada: "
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
    .lcomm op1, 8 # operador 1
    .lcomm op2, 8 # operador 2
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

# le o segundo operando do usuario via scanf
# entrada: nenhuma
# saida: op2 - segundo operando preenchido na memoria
recebe_op2:
    pushq %rbp
    movq %rsp, %rbp

    # recebe o operando 2 
    leaq msg_op2(%rip), %rdi
    call printf
    
    leaq fmt_op(%rip), %rdi
    leaq op2(%rip), %rsi
    xor %rax, %rax
    call scanf

    movq %rbp, %rsp
    pop %rbp
    ret

# MENSAGENS DE ERRO

# imprime o erro de divisao por zero e volta ao menu
# entrada: nenhuma
# saida: mensagem impressa, salta para continua
msg_erro_divisao:
    leaq msg_erro_divisao_zero(%rip), %rdi
    xor %rax, %rax
    call printf

    jmp continua

# imprime o erro de operando negativo ou fracionario e volta ao menu
# entrada: nenhuma
# saida: mensagem impressa, salta para continua
msg_erro_neg_frac:
    leaq msg_erro_neg_ou_frac(%rip), %rdi
    xor %rax, %rax
    call printf

    jmp continua

# imprime o erro de n menor que r e volta ao menu
# entrada: nenhuma
# saida: mensagem impressa, salta para continua
msg_erro_n_r: 
    leaq msg_erro_n_menor_r(%rip), %rdi
    xor %rax, %rax
    call printf

    jmp continua

# imprime o erro de base ou logaritmando invalidos e volta ao menu
# entrada: nenhuma
# saida: mensagem impressa, salta para continua
msg_erro_logaritmo:
    leaq msg_erro_log(%rip), %rdi
    xor %rax, %rax
    call printf

    jmp continua

# imprime o erro de raiz de numero negativo e volta ao menu
# entrada: nenhuma
# saida: mensagem impressa, salta para continua
msg_erro_raiz:
   leaq msg_erro_raiz_negativo(%rip), %rdi
   xor %rax, %rax
   call printf

   jmp continua

# POSSÍVEIS FINAIS

# imprime o resultado de uma operacao com retorno em ponto flutuante
# entrada: xmm0 - resultado da operacao
# saida: resultado impresso, salta para continua
fim_func_double:
    leaq resul_double(%rip), %rdi
    movq $1, %rax
    call printf
    
    jmp continua

# imprime o resultado de uma operacao com retorno inteiro
# entrada: rax - resultado da operacao
# saida: resultado impresso, salta para continua
fim_func_int:
    leaq resul_int(%rip), %rdi
    movq %rax, %rsi
    xor %rax, %rax
    call printf

    jmp continua

# pergunta se o usuario deseja realizar outra operacao
# entrada: nenhuma
# saida: volta para inicio se a resposta for 's', senao salta para fim_programa
continua:
    # pergunta se o usuário deseja continuar
    leaq msg_continua(%rip), %rdi
    call printf

    leaq fmt_sim(%rip), %rdi # formato caracter
    leaq sim(%rip), %rsi
    xor %rax, %rax
    call scanf

    movb sim(%rip), %al

    # se for 's', volta para o início do programa
    cmpb $'s', %al
    je inicio

    jmp fim_programa

# encerra o programa via syscall exit
# entrada: nenhuma
# saida: processo finalizado com codigo de saida 0
fim_programa:
    movq %rbp, %rsp
    popq %rbp
    movq $60, %rax
    xorq %rdi, %rdi
    syscall

# ponto de entrada do programa, monta o registro de ativacao
# entrada: nenhuma
# saida: nenhuma (cai direto em inicio)
main: 
    pushq %rbp
    movq %rsp, %rbp

# le o operando 1 e o simbolo da operacao, e despacha para a operacao escolhida
# entrada: nenhuma
# saida: op1 e sim preenchidos, salta para a rotina da operacao
inicio:
    # recebe o operando 1
    leaq msg_op1(%rip), %rdi
    call printf
    leaq fmt_op(%rip), %rdi
    leaq op1(%rip), %rsi
    xor %rax, %rax
    call scanf

    # recebe o símbolo do operador
    leaq in_sim(%rip), %rdi
    call printf
    leaq fmt_sim(%rip), %rdi
    leaq sim(%rip), %rsi
    xor %rax, %rax
    call scanf

    movb sim(%rip), %al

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
    jmp fim_programa


# SWITCH CASE DAS OPERAÇÕES

# le o operando 2 e soma os dois operandos
# entrada: op1 - primeiro operando
# saida: xmm0 - resultado da soma, salta para fim_func_double
soma:
    call recebe_op2

    # soma em double
    movsd op1(%rip), %xmm0
    movsd op2(%rip), %xmm1
    
    call soma_func

    jmp fim_func_double

# le o operando 2 e subtrai o segundo do primeiro
# entrada: op1 - primeiro operando
# saida: xmm0 - resultado da subtracao, salta para fim_func_double
subtracao:
    call recebe_op2

    movsd op1(%rip), %xmm0
    movsd op2(%rip), %xmm1

    call sub_func

    jmp fim_func_double

# le o operando 2 e divide o primeiro pelo segundo
# entrada: op1 - primeiro operando
# saida: xmm0 - resultado da divisao, salta para fim_func_double
# obs: verifica divisor zero antes de chamar div_func
divisao:
    call recebe_op2

    movsd op1(%rip), %xmm0
    movsd op2(%rip), %xmm1

    ucomisd const_zero(%rip), %xmm1
    je msg_erro_divisao

    call div_func

    jmp fim_func_double

# le o operando 2 e multiplica os dois operandos
# entrada: op1 - primeiro operando
# saida: xmm0 - resultado da multiplicacao, salta para fim_func_double
multiplicacao:
    call recebe_op2

    movsd op1(%rip), %xmm0
    movsd op2(%rip), %xmm1
    
    call mul_func

    jmp fim_func_double

# calcula o fatorial do operando 1
# entrada: op1 - numero a calcular
# saida: rax - resultado do fatorial, salta para fim_func_int
# obs: valida que o operando e inteiro e nao negativo antes de chamar
fatorial:
    movsd op1(%rip), %xmm0

    ucomisd const_zero(%rip), %xmm0
    jb msg_erro_neg_frac

    cvttsd2si %xmm0, %rax # double -> inteiro 
    cvtsi2sd %rax, %xmm1 # inteiro -> double
    ucomisd %xmm1, %xmm0
    jne msg_erro_neg_frac # se n forem iguais, tinha decimal
    
    movq %rax, %rdi

    call fat_func
    jmp fim_func_int

# calcula o inverso multiplicativo do operando 1 (1 / op1)
# entrada: op1 - numero a inverter
# saida: xmm0 - resultado do inverso, salta para fim_func_double
# obs: verifica operando zero antes de chamar inverso_func
inverso:
    movsd op1(%rip), %xmm0
    
    ucomisd const_zero(%rip), %xmm0
    je msg_erro_divisao

    call inverso_func

    jmp fim_func_double

# calcula a raiz quadrada do operando 1
# entrada: op1 - numero a calcular
# saida: xmm0 - resultado da raiz, salta para fim_func_double
# obs: verifica operando negativo antes de chamar sqrt_func
sqrt:
    movsd op1(%rip), %xmm0

    ucomisd const_zero(%rip), %xmm0
    jl msg_erro_raiz

    call sqrt_func

    jmp fim_func_double

# le o operando 2 e calcula o logaritmo (op2 na base op1)
# entrada: op1 - logaritmando, op2 - base
# saida: xmm0 - resultado do logaritmo, salta para fim_func_double
# obs: valida logaritmando > 0, base > 0 e base diferente de 1
logaritmo: 
    call recebe_op2
    
    movsd op1(%rip), %xmm1 # xmm1 = logaritmando
    movsd op2(%rip), %xmm0 # xmm0 = base

    ucomisd const_zero(%rip), %xmm1 
    jbe msg_erro_logaritmo # logaritmando <= 0

    ucomisd const_zero(%rip), %xmm0 
    jbe msg_erro_logaritmo # base <= 0
    
    ucomisd const_um(%rip), %xmm0 
    je msg_erro_logaritmo # base == 1

    call log_func

    jmp fim_func_double

# le o operando 2 e calcula op1 elevado a op2
# entrada: op1 - base, op2 - expoente
# saida: xmm0 - resultado da potencia, salta para fim_func_double
exponenciacao:
    call recebe_op2

    movsd op1(%rip), %xmm0
    movsd op2(%rip), %xmm1

    call exponenciacao_func

    jmp fim_func_double

# le o operando 2 e calcula o arranjo de n elementos tomados r a r
# entrada: op1 - n, op2 - r
# saida: rax - resultado do arranjo, salta para fim_func_int
# obs: valida que n e r sao inteiros nao negativos e que n >= r
arranjo:
    call recebe_op2        

    movsd op1(%rip), %xmm0
    
    ucomisd const_zero(%rip), %xmm0 
    jb msg_erro_neg_frac    

    cvttsd2si %xmm0, %rax  
    cvtsi2sd %rax, %xmm1       
    ucomisd %xmm1, %xmm0       
    jne msg_erro_neg_frac         

    movsd op2(%rip), %xmm0
    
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
    
# le o operando 2 e calcula a combinacao de n elementos tomados r a r
# entrada: op1 - n, op2 - r
# saida: rax - resultado da combinacao, salta para fim_func_int
# obs: valida que n e r sao inteiros nao negativos e que n >= r
combinacao:
    call recebe_op2

    movsd op1(%rip), %xmm0
    
    ucomisd const_zero(%rip), %xmm0 
    jb msg_erro_neg_frac    

    cvttsd2si %xmm0, %rax  
    cvtsi2sd %rax, %xmm1       
    ucomisd %xmm1, %xmm0       
    jne msg_erro_neg_frac         

    movsd op2(%rip), %xmm0
    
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

# encontra o proximo primo a partir do operando 1
# entrada: op1 - valor inicial
# saida: rax - proximo primo, salta para fim_func_int
prox_primo:
    movsd op1(%rip), %xmm0
    cvttsd2si %xmm0, %rdi

    call prox_primo_func

    jmp fim_func_int