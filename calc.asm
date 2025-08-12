; Asm Calculator 
; Doesnt work in negatives


section .data
    prompt1 db "Enter first number: ",0
    prompt1len equ $-prompt1

    prompt2 db "Enter operator (+ - * /): ",0
    prompt2len equ $-prompt2

    prompt3 db "Enter second number: ",0
    prompt3len equ $-prompt3

    resultMsg db "Result: ",0
    resultMsgLen equ $-resultMsg

    newline db 10

section .bss
    num1 resb 16
    num2 resb 16
    op resb 2
    outbuf resb 32

section .text
    global _start

_start:
    ; ---- First number ----
    mov eax,4
    mov ebx,1
    mov ecx,prompt1
    mov edx,prompt1len
    int 0x80

    mov eax,3
    mov ebx,0
    mov ecx,num1
    mov edx,16
    int 0x80

    ; ---- Operator ----
    mov eax,4
    mov ebx,1
    mov ecx,prompt2
    mov edx,prompt2len
    int 0x80

    mov eax,3
    mov ebx,0
    mov ecx,op
    mov edx,2
    int 0x80

    ; ---- Second number ----
    mov eax,4
    mov ebx,1
    mov ecx,prompt3
    mov edx,prompt3len
    int 0x80

    mov eax,3
    mov ebx,0
    mov ecx,num2
    mov edx,16
    int 0x80

    ; ---- Convert inputs ----
    mov ecx,num1
    call atoi
    mov esi,eax   ; first number

    mov ecx,num2
    call atoi
    mov edi,eax   ; second number

    ; ---- Perform calculation ----
    mov al,[op]
    cmp al,'+'
    je add_op
    cmp al,'-'
    je sub_op
    cmp al,'*'
    je mul_op
    cmp al,'/'
    je div_op
    jmp done

add_op:
    mov eax,esi
    add eax,edi
    jmp print_result

sub_op:
    mov eax,esi
    sub eax,edi
    jmp print_result

mul_op:
    mov eax,esi
    imul eax,edi
    jmp print_result

div_op:
    mov eax,esi
    cdq
    idiv edi
    jmp print_result

; ---- Print Result ----
print_result:
    push eax         ; save result

    mov eax,4
    mov ebx,1
    mov ecx,resultMsg
    mov edx,resultMsgLen
    int 0x80

    pop eax          ; restore result
    call itoa        ; returns ecx=ptr, edx=len

    mov eax,4
    mov ebx,1
    int 0x80

    ; newline
    mov eax,4
    mov ebx,1
    mov ecx,newline
    mov edx,1
    int 0x80

done:
    mov eax,1
    xor ebx,ebx
    int 0x80

; ---- atoi ----
atoi:
    xor eax,eax
    xor ebx,ebx
.next_digit:
    mov bl,[ecx]
    cmp bl,10
    je .done
    cmp bl,0
    je .done
    sub bl,'0'
    cmp bl,9
    ja .done
    imul eax,eax,10
    add eax,ebx
    inc ecx
    jmp .next_digit
.done:
    ret

; ---- itoa ----
itoa:
    mov ebx,10
    mov edi,outbuf+31
    mov byte [edi],0
    cmp eax,0
    jne .loop
    dec edi
    mov byte [edi],'0'
    mov ecx,edi
    mov edx,1
    ret
.loop:
    xor edx,edx
    div ebx
    add dl,'0'
    dec edi
    mov [edi],dl
    test eax,eax
    jnz .loop
    mov ecx,edi
    mov edx,outbuf+31
    sub edx,edi
    ret
