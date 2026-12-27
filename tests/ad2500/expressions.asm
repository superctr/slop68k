; Expressions: operators, their precedence, and the ways of writing numbers.

seven	equ	7
	dc.w	1+2*3,10-2-3,(1+2)*3
	dc.w	1+$10.shr.2,$100.shr.4+1,2+3.shl.1
	dc.w	8/2.shr.1,$40.shr.2*2,9.mod.4*2
	dc.w	2.and.3+4,1.or.2*3,1.or.2.and.0
	dc.w	$f0&$ff+1,$f0+1&$ff,$ff&$f0.shr.4
	dc.w	6.xor.3,~0,.not.1+1
	dc.w	5.gt.3,3.gt.5,5.eq.5,3.eq.3+1,5.gt.3.and.1
	dc.w	2.ugt.1,-1.ugt.1,-1.gt.1,1.lt.2,1.ult.2
	dc.w	.high.$1234,.low.$1234,.high.$123456
	dc.w	.high.$1234+1,.high.$1234.or.$ff00,.low.$1234*2,2*.low.$1234
	dc.w	(.high.$1234).gt.0
	dc.w	0ffh,$ff,FFh,0e8H,101b,%101,17o,17q,@17,10d,$42H
	dc.w	1.s,2.l,3.abc.1+4,seven.and.3
	dc.w	'AB',"CD","SP","cr","LF","HT","SQ"
	dc.b	"SP","CR",'x',"LF","HT","aSPb",0
	dc.w	$,*,$+2
	dc.w	-1,-32768,65535
	dc.b	-1,255,-128,127
	end
