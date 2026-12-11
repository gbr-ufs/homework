#import "@preview/touying:0.6.1": *
#import themes.metropolis: *
#import "@preview/lovelace:0.3.0": *
#import "@preview/codly:1.3.0": *

#show: metropolis-theme.with(
  aspect-ratio: "16-9",
  footer: [UFS / DCOMP],
  config-info(
    title: [Arquitetura de Computadores],
    subtitle: [Programa Recursivo - Tradução de C para Assembly RISC-V],
    institution: [
      Universidade Federal de Sergipe (UFS) \
      Departamento de Computação (DCOMP) \
      Engenharia de Computação
    ],
    date: datetime.today().display("[day]/[month]/[year]"),
  ),
)

#show: codly-init.with()
#codly(
  zebra-fill: none,
  stroke: 0.5pt + luma(185),
  display-name: false,
  inset: (x: 0.45em, y: 0.22em),
)

#set text(lang: "pt", region: "BR")

// Paleta consistente com o tema Metropolis.
#let c-primary = rgb("#23373b")
#let c-accent = rgb("#eb811b")
#let c-bg = rgb("#f4f6f7")
#let c-border = luma(210)

// Helpers para reproduzir o estilo do clrscode4e (pacote LaTeX do CLRS).
#let proc(name) = smallcaps(name)
#let comment(body) = text(fill: luma(110), style: "italic")[\/\/ #body]

// Painel de código com rótulo discreto.
#let code-panel(title, accent: c-primary, size: 9pt, offset: 0, body) = {
  stack(
    spacing: 0.28em,
    box(
      fill: accent,
      inset: (x: 0.55em, y: 0.22em),
      radius: 2pt,
      text(fill: white, size: 9.5pt, weight: "bold")[#title],
    ),
    {
      codly-offset(offset: offset)
      set text(size: size)
      set par(leading: 0.45em)
      body
    },
  )
}

// Caixa de explicação "Por que ficou assim?".
#let why-box(title: "Por que ficou assim em Assembly?", size: 12.2pt, body) = {
  block(
    width: 100%,
    fill: c-bg,
    stroke: (left: 3pt + c-accent, rest: 0.5pt + c-border),
    inset: (x: 0.8em, y: 0.5em),
    radius: (right: 3pt),
    [
      #text(fill: c-primary, weight: "bold", size: size + 0.5pt)[#title]
      #v(-0.25em)
      #set text(size: size)
      #set list(tight: true, spacing: 0.38em, marker: text(fill: c-accent)[▸])
      #body
    ],
  )
}

#title-slide()

== O que o programa faz?

O programa escolhido calcula a multiplicação entre duas matrizes quadradas, subdividindo-as em oito submatrizes, e realizando a multiplicação entre elas de forma recursiva.

== Por que foi escolhido?

Lendo _Introduction to Algorithms_ para a matéria _Algoritmos e Estruturas de Dados I_, esse foi o primeiro algoritmo onde o pseudocódigo chamou bastante minha atenção, ao definir o passo de subdivisão das matrizes em uma única linha de código.

== Listagem (Seção 4.1)

Na seção 4.1 de Cormen et al. (2022), nos deparamos com a seguinte listagem:

#[
  #set text(size: 11.5pt)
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

== Da Linha 6 ao RV32IM: Estratégia de Tradução

Para traduzir o algoritmo para o processador, explicitamos o que a linha 6 abstrai:

#grid(
  columns: (1fr, 1fr),
  gutter: 1.1em,
  block(
    width: 100%,
    fill: c-bg,
    stroke: (top: 2.5pt + c-primary, rest: 0.5pt + c-border),
    inset: 0.75em,
    radius: (bottom: 3pt),
    [
      #text(weight: "bold", fill: c-primary, size: 13.5pt)[C]
      #set text(size: 12.2pt)
      - Em vez de alocar submatrizes novas, fazemos particionamento #box[*_in-place_*] com aritmética de ponteiros.
      - Passamos `n` (dimensão atual) e `n_global` (largura fixa da matriz original) para calcular saltos de linha.
    ],
  ),
  block(
    width: 100%,
    fill: c-bg,
    stroke: (top: 2.5pt + c-accent, rest: 0.5pt + c-border),
    inset: 0.75em,
    radius: (bottom: 3pt),
    [
      #text(weight: "bold", fill: c-primary, size: 13.5pt)[Assembly]
      #set text(size: 12.2pt)
      - Memória de dados (`dmem.v`) linear de *2048 words (8 KiB)* em `0x2000-0x3FFF`, endereçada por byte.
      - Processador RV32I de ciclo único (com inclusão da extensão M!).
    ],
  ),
)

== Tradução (1/8) - Dados e Layout na Memória

#grid(
  columns: (1fr, 1.05fr),
  gutter: 0.9em,
  align: top,
  stack(
    spacing: 0.55em,
    code-panel("C - matrix_multiply.c (linhas 3-21)", size: 7.2pt, offset: 2)[
      ```c
      // Dimensão da matriz quadrada (potência de 2).
      #define N 4

      int matriz_A[N][N] = {
        {1, 2, 3, 4},
        {5, 6, 7, 8},
        {9, 10, 11, 12},
        {13, 14, 15, 16}
      };

      int matriz_B[N][N] = {
        {17, 18, 19, 20},
        {21, 22, 23, 24},
        {25, 26, 27, 28},
        {29, 30, 31, 32}
      };

      // Matriz de resultado.
      int matriz_C[N][N] = {0};
      ```
    ],
    block(
      width: 100%,
      inset: (x: 0.4em, y: 0.35em),
      stroke: 0.5pt + c-border,
      radius: 3pt,
      fill: white,
      [
        #text(size: 9pt, weight: "bold", fill: c-primary)[Mapa da `dmem.v` (2048 words = 8 KiB, RARS Compact)]
        #v(-0.25em)
        #set text(size: 7.7pt)
        #table(
          columns: (0.78fr, 1.15fr, 1.15fr, 1.15fr, 1.02fr),
          align: center,
          inset: 3.5pt,
          stroke: 0.5pt + luma(170),
          fill: (x, y) => if x == 0 { rgb("#f8dede") } else if x == 1 { rgb("#e4eef0") } else if x == 2 { rgb("#ddeae0") } else if x == 3 { rgb("#fdf0e1") } else { rgb("#ece9f6") },
          [*`0x2000`* \ `N` (4 B)],
          [*`0x2004..2043`* \ `matriz_A`],
          [*`0x2044..2083`* \ `matriz_B`],
          [*`0x2084..20C3`* \ `matriz_C`],
          [*`0x3FFC` $arrow.b$* \ pilha (`sp`)],
        )
      ],
    ),
  ),
  code-panel("Assembly - matrix_multiply.asm (.data, linhas 4-28)", accent: c-accent, size: 7.2pt, offset: 3)[
    ```asm
    .data

    # Dimensão da matriz quadrada (potência de 2).
    N:
      .word 4

    # Matrizes.
    matriz_A:
      .word 1, 2, 3, 4
      .word 5, 6, 7, 8
      .word 9, 10, 11, 12
      .word 13, 14, 15, 16

    matriz_B:
      .word 17, 18, 19, 20
      .word 21, 22, 23, 24
      .word 25, 26, 27, 28
      .word 29, 30, 31, 32

    # Matriz de resultado.
    matriz_C:
      .word 0, 0, 0, 0
      .word 0, 0, 0, 0
      .word 0, 0, 0, 0
      .word 0, 0, 0, 0
    ```
  ],
)

#v(0.25em)
#why-box(size: 11.2pt)[
  - *Memória linear*: o hardware não possui matriz 2D. As 4 linhas são gravadas em sequência como `.word` (4 bytes cada).
  - *Layout no mapa do RARS*: `N` ocupa `0x2000` (4 bytes). Cada matriz $4 times 4$ ocupa 64 bytes (`A` em `0x2004`, `B` em `0x2044`, `C` em `0x2084`), e `sp` inicia em `0x3FFC`.
  - *Carregamento em simulação*: `dmem.v` é puramente sintetizável. `tb_riscv.v` carrega `matrix_multiply.dados.hex` a partir de `0x2000` e `main` lê `N` diretamente da memória.
]

== Tradução (2/8) - Ponto de Entrada (`main` e `ecall`)

#grid(
  columns: (0.95fr, 1.15fr),
  gutter: 0.9em,
  align: top,
  code-panel("C - matrix_multiply.c (linhas 64-79)", size: 7.4pt, offset: 63)[
    ```c
    int main() {
      square_matrix_multiply_recursive(&matriz_A[0][0], &matriz_B[0][0], &matriz_C[0][0], N, N);

      for (int i = 0; i < N; i++) {
        for (int j = 0; j < N; j++) {
          printf("%d", matriz_C[i][j]);

          if (j + 1 < N) {
            printf(" ");
          }
        }
        printf("\n");
      }

      return 0;
    }
    ```
  ],
  code-panel("Assembly - matrix_multiply.asm (linhas 36-47, 74-76)", accent: c-accent, size: 7.5pt, offset: 35)[
    #codly(skips: ((13, 26),))
    ```asm
    main:
      # No RARS (Compact, Text at Address 0), sp já inicia em 0x00003FFC.
      # Carrega argumentos usando os endereços em .data (0x00002000..0x00003FFF).
      la   a0, matriz_A
      la   a1, matriz_B
      la   a2, matriz_C
      la   t0, N
      lw   a3, 0(t0)       # N atual da submatriz. Dividido por 2 a cada recursão.
      mv   a4, a3          # N global.
      jal  ra, square_matrix_multiply_recursive

      # Imprime a matriz C (4x4) usando ecall 1 (int) e ecall 11 (char).
    print_done:
      li   a7, 10          # Encerra a execução.
      ecall
    ```
  ],
)

#v(0.25em)
#why-box(size: 11.3pt)[
  - *Pilha no reset (`sp = 0x3FFC`)*: no mapa _Compact, Text at Address 0_ do RARS, `regfile.v` inicializa `sp` em `0x3FFC` e `gp` em `0x1800` no reset síncrono.
  - *Endereçamento simbólico (`la`)*: o montador expande `la` para `auipc` + `addi`, resolvendo os endereços de `matriz_A`, `matriz_B`, `matriz_C` e `N` em `.data`.
  - *Convenção RISC-V (`a0`-`a4` + `jal`)*: pela psABI (RISC-V INTERNATIONAL, 2024), os argumentos vão em `a0`-`a4` e `jal` salva o retorno em `ra`.
  - *Saída e término via `ecall`*: `tb_riscv.v` emula o SO do RARS, atendendo `a7 = 1/11` para imprimir `matriz_C` e encerrando a simulação com `a7 = 10`.
]

== Tradução (3/8) - Caso Base (`n == 1`)

#grid(
  columns: (0.95fr, 1.15fr),
  gutter: 0.9em,
  align: top,
  code-panel("C - matrix_multiply.c (linhas 33-38)", size: 8.2pt, offset: 32)[
    ```c
    void square_matrix_multiply_recursive(int *A, int *B, int *C, int n, int n_global) {
      if (n == 1) {
        C[0] += A[0] * B[0];

        return;
      }
    ```
  ],
  code-panel("Assembly - matrix_multiply.asm (linhas 86-99)", accent: c-accent, size: 7.7pt, offset: 85)[
    ```asm
    square_matrix_multiply_recursive:
      # Caso recursivo.
      li   t0, 1
      bne  a3, t0, recursive

      # Caso base:
      # A, B e C são matrizes 1 x 1: C[0][0] += A[0][0] * B[0][0].
      lw   t0, 0(a0)       # t0 = A[0][0]
      lw   t1, 0(a1)       # t1 = B[0][0]
      lw   t3, 0(a2)       # t3 = C[0][0]
      mul  t2, t0, t1      # t2 = A[0][0] * B[0][0]
      add  t3, t3, t2      # t3 = C[0][0] + A[0][0] * B[0][0]
      sw   t3, 0(a2)       # C[0][0] = C[0][0] + A[0][0] * B[0][0]
      ret
    ```
  ],
)

#v(0.25em)
#why-box(size: 11.4pt)[
  - *Teste invertido (`bne a3, t0, recursive`)*: desvia para o caso recursivo quando `n != 1`, deixando o caso base em linha reta.
  - *Arquitetura _load-store_*: as unidades funcionais só operam sobre registradores, logo é preciso trazer `A`, `B` e `C` com `lw`, calcular `mul` (unidade `muldiv.v` da extensão *M*) e `add` (`alu.v`), e gravar com `sw`.
  - *Sem manipulação de pilha*: só altera temporários `t0`-`t3` e não faz chamadas filhas, preservando `ra` e `s0`-`s6` e evitando o custo de _stack frame_ nas 64 folhas da recursão.
]

== Tradução (4/8) - Prólogo da Recursão (Pilha e Registradores)

#grid(
  columns: (0.98fr, 1.12fr),
  gutter: 0.9em,
  align: top,
  stack(
    spacing: 0.5em,
    code-panel("C - Escopo implícito da função", size: 8.8pt)[
      ```c
      // Ao entrar no caso recursivo,
      // A, B, C, metade, passo_* e o
      // endereço de retorno precisam
      // sobreviver às 8 chamadas filhas.
      // Em C, o compilador cria o stack
      // frame automaticamente.
      ```
    ],
    block(
      width: 100%,
      inset: (x: 0.5em, y: 0.35em),
      stroke: 0.5pt + c-border,
      radius: 3pt,
      fill: white,
      [
        #text(size: 9pt, weight: "bold", fill: c-primary)[_Stack Frame_ alocado (32 bytes = 8 words)]
        #v(-0.25em)
        #set text(size: 8.4pt)
        #table(
          columns: (auto, 1fr, auto, 1fr),
          inset: 3pt,
          stroke: 0.5pt + luma(180),
          [`28(sp)`], [`ra` (retorno)], [`12(sp)`], [`s3` (`metade`)],
          [`24(sp)`], [`s0` (base `A`)], [`8(sp)`], [`s4` (`passo_diag`)],
          [`20(sp)`], [`s1` (base `B`)], [`4(sp)`], [`s5` (`passo_dir`)],
          [`16(sp)`], [`s2` (base `C`)], [`0(sp)`], [`s6` (`passo_baixo`)],
        )
      ],
    ),
  ),
  code-panel("Assembly - matrix_multiply.asm (linhas 101-115)", accent: c-accent, size: 7.4pt, offset: 100)[
    ```asm
    recursive:
      # Alocando espaço na pilha (cresce para baixo).
      addi sp, sp, -32
      sw   ra, 28(sp)      # Retorno.
      sw   s0, 24(sp)      # Endereço base da matriz A.
      sw   s1, 20(sp)      # Endereço base da matriz B.
      sw   s2, 16(sp)      # Endereço base da matriz C.
      sw   s3, 12(sp)      # Dimensão da submatriz (N atual).
      sw   s4, 8(sp)       # Passo diagonal para blocos inferiores direitos.
      sw   s5, 4(sp)       # Passo horizontal para blocos da direita.
      sw   s6, 0(sp)       # Passo vertical para blocos de baixo.

      mv   s0, a0
      mv   s1, a1
      mv   s2, a2
    ```
  ],
)

#v(0.2em)
#why-box(size: 11.4pt)[
  - *Pilha decrescente (`addi sp, sp, -32`)*: no RISC-V a pilha cresce para endereços menores. 8 registradores de 4 bytes exigem 32 bytes.
  - *Por que salvar `ra`?* Os 8 `jal` subsequentes sobrescrevem `ra`. Guardá-lo na pilha garante o retorno correto ao chamador.
  - *Por que mover `a0`-`a2` para `s0`-`s2`?* `a0`-`a3` são _caller-saved_ (reutilizados nas chamadas filhas). `s0`-`s6` são _callee-saved_ e mantêm nossos ponteiros intactos.
  - *Por que `a4` (`n_global`) não é salvo?* É somente leitura e nunca muda em toda a recursão.
]

== Tradução (5/8) - Particionamento _In-Place_ (Cálculo dos Passos)

#grid(
  columns: (1.02fr, 1.08fr),
  gutter: 0.9em,
  align: top,
  stack(
    spacing: 0.5em,
    code-panel("C - matrix_multiply.c (linhas 40-44)", size: 8.2pt, offset: 39)[
      ```c
      int metade = n / 2;

      int passo_direita = metade;
      int passo_baixo = metade * n_global;
      int passo_diagonal = passo_direita + passo_baixo;
      ```
    ],
    block(
      width: 100%,
      inset: (x: 0.5em, y: 0.35em),
      stroke: 0.5pt + c-border,
      radius: 3pt,
      fill: white,
      [
        #text(size: 9pt, weight: "bold", fill: c-primary)[Deslocamento em bytes para cada quadrante]
        #v(-0.25em)
        #set text(size: 8.8pt)
        #table(
          columns: (1fr, 1fr),
          align: center,
          inset: 4pt,
          stroke: 0.5pt + luma(170),
          fill: (x, y) => if x == 0 and y == 0 { rgb("#e4eef0") } else { rgb("#f9fafa") },
          [$M_(11)$: `base + 0`], [$M_(12)$: `base + s5` (direita)],
          [$M_(21)$: `base + s6` (baixo)], [$M_(22)$: `base + s4` (diagonal)],
        )
      ],
    ),
  ),
  code-panel("Assembly - matrix_multiply.asm (linhas 117-121)", accent: c-accent, size: 8.2pt, offset: 116)[
    ```asm
    # Dimensão da submatriz (n / 2) e deslocamentos em bytes.
    srli s3, a3, 1
    slli s5, s3, 2       # Passo horizontal: (n / 2) * 4.
    mul  s6, s5, a4      # Passo vertical:   (n / 2) * 4 * N.
    add  s4, s5, s6      # Passo diagonal.
    ```
  ],
)

#v(0.25em)
#why-box(size: 11.4pt)[
  - *`srli s3, a3, 1` no lugar de `/ 2`*: como $n$ é potência de 2, deslocar 1 bit à direita divide por 2 em 1 ciclo.
  - *`slli s5, s3, 2` (conversão para bytes)*: C escala ponteiros por `sizeof(int)` automaticamente. Em Assembly, a memória é endereçada por byte, exigindo multiplicar por 4 (`<< 2`).
  - *`mul s6, s5, a4`*: descer `metade` linhas pula `metade * n_global` elementos. Como `s5` já vale `metade * 4`, multiplicar por `a4` (`n_global`) já gera o passo vertical em bytes.
  - *`add s4, s5, s6`*: pré-calcula `passo_diagonal` uma única vez, evitando somas repetidas nas chamadas.
]

== Tradução (6/8) - Chamadas Recursivas: $C_(11)$ e $C_(12)$

#grid(
  columns: (1.15fr, 0.9fr),
  gutter: 0.85em,
  align: top,
  stack(
    spacing: 0.4em,
    code-panel("C - matrix_multiply.c (linhas 46-53)", size: 7.3pt, offset: 45)[
      ```c
      // C11 += A11 * B11
      square_matrix_multiply_recursive(A, B, C, metade, n_global);
      // C11 += A12 * B21
      square_matrix_multiply_recursive(A + passo_direita, B + passo_baixo, C, metade, n_global);
      // C12 += A11 * B12
      square_matrix_multiply_recursive(A, B + passo_direita, C + passo_direita, metade, n_global);
      // C12 += A12 * B22
      square_matrix_multiply_recursive(A + passo_direita, B + passo_diagonal, C + passo_direita, metade, n_global);
      ```
    ],
    why-box(size: 10.6pt)[
      - *Exclusão na 1ª chamada*: `a0`, `a1` e `a2` já contêm os ponteiros de $A_(11), B_(11), C_(11)$ recebidos na entrada, daí só precisamos atualizar `a3` com `s3` (`metade`).
      - *Submatrizes via soma de ponteiros*: em vez de copiar dados (linha 6 do CLRS), cada submatriz vira uma única `add` sobre `s0`, `s1` ou `s2` (`+s5`, `+s6` ou `+s4`).
      - *Reordenação em relação ao CLRS*: calculamos as duas parcelas de $C_(11)$ seguidas (e depois as de $C_(12)$), melhorando a localidade de cache sobre a matriz de saída.
    ],
  ),
  code-panel("Assembly - matrix_multiply.asm (linhas 123-146)", accent: c-accent, size: 8.2pt, offset: 122)[
    ```asm
    # C11 += A11 * B11
    mv   a3, s3
    jal  ra, square_matrix_multiply_recursive

    # C11 += A12 * B21
    add  a0, s0, s5
    add  a1, s1, s6
    mv   a2, s2
    mv   a3, s3
    jal  ra, square_matrix_multiply_recursive

    # C12 += A11 * B12
    mv   a0, s0
    add  a1, s1, s5
    add  a2, s2, s5
    mv   a3, s3
    jal  ra, square_matrix_multiply_recursive

    # C12 += A12 * B22
    add  a0, s0, s5
    add  a1, s1, s4
    add  a2, s2, s5
    mv   a3, s3
    jal  ra, square_matrix_multiply_recursive
    ```
  ],
)

== Tradução (7/8) - Chamadas Recursivas: $C_(21)$ e $C_(22)$

#grid(
  columns: (1.15fr, 0.9fr),
  gutter: 0.85em,
  align: top,
  stack(
    spacing: 0.4em,
    code-panel("C - matrix_multiply.c (linhas 54-61)", size: 7.3pt, offset: 53)[
      ```c
      // C21 += A21 * B11
      square_matrix_multiply_recursive(A + passo_baixo, B, C + passo_baixo, metade, n_global);
      // C21 += A22 * B21
      square_matrix_multiply_recursive(A + passo_diagonal, B + passo_baixo, C + passo_baixo, metade, n_global);
      // C22 += A21 * B12
      square_matrix_multiply_recursive(A + passo_baixo, B + passo_direita, C + passo_diagonal, metade, n_global);
      // C22 += A22 * B22
      square_matrix_multiply_recursive(A + passo_diagonal, B + passo_diagonal, C + passo_diagonal, metade, n_global);
      ```
    ],
    why-box(size: 10.6pt)[
      - *Por que recarregar `a0`-`a3` a cada `jal`?* A chamada anterior modifica livremente `a0`-`a3`. Por isso reconstruímos os argumentos a partir de `s0`-`s6`.
      - *Por que `a4` nunca é recarregado?* Nenhuma instrução da função escreve em `a4`, mantendo `n_global` sempre pronto.
      - *Simetria completa*: qualquer quadrante de `A`, `B` ou `C` segue a mesma regra: `sX` (11), `sX + s5` (12), `sX + s6` (21) e `sX + s4` (22).
    ],
  ),
  code-panel("Assembly - matrix_multiply.asm (linhas 148-174)", accent: c-accent, size: 8pt, offset: 147)[
    ```asm
    # C21 += A21 * B11
    add  a0, s0, s6
    mv   a1, s1
    add  a2, s2, s6
    mv   a3, s3
    jal  ra, square_matrix_multiply_recursive

    # C21 += A22 * B21
    add  a0, s0, s4
    add  a1, s1, s6
    add  a2, s2, s6
    mv   a3, s3
    jal  ra, square_matrix_multiply_recursive

    # C22 += A21 * B12
    add  a0, s0, s6
    add  a1, s1, s5
    add  a2, s2, s4
    mv   a3, s3
    jal  ra, square_matrix_multiply_recursive

    # C22 += A22 * B22
    add  a0, s0, s4
    add  a1, s1, s4
    add  a2, s2, s4
    mv   a3, s3
    jal  ra, square_matrix_multiply_recursive
    ```
  ],
)

== Tradução (8/8) - Conclusão e Retorno da Função

#grid(
  columns: (0.95fr, 1.15fr),
  gutter: 0.9em,
  align: top,
  stack(
    spacing: 0.55em,
    code-panel("C - Fim da função", size: 9pt)[
      ```c
        // ... após a 8ª chamada recursiva
      }
      // Em C, o fechamento do bloco '}'
      // gera automaticamente a conclusão:
      // restaura o contexto do chamador,
      // libera o stack frame e retorna.
      ```
    ],
    block(
      width: 100%,
      inset: (x: 0.55em, y: 0.45em),
      stroke: 0.5pt + c-border,
      radius: 3pt,
      fill: white,
      [
        #text(size: 9.5pt, weight: "bold", fill: c-primary)[Simetria Introdução $arrow.l.r$ Conclusão]
        #set text(size: 9.2pt)
        - Introdução: `sp -= 32`, depois 8 $times$ `sw`.
        - Conclusão: 8 $times$ `lw`, depois `sp += 32` e `ret`.
        - Ao retornar à `main`, `sp` volta exatamente a `0x3FFC`.
      ],
    ),
  ),
  code-panel("Assembly - matrix_multiply.asm (linhas 176-186)", accent: c-accent, size: 8.2pt, offset: 175)[
    ```asm
    # Desalocando espaço na pilha e restaurando registradores salvos.
    lw   ra, 28(sp)
    lw   s0, 24(sp)
    lw   s1, 20(sp)
    lw   s2, 16(sp)
    lw   s3, 12(sp)
    lw   s4, 8(sp)
    lw   s5, 4(sp)
    lw   s6, 0(sp)
    addi sp, sp, 32
    ret
    ```
  ],
)

#v(0.25em)
#why-box(size: 11.4pt)[
  - *Registradores `s0`-`s6`*: restaurá-los garante que a chamada pai encontre seus ponteiros e passos intactos para continuar.
  - *Ordem antes de `addi sp, sp, 32`*: lemos da pilha enquanto o _frame_ ainda está reservado. Só então devolvemos os 32 bytes a `sp`.
  - *`ret` (`jalr zero, ra, 0`)*: com `ra` restaurado, `jalr` devolve o controle exatamente à instrução seguinte ao `jal` da chamada pai.
]

== Pontos de Otimização

- *Particionamento _in-place_*: substituição da cópia de matrizes (linha 6 do CLRS) por aritmética de ponteiros (`s4`, `s5`, `s6`), economizando tempo e memória.
- *Caso base sem pilha (_leaf function_)*: elimina o _overhead_ de introdução e conclusão nas 64 chamadas folha, economizando acessos à `dmem.v`.
- *Operações em potências de 2 com _shifts_*: `srli` (`n / 2`) e `slli` (`* 4` bytes) dispensam divisão e multiplicação extra.
- *Reordenação das chamadas e exclusão de cópias*: agrupa acessos consecutivos ao mesmo quadrante de $C$ ($C_(11), C_(11), C_(12), C_(12), dots$) e aproveita `a0`-`a2` já carregados na 1ª chamada recursiva.

== Referências

#block(width: 100%)[
  #let ref-title(body) = text(weight: "bold", fill: c-primary, body)
  #let ref-url(url) = box(text(hyphenate: false, fill: c-primary, link(url)))
  #set text(size: 12.2pt)
  #set par(leading: 0.55em, spacing: 0.72em, justify: false)

  CORMEN, Thomas H.; LEISERSON, Charles E.; RIVEST, Ronald L.; STEIN, Clifford. #ref-title[Introduction to Algorithms]. 4. ed. Cambridge, MA: The MIT Press, 2022. (Seção 4.1: _Multiplying square matrices_).

  HARRIS, Sarah L.; HARRIS, David. #ref-title[Digital Design and Computer Architecture]: RISC-V Edition. Cambridge, MA: Morgan Kaufmann, 2022.

  RISC-V INTERNATIONAL. #ref-title[RISC-V ABIs Specification] (psABI: _Integer Calling Convention_). 2024. Disponível em: #ref-url("https://github.com/riscv-non-isa/riscv-elf-psabi-doc").

  SANDERSON, Pete; VOLLMAR, Kenneth; PERKINS, Benjamin. #ref-title[RARS - RISC-V Assembler and Runtime Simulator]. Versão 1.6. Disponível em: #ref-url("https://github.com/TheThirdOne/rars").

  WATERMAN, Andrew; ASANOVIĆ, Krste (ed.). #ref-title[The RISC-V Instruction Set Manual, Volume I]: Unprivileged Architecture. Versão 20240411. RISC-V International, 2024. Disponível em: #ref-url("https://github.com/riscv/riscv-isa-manual").

  WILLIAMS, Stephen. #ref-title[Icarus Verilog]: compilador e simulador Verilog/SystemVerilog. Disponível em: #ref-url("https://github.com/steveicarus/iverilog").
]
