section .data
    value_a dq 100
    value_b dq 250
    value_c dq 500
    byte_data db 0x3A
    word_data dw 0x1234

    numbers dq 10, 20, 30, 40, 50

    bit_a db 0x3C
    bit_b db 0x0F

section .bss
 
    direct_result resq 1
    indirect_result resq 1
    indexed_result resq 1
    second_result resq 1
    third_result resq 1
    fifth_result resq 1

    zero_result resq 1
    carry_result resw 1
    overflow_result resb 1

    and_result resb 1
    or_result resb 1
    xor_result resb 1
    not_result resb 1

section .text
global main

main:
    mov rbp, rsp; for correct debugging

    mov rax, [value_a]
    mov rbx, [value_b]
    mov rcx, [value_c]
    mov al, [byte_data]
    mov dx, [word_data]

    mov rax, 0x123456789ABCDEF0

    mov al, 0x55

    mov ax, 0x1122

    mov eax, 0xAABBCCDD
    
    nop
  
    mov rax, rbx
    mov rcx, 100
    mov rdx, 0x1234

    mov rax, [numbers]
    mov [direct_result], rax

    lea rbx, [numbers]
    mov rax, [rbx]
    mov [indirect_result], rax

    mov rcx, 2
    mov rax, [rbx + rcx*8]
    mov [indexed_result], rax

    mov rax, [rbx + 8]
    mov [second_result], rax

    mov rax, [rbx + 16]
    mov [third_result], rax

    mov rax, [rbx + 32]
    mov [fifth_result], rax

    mov rax, 25
    sub rax, 25
zero_check:
    mov [zero_result], rax

    mov ax, 3
    sub ax, 5
carry_sign_check:
    mov [carry_result], ax

    mov al, 127
    add al, 1
overflow_check:
    mov [overflow_result], al

    mov al, [bit_a]
    and al, [bit_b]
    mov [and_result], al

    mov al, [bit_a]
    or al, [bit_b]
    mov [or_result], al

   
    mov al, [bit_a]
    xor al, [bit_b]
    mov [xor_result], al

    
    mov al, [bit_a]
    not al
    mov [not_result], al


    xor rax, rax
    ret
