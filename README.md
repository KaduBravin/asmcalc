# asmcalc
Calculadora -implementado na linguagem assembly para a arquitetura x86-64. A sintaxe do assembly utilizado é a sintaxe AT&T (a que é aceita pelo Gnu Assembly - GAS).

Alunos: Carlos Bravin e Eduarda Barragan. 


## Trabalho 1 (main1.s)

### Como compilar? 

#### Com AS e LD


#### Com GCC
1. Somente compilar o arquivo principal.
    
    `gcc main1.s lib.s -o calculadora`

### O que foi implementado: 
- Uma calculadora que recebe dois operadores e um operando separadamente e calcula o resultado utilizando funções implementadas na lib.s;
- O programa pode realizar diversas operações, perguntando ao usuário se o mesmo deseja continuar com a execução da calculadora.

### Limitações
- Funções de verificações que fogem do escopo da especificação desse trabalho não foram abordadas, desta forma o programa assume que o usuário sempre irá inserir valores válidos.

### Observações
- O programa realiza as verificações solicitadas na especificação por meio de funções implementadas na lib.s;
- Para encerrar o programa basta digitar qualquer tecla diferente de s para a pergunta: "Deseja realizar outra operação? (s/n): ".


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
- Uma calculadora que pode receber: operações diretas, atribuições, funções e chamadas de função;
- O programa pode realizar diversas operações perguntando ao usuário se o mesmo deseja continuar com a execução da calculadora, essas operações podem considerar funções e valores atribuidos durante toda a execução do programa.
- O programa realiza a leitura das operações, funções, chamadas de função e atribuições SEM o uso da libc(scanf);
- A impressão do resultado obtido, tanto para funções de inteiro como double é realizada SEM o uso da libc(printf);
- O programa realiza o armazenamento de funções e valores atribuidos para uso posterior em futuras operações, além disso o programa sobreescreve funções ou atribuições com o mesmo nome.

### Limitações:
- O programa não aceita operações com funções, como no exemplo: 5+f(12);
- O programa não considera funções e atribuições com a mesma váriavel, por exemplo: a=5 e a(x)=x+2;
- Funções de verificações que fogem do escopo da especificação desse trabalho não foram abordadas, desta forma o programa assume que o usuário sempre irá inserir valores válidos.

### Observações:
- A escrita de uma operação, atribuição ou função não devem adimitir espaços, devendo seguir os exemplos: 5+5, f(x)=x-2, a=2, f(a);
- Os resultados e as verificações são efetuados utilizando as funções implementadas na lib.s;
- Foi considerado para impressão dos resultados double apenas 04 casas decimais;
- Para encerrar o programa bastar apertar: Ctrl + C;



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

### Verificações realizadas:
- Na operação de divisão, quando o divisor for igual a zero, é informado que não é
possível realizar a operação;
- Na operação raiz quadrada é informado que não é possível realizar a operação
quando o operando for negativo;
- Na operação do inverso do número é informado que não é possível realizar a
operação quando o número for 0;
- Na operação de logaritmo (“l”), o logaritmando deve ser maior que 0 e a base um
número positivo diferente de 1, informando assim mensagens de erro para estes casos.
- Nas operações de combinação, arranjo e fatorial, é informado que não é possível
realizar a operação quando houverem operandos negativos ou operandos que não são do
tipo inteiro;
- Nas operações de combinação e arranjo o valor do primeiro operando (n) deve ser maior
ou igual ao valor do segundo operando (r), caso isso não aconteça, é exibida uma mensagem de que
não é possível realizar a operação.

### Limitações:
- O calculo da exponeciação considera somente a base elevada a um expoente inteiro;
- Funções de verificações que fogem do escopo da especificação desse trabalho não foram abordadas, desta forma o programa assume que o usuário sempre irá inserir valores válidos.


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

