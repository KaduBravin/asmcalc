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
- ! : Para efetuar a operação fatorial;
- a : Para calcular a quantidade de arranjos simples;
- c : Para calcular a quantidade de combinações simples;
- l: para o logaritmo do primeiro operando na base do segundo operando;
- p: calcular o próximo primo maior ou igual ao número;

### Verificações feitas:
- Na operação de divisão, quando o divisor for igual a zero, deve-se informar que não é
possível realizar a operação;
- Na operação raiz quadrada deve-se informar que não é possível realizar a operação
quando o operando for negativo;
- Na operação do inverso do número deve-se informar que não é possível realizar a
operação quando o número for 0;
- Na operação de logaritmo (“l”), o logaritmando deve ser maior que 0 e a base um
número positivo diferente de 1.

### A fazer? 

- Todas as verificações

## Conteudos:
Os tipos de saltos condicionais mais comuns são:
○ JE: salta se igual;
○ JNE: salta se diferente;
○ JG: Salta se maior;
○ JGE: Salta se maior ou igual;
○ JL:salta se menor;
○ JLE: salta se menor ou igual;
○ JA: Salta se maior (comparação para inteiros sem sinal);
○ JAE: Salta se maior ou igual (comparação para inteiros sem sinal);
○ JB: salta se menor (comparação para inteiros sem sinal);
○ JBE: salta se menor ou igual (comparação para inteiros sem sinal);


