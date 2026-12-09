# Processador RISC-V (Ciclo Único)

Implementação em SystemVerilog de um microprocessador de ciclo único baseado na Seção 7.6.1 do livro *Digital Design and Computer Architecture: RISC-V Edition*, expandido para suportar o conjunto completo **RV32IM**.

## Arquitetura

Seguindo a nomenclatura padrão do RISC-V, este processador implementa a arquitetura **RV32IM**:

- **RV**: RISC-V.
- **32**: Registradores e barramentos de 32 bits.
- **I**: Conjunto base de instruções inteiras (RV32I).
- **M**: Extensão padrão de multiplicação e divisão de inteiros (RV32M).

## Execução

Para compilar e executar a simulação do *testbench*:

```bash
make
```

Para remover o binário gerado pela simulação:

```bash
make clean
```
