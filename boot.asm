[org 0x7c00]
bits 16

BufferAddress equ 0x1000
TextVRAMAddress equ 0xB800
DefaultRow equ 24

mov ax, TextVRAMAddress
mov ds, ax
mov es, ax

call SetCursorPosition

.Start:
xor bx, bx ; bx у нас будет индексом символа и по окончанию цикла длиной

.ReadKey:
    xor ax, ax
    int 0x16
    cmp al, 0xD ; 0xD -- Enter
    jz .LineEnded
    mov [bx + BufferAddress], al 
    inc bx
    ; чтобы вызвать мою гениальнейшую процедуру нужно сначала сохранить bx ибо мне конечно лень делать push/pop
    ; плюсом я не уверен что уложусь в 512 байт загрузчика (хотя 512 байт это много, да и вообще 640КБ хватит всем)
    push bx
    ; пишем 1 символ на экран чтобы пользователь хотя бы видел чё он там пишет
    mov cx, bx
    mov bx, DefaultRow
    mov si, BufferAddress
    call WriteToTerminal
    pop bx
jmp .ReadKey ; Loopимся пока не введут энтер
.LineEnded:

; Если мы просто нажали enter то без этой проверки будет пиздец
cmp bx, 0
jz .Start

mov cx, bx
mov bx, DefaultRow
mov si, BufferAddress
call WriteToTerminal

; двигаем экран вниз и по новой
mov ax,  0x0601 ; ah == 06 -- листать вверх, al == 01 -- на 1 строку
xor cx, cx
mov dx, 0x184F ; 80 строк 25 столбцов
int 0x10

;Врзвращаем курсор
call SetCursorPosition
jmp .Start
jmp $

; Сделать дефолтную позицию курсору
SetCursorPosition:
    mov ah, 02h ; Функция установки позиции курсора
    mov bh, 0 ; Видеостраница
    mov dh, DefaultRow
    mov dl, 0
    int 0x10
    ret

; Пишет строку из [SI] в терминал. bx - строка, cx - количество символов
WriteToTerminal:
        mov di, bx
        imul di, 160 ; в видеопамяти каждый символ занимает 2 байта, а в строке символов 80, потому множим на 80 * 2
    .WriteLoop:
        mov ah, 0x7
        mov al, [si]
        stosw
        inc si
    loop .WriteLoop
    ret

times 510 - ($- $$) db 0
dw 0xAA55