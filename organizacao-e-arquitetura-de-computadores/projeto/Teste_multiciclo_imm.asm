.data
vet: .word 15 63

.text
    auipc a0, 2
    auipc a1, 2
    lui   s0, 2
    lw    s1, 0(s0)
    lw    s2, 4(s0)
    add   s3, s1, s2
    sw    s3, 8(s0)
    lw    a0, 8(s0)
    addi  s4, zero, 0x7F0
    addi  s5, zero, 0x0FF
    and   s6, s5, s4
    or    s7, s5, s4
    xor   s8, s5, s4
    addi  t0, x0, -1
    addi  t1, x0, 1
    slt   s0, t0, t1
    slt   s1, t1, t0
    sub   s2, t0, t1
    sub   s3, t1, t0
    jal   ra, testasub
    jal   x0, next
testasub:
    sub   t3, t0, t1
    jalr  x0, ra, 0
next:
    addi  t0, zero, -2
beqsim:
    addi  t0, t0, 2
    beq   t0, zero, beqsim
bnesim:
    addi  t0, t0, -1
    bne   t0, zero, bnesim

    # Instrucoes do Grupo Imm atribuídas ao grupo.
    ori   a0, zero, 0xFF
    andi  a1, a0, 0xF0
    xori  a2, a0, -1
    ori   a3, a1, 0x7FF

fim:
    jal   x0, fim
