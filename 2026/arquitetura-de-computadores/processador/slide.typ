#import "@preview/touying:0.6.1": *
#import themes.metropolis: *
#import "@preview/lovelace:0.3.0": *
#import "@preview/codly:1.3.0": *

#show: metropolis-theme.with(
  aspect-ratio: "16-9",
  footer: [UFS / DCOMP],
  config-info(
    title: [Arquitetura de Computadores],
    subtitle: [Programa Recursivo],
    institution: [
      Universidade Federal de Sergipe (UFS) \
      Departamento de Computação (DCOMP) \
      Engenharia de Computação
    ],
    date: datetime.today().display("[day]/[month]/[year]"),
  ),
)

#show: codly-init.with()
#codly(zebra-fill: none, stroke: 0.5pt + luma(180))

#set text(lang: "pt", region: "BR")

// Helpers para reproduzir o estilo do clrscode4e
#let proc(name) = smallcaps(name)
#let comment(body) = text(fill: luma(110), style: "italic")[\/\/ #body]

#title-slide()

== O que o programa faz?

O programa escolhido calcula a multiplicação entre duas matrizes quadradas subdividindo-as em oito submatrizes, e realizando a multiplicação entre elas de forma recursiva.

== Por que foi escolhido?

Na obra _Introduction to Algorithms_, mais conhecida como CLRS (Cormen, Leiserson, Rivest e Stein), este algoritmo serve como um dos primeiros exemplos para o poder do pseudocódigo, ao definir o passo de subdivisão das matrizes em uma única linha de código.

== Listagem (Seção 4.1)

Na seção 4.1, nos deparamos com a seguinte listagem:

#[
  #set text(size: 13pt)
  #pseudocode-list(
    booktabs: true,
    title: [#proc[Matrix-Multiply-Recursive]$(A, B, C, n)$],
  )[
    + *if* $n = 1$ *then*
    + #comment[Base case.]
      + $c_(11) = c_(11) + a_(11) dot b_(11)$
      + *return*
    + #comment[Divide.]
    + partition $A$, $B$, and $C$ into $n\/2 times n\/2$ submatrices \
      $A_(11), A_(12), A_(21), A_(22)$, $B_(11), B_(12), B_(21), B_(22)$; \
      and $C_(11), C_(12), C_(21), C_(22)$; respectively
    + #comment[Conquer.]
    + #proc[Matrix-Multiply-Recursive]$(A_(11), B_(11), C_(11), n\/2)$
    + #proc[Matrix-Multiply-Recursive]$(A_(11), B_(12), C_(12), n\/2)$
    + #proc[Matrix-Multiply-Recursive]$(A_(21), B_(11), C_(21), n\/2)$
    + #proc[Matrix-Multiply-Recursive]$(A_(21), B_(12), C_(22), n\/2)$
    + #proc[Matrix-Multiply-Recursive]$(A_(12), B_(21), C_(11), n\/2)$
    + #proc[Matrix-Multiply-Recursive]$(A_(12), B_(22), C_(12), n\/2)$
    + #proc[Matrix-Multiply-Recursive]$(A_(22), B_(21), C_(21), n\/2)$
    + #proc[Matrix-Multiply-Recursive]$(A_(22), B_(22), C_(22), n\/2)$
  ]
]

#focus-slide[
  Durante a leitura da obra, a linha que me chamou atenção foi a 6.
]

== Código em C

#[
  #set text(size: 10pt)
  #raw(read("src/tests/matrix_multiply.c"), lang: "c", block: true)
]

== Código em Assembly

#[
  #set text(size: 10pt)
  #raw(read("src/tests/matrix_multiply.s"), lang: "asm", block: true)
]

== Pontos de Otimização

- Particionamento _in-place_ das matrizes, evitando a criação de novas matrizes para cada chamada recursiva.
- Sem manipulação de pilha no caso base.
- Reordenação das chamadas para reaproveitar endereços já em cache ($C_(11), C_(12), dots -> C_(11), C_(11), dots$).
