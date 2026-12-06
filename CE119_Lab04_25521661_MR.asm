# CE119 - LAB 04
# PHAN MO RONG: CHIA CO DAU VA DOI SO CO DAU
# MSSV: 25521661
.data
.align 2

# Test cases for signed division
pairs:
    .word 7, 2
    .word -7, 2
    .word 7, -2
    .word -7, -2
    .word 0x80000000, -1

# Test cases for itoa
values:
    .word 0
    .word 7
    .word -7
    .word 25521661
    .word -25521661
    .word 2147483647
    .word 0x80000000

buffer:  .space 12

header1: .asciiz "SIGNED DIVISION\n"
header2: .asciiz "\nTOA TEST\n"

sw_msg:  .asciiz "SW: "
hw_msg:  .asciiz "HW: "
sep:     .asciiz " / "
newline: .asciiz "\n"

.text
.globl main

main:

    la    $a0, header1
    li    $v0, 4
    syscall

    la    $s0, pairs
    li    $s1, 5

signed_test_loop:

    # Load operands
    lw    $s2, 0($s0)
    lw    $s3, 4($s0)

    # Print SW label
    la    $a0, sw_msg
    li    $v0, 4
    syscall

    # Software signed division
    move  $a0, $s2
    move  $a1, $s3
    jal   div_sw

    # Print software result
    move  $a0, $v0
    move  $a1, $v1
    jal   print_signed_pair

    # Print HW label
    la    $a0, hw_msg
    li    $v0, 4
    syscall

    # Hardware signed division
    div   $s2, $s3
    mflo  $a0
    mfhi  $a1

    jal   print_signed_pair

    # Blank line
    la    $a0, newline
    li    $v0, 4
    syscall

    # Move to next test case
    addiu $s0, $s0, 8
    addiu $s1, $s1, -1

    bne   $s1, $zero, signed_test_loop
    # TEST ITOA

    la    $a0, header2
    li    $v0, 4
    syscall

    la    $s0, values
    li    $s1, 7

itoa_test_loop:

    # Load test value
    lw    $s2, 0($s0)

    # Call itoa
    move  $a0, $s2
    la    $a1, buffer
    jal   itoa

    # Print converted string
    la    $a0, buffer
    li    $v0, 4
    syscall

    # Print separator
    la    $a0, sep
    li    $v0, 4
    syscall

    # Print original signed integer
    move  $a0, $s2
    li    $v0, 1
    syscall

    # Print newline
    la    $a0, newline
    li    $v0, 4
    syscall

    # Next test value
    addiu $s0, $s0, 4
    addiu $s1, $s1, -1

    bne   $s1, $zero, itoa_test_loop

    # Exit program
    li    $v0, 10
    syscall
# div_sw: Signed software division
#
# Input:
#   $a0 = Signed dividend
#   $a1 = Signed divisor
#
# Output:
#   $v0 = Signed quotient
#   $v1 = Signed remainder
# Calls divu_sw
# Stack frame: 16 bytes


div_sw:

    # Check division by zero
    beq   $a1, $zero, ds_zero

    # Save registers
    addiu $sp, $sp, -16
    sw    $ra, 12($sp)
    sw    $s0, 8($sp)
    sw    $s1, 4($sp)

    # Save original operands
    move  $s0, $a0
    move  $s1, $a1

    # Absolute value of dividend
    bgez  $a0, ds_abs_b
    subu  $a0, $zero, $a0

ds_abs_b:

    # Absolute value of divisor
    bgez  $a1, ds_unsigned
    subu  $a1, $zero, $a1

ds_unsigned:

    # Unsigned division
    jal   divu_sw

    # Determine quotient sign
    xor   $t0, $s0, $s1

    bgez  $t0, ds_remainder

    # Negate quotient
    subu  $v0, $zero, $v0

ds_remainder:

    # Remainder follows dividend sign
    bgez  $s0, ds_done

    subu  $v1, $zero, $v1

ds_done:

    # Restore registers
    lw    $s1, 4($sp)
    lw    $s0, 8($sp)
    lw    $ra, 12($sp)
    addiu $sp, $sp, 16

    jr    $ra

ds_zero:

    # Division by zero
    li    $v0, -1
    move  $v1, $a0

    jr    $ra
# divu_sw: Unsigned software division
#
# Input:
#   $a0 = Unsigned dividend
#   $a1 = Unsigned divisor
#
# Output:
#   $v0 = Quotient
#   $v1 = Remainder
#
# Algorithm: 33 iterations
#
# $t1:$t0 = 64-bit divisor
# $t3:$t2 = 64-bit remainder
# $t4     = Iteration counter

divu_sw:

    # Check division by zero
    beq   $a1, $zero, du_zero

    # Initialize divisor D = B << 32
    move  $t1, $a1
    move  $t0, $zero

    # Initialize remainder R = A
    move  $t3, $zero
    move  $t2, $a0

    # Initialize quotient
    move  $v0, $zero

    # 33 iterations
    li    $t4, 33

du_loop:

    # Shift quotient left
    sll   $v0, $v0, 1

    # Compare high words
    sltu  $t5, $t3, $t1
    bne   $t5, $zero, du_shift

    sltu  $t5, $t1, $t3
    bne   $t5, $zero, du_sub

    # Compare low words
    sltu  $t5, $t2, $t0
    bne   $t5, $zero, du_shift

du_sub:

    # Calculate borrow
    sltu  $t6, $t2, $t0

    # Subtract low word
    subu  $t2, $t2, $t0

    # Subtract high word
    subu  $t3, $t3, $t1
    subu  $t3, $t3, $t6

    # Set quotient bit 0
    ori   $v0, $v0, 1

du_shift:

    # Shift 64-bit divisor right
    sll   $t7, $t1, 31
    srl   $t0, $t0, 1
    or    $t0, $t0, $t7
    srl   $t1, $t1, 1

    # Decrease counter
    addiu $t4, $t4, -1

    bne   $t4, $zero, du_loop

    # Return remainder
    move  $v1, $t2

    jr    $ra

du_zero:

    # Division by zero
    li    $v0, 0xFFFFFFFF
    move  $v1, $a0

    jr    $ra

# itoa: Signed integer to ASCII string
#
# Input:
#   $a0 = Signed integer
#   $a1 = Buffer address (at least 12 bytes)
#
# Output:
#   $v0 = String length
#
# Calls utoa
# Stack frame: 8 bytes

itoa:

    # Save registers
    addiu $sp, $sp, -8
    sw    $ra, 4($sp)
    sw    $s0, 0($sp)

    # Sign length = 0
    move  $s0, $zero

    # Check sign
    bgez  $a0, it_positive

    # Store minus character
    li    $t0, 45
    sb    $t0, 0($a1)

    # Advance buffer pointer
    addiu $a1, $a1, 1

    # Get unsigned absolute magnitude
    subu  $a0, $zero, $a0

    # Sign length = 1
    li    $s0, 1

it_positive:

    # Convert magnitude
    jal   utoa

    # Add sign length
    addu  $v0, $v0, $s0

    # Restore registers
    lw    $s0, 0($sp)
    lw    $ra, 4($sp)
    addiu $sp, $sp, 8

    jr    $ra
# utoa: Unsigned integer to ASCII string
#
# Input:
#   $a0 = Unsigned integer
#   $a1 = Buffer address (at least 11 bytes)
#
# Output:
#   $v0 = Number of digits
#
# Calls divu_sw and rev_range
# Stack frame: 16 bytes

utoa:

    # Save registers
    addiu $sp, $sp, -16
    sw    $ra, 12($sp)
    sw    $s0, 8($sp)
    sw    $s1, 4($sp)
    sw    $s2, 0($sp)

    # Initialize
    move  $s0, $a0
    move  $s1, $a1
    move  $s2, $zero

ut_loop:

    # Divide current value by 10
    move  $a0, $s0
    li    $a1, 10
    jal   divu_sw

    # Convert remainder to ASCII
    addiu $t0, $v1, 48

    # Calculate buffer address
    addu  $t1, $s1, $s2

    # Store character
    sb    $t0, 0($t1)

    # Increase digit count
    addiu $s2, $s2, 1

    # Continue with quotient
    move  $s0, $v0

    bne   $s0, $zero, ut_loop

    # Null terminator
    addu  $t1, $s1, $s2
    sb    $zero, 0($t1)

    # Reverse digit range
    move  $a0, $s1
    move  $a1, $zero
    addiu $a2, $s2, -1

    jal   rev_range

    # Return number of digits
    move  $v0, $s2

    # Restore registers
    lw    $s2, 0($sp)
    lw    $s1, 4($sp)
    lw    $s0, 8($sp)
    lw    $ra, 12($sp)
    addiu $sp, $sp, 16

    jr    $ra


# rev_range: Reverse a range of characters
#
# Input:
#   $a0 = Buffer address
#   $a1 = Left index
#   $a2 = Right index (inclusive)

rev_range:

rv_loop:

    # Stop if left >= right
    slt   $t0, $a1, $a2
    beq   $t0, $zero, rv_done

    # Calculate character addresses
    addu  $t1, $a0, $a1
    addu  $t2, $a0, $a2

    # Load characters
    lbu   $t3, 0($t1)
    lbu   $t4, 0($t2)

    # Swap characters
    sb    $t4, 0($t1)
    sb    $t3, 0($t2)

    # Move indices inward
    addiu $a1, $a1, 1
    addiu $a2, $a2, -1

    j     rv_loop

rv_done:

    jr    $ra
# print_signed_pair: Print quotient and remainder
#
# Input:
#   $a0 = Signed quotient
#   $a1 = Signed remainder

print_signed_pair:

    # Save remainder
    move  $t9, $a1

    # Print signed quotient
    li    $v0, 1
    syscall

    # Print colon
    li    $a0, 58
    li    $v0, 11
    syscall

    # Print signed remainder
    move  $a0, $t9
    li    $v0, 1
    syscall

    # Print newline
    li    $a0, 10
    li    $v0, 11
    syscall

    jr    $ra
