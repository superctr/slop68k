; Macros: parameters are replaced throughout each line of the body.

pair	macro	first,second
	dc.w	first,second
	dc.b	'first',firstx,0
	endm
firstx	equ	7

field	macro	size,name
name	equ	offset
offset	defl	offset+size
	endm
offset	defl	0
	field	2,xpos
	field	4,ypos
	field	1,flags
	dc.w	xpos,ypos,flags,offset

; A vertical bar joins a parameter to the text around it.
tagged	macro	name
tag_|name	equ	$
	dc.b	1
	endm
	tagged	one
	tagged	two
	dc.w	tag_one,tag_two

; A hash makes a local label unique to the expansion.
clear	macro	count
	moveq	#count-1,d0
?clr#:	clr.b	(a0)+
	dbra	d0,?clr#
	endm
	clear	4
	clear	8

; White space may come before the commas between arguments, and the list of
; parameters may end with a comma.
three	macro	a1,b1,c1,
	dc.b	a1,b1,c1,0
	endm
	three	1 ,2, 3
	pair	$1234 ,$5678

; Macros and symbols have names of their own.
sound	equ	$80
sound	macro	n
	dc.b	sound+n,0
	endm
	sound	1
	dc.b	0
	end
