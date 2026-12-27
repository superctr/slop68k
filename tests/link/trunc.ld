/* The modules of tests/link/trunc*.asm, placed as L68K would place them.
   The second starts with an ORG, which is added to where it would go. */
SECTIONS
{
  . = 0x20fff0;
  .text : { *trunc1.o(.text) }
  . = . + 0xf00;
  .text2 : { *trunc2.o(.text) }
}
