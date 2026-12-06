
.data
.align 2

pairs:
    .word 0xFFFFFFFF, 0xFFFFFFFF
    .word 0x80000000, 0x80000000
    .word 0x7FFFFFFF, 0x80000000
    .word 25521661, 25521661
    .word -25521661, 25521661

.text
.globl main

main:
    la    $s0, pairs
    li    $s1, 5

test_loop:
    lw    $s2, 0($s0)
    lw    $s3, 4($s0)

    # 1. Unsigned software
    move  $a0, $s2
    move  $a1, $s3
    jal   multu_sw

    move  $a0, $v1
    move  $a1, $v0
    jal   print_pair

    # 2. Unsigned hardware
    multu $s2, $s3
    mfhi  $a0
    mflo  $a1
    jal   print_pair

    # 3. Signed software
    move  $a0, $s2
    move  $a1, $s3
    jal   mult_sw

    move  $a0, $v1
    move  $a1, $v0
    jal   print_pair

    # 4. Signed hardware
    mult  $s2, $s3
    mfhi  $a0
    mflo  $a1
    jal   print_pair

    # Print blank line
    li    $a0, 10
    li    $v0, 11
    syscall

    # Next pair
    addiu $s0, $s0, 8
    addiu $s1, $s1, -1
    bne   $s1, $zero, test_loop

    li    $v0, 10
    syscall

# multu_sw: Unsigned 32 x 32 -> 64 bit
# Input:  $a0 = A, $a1 = B
# Output: $v0 = LO, $v1 = HI
# Uses:   $t0 - $t6
multu_sw:
    move  $t0, $a0
    li    $t1, 0
    move  $t2, $a1
    li    $t3, 32
    li    $v0, 0
    li    $v1, 0

mul_loop:
    andi  $t4, $t2, 1
    beq   $t4, $zero, skip_add

    # Add 64-bit multiplicand to product
    addu  $v0, $v0, $t0
    sltu  $t5, $v0, $t0
    addu  $v1, $v1, $t1
    addu  $v1, $v1, $t5

skip_add:
    # Shift multiplicand left
    srl   $t6, $t0, 31
    sll   $t1, $t1, 1
    or    $t1, $t1, $t6
    sll   $t0, $t0, 1

    # Shift multiplier right
    srl   $t2, $t2, 1

    # Update counter
    addiu $t3, $t3, -1
    bne   $t3, $zero, mul_loop

    jr    $ra

# mult_sw: Signed 32 x 32 -> 64 bit
# Input:  $a0 = A, $a1 = B
# Output: $v0 = LO, $v1 = HI
# Uses:   $t0 - $t7, $a0, $a1
mult_sw:
    # Save return address
    addiu $sp, $sp, -8
    sw    $ra, 4($sp)

    # Determine product sign
    xor   $t7, $a0, $a1
    srl   $t7, $t7, 31
    sw    $t7, 0($sp)

    # Absolute value of A
    bgez  $a0, abs_b
    subu  $a0, $zero, $a0

abs_b:
    # Absolute value of B
    bgez  $a1, multiply_abs
    subu  $a1, $zero, $a1

multiply_abs:
    jal   multu_sw

    # Restore sign
    lw    $t7, 0($sp)
    beq   $t7, $zero, signed_done

    # Negate 64-bit product
    nor   $v0, $v0, $zero
    nor   $v1, $v1, $zero
    addiu $v0, $v0, 1
    sltiu $t0, $v0, 1
    addu  $v1, $v1, $t0

signed_done:
    lw    $ra, 4($sp)
    addiu $sp, $sp, 8
    jr    $ra

# print_pair
# Input: $a0 = HI, $a1 = LO
# Uses:  $t9, $v0, $a0
print_pair:
    move  $t9, $a1

    li    $v0, 34
    syscall

    li    $a0, 32
    li    $v0, 11
    syscall

    move  $a0, $t9
    li    $v0, 34
    syscall

    li    $a0, 10
    li    $v0, 11
    syscall

    jr    $ra
