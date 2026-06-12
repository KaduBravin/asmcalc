# asmcalc
Calculadora em Assembly

### Como compilar? 
`gcc -no-pie main.s -o main`

o `-lm` pode ser utilizado quando precisa-se linkar funções matemáticas


### O que foi implementado:
- \+ : Para efetuar a operação de soma;
- \- : Para efetuar a operação de subtração;
- \* : Para efetuar a operação de multiplicação;
- \/ : Para efetuar a operação de divisão;
- r : para calcular a raiz quadrada do número;
- i : Para calcular o inverso do número; (1÷numero)
- ! : Para efetuar a operação fatorial

# exponenciacao - ideia

op = -2
rcx = -(-2) = 2
cmp $op, %rcx -> call inverso

f(a,b) = soma(a,2)





