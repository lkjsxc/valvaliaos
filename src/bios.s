# One 2 KiB loader for SeaBIOS. The CD boots it all in one go. The disk
# boots just the first sector, which reads the remaining three itself.
.code16
.global _start
_start:
    cli
    xorw %ax, %ax
    movw %ax, %ss
    movw $0x7c00, %sp
    movw %ax, %ds
    movw %ax, %es
    cld
    sti
    movb %dl, drive
    cmpw $16, blocks
    je loaded
    call read
    jmp loaded
read:
    movw $packet, %si
    movb drive, %dl
    movb $0x42, %ah
    int $0x13
    jc failed
    ret
failed:
    movw $0x3f8, %dx
    movb $'!', %al
    outb %al, %dx
    cli
1:  hlt
    jmp 1b

.balign 4
packet:
    .byte 16, 0
count:  .word 3
buffer: .word 0x7e00, 0
lba:    .quad 1
drive:  .byte 0
.org 128
saved_command:
    .space 288
.org 440
blocks: .word 0                  # 32 KiB in BIOS blocks (64 disk, 16 CD)
.org 510
    .word 0xaa55

# Slots 1 and 3 persist. Slot 2 is the current selection's upgrade.
.org 512
slot:   .byte 1
# Installed desktops reserve bytes 520..535 for SSH forwarding settings.
.org 1024
setup:  .long 0                  # first block after loader
kernel: .long 0                  # protected-mode kernel in 32 KiB chunks
first:  .long 0                  # exact initramfs lengths
second: .long 0
third:  .long 0

loaded:
    movl setup, %eax
    movl %eax, lba
    movl $0x10000000, buffer     # Linux real-mode setup at 1000:0000
    call chunk
    movl kernel, %eax
    movl $0x100000, destination
    call copy

    movl first, %eax
    cmpb $1, slot
    je selected
    # A zero third length means both v1 selections share the same bytes.
    cmpb $3, slot
    jne separate
    cmpl $0, third
    je selected
separate:
    call skip
    movl second, %eax
    cmpb $2, slot
    je selected
    cmpb $3, slot
    jne failed
    call skip
    movl third, %eax
selected:
    testl %eax, %eax
    jz failed
    movl %eax, length
    call round_up
    movl $0x8000000, destination
    call copy

    # Linux x86 boot protocol 2.03 or newer. Give setup a heap, stack
    # and command line in its own segment, then enter at setup + 512.
    movw $0x1000, %ax
    movw %ax, %es
    movb $0xff, %es:0x210
    orb $0x80, %es:0x211
    movw $0xde00, %es:0x224
    movl $0x8000000, %es:0x218
    movl length, %eax
    movl %eax, %es:0x21c
    movl $0x1e000, %es:0x228
    movw $command, %si
    cmpb $3, slot
    jne 1f
    movw $saved_command, %si
1:
    movw $0xe000, %di
    movw $end_command-command, %cx
    cld
    rep movsb
    cli
    movw %es, %ax
    movw %ax, %ss
    movw $0xe000, %sp
    movw %ax, %ds
    movw %ax, %fs
    movw %ax, %gs
    ljmp $0x1020, $0

skip:
    call round_up
    movzwl blocks, %edx
    imull %edx, %eax
    addl %eax, lba
    ret
round_up:
    addl $32767, %eax
    shrl $15, %eax
    ret
chunk:
    movw blocks, %ax
    movw %ax, count
    call read
    movzwl blocks, %eax
    addl %eax, lba
    ret

# Read into a low buffer at 2000:0000. BIOS block move (INT 15h, AH=87h)
# copies 16384 words into high memory using the two descriptors below.
copy:
    movl %eax, remaining
    movl $0x20000000, buffer
1:  call chunk
    movl destination, %eax
    movw %ax, base
    shrl $16, %eax
    movb %al, base+2
    movb %ah, base+5
    xorw %ax, %ax
    movw %ax, %es
    movw $table, %si
    movw $0x4000, %cx
    movb $0x87, %ah
    int $0x15
    jc failed
    addl $32768, destination
    decl remaining
    jnz 1b
    ret
.balign 8
table:
    .space 16
    .word 0xffff, 0
    .byte 2, 0x93, 0, 0
    .word 0xffff
base:
    .word 0
    .byte 0, 0x93, 0, 0
    .space 16
remaining:   .long 0
destination: .long 0
length:      .long 0
# The media builder fills this zero-terminated field on CD and disk.
.org 1760
command:
    .space 288
end_command:
.org 2048
