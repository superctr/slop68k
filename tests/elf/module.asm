; A module written for the 2500 A.D. assembler.

; An ORG at the start says where the module goes, from wherever it is
; linked: it becomes the address of the section.
	org	$1000
	.extern	ext
	globals	on
start:
; .AND. leaves the base of a relocatable value to the linker, which
; truncates the address to the size of the field.
	dc.w	start.and.$ffff
	dc.w	(start+4).and.$ffff
; Blocks are filled with the offset of a label, without relocation.
	blkl	2,target
	dc.l	target
	dc.l	ext
	bsr	ext
var	set	1
equate	equ	2
	globals	off
hidden:
target:	dc.b	1
; The module is padded to an even size.
	end
