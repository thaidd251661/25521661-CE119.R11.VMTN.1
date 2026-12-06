# CE119_Lab04_25521661_TN1.asm
# Ho ten: Do Duy Thai - MSSV: 25521661 (d = 1)
.data
pairs:  .word 0x7FFFFFFF, 0x00000001
        .word 0xFFFFFFFF, 0x00000001
        .word 0x80000000, 0x80000000
        .word 0x00000001, 0x00000002
        .word 0xFFFFFFF0, 0x00000020    # Cap P(1) theo MSSV

.text
.globl main
main:
        la    $s0, pairs                # dia chi mang 5 cap so
        li    $s1, 5                    # so luong cap can duyet
loop_tn1:
        lw    $a0, 0($s0)               # nap A
        lw    $a1, 4($s0)               # nap B
        jal   add_flags                 # $v0 = tong, $v1 = C + 2V
        move  $a0, $v0
        move  $a1, $v1
        jal   print_pair                # in tong va ma co dang hex
        addi  $s0, $s0, 8               # chuyen sang cap tiep theo
        addi  $s1, $s1, -1
        bne   $s1, $zero, loop_tn1

        li    $v0, 10                   
        syscall

# add_flags: cong hai so 32 bit va tinh co C, V (khong re nhanh)
#   vao: $a0 = A, $a1 = B
#   ra : $v0 = 32 bit thap cua A + B; $v1 = C + 2V
#   dung: $t0, $t1, $t2
add_flags:
        addu  $v0, $a0, $a1             # tong 32 bit khong bao loi
        sltu  $t0, $v0, $a0             # C = 1 khi tong (khong dau) < A
        xor   $t1, $a0, $v0             # bit 31 = 1 khi dau A khac dau tong
        xor   $t2, $a1, $v0             # bit 31 = 1 khi dau B khac dau tong
        and   $t1, $t1, $t2             # ca hai khac dau tong -> tran co dau
        srl   $t1, $t1, 31              # dua bit V ve vi tri 0
        sll   $t1, $t1, 1               # tinh 2*V (dua ve bit 1)
        or    $v1, $t0, $t1             # $v1 = C + 2V
        jr    $ra

# print_pair (cap san): in $a0 va $a1 dang hex, cach nhau dau cach, roi xuong dong
#   vao: $a0, $a1 ; dung: $t9, $v0 ; khong goi thu tuc khac
print_pair:
        move  $t9, $a1
        li    $v0, 34                   # in so nguyen dang hex
        syscall
        li    $a0, 32                   # dau cach
        li    $v0, 11
        syscall
        move  $a0, $t9
        li    $v0, 34
        syscall
        li    $a0, 10                   # xuong dong
        li    $v0, 11
        syscall
        jr    $ra
