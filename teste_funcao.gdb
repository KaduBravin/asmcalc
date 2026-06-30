# ============================================================
# teste_funcao.gdb
# Acompanha a analise de uma funcao no main2: definir f(x)=2*x e chamar f(4),
# mostrando a MEMORIA por dentro (buffer cru, tabela formulas, char_x, valor_x).
#
# Como usar:
#   gcc -no-pie -g main2.s lib.s -o calc2
#   gdb -x teste_funcao.gdb ./calc2
#
# Quando o programa estiver rodando, digite (uma linha por vez):
#   f(x)=2*x   <Enter>
#   f(4)       <Enter>
#
# Para encerrar: Ctrl-C  e depois  quit
#
# IMPORTANTE: precisa ser INTERATIVO (digitando no terminal).
#   Nao use "gdb ... < arquivo": o main2 le tudo de uma vez via 'read'
#   e so reprocessaria a 1a linha (o argumento f(4) nunca seria avaliado).
#
# Comandos uteis para olhar a memoria a mao (use a qualquer momento):
#   x/s   &buffer                  -> buffer como string
#   x/16c &buffer                  -> 16 bytes do buffer (decimal + ASCII)
#   x/16xb &buffer                 -> 16 bytes do buffer em hex
#   x/32xb (char*)&formulas+160    -> slot da funcao 'f' (offset ('f'-'a')*32)
#
# Layout: 'formulas' = 26 slots de 32 bytes, indice = (letra-'a')*32.
#   slot[0] = letra do parametro ; slot[1..] = a formula (termina em '\n').
# ============================================================

set pagination off

echo \n>>> Digite agora:  f(x)=2*x   <Enter>   e depois   f(4)   <Enter>\n\n

# --- (1) DEFINICAO: para ao salvar a funcao (linha "f(x)=2*x") ---
break salva_funcao
commands
  silent
  printf "\n=== [salva_funcao] guardando a definicao ===\n"
  printf "buffer (string)       : "
  x/s &buffer
  printf "buffer (bytes)        : "
  x/12c &buffer
  continue
end

# --- (2) CHAMADA: para ao avaliar a formula (acontece em f(4)) ---
break avalia_matematica
commands
  silent
  printf "\n=== [avalia_matematica] contexto da chamada ===\n"
  printf "buffer (string)       : "
  x/s &buffer
  printf "buffer (bytes, c/lixo): "
  x/12c &buffer
  printf "formulas[f] (32 bytes): "
  x/32xb (char*)&formulas+160
  printf "formulas[f] parametro : '%c'\n", *((char*)&formulas+160)
  printf "formulas[f] formula   : %s", (char*)&formulas+161
  printf "char_x  (parametro)   : '%c'\n", *(char*)&char_x
  printf "valor_x (argumento)   : %g\n", *(double*)&valor_x
  printf "rdi -> formula a ler  : %s", $rdi
  continue
end

# --- (3) resultado pronto em xmm0 ---
break print_double
commands
  silent
  printf "resultado (xmm0)      : %g\n\n", $xmm0.v2_double[0]
  continue
end

run
