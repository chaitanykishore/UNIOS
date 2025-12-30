[BITS 16]
[ORG 0x7C00]

start:
    ; Set up segments
    xor ax, ax
    mov ds, ax
    mov es, ax
    mov ss, ax
    mov sp, 0x7C00

    ; Print boot message
    mov si, boot_msg
    call print_string

    ; Load kernel from disk
    mov bx, 0x1000        ; Kernel load address
    mov dh, 4             ; Number of sectors to read
    call load_kernel

    ; Jump to kernel
    jmp 0x0000:0x1000

; -----------------------------
; Print string using BIOS
; -----------------------------
print_string:
    mov ah, 0x0E
.next_char:
    lodsb
    cmp al, 0
    je .done
    int 0x10
    jmp .next_char
.done:
    ret

; -----------------------------
; Load kernel from disk
; -----------------------------
load_kernel:
    mov ah, 0x02          ; BIOS read sectors
    mov al, dh            ; Number of sectors
    mov ch, 0x00          ; Cylinder
    mov cl, 0x02          ; Sector (start after bootloader)
    mov dh, 0x00          ; Head
    mov dl, 0x80          ; First hard disk
    int 0x13
    jc disk_error
    ret

disk_error:
    mov si, disk_err_msg
    call print_string
    jmp $

; -----------------------------
; Data
; -----------------------------
boot_msg db "Booting Single Process OS...", 0
disk_err_msg db "Disk read error!", 0

; -----------------------------
; Boot signature
; -----------------------------
times 510-($-$$) db 0
dw 0xAA55
