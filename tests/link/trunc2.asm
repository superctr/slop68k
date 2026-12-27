; A module that starts beyond where it is linked.
	org	$f00
	.public	far
	dc.w	0
far:	dc.w	far.and.$ffff
	end
