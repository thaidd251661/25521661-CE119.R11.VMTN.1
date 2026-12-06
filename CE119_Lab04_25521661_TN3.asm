# CE119 - LAB 04 - TN3
# UNSIGNED DIVISION AND INTEGER TO ASCII
# Ho ten: Do Duy Thai
# MSSV: 25521661
# d = 1, N = 25521661

.data
.align 2

# Step 3.2: Division test cases
pairs:
    .word 100, 7
    .word 0xFFFFFFFF, 10
    .word 7, 10
    .word 25521661, 10
    .word 12345, 0

# Step 3.3: utoa test cases
values:
    .word 0
    .word 7
    .word 10
    .word 0xFFFFFFFF
    .word 25521661
    .word 1000000001

# Question 3.3:
magic_values:
    .word 0xFFFFFFFF
    .word 25521661
    .word 9

buffer: .space 11

header1: .asciiz "STEP 3.2: UNSIGNED DIVISION \n"
header2: .asciiz "\nSTEP 3.3: UTOA\n"
header3: .asciiz "\nQUESTION 3.3:\n"

sw_msg:    .asciiz "SW: "
hw_msg:    .asciiz "HW: "
separator: .asciiz " / "
newline:   .asciiz "\n"

.text
.globl main

main:
    # STEP 3.2: TEST UNSIGNED DIVISION

    la    $a0, header1
    li    $v0, 4
    syscall

    la    $s0, pairs
    li    $s1, 5

division_test_loop:

    # Load dividend and divisor
    lw    $s2, 0($s0)
    lw    $s3, 4($s0)

    # Print software label
    la    $a0, sw_msg
    li    $v0, 4
    syscall

    # Software division
    move  $a0, $s2
    move  $a1, $s3
    jal   divu_sw

    # Print software quotient and remainder
    move  $a0, $v0
    move  $a1, $v1
    jal   print_pair

    # Print hardware label
    la    $a0, hw_msg
    li    $v0, 4
    syscall

    # Hardware division
    # Division by zero is intentionally tested
    divu  $s2, $s3
    mflo  $a0
    mfhi  $a1
    jal   print_pair

    # Print blank line
    la    $a0, newline
    li    $v0, 4
    syscall

    # Move to next pair
    addiu $s0, $s0, 8
    addiu $s1, $s1, -1

    bne   $s1, $zero, division_test_loop

    # STEP 3.3: TEST UTOA

    la    $a0, header2
    li    $v0, 4
    syscall

    la    $s0, values
    li    $s1, 6

utoa_test_loop:

    # Load unsigned integer
    lw    $s2, 0($s0)

    # Convert integer to ASCII
    move  $a0, $s2
    la    $a1, buffer
    jal   utoa

    # Print converted string
    la    $a0, buffer
    li    $v0, 4
    syscall

    # Print separator
    la    $a0, separator
    li    $v0, 4
    syscall

    # Print original unsigned integer
    move  $a0, $s2
    li    $v0, 36
    syscall

    # Print newline
    la    $a0, newline
    li    $v0, 4
    syscall

    # Next test case
    addiu $s0, $s0, 4
    addiu $s1, $s1, -1

    bne   $s1, $zero, utoa_test_loop

    # QUESTION 3.3: 

    la    $a0, header3
    li    $v0, 4
    syscall

    la    $s0, magic_values
    li    $s1, 3

magic_test_loop:

    # Load test value
    lw    $s2, 0($s0)

    # Divide by 10 using magic number
    move  $a0, $s2
    jal   div10_magic

    # Print quotient from magic number
    move  $a0, $v0
    li    $v0, 36
    syscall

    # Print separator
    la    $a0, separator
    li    $v0, 4
    syscall

    # Compare with hardware division
    li    $t0, 10
    divu  $s2, $t0
    mflo  $a0

    li    $v0, 36
    syscall

    # Print newline
    la    $a0, newline
    li    $v0, 4
    syscall

    # Next test case
    addiu $s0, $s0, 4
    addiu $s1, $s1, -1

    bne   $s1, $zero, magic_test_loop

    # Exit program
    li    $v0, 10
    syscall

# divu_sw: Unsigned software division
#
# Input:
#   $a0 = Dividend
#   $a1 = Divisor
#
# Output:
#   $v0 = Quotient
#   $v1 = Remainder
#
# Uses: $t0-$t7
# Algorithm: 33 iterations
#
# $t1:$t0 = 64-bit divisor
# $t3:$t2 = 64-bit remainder
# $t4     = Iteration counter

divu_sw:

    # Check division by zero
    beq   $a1, $zero, div_zero

    # Initialize divisor
    li    $t0, 0
    move  $t1, $a1

    # Initialize remainder
    move  $t2, $a0
    li    $t3, 0

    # Initialize counter and quotient
    li    $t4, 33
    li    $v0, 0

div_loop:

    # Shift quotient left
    sll   $v0, $v0, 1

    # Compare high words
    sltu  $t5, $t3, $t1
    bne   $t5, $zero, div_shift

    sltu  $t5, $t1, $t3
    bne   $t5, $zero, div_sub

    # Compare low words
    sltu  $t5, $t2, $t0
    bne   $t5, $zero, div_shift

div_sub:

    # Calculate borrow
    sltu  $t6, $t2, $t0

    # Subtract divisor from remainder
    subu  $t2, $t2, $t0
    subu  $t3, $t3, $t1
    subu  $t3, $t3, $t6

    # Set quotient bit 0
    ori   $v0, $v0, 1

div_shift:

    # Shift 64-bit divisor right
    sll   $t7, $t1, 31
    srl   $t0, $t0, 1
    or    $t0, $t0, $t7
    srl   $t1, $t1, 1

    # Update iteration counter
    addiu $t4, $t4, -1
    bne   $t4, $zero, div_loop

    # Return remainder
    move  $v1, $t2

    jr    $ra

div_zero:

    # Division by zero
    li    $v0, 0xFFFFFFFF
    move  $v1, $a0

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
# Uses: $s0-$s2, $t0-$t7, $ra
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
    li    $s2, 0

utoa_loop:

    # Divide current value by 10
    move  $a0, $s0
    li    $a1, 10
    jal   divu_sw

    # Convert remainder to ASCII
    addiu $t0, $v1, 48

    # Store character in buffer
    addu  $t1, $s1, $s2
    sb    $t0, 0($t1)

    # Update digit count
    addiu $s2, $s2, 1

    # Continue with quotient
    move  $s0, $v0

    bne   $s0, $zero, utoa_loop

    # Null terminator
    addu  $t1, $s1, $s2
    sb    $zero, 0($t1)

    # Reverse digits
    move  $a0, $s1
    li    $a1, 0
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

# utoa_hw: Unsigned integer to ASCII string
#          using hardware division
#
# Input:
#   $a0 = Unsigned integer
#   $a1 = Buffer address (at least 11 bytes)
#
# Output:
#   $v0 = Number of digits
#
# Uses: $s0-$s2, $t0-$t4, HI, LO, $ra
# Calls rev_range
# Stack frame: 16 bytes

utoa_hw:

    addiu $sp, $sp, -16
    sw    $ra, 12($sp)
    sw    $s0, 8($sp)
    sw    $s1, 4($sp)
    sw    $s2, 0($sp)

    # Initialize
    move  $s0, $a0
    move  $s1, $a1
    li    $s2, 0

utoa_hw_loop:

    # Hardware division
    move  $a0, $s0
    li    $a1, 10

    divu  $a0, $a1
    mflo  $v0
    mfhi  $v1

    # Convert remainder to ASCII
    addiu $t0, $v1, 48

    # Store character in buffer
    addu  $t1, $s1, $s2
    sb    $t0, 0($t1)

    # Update digit count
    addiu $s2, $s2, 1

    # Continue with quotient
    move  $s0, $v0

    bne   $s0, $zero, utoa_hw_loop

    # Null terminator
    addu  $t1, $s1, $s2
    sb    $zero, 0($t1)

    # Reverse digits
    move  $a0, $s1
    li    $a1, 0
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


# Uses: $t0-$t4, $a1, $a2

rev_range:

rev_loop:

    # Stop if left >= right
    slt   $t0, $a1, $a2
    beq   $t0, $zero, rev_done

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

    j     rev_loop

rev_done:

    jr    $ra

# div10_magic: Divide unsigned integer by 10
#
# Input:
#   $a0 = Unsigned integer
#
# Output:
#   $v0 = Quotient
#
# Uses: $t0, $t1, HI, LO
#
# Q = (X * 0xCCCCCCCD) >> 35

div10_magic:

    # Load magic constant
    li    $t0, 0xCCCCCCCD

    # Calculate 64-bit product
    multu $a0, $t0

    # Extract high 32 bits
    mfhi  $t1

    # Shift right 3 more bits
    srl   $v0, $t1, 3

    jr    $ra
# print_pair: Print two hexadecimal words
#
# Input:
#   $a0 = First word
#   $a1 = Second word
#
# Uses: $t9, $v0, $a0


print_pair:

    move  $t9, $a1

    # Print first word
    li    $v0, 34
    syscall

    # Print space
    li    $a0, 32
    li    $v0, 11
    syscall

    # Print second word
    move  $a0, $t9
    li    $v0, 34
    syscall

    # Print newline
    li    $a0, 10
    li    $v0, 11
    syscall

    jr    $ra