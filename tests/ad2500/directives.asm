; Data, alignment, conditional assembly and other directives.

	db	1,'ab',2
	dc.w	3
	defb	4
	dw	5,6
	defw	7
	dc.b	8
	dl	9
	blkb	3,$aa
	blkw	2,$bbbb
	blkl	1,$cccccccc
	blkb	2
	ds.b	3
	ds.w	1
	dc.b	10
	even	off
	dc.w	11
	dc.b	12
	even	on
	dc.w	13
	dc.b	14
alone:
	dc.b	15
inline:	dc.b	16
	dc.b	17
nocolon
	dc.b	18
here	equ	$
	dc.b	19
there:	set	$
	dc.w	alone,inline,nocolon,here,there

	comment	@
	dc.b	$ff
	this line is not assembled either @ nor is this one
	dc.b	$20

sw	equ	0
	if	sw
	dc.b	$11
	else
	dc.b	$22
	endif
	ifz	sw
	dc.b	$33
	endif
	ifnz	sw
	dc.b	$44
	endc
	iftrue	sw.eq.0
	dc.b	$55
	endif
	ifntrue	sw.eq.0
	dc.b	$66
	endif
	ifdef	sw
	dc.b	$77
	endif
	ifndef	sw
	dc.b	$88
	endif

	list	off
	dc.b	$99
	list	on
	nolist
	dc.b	$9a

; A variable may be set to a value that is only known further on, and is
; used with the value it was last set to.
dist	set	later-early
early:	dc.w	dist
dist	var	later2-early
	dc.w	dist
dist	defl	3
	dc.w	dist
later:	dc.w	0
later2:	dc.w	0

; Symbols are case sensitive.
Case	equ	1
CASE	equ	2
case	equ	3
	dc.b	Case,CASE,case,0
	end
