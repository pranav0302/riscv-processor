.section .text
.globl _start

_start:
    addi x1, x0, 16

    jalr x5, 0(x1)

    addi x2, x0, 99
    addi x2, x0, 88

target:
    addi x3, x0, 42