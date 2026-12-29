# Guest Linux x86-64. Process.spawn_file gives this child an empty
# environment. PID 1 supplies the path, LANG and optional numeric IDs.
# Replace this process so the supervisor still owns the service directly.
.text
.global _start
_start:
    mov %rsp, %rbp
    mov (%rbp), %r12
    cmp $3, %r12
    je run
    sub $5, %r12                  # uid, gid and up to 16 extra groups
    cmp $16, %r12
    ja fail
    sub $144, %rsp
    xor %ebx, %ebx
number:
    mov 32(%rbp,%rbx,8), %rsi
    xor %eax, %eax
digit:
    movzbl (%rsi), %edx
    test %edx, %edx
    jz parsed
    sub $48, %edx
    cmp $9, %edx
    ja fail
    imul $10, %eax, %eax
    add %edx, %eax
    cmp $65533, %eax
    ja fail
    inc %rsi
    jmp digit
parsed:
    test %eax, %eax
    jz fail
    mov %eax, (%rsp,%rbx,4)
    inc %rbx
    lea 2(%r12), %rax
    cmp %rax, %rbx
    jb number

    mov %r12, %rdi
    lea 8(%rsp), %rsi
    mov $116, %eax                # setgroups
    syscall
    test %rax, %rax
    jne fail
    mov 4(%rsp), %edi
    mov $106, %eax                # setgid
    syscall
    test %rax, %rax
    jne fail
    mov (%rsp), %edi
    mov $105, %eax                # setuid
    syscall
    test %rax, %rax
    jne fail

    mov $107, %eax                # geteuid
    syscall
    cmp (%rsp), %eax
    jne fail
    mov $108, %eax                # getegid
    syscall
    cmp 4(%rsp), %eax
    jne fail
    mov %r12, %rdi
    lea 72(%rsp), %rsi
    mov $115, %eax                # getgroups, sorted by Linux
    syscall
    cmp %r12, %rax
    jne fail
    mov %r12, %rcx
    lea 8(%rsp), %rdi
    repe cmpsl
    jne fail
run:
    mov 16(%rbp), %rdi
    pushq $0
    pushq 24(%rbp)
    mov %rsp, %rdx
    pushq $0
    push %rdi
    mov %rsp, %rsi
    mov $59, %eax                 # execve(path, [path], [LANG])
    syscall
fail:
    mov $126, %edi
    mov $60, %eax
    syscall
.section .note.GNU-stack,"",@progbits
