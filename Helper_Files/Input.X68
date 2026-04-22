*-----------------------------------------------------------
* Title      :
* Written by :
* Date       :
* Description:
*-----------------------------------------------------------
    ORG    $7000
InputCollection:                  ; first instruction of program

pauseLoop
   move.b   #7, d0 
   trap   #15 
   
   cmp.b   #0, d1 
   beq   faildown1
   
   move.b   #5, d0 
   trap   #15
   
   cmp.b   #'w', d1
   bne   failup0
   move.b   #0, paddle0DownFlag
   move.b   #1, paddle0UpFlag   
failup0 
   cmp.b   #'s', d1 
   bne   faildown0 
   move.b   #0, paddle0UpFlag
   move.b   #1, paddle0DownFlag 
   
faildown0 
   cmp.b   #'p', d1 
   bne   failup1 
   move.b   #0, paddle1DownFlag
   move.b   #1, paddle1UpFlag 
   
failup1 
   cmp.b   #'l', d1 
   bne   faildown1
   move.b   #0, paddle1UpFlag 
   move.b   #1, paddle1DownFlag 
   
faildown1
   rts
   


CheckInputs:
   move.l   paddle0Y, d6 
   sub.l   paddleSize, d6 
   cmp.l   #0, d6 
   bgt   paddle0nofix 
   move.b   #0, paddle0UpFlag
   move.l   #0, paddle0Delta 
   
paddle0nofix 
   move.l   paddle1Y, d6 
   sub.l   paddleSize, d6 
   cmp.l   #0, d6 
   bgt   paddle1nofix 
   move.b   #0, paddle1UpFlag 
   move.l   #0, paddle1Delta
   
paddle1nofix 
   move.l   paddle0Y, d6 
   add.l   paddleSize, d6 
   cmp.l   #610, d6 
   blt   paddle0nofix2 
   move.b   #0, paddle0DownFlag 
   move.l   #0, paddle0Delta
   
paddle0nofix2 
   move.l   paddle1Y, d6 
   add.l   paddleSize, d6 
   cmp.l   #610, d6 
   blt   paddle1nofix2 
   move.b   #0, paddle1DownFlag
   move.l   #0, paddle1Delta
 
   
paddle1nofix2 
   rts
   
   
   
CarryOutInputs:
    cmp.b   #1, paddle0UpFlag
    beq     MovePaddle0Up
    
    cmp.b   #1, paddle0DownFlag
    beq     MovePaddle0Down
    
    cmp.b   #1, paddle1UpFlag
    beq     MovePaddle1Up
    
    cmp.b   #1, paddle1DownFlag
    beq     MovePaddle1Down    
    rts
MovePaddle0Up
    move.l  #-4,    paddle0Delta
    move.b  #0,     paddle0UpFlag
    bra CarryOutInputs
MovePaddle0Down
    move.l  #4,     paddle0Delta
    move.b  #0,     paddle0DownFlag
    bra CarryOutInputs
MovePaddle1Up
    move.l  #-4,    paddle1Delta
    move.b  #0,     paddle1UpFlag
    bra CarryOutInputs
MovePaddle1Down
    move.l  #4,     paddle1Delta
    move.b  #0,     paddle1DownFlag
    bra CarryOutInputs


*~Font name~Courier New~
*~Font size~10~
*~Tab type~1~
*~Tab size~4~
