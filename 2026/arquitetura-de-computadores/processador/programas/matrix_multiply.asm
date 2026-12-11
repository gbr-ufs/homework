# matrix_multiply.asm -- multiplicação recursiva de matrizes quadradas (CLRS 4.1).
# Calcula C = A * B (4x4), armazena o resultado em .data (matriz_C) e imprime a matriz C.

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

.text

.globl main
.globl square_matrix_multiply_recursive

# Ponto de entrada do programa.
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
	la   s0, matriz_C
	la   t0, N
	lw   s1, 0(t0)       # N
	li   s2, 0           # i = 0
print_row:
	bge  s2, s1, print_done
	li   s3, 0           # j = 0
print_col:
	bge  s3, s1, print_nl
	lw   a0, 0(s0)
	li   a7, 1           # Imprime inteiro.
	ecall
	addi s0, s0, 4
	addi s3, s3, 1
	bge  s3, s1, print_nl
	li   a0, 32          # Espaço.
	li   a7, 11          # Imprime caractere.
	ecall
	j    print_col
print_nl:
	li   a0, 10          # Quebra de linha.
	li   a7, 11          # Imprime caractere.
	ecall
	addi s2, s2, 1
	j    print_row

print_done:
	li   a7, 10          # Encerra a execução.
	ecall

# Função recursiva para multiplicação de matrizes quadradas.
#
# Argumentos:
# - a0: Endereço base da matriz A.
# - a1: Endereço base da matriz B.
# - a2: Endereço base da matriz C.
# - a3: Dimensão da submatriz (N atual).
# - a4: Dimensão da matriz original (N global).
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

	# Dimensão da submatriz (n / 2) e deslocamentos em bytes.
	srli s3, a3, 1
	slli s5, s3, 2       # Passo horizontal: (n / 2) * 4.
	mul  s6, s5, a4      # Passo vertical:   (n / 2) * 4 * N.
	add  s4, s5, s6      # Passo diagonal.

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
