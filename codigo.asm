.text
.globl main

# OBS: ponteiro head é mantido no registrador salvo s0 e gerenciado pela main
main:        
  # exibindo titulo
  la  a0, titulo
  addi  a7, x0, 4
  ecall


  # teste 1 - inserindo primeiro item
  la  a0, msg_teste1
  jal  print_string
  ori  s0, x0, 0 # definindo s0 = head (a lista começa vazia, então head = nullptr)
  ori  a0, s0, 0 # a0 = head
  jal  exibir_lista

  addi  a0, x0, 1 # valor a ser inserido = 1
  jal  list_alloc_node # aloca primeiro nó, sem inserir na lista
  ori  a1, s0, 0 # a1 (head) = s0
  jal  list_insert_head
  ori  s0, a0, 0 # atualizando head após a chamada insert (sempre é necessário)
  ori  a0, s0, 0 # a0 = head
  jal  exibir_lista

  # teste 2 - inserindo no final
  la  a0, msg_teste2
  jal  print_string

  addi  a0, x0, 2 # valor a ser inserido = 2
  jal  list_alloc_node
  ori  a1, s0, 0 # a1 = head
  jal  list_insert_end
  ori  s0, a0, 0 # s0 = a0 (novo head retornado)
  jal  exibir_lista

  # teste 3 - inserindo no começo
  la  a0, msg_teste3
  jal  print_string

  addi  a0, x0, 2 # valor a ser inserido = 2
  jal  list_alloc_node
  ori  a1, s0, 0 # a1 = head (ou 0, se a lista está vazia)
  jal  list_insert_head
  ori  s0, a0, 0 # s0 = a0 (novo head retornado)
  jal  exibir_lista

  # teste 4 - procurando itens
  la  a0, msg_teste4
  jal  print_string
  
  ori  a0, s0, 0 # a0 = head
  addi  a1, x0, 1 
  jal  list_find # procurando item 1
  ori  a0, s0, 0 # a0 = head
  addi  a1, x0, 90
  jal  list_find # procurando item 90 (inexistente)

  ori  a0, s0, 0 # a0 = head
  jal  exibir_lista

  # teste 5 - removendo itens
  la  a0, msg_teste5
  jal  print_string

  ori  a0, s0, 0 # a0 = head
  addi  a1, x0, 2 # a1 = 2
  jal  list_delete # removendo item 2 (primeira ocorrência)
  ori  s0, a1, 0 # head = novo head (função pode alterar o head caso seja o primeiro item)
  ori  a0, s0, 0 # a0 = head
  jal  exibir_lista

  ori  a0, s0, 0 # a0 = head
  addi  a1, x0, 90 # a1 = 90
  jal  list_delete # removendo item 90 (inexistente)
  ori  s0, a1, 0 # head = novo head (função pode alterar o head caso seja o primeiro item)
  ori  a0, s0, 0 # a0 = head
  jal  exibir_lista

  # teste 6 - esgotando a memória
  la  a0, msg_teste6
  jal  print_string
  
  addi  s1, x0, 30 # i = 30
  addi  s2, x0, 100 # limite = 100

inserir_itens: # insere itens enquando i < limite
  beq  s1, s2, teste7 
  ori  a0, s1, 0 # a0 = i
  jal  list_alloc_node # alocando nó com valor i
  ori  a1, s0, 0 # a1 = head
  jal  list_insert_end # adicionando novo nó à lista (obs: a0 = endereço do nó)
  ori  s0, a0, 0 # s0 = a0 (novo head retornado)
  addi  s1, s1, 10 # i += 10
  j  inserir_itens

teste7:
  ori  a0, s0, 0 # a0 = head
  jal  exibir_lista

  # teste 7 - erro ao alocar um nó
  la  a0, msg_teste7
  jal  print_string

  ori  a0, s2, 0 # a0 = limite 
  jal  list_alloc_node # tentando alocar mais um nó com valor limite

  ori  a0, s0, 0 # a0 = head
  jal  exibir_lista

  # teste 8 - liberando memória
  la  a0, msg_teste8
  jal  print_string
  ori  a0, s0, 0 # a1 = head
  jal  list_free
  ori  s0, x0, 0 # head = nullptr

  ori  a0, s0, 0 # a0 = head
  jal  exibir_lista # exibindo lista vazia

  ori  a0, s2, 0 # a0 = limite
  jal  list_alloc_node # tentando novamente alocar o nó com valor limite
  ori  a1, s0, 0 # a1 = head
  jal  list_insert_end # adicionando novo nó à lista (obs: a0 = endereço do nó)
  ori  s0, a0, 0 # s0 = a0 (novo head retornado)
  jal  exibir_lista

  j  end

##---------------------------------- Alocaçãa de Nó ------------------------------------##
## Argumentos: a0 = valor do dado
## Retorno: a0 = endereço do nó obtido, ou 0 (sem espaço)
list_alloc_node:
  addi  sp, sp, -12
  sw  ra, 8(sp) # salvando retorno
  sw  s0, 4(sp) # salvando s0
  sw  a0, 0(sp) # salvando argumento
  # exibe chamada da função
  la  a0, msg_chamada_alloc_node
  jal  print_string
  la  a0, msg_argumento
  jal  print_string
  lw  a0, 0(sp)
  jal  print_int
  la  a0, txt_line
  jal  print_string
  lw  a0, 0(sp)
  addi  sp, sp, 4
  
  # inicio da função:
  la  t0, next_free 
  lw  s0, 0(t0) # s0 = endereço do próximo nó livre
  beq  x0, s0, erro_alocacao_no # verifica se a lista está cheia (next_free == nullptr)

  sw  a0, 0(s0) # inicializa valor do novo nó
  la  t2, node_pool
  addi  t2, t2, 80 # t2 = endereço do último espaço de memória reservado para um nó (node_pool + 80)
  addi  t3, s0, 8 # t3 = novo endereço do próximo nó livre
  beq t2, t3, esgotamento_de_memoria # verifica se a lista encheu (next_free + 8 == node_pool + 80)
  sw  t3, 0(t0) # next_free += 8
  j  return_alloc_node

esgotamento_de_memoria:
  sw  x0, 0(t0) # next_free = nullptr

  # exibindo mensagem de alerta
  la  a0, msg_esgotamento_de_memoria
  addi a7, x0, 4
  ecall
  j  return_alloc_node

erro_alocacao_no:
  # exibindo mensagem de erro
  la  a0, msg_erro_alocacao_no
  addi a7, x0, 4
  ecall
  
return_alloc_node:
  la  a0, msg_retorno
  jal  print_string
  ori  a0, s0, 0
  jal  print_int
  la  a0, txt_line
  jal  print_string
  ori  a0, s0, 0 # registrando retorno = endereço do nó alocado (ou 0)
  lw  s0, 0(sp) # recuperando valor inicial do registrador salvo
  lw  ra, 4(sp) # recuperando endereço de retorno
  addi  sp, sp, 8
  ret
##-------------------------------------------------------------------------------------##

##-------------------------------- Inserções de Item ----------------------------------## 
## Argumentos: a1 = head (ou 0, se a lista está vazia), a0 = endereço do nó a ser inserido
## Retorno: (EXTRA) a0 = head
list_insert_head:
  addi  sp, sp, -12
  sw  ra, 8(sp) # salvando endereço de retorno
  sw  a0, 4(sp) # salvando argumento 0 (e retorno 0)
  sw  a1, 0(sp) # salvando argumento 1
  # exibe chamada da função
  la  a0, msg_chamada_insert_head
  jal  print_string
  la  a0, msg_argumentos
  jal  print_string
  lw  a0, 4(sp)
  jal  print_int # imprime argumento 0
  lw  a0, 0(sp)
  jal  print_int # imprime argumento 1
  la  a0, txt_line
  jal  print_string
  lw  a0, 4(sp) # recuperando argumento 0
  lw  a1, 0(sp) # recuperando argumento 1
  
  # inicio da função:
  sw  a1, 4(a0) # novo_nó->prox = head

  la  a0, msg_retorno
  jal  print_string
  lw  a0, 4(sp)
  jal  print_int # imprime retorno 0
  la  a0, txt_line
  jal  print_string
  lw  ra, 8(sp)
  lw  a0, 4(sp) # recuperando retorno 0
  addi  sp, sp, 12
  ret # OBS: é necessário atualizar o valor do head na main

## Argumentos: a1 = head (ou 0, se a lista está vazia), a0 = endereço do nó a ser inserido
## Retorno: (EXTRA) a0 = head 
list_insert_end:
  addi  sp, sp, -12
  sw  ra, 8(sp) # salvando retorno
  sw  a0, 4(sp) # salvando argumento 0
  sw  a1, 0(sp) # salvando argumento 1
  # exibe chamada da função
  la  a0, msg_chamada_insert_end
  jal  print_string
  la  a0, msg_argumentos
  jal  print_string
  lw  a0, 4(sp)
  jal  print_int # imprime argumento 0
  lw  a0, 0(sp)
  jal  print_int # imprime argumento 1
  la  a0, txt_line
  jal  print_string
  lw  a0, 4(sp) # recuperando argumento 0
  lw  a1, 0(sp) # recuperando argumento 1
  
  # inicio da função:
  beq  a1, x0, mudar_head_insert_end # lista vazia => não precisamos procurar o último elemento e o novo nó vira o head

procurar_ultimo:
  lw  t0, 4(a1) # t0 = nó->prox
  beq  t0, x0, transformar_ultimo_em_penultimo # nó->prox == nullptr => encontramos o último
  lw  a1, 4(a1) # nó = nó->prox
  j  procurar_ultimo

transformar_ultimo_em_penultimo:
  sw  a0, 4(a1) # tail->prox = novo_nó (ajustando o encadeamento)
  sw  x0, 4(a0) # novo_nó->prox = nullptr (novo nó será o tail)
  lw  a0, 0(sp) # retorno a0 = ponteiro head recebido inicialmente em a1 (valor não precisa ser alterado)
  j  return_insert_end

mudar_head_insert_end:
  sw  x0, 4(a0) # novo_nó->prox = nullptr (retorno a0 = novo nó)

return_insert_end:
  sw  a0, 4(sp) # salvando retorno 0 = endereço head
  # exibindo mensagem de retorno
  la  a0, msg_retorno
  jal  print_string
  lw  a0, 4(sp)
  jal  print_int # imprime retorno 0
  la  a0, txt_line
  jal  print_string
  lw  ra, 8(sp)
  lw  a0, 4(sp) # recuperando retorno 0
  addi  sp, sp, 12
  ret # OBS: caso o nó inserido seja o novo head, é necessário atualizar o valor na main
##-------------------------------------------------------------------------------------##

##------------------------------- Impressão da Lista ---------------------------------##
## Argumentos: a0 = head
## Retorno: Nenhum
list_print:
  addi  sp, sp, -4
  sw  ra, 0(sp)
  ori  t0, a0, 0 # nó (t0) = head

imprimir_elemento:  
  beq  t0, x0, return_list_print # nó == nullptr => fim da lista
  lw  a0, 0(t0) # a0 = nó->item
  jal  print_int # imprime a0
  lw  t0, 4(t0) # nó = nó->prox
  j  imprimir_elemento

return_list_print:
  lw  ra, 0(sp)
  addi  sp, sp, 4
  ret
##-------------------------------------------------------------------------------------##

##--------------------------------- Busca por Item -----------------------------------##
## Argumentos: a0 = head, a1 = valor
## Retorno: a0 = endereço do nó (primeiro) encontrado, ou 0 se não; 
##  (EXTRA) a1 = endereço do nó antecessor ao em a0 (ou o endereço do último nó da lista, caso o item não seja encontrado)
list_find:
  addi  sp, sp, -12
  sw  ra, 8(sp) # salvando retorno
  sw  a0, 4(sp) # salvando argumento 0
  sw  a1, 0(sp) # salvando argumento 1
  # exibe chamada da função
  la  a0, msg_chamada_find
  jal  print_string
  la  a0, msg_argumentos
  jal  print_string
  lw  a0, 4(sp)
  jal  print_int # imprime argumento 0
  lw  a0, 0(sp)
  jal  print_int # imprime argumento 1
  la  a0, txt_line
  jal  print_string
  lw  a0, 4(sp)
  lw  a1, 0(sp)
  addi  sp, sp, 8
  
  # inicio da função:
  ori  t0, a0, 0 # nó (t0) = head
  ori  t1, x0, 0 # anterior (t1) = nullptr

procurar_elemento:  
  beq  a0, x0, return_list_find # nó == nullptr => fim da lista (a0 == nullptr)
  lw  t0, 0(a0) # t0 = nó->item
  beq  a1, t0, return_list_find # t0 == a1 => nó com o valor procurado foi encontrado (a0 é o nó buscado)
  ori  t1, a0, 0 # anterior = nó
  lw  a0, 4(a0) # nó = nó->prox
  j  procurar_elemento

return_list_find:
  addi  sp, sp, -8
  sw  a0, 4(sp) # salvando retorno 0 = endereço do nó
  sw  t1, 0(sp) # salvando retorno 1 = endereço do nó anterior
  # exibindo mensagem de retorno
  la  a0, msg_retornos
  jal  print_string
  lw  a0, 4(sp)
  jal  print_int # imprime retorno 0
  lw  a0, 0(sp)
  jal  print_int # imprime retorno 1
  la  a0, txt_line
  jal  print_string
  lw  ra, 8(sp) # recuperando endereço de retorno
  lw  a0, 4(sp) # recuperando retorno 0
  lw  a1, 0(sp) # recuperando retorno 1
  addi  sp, sp, 12
  ret
##-------------------------------------------------------------------------------------##

##--------------------------------- Remoção de Item -----------------------------------##
## Argumentos: a0 = head, a1 = valor
## Retorno: a0 = 1 se o nó foi removido e 0 caso contrário
##  (EXTRA) a1 = head
list_delete:
  addi  sp, sp, -12
  sw  ra, 8(sp) # salvando retorno
  sw  a0, 4(sp) # salvando argumento 0
  sw  a1, 0(sp) # salvando argumento 1
  # exibe chamada da função
  la  a0, msg_chamada_delete
  jal  print_string
  la  a0, msg_argumentos
  jal  print_string
  lw  a0, 4(sp)
  jal  print_int # imprime argumento 0
  lw  a0, 0(sp)
  jal  print_int # imprime argumento 1
  la  a0, txt_line
  jal  print_string
  lw  a0, 4(sp)
  lw  a1, 0(sp)
  
  # inicio da função:
  jal  list_find # procurando item na lista
  beq  a0, x0, manter_head # item não foi encontrado => nem o head precisa ser alterado, nem o encadeamento precisa ser corrigido
  lw  t0, 4(a0) # t0 = nó_encontrado->prox
  beq  a1, x0, trocar_head # anterior = nullptr (nó removido é o head) => head precisa ser alterado
  sw  t0, 4(a1) # anterior->prox = nó_encontrado->prox (corrijindo encadeamento da lista)
  addi  a0, x0, 1 # nó foi removido => a0 = 1

manter_head:
  lw  a1, 4(sp) # recuperando endereço head recebido
  j  return_list_delete

trocar_head:
  ori  a1, t0, 0 # a1 (novo head) = head->prox 
  addi  a0, x0, 1 # nó foi removido => a0 = 1

return_list_delete:
  # OBS: sobrescrevendo valores da pilha pois já foram utilizados, se necessário
  sw  a0, 4(sp) # salvando retorno 0 = 0 ou 1
  sw  a1, 0(sp) # salvando retorno 1 = endereço head
  # exibindo mensagem de retorno
  la  a0, msg_retornos
  jal  print_string
  lw  a0, 4(sp)
  jal  print_int # imprime retorno 0
  lw  a0, 0(sp)
  jal  print_int # imprime retorno 1
  la  a0, txt_line
  jal  print_string
  lw  ra, 8(sp) # recuperando endereço de retorno
  lw  a0, 4(sp) # recuperando retorno 0
  lw  a1, 0(sp) # recuperando retorno 1
  addi  sp, sp, 12
  ret # OBS: é necessário alterar o head na função main!
##-------------------------------------------------------------------------------------##

##------------------------------ Esvaziamento da Lista --------------------------------##
## Argumentos: a0 = head
## Retorno: Nenhum.
list_free:
  addi  sp, sp, -4
  sw  ra, 0(sp) # salvando retorno
  # OBS: argumento a0 não é salvo pois não é utilizado!
  # exibe chamada da função
  la  a0, msg_chamada_free
  jal  print_string
  lw  ra, 0(sp)
  addi  sp, sp, 4
  
  # inicio da função:
  la  t0, next_free
  la  t1, node_pool
  sw  t1, 0(t0) # reinicia o ponteiro gerenciador
  ret # OBS: é necessário anular o ponteiro head na main
##-------------------------------------------------------------------------------------##

##=================================================================================================================================================##

##--------------------------------- Seção Auxiliar -----------------------------------##

## Argumentos: a0 = head
## Retorno: Nenhum
exibir_lista:
  addi  sp, sp, -8
  sw  ra, 4(sp)
  sw  a0, 0(sp)
  la  a0, msg_exibicao_lista
  ori  a7, zero, 4
  ecall
  lw  a0, 0(sp)
  jal  list_print
  la  a0, txt_line
  ori  a7, zero, 4
  ecall
  lw  ra, 4(sp)
  addi  sp, sp, 8
  ret

print_int:	# Imprime o inteiro de a0 e coloca um espa�o
  ori  a7, zero, 1			
  ecall
  ori  a7, zero, 4
  la   a0, txt_space			
  ecall
  ret
  
print_string:
  ori  a7, zero, 4
  ecall
  ret
 
end:	# Chanamda que encerra o programa				
  ori  a7, zero, 10			
  ecall				

.data
txt_space:	  .asciz  " "
txt_line:	  .asciz  "\n"
next_free: 	  .word	 node_pool	# Endere�o do label de in�cio do espa�o dos n�s  		
node_pool:	  .space 80 		# Espaco para 10 nos (10 * 8 bytes )
titulo:  .asciz "Trabalho Pratico 1 - Organizacao de Computadores\nInicio dos Testes :)"
msg_teste1:    .asciz "\n\n============================================================\nTeste 1 - Adicionando primeiro item\n============================================================\n\n"
msg_teste2:    .asciz "\n\n============================================================\nTeste 2 - Adicionando item no final\n============================================================\n\n"
msg_teste3:    .asciz "\n\n============================================================\nTeste 3 - Adicionando item no comeco\n============================================================\n\n"
msg_teste4:    .asciz "\n\n============================================================\nTeste 4 - Procurando itens\n============================================================\n\n"
msg_teste5:    .asciz "\n\n============================================================\nTeste 5 - Deletando itens\n============================================================\n\n"
msg_teste6:    .asciz "\n\n============================================================\nTeste 6 - Atingindo o limite de memoria disponivel\n============================================================\n\n"
msg_teste7:    .asciz "\n\n============================================================\nTeste 7 - Erro de alocacao de no por memoria insuficiente\n============================================================\n\n"
msg_teste8:    .asciz "\n\n============================================================\nTeste 8 - Liberacao de memoria\n============================================================\n\n"
msg_esgotamento_de_memoria:    .asciz "Atencao! Limite de espaço para nos da lista foi atingido.\n"
msg_erro_alocacao_no:    .asciz "Erro! Nao eh possivel alocar um novo no espaco pre definido.\n"
msg_exibicao_lista:   .asciz "Lista atual: "
msg_chamada_alloc_node:    .asciz "Chamada list_alloc_node"
msg_chamada_insert_head:    .asciz "Chamada list_insert_head"
msg_chamada_insert_end:    .asciz "Chamada list_insert_end"
msg_chamada_find:    .asciz "Chamada list_find"
msg_chamada_delete:    .asciz "Chamada list_delete"
msg_chamada_free:    .asciz "Chamada list_free\n"
msg_argumento:    .asciz " - Argumento: "
msg_argumentos:    .asciz " - Argumentos: "
msg_retorno:    .asciz "Retorno: "
msg_retornos:    .asciz "Retornos: "