.section .text
.globl _start

_start:
    addi x1, x0, 5
    addi x2, x0, 6

    bne x1, x2, target

    addi x3, x0, 99

target:
    addi x4, x0, 42