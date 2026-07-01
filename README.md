# asmcalc: Calculadoras em Assembly x86-64

Este projeto consiste em duas implementações de calculadoras desenvolvidas em linguagem Assembly x86-64 para sistemas Linux, utilizando a sintaxe AT&T (padrão GNU Assembler - GAS). O projeto demonstra desde a integração com bibliotecas externas até a manipulação direta de chamadas de sistema e da Unidade de Ponto Flutuante (FPU).

**Autores:** Carlos Bravin e Eduarda Barragan

## 1. Estrutura do Projeto
O projeto é dividido em três componentes principais:
- **main1.s (Trabalho 1):** Calculadora interativa fundamentada na biblioteca padrão do C (libc).
- **main2.s (Trabalho 2):** Interpretador de expressões e funções, com I/O nativo (sem libc para entrada/saída).
- **lib.s (Biblioteca):** Responsável pelas operações matemáticas e validações, sendo compartilhada pelos dois trabalhos.



## 2. Trabalho 1 (main1.s)
Esta versão implementa uma calculadora que interage com o usuário através de menus sequenciais.

### O que foi implementado
- Interface via printf e scanf para leitura e exibição de dados;
- Suporte a diversas operações conforme a escolha do usuário.

### Limitações
- O programa assume que o usuário sempre insere valores numéricos válidos, focando as verificações apenas nas restrições matemáticas das funções.

### Observação
- Para encerrar o programa basta digitar qualquer tecla diferente de *s* para a pergunta: "Deseja realizar outra operação? (s/n): ".


## 3. Trabalho 2 (main2.s)
Implementação de baixo nível que processa expressões, funções e variáveis.

### O que foi implementado
- Entrada e saída independentes: leitura e escrita realizadas diretamente por meio das chamadas de sistema (`read` e `write`), sem utilização de bibliotecas da linguagem, como `printf` e `scanf`.
- Processamento com a FPU: utilização da pilha da FPU e de instruções como `fildq`, `fldl` e `fstpl` para conversão e manipulação de números em ponto flutuante.
- Tabela de fórmulas: armazenamento de variáveis (por exemplo, `a=10`) e funções (por exemplo, `f(x)=x*2`), permitindo sua reutilização em operações posteriores.
- Múltiplos tipos de entrada: suporte à execução de operações aritméticas diretas, atribuições de variáveis, definição de funções e chamadas de funções.
- Persistência durante a execução: variáveis e funções definidas permanecem disponíveis durante toda a execução do programa e podem ser utilizadas em cálculos subsequentes.
- Redefinição de identificadores: caso uma variável ou função seja declarada novamente utilizando o mesmo nome, a definição anterior é substituída pela nova.

### Limitações
- Não aceita espaços nas expressões (ex: use 5+5 em vez de 5 + 5).
- Não permite aninhamento de funções em expressões (ex: 5+f(12) não é suportado). 
- Não é permitido usar o mesmo nome para uma variável e uma função simultaneamente.


### Observações
- O programa exibe resultados de ponto flutuante com precisão de 04 casas decimais.
- Para encerrar o programa basta pressionar: Ctrl + C;



## 4. Biblioteca de operações (lib.s)

A biblioteca `lib.s` implementa todas as operações matemáticas utilizadas pela calculadora, além de realizar validações para evitar operações inválidas previstas na especificação do trabalho.


### Operações implementadas

| Operação | Símbolo | Descrição |
|:---------:|:-------:|-----------|
| Soma | `+` | Realiza a soma entre dois operandos. |
| Subtração | `-` | Realiza a subtração entre dois operandos. |
| Multiplicação | `*` | Realiza a multiplicação entre dois operandos. |
| Divisão | `/` | Realiza a divisão entre dois operandos. |
| Exponenciação | `^` | Calcula a potência do primeiro operando elevado ao segundo. |
| Raiz quadrada | `r` | Calcula a raiz quadrada do operando. |
| Inverso | `i` | Calcula o inverso do número (`1 / n`). |
| Fatorial | `!` | Calcula o fatorial de um número inteiro. |
| Arranjo simples | `a` | Calcula o número de arranjos simples. |
| Combinação simples | `c` | Calcula o número de combinações simples. |
| Logaritmo | `l` | Calcula o logaritmo do primeiro operando na base do segundo. |
| Próximo primo | `p` | Retorna o menor número primo maior ou igual ao operando informado. |


### Verificações implementadas

| Operação | Validação realizada |
|-----------|---------------------|
| Divisão | Impede divisão por zero, exibindo uma mensagem de erro. |
| Raiz quadrada | Impede o cálculo para operandos negativos. |
| Inverso | Impede o cálculo do inverso quando o operando é igual a zero. |
| Logaritmo | Verifica se o logaritmando é maior que zero e se a base é positiva e diferente de 1. |
| Fatorial | Permite apenas operandos inteiros e não negativos. |
| Arranjo simples | Permite apenas operandos inteiros, não negativos e exige `n ≥ r`. |
| Combinação simples | Permite apenas operandos inteiros, não negativos e exige `n ≥ r`. |
| Próximo primo | Permite apenas operandos inteiros. |

### Limitações:
- A operação de exponenciação considera apenas expoentes inteiros.
- O programa realiza apenas as validações exigidas pela especificação do trabalho.
- Assume-se que os valores informados pelo usuário possuem formato válido de entrada.


## 5. Como compilar e Executar? 

#### Com GCC
O GCC gerencia automaticamente o modo PIE (Position Independent Executable) 

1. Para o Trabalho 1:
    
    `gcc main1.s lib.s -o calculadora`

2. Para o Trabalho 2:

     `gcc main2.s lib.s -o calculadora`

3. Execução em ambos os trabalhos:
    `./calculadora`

#### Com AS e LD
1. Trabalho 1:

-  Monta o arquivo principal gerando main.o;

    

-  Monta o arquivo de biblioteca gerando lib.o;

    

-  Usa o LD para ligar os dois pedaços e criar o executável "calculadora";


2. Trabalho 2: 

-  Monta o arquivo principal gerando main.o;

    `as main2.s -o main2.o`

-  Monta o arquivo de biblioteca gerando lib.o;

    `as lib.s -o lib.o`

-  Usa o LD para ligar os dois pedaços e criar o executável "calculadora";

    `ld -dynamic-link /usr/bin/ld.so -lc main2.o lib.o -e main -o calculadora`

3. Execução em ambos os trabalhos:
    `./calculadora`
