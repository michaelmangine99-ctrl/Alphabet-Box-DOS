.code16
.intel_syntax noprefix
.global _start
_start:
 push cs
 pop ds
 mov ax,3
 int 0x10
 mov ax,0xb800
 mov es,ax
 mov ah,1
 mov cx,0x2607
 int 0x10
 xor ah,ah
 int 0x1a
 mov [seed],dx
 movzx eax,dx
 shl eax,16
 mov ax,cx
 or eax,1
 mov [dictseed],eax
 mov si,offset intro
 mov di,0
 mov ah,14
 call puts
 call waitkey
round:
 mov ax,0x3d00
 mov dx,offset filename
 int 0x21
 jc fileerror
 mov [handle],ax
 mov eax,[dictseed]
 imul eax,eax,1664525
 add eax,1013904223
 mov [dictseed],eax
 xor edx,edx
 mov ecx,111493
 div ecx
 shl edx,5
 mov ecx,edx
 shr ecx,16
 mov bx,[handle]
 mov ax,0x4200
 int 0x21
 jc fileerror
 mov bx,[handle]
 mov dx,offset wordbuf
 mov cx,32
 mov ah,0x3f
 int 0x21
 jc fileerror
 cmp ax,32
 jne fileerror
 mov bx,[handle]
 mov ah,0x3e
 int 0x21
 mov word ptr [wordptr],offset wordbuf
 mov si,offset wordbuf
 xor cx,cx
lenloop:
 lodsb
 test al,al
 jz lenend
 inc cx
 jmp lenloop
lenend:
 mov [length],cx
 mov [remaining],cx
 push es
 push ds
 pop es
 mov di,offset filled
 xor ax,ax
 mov cx,32
 rep stosb
 pop es
 mov word ptr [player],21
 mov word ptr [spawn],1
 mov word ptr [result],0
 mov di,offset objects
 push es
 push ds
 pop es
 xor ax,ax
 mov cx,24
 rep stosw
 pop es
 call draw
 xor ah,ah
 int 0x1a
 mov [tick],dx
loopgame:
 mov ah,1
 int 0x16
 jz timing
 xor ah,ah
 int 0x16
 cmp al,27
 je quit
 or al,32
 cmp al,'q'
 je quit
 cmp ah,75
 je left
 cmp al,'a'
 je left
 cmp ah,77
 je right
 cmp al,'d'
 jne timing
right:
 cmp word ptr [player],40
 jae timing
 inc word ptr [player]
 call draw
 jmp timing
left:
 cmp word ptr [player],2
 jbe timing
 dec word ptr [player]
 call draw
timing:
 xor ah,ah
 int 0x1a
 sub dx,[tick]
 cmp dx,2
 jb loopgame
 add [tick],dx
 mov si,offset objects
 mov cx,6
update:
 cmp word ptr [si],0
 je nextobj
 inc word ptr [si]
 cmp word ptr [si],17
 jne nextobj
 mov word ptr [si],0
 mov ax,[si+2]
 sub ax,[player]
 inc ax
 cmp ax,2
 ja nextobj
 cmp byte ptr [si+5],0
 je catchletter
 mov word ptr [result],2
 jmp nextobj
catchletter:
 push cx
 mov bx,[wordptr]
 xor cx,cx
findletter:
 cmp cx,[length]
 jae catchdone
 mov al,[si+4]
 cmp al,[bx]
 jne skipletter
 push bx
 mov bx,cx
 cmp byte ptr [filled+bx],0
 jne already
 mov byte ptr [filled+bx],1
 pop bx
 dec word ptr [remaining]
 mov al,7
 mov ah,0x0e
 push si
 int 0x10
 pop si
 jmp catchdone
already:
 pop bx
skipletter:
 inc bx
 inc cx
 jmp findletter
picked:
 mov al,[bx]
 mov [si+4],al
catchdone:
 pop cx
nextobj:
 add si,8
 loop update
 cmp word ptr [result],2
 je finish
 cmp word ptr [remaining],0
 jne spawning
 mov word ptr [result],1
 jmp finish
spawning:
 dec word ptr [spawn]
 jnz redraw
 mov word ptr [spawn],4
 mov si,offset objects
 mov cx,6
findslot:
 cmp word ptr [si],0
 je makeobj
 add si,8
 loop findslot
 jmp redraw
makeobj:
 mov word ptr [si],4
 call rnd
 xor dx,dx
 mov bx,37
 div bx
 add dx,3
 mov [si+2],dx
 call rnd
 and ax,7
 mov byte ptr [si+5],0
 cmp ax,2
 jae notbomb
 mov byte ptr [si+4],'O'
 mov byte ptr [si+5],1
 jmp redraw
notbomb:
 cmp ax,4
 jae needed
 call rnd
 xor dx,dx
 mov bx,26
 div bx
 add dl,'A'
 mov [si+4],dl
 jmp redraw
needed:
 call rnd
 xor dx,dx
 div word ptr [remaining]
 mov bx,[wordptr]
 xor cx,cx
pickloop:
 push bx
 mov bx,cx
 cmp byte ptr [filled+bx],0
 pop bx
 jne picknext
 test dx,dx
 jz picked
 dec dx
picknext:
 inc bx
 inc cx
 jmp pickloop
redraw:
 call draw
 jmp loopgame
finish:
 call draw
 mov di,21*160
 mov ah,10
 mov si,offset winmsg
 cmp word ptr [result],1
 je showend
 mov ah,12
 mov si,offset losemsg
showend:
 call puts
 mov si,[wordptr]
 call puts
 mov di,22*160
 mov si,offset again
 mov ah,7
 call puts
 call waitkey
 jmp round
waitkey:
 xor ah,ah
 int 0x16
 cmp al,27
 je quit
 cmp al,'q'
 je quit
 cmp al,'Q'
 je quit
 cmp al,13
 jne waitkey
 ret
fileerror:
 mov dx,offset errmsg
 mov ah,9
 int 0x21
 mov ax,0x4c01
 int 0x21
quit:
 mov ax,3
 int 0x10
 mov ax,0x4c00
 int 0x21
rnd:
 mov ax,[seed]
 imul ax,ax,25173
 add ax,13849
 mov [seed],ax
 ret
puts:
 lodsb
 test al,al
 jz putdone
 stosw
 jmp puts
putdone:
 ret
draw:
 xor di,di
 mov ax,0x0720
 mov cx,2000
 rep stosw
 xor di,di
 mov si,offset title
 mov ah,14
 call puts
 mov di,160
 mov si,offset wordlabel
 mov ah,11
 call puts
 mov si,[wordptr]
 xor cx,cx
worddraw:
 lodsb
 mov dl,al
 mov bx,cx
 cmp byte ptr [filled+bx],0
 mov al,'_'
 jz hidden
 mov al,dl
hidden:
 mov ah,11
 stosw
 add di,2
 inc cx
 cmp cx,[length]
 jb worddraw
 mov di,2*160+28
 mov si,offset box1
 mov ah,7
 call puts
 mov di,3*160+28
 mov si,offset box2
 call puts
 mov di,4*160+28
 mov si,offset box3
 mov ah,7
 call puts
 mov si,offset objects
 mov cx,6
objdraw:
 cmp word ptr [si],0
 je objnext
 mov ax,[si+2]
 sub ax,21
 mov bx,[si]
 sub bx,4
 imul bx
 mov bx,13
 idiv bx
 add ax,21
 shl ax,1
 mov di,ax
 imul ax,[si],160
 add di,ax
 mov al,[si+4]
 mov ah,14
 cmp byte ptr [si+5],0
 je objcolor
 mov ah,12
objcolor:
 stosw
objnext:
 add si,8
 loop objdraw
 mov di,[player]
 shl di,1
 add di,17*160-2
 mov ax,0x0a2d
 stosw
 mov al,'o'
 stosw
 mov al,'-'
 stosw
 add di,156
 mov al,'A'
 stosw
 mov di,19*160
 mov ax,0x072d
 mov cx,43
 rep stosw
 mov di,20*160
 mov si,offset controls
 mov ah,7
 call puts
 ret
intro: .asciz "ALPHABET BOX - DOS EDITION   Press Enter to play. Q/Esc quits."
title: .asciz "ALPHABET BOX - DOS EDITION"
wordlabel: .asciz "Word: "
box1: .asciz "+---------------+"
box2: .asciz "| ALPHABET BOX  |"
box3: .asciz "+------   ------+"
controls: .asciz "Arrows/A/D   Red O = bomb   Q/Esc quits"
winmsg: .asciz "You caught every letter! Word: "
losemsg: .asciz "A bomb hit the catcher! Word: "
again: .asciz "Enter plays again. Q or Esc quits."
seed: .word 0
tick: .word 0
wordptr: .word 0
length: .word 0
remaining: .word 0
filled: .zero 32
wordbuf: .zero 32
filename: .asciz "WORDS.DAT"
errmsg: .ascii "\r\nMissing or invalid WORDS.DAT. Run from game folder.\r\n$"
handle: .word 0
dictseed: .long 0
player: .word 0
spawn: .word 0
result: .word 0
objects: .zero 48
