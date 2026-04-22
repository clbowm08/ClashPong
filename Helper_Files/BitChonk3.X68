

HEADER_OFFSET           equ     10
BITMAP_DIMENSIONS       equ     8
BITS_PER_PIXEL          equ     2
BITMAP_IMAGE_SIZE       equ     6

SET_SCREEN_RESOLUTION   equ     33

    ORG     $4000
*-----------------------------------------------------------------------
* called once at the begining to properly set the screen size to 
* display all bitmaps properly.
*-----------------------------------------------------------------------    
FixScreen:
    clr.l   d7
    clr.l   d5
    clr.l   d6
    move.l  a2, a1
    add.l   #18,    a1
    jsr     LittleEndianConversionLong
    move.w  d7, d5
    move.w  d7, d1
    swap    d1
    jsr     LittleEndianConversionLong
    move.w  d7, d6
    move.w  d7, d1
    move.l  #33, d0
    trap    #15
    rts
    
*-----------------------------------------------------------------------
* main draw chunk function, which reads the header and determines
* color of pixel and positions start of image with given x, y, width,
* and hieght values.
*-----------------------------------------------------------------------
DrawChunk:   
    clr.l   d1               
    move.l  CHUNK_X, d4      
    move.l  CHUNK_Y, d5        
    move.l  d4, d6             
    move.l  d5, d7
    add.l   CHUNK_W, d6   
    add.l   CHUNK_H, d7  
    move.l  a2, a1      
    clr.l   d1
    move.b  BITMAP_OFFSET, d1 
    add.l   d1, a1
    clr.l   d1                 
    clr.l   d2
    clr.l   d3
    move.w  BITMAP_W, d2   
    move.w  BITMAP_H, d3   
    sub.l   d7, d3             
    mulu    d2, d3              
    add.l   CHUNK_X, d3       
    move.l  d3, d1             
    add.l   d1, d3
    cmp.b   #3, BYTES_PER_PIXEL
    blt     ContinueSetup
    add.l   d1, d3
    cmp.b   #4, BYTES_PER_PIXEL
    bne     ContinueSetup
    add.l   d1, d3
ContinueSetup:
    add.l   d3, a1           
    sub.l   CHUNK_W, d2  
    clr.l   d1               
    move.l  d2, d5              
    cmp.b   #3, BYTES_PER_PIXEL
    bne     LongMulu
    mulu    #3, d5             
    bra     FinishSetup
LongMulu:
    mulu    #4, d5
FinishSetup:
    move.l  d7, d2           
    subi.l  #1, d2
DrawChunkLoop:
    jsr     DColor     
    move.l  #82, d0       
    move.l  d4, d1         
    trap    #15             
    addi.l  #1, d4            
    cmp.l   d4, d6           
    bne     DrawChunkLoop      
    subi.l  #1, d2            
    move.l  CHUNK_X, d4    
    add.l   d5, a1              
    cmp.l   CHUNK_Y, d2     
    bge     DrawChunkLoop       
    rts                         
LittleEndianConversionLong:
    clr.l   d7
    move.l  (a1)+, d7
    rol.w   #8, d7
    swap    d7
    rol.w   #8, d7
    rts
ReadNextPixelTriple:
    clr.l   d1
    move.b  (a1)+, d1
    lsl.l   #8, d1
    move.b  (a1)+, d1
    lsl.l   #8, d1
    move.b  (a1)+, d1
    rts
DColor:
    clr.l   d1
    jsr     ReadNextPixelTriple
    bra     ContinueColor
ContinueColor:
    move.l  #80, d0
    trap    #15
    rts
    
    ORG    $5000
*-----------------------------------------------------------------------
* handles user given deminsions and puts them into storage. Also reads
* bitmap header and determines offset to set up the draw chunk function.
*-----------------------------------------------------------------------
ChunkLoad                  ; first instruction of program
    move.l  a1, a2
    move.l  d0,     (CHUNK_X)
    move.l  d1,     (CHUNK_Y)
    move.l  d2,     (CHUNK_W)
    move.l  d3,     (CHUNK_H)
    
    clr.l   d0
    clr.l   d1
    clr.l   d2
    clr.l   d3
    
    move.l  a2, a1
    add.l   #HEADER_OFFSET, a1
    move.b  (a1), d3
    move.b  d3, BITMAP_OFFSET
    add.l  #BITMAP_DIMENSIONS, a1
    jsr     LittleEndianConversionLong
    move.w  d7, BITMAP_W
    move.w  d7, d1
    swap    d1
    jsr     LittleEndianConversionLong
    move.w  d7, BITMAP_H
    move.w  d7, d1
    move.l  #SET_SCREEN_RESOLUTION, d0
    
    add.l   #BITS_PER_PIXEL, a1
    move.b  (a1), d4
    add.l   #BITMAP_IMAGE_SIZE, a1
    jsr LittleEndianConversionLong
    move.l  d7, BITMAP_SIZE
    move.l  a2, a1
    add.l   d3, a1
    move.b  #3, BYTES_PER_PIXEL
    bra     DrawSetup
DrawSetup:
    clr.l   d3
    move.w  BITMAP_H, d4
    subi.l  #1, d4
    jsr     DrawChunk
    
    rts

*-----------------------------------------------------------------------
* variables
*-----------------------------------------------------------------------
BITMAP_W        ds.w    1
BITMAP_H        ds.w    1
BITMAP_SIZE     ds.l    1
BYTES_PER_PIXEL ds.b    1
BITMAP_OFFSET   ds.b    1
CHUNK_X         ds.l    1
CHUNK_Y         ds.l    1
CHUNK_W         ds.l    1
CHUNK_H         ds.l    1
    


















*~Font name~Courier New~
*~Font size~10~
*~Tab type~1~
*~Tab size~4~
