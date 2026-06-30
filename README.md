# asmcalc
Calculadora em Assembly

## Trabalho 1 (main1.s)

### Como compilar? 

#### Com AS e LD


#### Com GCC
1. Somente compilar o arquivo principal.
    
    `gcc main1.s lib.s -o calculadora`

### O que foi implementado: 

### Limitações

### Observações


## Trabalho 2 (main2.s)

### Como compilar? 

#### Com AS e LD
1. Monta o arquivo principal gerando main.o;

    `as main2.s -o main2.o`

2. Monta o arquivo de biblioteca gerando lib.o;

    `as lib.s -o lib.o`

3. Usa o LD para ligar os dois pedaços e criar o executável "calculadora";

    `ld -dynamic-link /usr/bin/ld.so -lc main2.o lib.o -e main -o calculadora`

#### Com GCC
1. Somente compilar o arquivo principal.
    
    `gcc main2.s lib.s -o calculadora`

### O que foi implementado:

### Limitações:

### Observações:


## Biblioteca de operações (lib.s)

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
- Nas operações de combinação, arranjo e fatorial, deve-se informar que não é possível
realizar a operação quando houverem operandos negativos ou operandos que não são do
tipo inteiro;
- Nas operações de combinação e arranjo o valor do primeiro operando (n) deve ser maior
ou igual ao valor do segundo operando (r), caso isso não aconteça, deve-se informar que
não é possível realizar a operação.


### Conteudos:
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

