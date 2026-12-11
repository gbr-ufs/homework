#include <stdio.h>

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

/**
* Função recursiva para multiplicação de matrizes quadradas.
*
* Argumentos:
* - A: Ponteiro para a primeira matriz.
* - B: Ponteiro para a segunda matriz.
* - C: Ponteiro para a matriz de resultado.
* - n: Dimensão da matriz (N atual).
* - n_global: Dimensão da matriz original (N global).
*/
void square_matrix_multiply_recursive(int *A, int *B, int *C, int n, int n_global) {
        if (n == 1) {
                C[0] += A[0] * B[0];

                return;
        }

        int metade = n / 2;

        int passo_direita = metade;
        int passo_baixo = metade * n_global;
        int passo_diagonal = passo_direita + passo_baixo;

        // C11 += A11 * B11
        square_matrix_multiply_recursive(A, B, C, metade, n_global);
        // C11 += A12 * B21
        square_matrix_multiply_recursive(A + passo_direita, B + passo_baixo, C, metade, n_global);
        // C12 += A11 * B12
        square_matrix_multiply_recursive(A, B + passo_direita, C + passo_direita, metade, n_global);
        // C12 += A12 * B22
        square_matrix_multiply_recursive(A + passo_direita, B + passo_diagonal, C + passo_direita, metade, n_global);
        // C21 += A21 * B11
        square_matrix_multiply_recursive(A + passo_baixo, B, C + passo_baixo, metade, n_global);
        // C21 += A22 * B21
        square_matrix_multiply_recursive(A + passo_diagonal, B + passo_baixo, C + passo_baixo, metade, n_global);
        // C22 += A21 * B12
        square_matrix_multiply_recursive(A + passo_baixo, B + passo_direita, C + passo_diagonal, metade, n_global);
        // C22 += A22 * B22
        square_matrix_multiply_recursive(A + passo_diagonal, B + passo_diagonal, C + passo_diagonal, metade, n_global);
}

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
