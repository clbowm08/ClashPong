*-------------------------------------------------------------------------
* This file is the meat and potatoes of the game mechanics in play.
* All of the subroutines listed work with bounds checking and Game movement
* functions are register independent and do not rely on set registers
*-------------------------------------------------------------------------
   ORG   $3000 
*------------------------------------------------------------------------
* Draw the ball in the new spot determined by the function in main loop,
* called every game loop iteration. Also determines the sign of the
* ball's deltaX and changes pen and fill color accordingly.
*
* sets pen color to black
*------------------------------------------------------------------------
drawBall
   move.l   #SET_PEN_COLOR_TRAP,  d0
   move.l   #BLACK, d1
   trap #15
   cmp.l    #0, deltaX
   blt BlueBall   
   
*------------------------------------------------------------------------
* If delta X is positive, change color to red
*------------------------------------------------------------------------
RedBall
   move.l   #SET_FILL_COLOR_TRAP, d0
   move.l   #RED, d1
   trap #15
   bra  ContDraw
   
*------------------------------------------------------------------------
* Otherwise, change ball color to Blue to indicate player possesion
*------------------------------------------------------------------------
BlueBall
   move.l   #SET_FILL_COLOR_TRAP, d0
   move.l   #BLUE, d1
   trap #15
   
*------------------------------------------------------------------------
* Draw the ball in new position with colors calculated
*------------------------------------------------------------------------
ContDraw
   move.l   ballX, d6 
   move.l   ballY, d7 
   move.l   d6, d1   ;Move X 
   move.l   d6, d3   ;Move X 
   move.l   d7, d2   ;Move Y 
   move.l   d7, d4   ;Move Y 

   move.l   ballSize, d5   ;Give the ball a size 
   sub   d5, d1 
   sub   d5, d2    
   add   d5, d3 
   add   d5, d4 

   move.b   #88, d0   ;Draw a circle 
   trap   #15 

   rts 

*------------------------------------------------------------------------
* Change pen color and fill color accordingly to draw player 1's paddle.
* Then, draw the new paddle in the appropiate position which has been 
* calculated using paddle deltas
*------------------------------------------------------------------------
drawPaddle0 
   move.l   #SET_FILL_COLOR_TRAP, d0
   move.l   #RED, d1
   trap #15
   
   move.l   #SET_PEN_COLOR_TRAP,  d0
   move.l   #BLACK, d1
   trap #15

   move.l   paddle0X, d6 
   move.l   paddle0Y, d7 
   move.l   d6, d1   ;Move X 
   move.l   d6, d3   ;Move X 
   move.l   d7, d2   ;Move Y 
   move.l   d7, d4   ;Move Y 

   move.l   #4, d5   ;Giving the paddle a size 
   sub   d5, d1 
   add   d5, d3 

   move.l   paddleSize, d5   ;Giving the paddle a size 
   sub   d5, d2    
   add   d5, d4 

   move.b   #87, d0   ;Drawing a block for the paddle
   trap   #15 

   rts 

*------------------------------------------------------------------------
* Same as listed above but with Paddle for player 2 instead
*------------------------------------------------------------------------
drawPaddle1   
   move.l   #SET_FILL_COLOR_TRAP, d0
   move.l   #BLUE, d1
   trap #15
   
   move.l   #SET_PEN_COLOR_TRAP,  d0
   move.l   #BLACK, d1
   trap #15

   move.l   paddle1X, d6 
   move.l   paddle1Y, d7 
   move.l   d6, d1    
   move.l   d6, d3    
   move.l   d7, d2    
   move.l   d7, d4    

   move.l   #4, d5   
   sub   d5, d1 
   add   d5, d3 

   move.l   paddleSize, d5    
   sub   d5, d2    
   add   d5, d4 

   move.b   #87, d0    
   trap   #15 

   rts 

*------------------------------------------------------------------------
* Subroutine to see if the ball has colided with the screen. Function
* is called every iteration of the main game loop to check conditions.
*------------------------------------------------------------------------
screenCollide 
   cmp   #760, d6 
   bgt   scnballXRev0 
   cmp   #240, d6 
   blt   scnballXRev1 
   cmp   #595, d7 
   bgt   scnballYRev 
   cmp   #15, d7 
   blt   scnballYRev 
   
scnendY 
   rts 

*------------------------------------------------------------------------
* Logic for whenever deciding if player 1 has scored, and conditions
* to check for if player 1 has scored. Called every iteration of main
* loop. Also Resets ball position and ball deltas whenever player 1 does
* score.
*------------------------------------------------------------------------
scnballXRev0 
   jsr  CheckBlueTowers
   move.b   score0, d0 
   add.b   #1, d0 
   move.b   d0, score0 
   move.l   #BALL_INITIAL_X, ballX 
   move.l   #BALL_INITIAL_Y, ballY 
   move.l   #-3, deltaX 
   move.l   #0, deltaY 
   rts      
   
*------------------------------------------------------------------------
* Checks to see where ball is located to determine which tower it would
* effect.
*------------------------------------------------------------------------
CheckBlueTowers:
   lea FunctionTable, a3
   cmp.l    #200, ballY
   blt  CheckBlueLeftTower
   cmp.l    #400, ballY
   blt  CheckBlueKingTower
   bra  CheckBlueRightTower
   rts
   
*------------------------------------------------------------------------
* Checks to see if determined towers have already been hit. If so, 
* it plays a song and sends the Program back to the main loop.
*------------------------------------------------------------------------
CheckBlueLeftTower:
   cmp.b    #1, blueLeftTower
   beq  AlreadyHit
   add.b    #1, blueLeftTower
   jsr UpdateTower
   rts
   
CheckBlueRightTower:
   cmp.b    #1, blueRightTower
   beq  AlreadyHit
   add.b    #1, blueRightTower
   add.l    #32, a3
   jsr UpdateTower
   rts
   
CheckBlueKingTower:
   move.b   blueLeftTower, d2
   add.b    blueRightTower, d2
   cmp.b    #2, d2
   bne  AlreadyHit
   add.b    #1, blueKingTower
   add.l    #64, a3
   jsr UpdateTower
   rts
   
*------------------------------------------------------------------------
* Once all conditions have been met, routine then updates selected 
* tower to 'destroyed' and updates boolean. Also replaces tower with
* destroyed bitmap and adds a crown to the players score.
*------------------------------------------------------------------------
AlreadyHit:
   move.l   #6, d2
   jsr  PlayMusic
   rts 
*------------------------------------------------------------------------
* Logic for whenever deciding if player 2 has scored, and conditions
* to check for if player 2 has scored. Called every iteration of main
* loop. Also Resets ball position and ball deltas whenever player 2,. does
* score.
*------------------------------------------------------------------------
scnballXRev1 
   jsr  CheckRedTowers
   move.b   score1, d0 
   add.b    #1, d0 
   move.b   d0, score1 
   move.l   #BALL_INITIAL_X, ballX 
   move.l   #BALL_INITIAL_Y, ballY 
   move.l   #3, deltaX 
   move.l   #0, deltaY 
   rts  

*------------------------------------------------------------------------
* Checks to see if determined towers have already been hit. If so, 
* it plays a song and sends the Program back to the main loop.
*------------------------------------------------------------------------
CheckRedTowers:
   lea FunctionTable, a3
   cmp.l    #200, ballY
   blt  CheckRedLeftTower
   cmp.l    #400, ballY
   blt  CheckRedKingTower
   bra  CheckRedRightTower
   rts
     
CheckRedLeftTower:
   cmp.b    #1, redLeftTower
   beq  AlreadyHit
   add.b    #1, redLeftTower
   add.l    #96, a3
   jsr UpdateTower
   rts
   
CheckRedRightTower:
   cmp.b    #1, redRightTower
   beq  AlreadyHit
   add.b    #1, redRightTower
   add.l    #128, a3
   jsr UpdateTower
   rts
   
CheckRedKingTower:
   move.b   redLeftTower, d2
   add.b    redRightTower, d2
   cmp.b    #2, d2
   bne  AlreadyHit
   add.b    #1, redKingTower
   add.l    #160, a3
   jsr UpdateTower
   rts

*------------------------------------------------------------------------
* Once all conditions have been met, routine then updates selected 
* tower to 'destroyed' and updates boolean. Also replaces tower with
* destroyed bitmap and adds a crown to the players score.
*------------------------------------------------------------------------
UpdateTower:
   move.l   #4, d2
   jsr  PlayMusic
   
   lea  DestroyedTower, a1
   move.l       (a3)+,   d0                                                                                                       d0
   move.l       (a3)+,   d1
   move.l       (a3)+,   d2
   move.l       (a3)+,   d3
   jsr  ChunkLoad
   
   lea  DestroyedTower, a1
   move.l       (a3)+,   d0
   move.l       (a3)+,   d1
   move.l       (a3)+,   d2
   move.l       (a3)+,   d3
   jsr  ChunkLoad
   
   clr.l        d0
   clr.l        d1
   clr.l        d2
   clr.l        d3
   rts

scnballYRev   
   move.l   deltaY, d0 
   neg.l   d0 
   move.l   d0, deltaY 
   jmp scnendY 


*------------------------------------------------------------------------
* Routine that checks for collision between paddle and ball, by taking
* ball X and Y coordinates and comparing them to the paddle boundaries
*------------------------------------------------------------------------
paddle0Collide 
   move.l   ballX, d0 
   move.l   ballY, d1 
   move.l   paddle0X, d6 
   move.l   paddle0Y, d7 

*------------------------------------------------------------------------
* Checks to see if the ball Y coordinate is in the Y bounds of the
* paddle
*------------------------------------------------------------------------
   move.l   d7, d5    
   sub.l   paddleSize, d5       ;Paddle Y top 
   cmp   d5, d1                 ;Compare ball Y with paddle Y 
   blt   failpaddle0            ;If its less than we fail 

   move.l   d7, d5    
   add.l   paddleSize, d5       ;Paddle Y bottom 
   cmp   d5, d1                 ;Compare ball Y with paddle Y 
   bgt   failpaddle0            ;If its greater than we fail 

*------------------------------------------------------------------------
* Checks to see if ball X is greater than the left side of the paddle's
* X
*------------------------------------------------------------------------ 
   add.l   ballSize, d6 
   cmp   d6, d0 
   bgt   failpaddle0 

*------------------------------------------------------------------------
* jump to subroutine to Flip X value, incremate it, and then give new
* Y value
*------------------------------------------------------------------------
   jmp   pdBallXRev 
   
failpaddle0   
        rts 

*------------------------------------------------------------------------
* same as above but for paddle 2 instead
*------------------------------------------------------------------------ 
paddle1Collide 
   move.l   ballX, d0 
   move.l   ballY, d1 
   move.l   paddle1X, d6 
   move.l   paddle1Y, d7 


   move.l   d7, d5    
   sub.l   paddleSize, d5       ;Paddle Y top 
   cmp   d5, d1                 ;Compare ball Y with paddle Y 
   blt   failpaddle1            ;If its less than we fail 

   move.l   d7, d5    
   add.l   paddleSize, d5       ;Paddle Y bottom 
   cmp   d5, d1                 ;Compare ball Y with paddle Y 
   bgt   failpaddle1            ;If its greater than we fail 

   sub.l   ballSize, d6 
   cmp   d6, d0 
   blt   failpaddle1 

   jmp   pdBallXRev 

failpaddle1   
        rts 

*------------------------------------------------------------------------
* Subroutine to flip X value, add 1 to it, and give the ball a new Y
* value. called when determined that a paddle/ ball collision has 
* happened. Also includes logic for determining if ball X is Pos
* or neg and what to do in both scenarios. (add 1/ subtract 1)
*------------------------------------------------------------------------
pdBallXRev   
   jsr  GetRandomNumber
   sub.l   #6, RandomNumber
   move.l  RandomNumber, deltaY
   move.l  deltaX, d0 
   cmp.l   #0,d0
   bgt     PosX
   sub.l   #1,d0
   neg.l   d0 
   move.l   d0, deltaX 
   rts 
   
PosX
   add.l   #1,d0
   neg.l   d0
   move.l  d0, deltaX
   rts
   
FunctionTable
        dc.l 748, 52,  194, 122, 88,  24,  31,  24 ;Blue Left Tower
        dc.l 748, 439, 194, 122, 190, 24,  31,  24 ;Blue Right Tower
        dc.l 817, 232, 143, 147, 128, 12,  52,  39 ;Blue King Tower
        dc.l 71,  57,  165, 117, 811, 24,  31,  24 ;Red Left Tower
        dc.l 71,  439, 165, 117, 913, 23,  31,  24 ;Red Right Tower
        dc.l 0,   230, 182, 145, 852, 7,   52,  39 ;Red King Tower
        


*~Font name~Courier New~
*~Font size~10~
*~Tab type~1~
*~Tab size~8~
