; The lower words of addresses, as the 2500 A.D. linker gives them.
	.extern	far
	.public	near
near:
	dc.w	near.and.$ffff
	dc.w	far.and.$ffff
	dc.w	(near+$10).and.$ffff
	dc.l	far
	end
