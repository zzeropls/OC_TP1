# Trabalho Prático 1 de OC - Listas Encadeadas em Assembly

## Contexto

Este trabalho foi proposto na disciplina **Organização de Computadores I**, com
o objetivo de implementar uma estrutura dinâmica em linguagem Assembly para a
arquitetura **RV32I**.

O projeto concentra-se em ponteiros, manipulação de memória, chamadas de
procedimento e atualização de encadeamentos.

## Objetivo

Construir um programa que mantenha uma lista encadeada simples usando uma área
de memória pré-determinada. Os nós devem ser percorridos a partir de um ponteiro
que representa o início da lista, conhecido como `head`.

## Representação dos nós

Cada elemento ocupa exatamente 8 bytes:

- 4 bytes para um número inteiro de 32 bits;
- 4 bytes para o endereço do próximo elemento.

Quando não existe elemento seguinte, o endereço armazenado no campo `next`
deve valer zero. Não é permitido tratar a memória como um vetor comum: os
relacionamentos entre os nós devem ser feitos por ponteiros.

## Gerenciamento de memória

A alocação deve ser feita sobre um conjunto fixo de posições reservadas na seção
`.data`. Por exemplo, o programa pode reservar espaço suficiente para dez nós.

Um ponteiro global indica a próxima posição livre desse conjunto. Ele avança
sempre que um nó é obtido e não volta quando um nó é removido da lista. Ao
terminar o espaço disponível, novas tentativas de alocação devem ser recusadas
com uma mensagem clara.

## Procedimentos obrigatórios

As chamadas devem seguir a convenção usada pelo RISC-V: parâmetros são passados
nos registradores `a0`, `a1` e seguintes, enquanto resultados são devolvidos em
`a0`.

| Procedimento | Responsabilidade |
|---|---|
| `list_alloc_node` | Seleciona um nó disponível, grava o valor recebido e devolve seu endereço. |
| `list_insert_head` | Conecta um nó antes do elemento atual e transforma-o no novo `head`. |
| `list_insert_end` | Percorre a lista até o último nó e conecta o novo elemento depois dele. |
| `list_print` | Percorre todos os nós e apresenta seus valores. |
| `list_find` | Localiza o primeiro nó que contém um determinado valor. |
| `list_delete` | Desvincula a primeira ocorrência de um valor e informa se a operação foi feita. |
| `list_free` | Reinicializa logicamente a lista, deixando o ponteiro `head` vazio. |

Os procedimentos devem preservar os registradores necessários à execução,
especialmente os endereços de retorno e registradores salvos. As funções de
chamada de sistema do RARS podem ser utilizadas para leitura e impressão.

## Programa principal

O `main` deve demonstrar a integração das operações. A demonstração deve
conter, pelo menos:

1. criação de uma lista vazia;
2. inserções no início e no fim;
3. impressão do estado da lista;
4. busca de valores existentes e inexistentes;
5. remoção de um nó presente e de um valor ausente;
6. tentativas de alocação até esgotar o espaço reservado;
7. tentativa adicional que provoque a mensagem de memória insuficiente;
8. limpeza da lista e confirmação de que ela ficou vazia.

As saídas precisam mostrar o que está sendo testado, os dados fornecidos e o
resultado obtido. Os números e procedimentos não precisam seguir um roteiro
fixo, desde que todos os comportamentos sejam comprovados.

## Roteiro de testes

Junto ao programa, o estudante deve preparar um documento curto, com no máximo
duas páginas, descrevendo as entradas usadas, as operações executadas e os
resultados observados. Esse roteiro auxilia a verificar se a implementação está
completa e facilita a apresentação dos testes no RARS.
