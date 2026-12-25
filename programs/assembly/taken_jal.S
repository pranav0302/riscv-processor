.section .text
.globl _start

_start:
    addi x1, x0, 10

    jal x5, target

    addi x2, x0, 99

target:
    addi x3, x0, 42