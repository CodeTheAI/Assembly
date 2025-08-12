section .data
    message db 'Hello, World!', 0xA    ; Message to print with newline (0xA)
    message_length equ $ - message     ; Length of the message

section .text
    global _start

_start:
    ; Write the message to stdout
    mov eax, 4          ; System call for write
    mov ebx, 1          ; File descriptor 1 is stdout
    mov ecx, message    ; Address of the message
    mov edx, message_length ; Length of the message
    int 0x80           ; Call kernel

    ; Exit program
    mov eax, 1          ; System call for exit
    mov ebx, 0          ; Exit code 0
    int 0x80           ; Call kernel