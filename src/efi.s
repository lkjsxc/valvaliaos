# x86-64 UEFI application. Use the firmware's own device path to find
# the kernel on this volume. Only a multi-system disk needs its parent
# block device, for the same selector sector that the BIOS loader reads.
.code64
.global start
.equ HandleProtocol, 152
.equ LocateDevicePath, 184
.equ LoadImage, 200
.equ StartImage, 208
.text
start:
    pushq %rbx
    pushq %rsi
    pushq %rdi
    pushq %r12
    pushq %r13
    pushq %r14
    pushq %r15
    subq $48, %rsp                  # Win64 shadow space and two arguments
    cld
    movq %rcx, %r12                 # parent image handle
    movq 96(%rdx), %rbx             # boot services
    leaq loaded_image(%rip), %rdx
    leaq object(%rip), %r8
    movb $'1', stage(%rip)
    call *HandleProtocol(%rbx)
    testq %rax, %rax
    js failed
    movq object(%rip), %rax
    movq 24(%rax), %rcx             # loaded image's DeviceHandle
    leaq device_path(%rip), %rdx
    leaq object(%rip), %r8
    movb $'2', stage(%rip)
    call *HandleProtocol(%rbx)
    testq %rax, %rax
    js failed
    movq object(%rip), %rsi
    leaq path(%rip), %rdi
    leaq path_end(%rip), %r14
    movl $1, %r13d
node:
    cmpw $0xff7f, (%rsi)            # end of entire path
    je file
    cmpw $0x0104, (%rsi)            # hard drive media device path
    jne copy
    cmpb $0, options+1024(%rip)     # no upgrade on a one-system disk
    je copy
    movl $0x0004ff7f, (%rdi)
    leaq path(%rip), %rax
    movq %rax, cursor(%rip)
    leaq block_io(%rip), %rcx
    leaq cursor(%rip), %rdx
    leaq object(%rip), %r8
    movb $'3', stage(%rip)
    call *LocateDevicePath(%rbx)
    testq %rax, %rax
    js failed
    movq cursor(%rip), %rax
    cmpw $0xff7f, (%rax)            # must match the entire parent path
    jne failed
    movq object(%rip), %rcx
    leaq block_io(%rip), %rdx
    leaq object(%rip), %r8
    movb $'4', stage(%rip)
    call *HandleProtocol(%rbx)
    testq %rax, %rax
    js failed
    movq object(%rip), %rcx
    movq 8(%rcx), %rax
    cmpl $512, 12(%rax)
    jne failed
    movl (%rax), %edx               # MediaId
    movl $1, %r8d                   # sector one
    movl $512, %r9d
    leaq selector(%rip), %rax
    movq %rax, 32(%rsp)
    movb $'5', stage(%rip)
    call *24(%rcx)                  # BlockIo.ReadBlocks
    testq %rax, %rax
    js failed
    movzbl selector(%rip), %r13d
copy:
    movzwl 2(%rsi), %ecx
    cmpl $4, %ecx
    jb failed
    leaq (%rdi,%rcx), %rax
    cmpq %r14, %rax
    ja failed
    rep movsb
    jmp node
file:
    leaq kernel(%rip), %rsi
    movl $end_kernel-kernel, %ecx
    rep movsb
    leal -1(%r13), %eax
    cmpl $2, %eax
    ja failed
    shll $10, %eax
    leaq options(%rip), %r15
    addq %rax, %r15
    cmpb $0, (%r15)
    je failed
    xorl %ecx, %ecx
    movq %r12, %rdx
    leaq path(%rip), %r8
    xorl %r9d, %r9d
    movq $0, 32(%rsp)
    leaq child(%rip), %rax
    movq %rax, 40(%rsp)
    movb $'6', stage(%rip)
    call *LoadImage(%rbx)
    testq %rax, %rax
    js failed
    movq child(%rip), %rcx
    leaq loaded_image(%rip), %rdx
    leaq object(%rip), %r8
    movb $'7', stage(%rip)
    call *HandleProtocol(%rbx)
    testq %rax, %rax
    js failed
    movq object(%rip), %rax
    movl $1024, 48(%rax)            # LoadOptionsSize, in bytes
    movq %r15, 56(%rax)             # UTF-16 command and initrd path
    addb $'0', %r13b
    movb %r13b, number(%rip)
    leaq message(%rip), %rsi
    call serial
    movq child(%rip), %rcx
    xorl %edx, %edx
    xorl %r8d, %r8d
    movb $'8', stage(%rip)
    call *StartImage(%rbx)
failed:
    andl $255, %eax
    movl %eax, %ecx
    shrl $4, %ecx
    andl $15, %eax
    leaq digits(%rip), %rdx
    movb (%rdx,%rcx), %cl
    movb (%rdx,%rax), %al
    movb %cl, code(%rip)
    movb %al, code+1(%rip)
    leaq error(%rip), %rsi
    call serial
    movabsq $0x8000000000000001, %rax   # EFI_LOAD_ERROR
    addq $48, %rsp
    popq %r15
    popq %r14
    popq %r13
    popq %r12
    popq %rdi
    popq %rsi
    popq %rbx
    ret
serial:
    movw $0x3f8, %dx
1:  lodsb
    testb %al, %al
    jz 2f
    outb %al, %dx
    jmp 1b
2:  ret

.data
.balign 8
loaded_image:
    .long 0x5b1b31a1
    .word 0x9562, 0x11d2
    .byte 0x8e,0x3f,0,0xa0,0xc9,0x69,0x72,0x3b
device_path:
    .long 0x09576e91
    .word 0x6d3f, 0x11d2
    .byte 0x8e,0x39,0,0xa0,0xc9,0x69,0x72,0x3b
block_io:
    .long 0x964e5b21
    .word 0x6459, 0x11d2
    .byte 0x8e,0x39,0,0xa0,0xc9,0x69,0x72,0x3b
kernel:
    .byte 4, 4
    .word end_kernel-kernel-4
    .word 92, 'L','I','N','U','X','.','E','F','I',0
    .long 0x0004ff7f
end_kernel:
message: .ascii "valvalia: UEFI slot "
number:  .asciz "1\r\n"
digits:  .ascii "0123456789abcdef"
error:   .ascii "valvalia: UEFI load failed at step "
stage:   .ascii "? status "
code:    .asciz "??\r\n"
.balign 8
    .ascii "VVA EFI1"
options: .space 3072
# Retain a base relocation for firmware which moves the image.
cursor: .quad path
.bss
.balign 8
object: .space 8
child: .space 8
path: .space 4096
path_end: .space end_kernel-kernel
.balign 4096
selector: .space 512
