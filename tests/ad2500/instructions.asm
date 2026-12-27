; How instructions are assembled: which forms are chosen for operands.

ram	equ	$fffff600
low	equ	$1234
high	equ	$a10001
back:
	nop
	bra	back
	bra	ahead
	bsr	ahead
	beq	ahead
	bra.s	ahead
	nop
ahead:
	move.b	ram,d0
	move.b	low,d0
	move.b	high,d0
	move.b	later,d0
	move.b	back,d0
	lea	back,a0
	lea	back(pc),a0
	jsr	back
	move.l	#1,d0
	move.l	#$80,d0
	move.l	#-128,d0
	move.w	#2,d0
	move.l	#2,a0
	add.w	#1,d0
	addi.w	#2,d0
	add.l	#8,a0
	adda.l	#2,a0
	adda.w	#2,a0
	sub.l	#2,a0
	suba.l	#2,a0
	subi.w	#2,d0
	cmp.w	#0,d0
	clr.l	d0
	move.l	(a0,d0),d1
	move.w	0(a0),d1
	adda.w	d0.w,a0
	movea.l	a0,-(sp)
	movea.l	a1,ram
	movea.l	a2,a3
	movem.l	d0-d7/a0,-(sp)
	moveq	#-1,d0
	dc.b	1
	nop

; Symbols defined with EQU while the section for absolute short addresses
; is current are reached with absolute short addressing, whatever their
; value.
wordsec	.section	high32k
var1	equ	$ff8000
var2	equ	$ffff68
var3	equ	$123456
var4	equ	var1+2
	.CODE
var5	equ	var1+4
	move.b	var1,d0
	move.b	var2,d0
	move.b	var3,d0
	move.b	var4,d0
	move.b	var5,d0
	move.b	var1+1,d0
	lea	var1,a0
	move.l	#var1,d0
	dc.l	var1
	rts
later	equ	$7ffe
	end
